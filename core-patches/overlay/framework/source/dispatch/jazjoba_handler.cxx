/* -*- Mode: C++; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*- */
/*
 * Jaz Office 0082: projects of Jaz Joba (.joba) open in Jaz Joba (program/jazjoba.exe) from inside Jaz Office.
 *
 * Type "jaz_Joba_Project" (filter/source/config/fragments/types/jaz_Joba_Project.xcu, extension "joba") with this
 * class as its detect service - like the type of extensions (.oxt) and its Oxt_Handler - and content handler for
 * the type (filter/source/config/fragments/contenthandlers/org_jazoffice_comp_framework_JazJobaHandler.xcu).
 * File > Open, File > Recent Documents, the Centre ("All documents"), drag and drop go through framework's
 * LoadDispatcher, which asks content handlers before frame loaders: the project is handed to jazjoba.exe. Without
 * jazjoba.exe the open fails as before (LibreOffice has no filter for .joba). Since 0082 the Centre adds the
 * projects of Jaz Joba to the recent documents (sfx2 backingwindow.cxx, importJazJobaRecent).
 *
 * Copyright (c) 2026 Jaz Office.
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#include <sal/config.h>

#include <config_folders.h>

#include <com/sun/star/beans/PropertyValue.hpp>
#include <com/sun/star/document/XExtendedFilterDetection.hpp>
#include <com/sun/star/frame/DispatchResultEvent.hpp>
#include <com/sun/star/frame/DispatchResultState.hpp>
#include <com/sun/star/frame/XDispatchResultListener.hpp>
#include <com/sun/star/frame/XNotifyingDispatch.hpp>
#include <com/sun/star/frame/XStatusListener.hpp>
#include <com/sun/star/lang/XServiceInfo.hpp>
#include <com/sun/star/system/SystemShellExecute.hpp>
#include <com/sun/star/system/SystemShellExecuteFlags.hpp>
#include <com/sun/star/uno/XComponentContext.hpp>
#include <com/sun/star/util/URL.hpp>

#include <comphelper/diagnose_ex.hxx>
#include <comphelper/sequenceashashmap.hxx>
#include <cppuhelper/implbase.hxx>
#include <cppuhelper/supportsservice.hxx>
#include <osl/file.hxx>
#include <rtl/bootstrap.hxx>
#include <unotools/mediadescriptor.hxx>

#include <utility>

namespace
{
constexpr OUString TYPE_JOBA = u"jaz_Joba_Project"_ustr;

/// System path of program/jazjoba.exe next to soffice, or empty if Jaz Joba is not installed.
OUString jazJobaProgram()
{
    OUString aURL(u"$BRAND_BASE_DIR/" LIBO_BIN_FOLDER "/jazjoba.exe"_ustr);
    rtl::Bootstrap::expandMacros(aURL);
    osl::DirectoryItem aItem;
    if (osl::DirectoryItem::get(aURL, aItem) != osl::FileBase::E_None)
        return OUString();
    OUString aPath;
    if (osl::FileBase::getSystemPathFromFileURL(aURL, aPath) != osl::FileBase::E_None)
        return OUString();
    return aPath;
}

class JazJobaHandler final
    : public cppu::WeakImplHelper<css::lang::XServiceInfo, css::frame::XNotifyingDispatch,
                                  css::document::XExtendedFilterDetection>
{
public:
    explicit JazJobaHandler(css::uno::Reference<css::uno::XComponentContext> xContext)
        : m_xContext(std::move(xContext))
    {
    }

    // XServiceInfo
    OUString SAL_CALL getImplementationName() override
    {
        return u"org.jazoffice.comp.framework.JazJobaHandler"_ustr;
    }
    sal_Bool SAL_CALL supportsService(const OUString& rServiceName) override
    {
        return cppu::supportsService(this, rServiceName);
    }
    css::uno::Sequence<OUString> SAL_CALL getSupportedServiceNames() override
    {
        return { u"com.sun.star.frame.ContentHandler"_ustr };
    }

    // XExtendedFilterDetection: a .joba file is a project of Jaz Joba (by its extension, as for .oxt)
    OUString SAL_CALL detect(css::uno::Sequence<css::beans::PropertyValue>& rDescriptor) override
    {
        comphelper::SequenceAsHashMap aDescriptor(rDescriptor);
        const OUString aURL
            = aDescriptor.getUnpackedValueOrDefault(utl::MediaDescriptor::PROP_URL, OUString());
        if (aURL.getLength() <= 5 || !aURL.endsWithIgnoreAsciiCase(".joba"))
            return OUString();
        aDescriptor[utl::MediaDescriptor::PROP_TYPENAME] <<= TYPE_JOBA;
        aDescriptor >> rDescriptor;
        return TYPE_JOBA;
    }

    // XNotifyingDispatch
    void SAL_CALL dispatchWithNotification(
        const css::util::URL& rURL, const css::uno::Sequence<css::beans::PropertyValue>& rArgs,
        const css::uno::Reference<css::frame::XDispatchResultListener>& xListener) override;

    // XDispatch
    void SAL_CALL dispatch(const css::util::URL& rURL,
                           const css::uno::Sequence<css::beans::PropertyValue>& rArgs) override
    {
        dispatchWithNotification(rURL, rArgs, {});
    }
    void SAL_CALL addStatusListener(const css::uno::Reference<css::frame::XStatusListener>&,
                                    const css::util::URL&) override
    {
    }
    void SAL_CALL removeStatusListener(const css::uno::Reference<css::frame::XStatusListener>&,
                                       const css::util::URL&) override
    {
    }

private:
    bool openInJazJoba(const OUString& rDocURL);

    css::uno::Reference<css::uno::XComponentContext> m_xContext;
};

void JazJobaHandler::dispatchWithNotification(
    const css::util::URL& rURL, const css::uno::Sequence<css::beans::PropertyValue>& rArgs,
    const css::uno::Reference<css::frame::XDispatchResultListener>& xListener)
{
    comphelper::SequenceAsHashMap aDescriptor(rArgs);
    const OUString aDocURL
        = aDescriptor.getUnpackedValueOrDefault(utl::MediaDescriptor::PROP_URL, rURL.Complete);
    const bool bDone = openInJazJoba(aDocURL);
    if (xListener.is())
    {
        css::frame::DispatchResultEvent aEvent;
        aEvent.Source = getXWeak();
        aEvent.State = bDone ? css::frame::DispatchResultState::SUCCESS
                             : css::frame::DispatchResultState::FAILURE;
        xListener->dispatchFinished(aEvent);
    }
}

bool JazJobaHandler::openInJazJoba(const OUString& rDocURL)
{
    const OUString aProgram = jazJobaProgram();
    OUString aDocPath;
    if (aProgram.isEmpty()
        || osl::FileBase::getSystemPathFromFileURL(rDocURL, aDocPath) != osl::FileBase::E_None)
        return false;
    try
    {
        css::uno::Reference<css::system::XSystemShellExecute> xShell(
            css::system::SystemShellExecute::create(m_xContext));
        xShell->execute(aProgram, OUString::Concat(u"\"") + aDocPath + u"\"",
                        css::system::SystemShellExecuteFlags::DEFAULTS);
        return true;
    }
    catch (const css::uno::Exception&)
    {
        TOOLS_WARN_EXCEPTION("fwk.dispatch", "Jaz Joba could not be started");
    }
    return false;
}
}

extern "C" SAL_DLLPUBLIC_EXPORT css::uno::XInterface*
framework_JazJobaHandler_get_implementation(css::uno::XComponentContext* context,
                                            css::uno::Sequence<css::uno::Any> const&)
{
    return cppu::acquire(new JazJobaHandler(context));
}

/* vim:set shiftwidth=4 softtabstop=4 expandtab: */
