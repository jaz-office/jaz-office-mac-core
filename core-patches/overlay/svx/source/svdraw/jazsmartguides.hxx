/* -*- Mode: C++; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*- */
/*
 * Jaz Office: smart guides for moving drawing objects (Impress / Draw).
 *
 * Pure geometry, no LibreOffice types: given the selection rectangle at its proposed position,
 * the other objects on the page and the page itself, find the small correction that makes an
 * edge or the centre line up with another object or the page (or makes the gaps to neighbours
 * equal), and the guide lines to show for that position.  Used by SdrDragMove (svddrgmt.cxx).
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#pragma once

#include <algorithm>
#include <cstdlib>
#include <vector>

namespace jaz::smartguides
{
typedef long long Coord;

struct Box
{
    Coord l, t, r, b; // left, top, right, bottom (page coordinates, l <= r, t <= b)
};

struct Segment
{
    Coord x1, y1, x2, y2;
};

struct Result
{
    Coord dx = 0; // correction to add to the proposed move
    Coord dy = 0;
    std::vector<Segment> lines; // guide lines and spacing marks to draw
};

namespace detail
{
// One axis: "a" is the axis we correct (x when dir == 0), "c" the cross axis.
struct Span
{
    Coord a1, a2, c1, c2; // a1 <= a2 along the axis, c1 <= c2 across
};

inline Span toSpan(const Box& r, bool bVertical)
{
    return bVertical ? Span{ r.t, r.b, r.l, r.r } : Span{ r.l, r.r, r.t, r.b };
}

inline Segment toSegment(Coord a1, Coord c1, Coord a2, Coord c2, bool bVertical)
{
    // a = along the corrected axis; for x guides the line runs across (constant a)
    return bVertical ? Segment{ c1, a1, c2, a2 } : Segment{ a1, c1, a2, c2 };
}

inline Coord mid(Coord a, Coord b) { return a + (b - a) / 2; }

inline bool crossOverlap(const Span& x, const Span& y) { return x.c1 < y.c2 && y.c1 < x.c2; }

// nearest neighbour of s in direction (before: ends before s starts), overlapping across
inline const Span* neighbour(const Span& s, const std::vector<Span>& rOthers, bool bBefore, Coord nTol)
{
    const Span* pBest = nullptr;
    for (const Span& o : rOthers)
    {
        if (!crossOverlap(s, o))
            continue;
        if (bBefore)
        {
            if (o.a2 <= s.a1 + nTol && o.a1 < s.a1 && (!pBest || o.a2 > pBest->a2))
                pBest = &o;
        }
        else
        {
            if (o.a1 >= s.a2 - nTol && o.a2 > s.a2 && (!pBest || o.a1 < pBest->a1))
                pBest = &o;
        }
    }
    return pBest;
}

struct Axis
{
    Coord nBest;
    bool bFound;
};

// best correction along one axis (alignment of edges/centres, or equal spacing)
inline Axis bestCorrection(const Span& m, const std::vector<Span>& rOthers, const Span* pPage, Coord nTol)
{
    Axis aRes{ 0, false };
    auto consider = [&](Coord d) {
        if (std::llabs(d) <= nTol && (!aRes.bFound || std::llabs(d) < std::llabs(aRes.nBest)))
        {
            aRes.nBest = d;
            aRes.bFound = true;
        }
    };
    const Coord aMine[3] = { m.a1, mid(m.a1, m.a2), m.a2 };
    auto alignTo = [&](const Span& o) {
        const Coord aTheirs[3] = { o.a1, mid(o.a1, o.a2), o.a2 };
        for (Coord t : aTheirs)
            for (Coord v : aMine)
                consider(t - v);
    };
    for (const Span& o : rOthers)
        alignTo(o);
    if (pPage)
        alignTo(*pPage);

    // equal spacing with the neighbours on the same row / column
    const Span* pA = neighbour(m, rOthers, true, nTol);
    const Span* pB = neighbour(m, rOthers, false, nTol);
    if (pA && pB)
    {
        const Coord nGapA = m.a1 - pA->a2, nGapB = pB->a1 - m.a2;
        const Coord d = (nGapB - nGapA) / 2;
        if (nGapA + d > 0)
            consider(d);
    }
    if (pA)
    {
        if (const Span* pA2 = neighbour(*pA, rOthers, true, 0))
        {
            const Coord nGap0 = pA->a1 - pA2->a2;
            if (nGap0 > 0)
                consider(pA->a2 + nGap0 - m.a1);
        }
    }
    if (pB)
    {
        if (const Span* pB2 = neighbour(*pB, rOthers, false, 0))
        {
            const Coord nGap0 = pB2->a1 - pB->a2;
            if (nGap0 > 0)
                consider(pB->a1 - nGap0 - m.a2);
        }
    }
    return aRes;
}

// guide lines for the final position along one axis
inline void collectLines(const Span& m, const std::vector<Span>& rOthers, const Span* pPage, Coord nEps,
                         Coord nTick, bool bVertical, std::vector<Segment>& rLines)
{
    // alignment: one line per position, spanning everything aligned there
    struct Line
    {
        Coord a, c1, c2;
    };
    std::vector<Line> aLines;
    auto addLine = [&](Coord a, Coord c1, Coord c2) {
        for (Line& l : aLines)
            if (std::llabs(l.a - a) <= nEps)
            {
                l.c1 = std::min(l.c1, c1);
                l.c2 = std::max(l.c2, c2);
                return;
            }
        aLines.push_back(Line{ a, c1, c2 });
    };
    const Coord aMine[3] = { m.a1, mid(m.a1, m.a2), m.a2 };
    for (const Span& o : rOthers)
    {
        const Coord aTheirs[3] = { o.a1, mid(o.a1, o.a2), o.a2 };
        for (Coord t : aTheirs)
            for (Coord v : aMine)
                if (std::llabs(t - v) <= nEps)
                    addLine(t, std::min(m.c1, o.c1), std::max(m.c2, o.c2));
    }
    if (pPage)
    {
        const Coord aTheirs[3] = { pPage->a1, mid(pPage->a1, pPage->a2), pPage->a2 };
        for (Coord t : aTheirs)
            for (Coord v : aMine)
                if (std::llabs(t - v) <= nEps)
                    addLine(t, pPage->c1, pPage->c2);
    }
    for (const Line& l : aLines)
        rLines.push_back(toSegment(l.a, l.c1, l.a, l.c2, bVertical));

    // equal spacing: a mark across each equal gap, with end ticks
    auto gapMark = [&](const Span& x, const Span& y) { // x before y
        const Coord c = mid(std::max(x.c1, y.c1), std::min(x.c2, y.c2));
        rLines.push_back(toSegment(x.a2, c, y.a1, c, bVertical));
        rLines.push_back(toSegment(x.a2, c - nTick, x.a2, c + nTick, bVertical));
        rLines.push_back(toSegment(y.a1, c - nTick, y.a1, c + nTick, bVertical));
    };
    const Span* pA = neighbour(m, rOthers, true, 0);
    const Span* pB = neighbour(m, rOthers, false, 0);
    const Coord nGapA = pA ? m.a1 - pA->a2 : -1;
    const Coord nGapB = pB ? pB->a1 - m.a2 : -1;
    bool bMarkA = false, bMarkB = false;
    if (pA && pB && nGapA > 0 && std::llabs(nGapA - nGapB) <= nEps)
        bMarkA = bMarkB = true;
    if (pA && nGapA > 0)
        if (const Span* pA2 = neighbour(*pA, rOthers, true, 0))
            if (std::llabs((pA->a1 - pA2->a2) - nGapA) <= nEps)
            {
                gapMark(*pA2, *pA);
                bMarkA = true;
            }
    if (pB && nGapB > 0)
        if (const Span* pB2 = neighbour(*pB, rOthers, false, 0))
            if (std::llabs((pB2->a1 - pB->a2) - nGapB) <= nEps)
            {
                gapMark(*pB, *pB2);
                bMarkB = true;
            }
    if (bMarkA)
        gapMark(*pA, m);
    if (bMarkB)
        gapMark(m, *pB);
}
} // namespace detail

/** rMoving: the selection at its proposed position; nTol: snap distance (page units);
    nEps: how close counts as aligned; nTick: half length of the spacing end marks. */
