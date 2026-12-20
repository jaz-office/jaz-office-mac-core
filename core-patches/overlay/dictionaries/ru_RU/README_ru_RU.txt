* Copyright (c) 1997-2008, Alexander I. Lebedev

Modifications:
------------------------------------------------------------------
2012-08-24: Laszlo Nemeth (nemeth at numbertext org)
* ru_RU.aff: add TRY line for better suggestions
  (fix fdo#35001, reported by sasha.libreoffice at gmail)

Copyright:
------------------------------------------------------------------
* Copyright (c) 1997-2008, Alexander I. Lebedev

All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:
* Redistributions of source code must retain the above copyright
  notice, this list of conditions and the following disclaimer.
* Redistributions in binary form must reproduce the above copyright
  notice, this list of conditions and the following disclaimer in the
  documentation and/or other materials provided with the distribution.
* Modified versions must be clearly marked as such.
* The name of Alexander I. Lebedev may not be used to endorse or promote
  products derived from this software without specific prior written
  permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.

==================================================================
Hyphenation patterns (hyph_ru_RU.dic) - Jaz Office
==================================================================

Copyright (C) 1999-2003 Alexander I. Lebedev
License: LaTeX Project Public License (LPPL), version 1.2 or any
later version (https://latex-project.org/lppl/). The full text of
LPPL 1.3c is in LICENSE.html of Jaz Office.

The file hyph_ru_RU.dic is a MODIFIED version of hyph-ru.tex from the
hyph-utf8 package (version 2003/03/10). Changes made by the Jaz Office
project (17.11.2026):
* the TeX patterns were converted to the Hyphen (libhnj) format;
* the \hyphenation exception list (184 words) was converted to
  patterns with the weights 8 (no break) and 9 (break);
* substrings.pl of Hyphen 2.8.9 was applied;
* LEFTHYPHENMIN 2 and RIGHTHYPHENMIN 2 were added (as in hyph-ru.tex).
No pattern was changed. On 40 000 words of ru_RU.dic the result is
the same as TeX with hyph-ru.tex.

The unmodified original is available at https://ctan.org/pkg/hyph-utf8
and https://github.com/hyphenation/tex-hyphen. The authors of the
original do not provide support for this modified version; please
report problems to the Jaz Office project.

This replaces the previous hyph_ru_RU.dic of LibreOffice, whose origin
and license were not documented.