inline Result compute(const Box& rMoving, const std::vector<Box>& rOthers, const Box* pPage, Coord nTol,
                      Coord nEps, Coord nTick)
{
    Result aRes;
    for (int nDir = 0; nDir < 2; ++nDir)
    {
        const bool bVertical = nDir == 1;
        std::vector<detail::Span> aOthers;
        aOthers.reserve(rOthers.size());
        for (const Box& r : rOthers)
            aOthers.push_back(detail::toSpan(r, bVertical));
        detail::Span aPage{};
        if (pPage)
            aPage = detail::toSpan(*pPage, bVertical);
        const detail::Axis a
            = detail::bestCorrection(detail::toSpan(rMoving, bVertical), aOthers, pPage ? &aPage : nullptr, nTol);
        if (a.bFound)
            (bVertical ? aRes.dy : aRes.dx) = a.nBest;
    }
    const Box aFinal{ rMoving.l + aRes.dx, rMoving.t + aRes.dy, rMoving.r + aRes.dx, rMoving.b + aRes.dy };
    for (int nDir = 0; nDir < 2; ++nDir)
    {
        const bool bVertical = nDir == 1;
        std::vector<detail::Span> aOthers;
        for (const Box& r : rOthers)
            aOthers.push_back(detail::toSpan(r, bVertical));
        detail::Span aPage{};
        if (pPage)
            aPage = detail::toSpan(*pPage, bVertical);
        detail::collectLines(detail::toSpan(aFinal, bVertical), aOthers, pPage ? &aPage : nullptr, nEps, nTick,
                             bVertical, aRes.lines);
    }
    return aRes;
}
} // namespace jaz::smartguides

/* vim:set shiftwidth=4 softtabstop=4 expandtab: */
