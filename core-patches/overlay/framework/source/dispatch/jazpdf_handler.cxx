/* -*- Mode: C++; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*- */
/*
 * Jaz Office: PDF files open in Jaz PDF (program/jazpdf.exe) instead of Draw.
 *
 * Content handler for the type "pdf_Portable_Document_Format", registered in
 * filter/source/config/fragments/contenthandlers/org_jazoffice_comp_framework_JazPdfHandler.xcu.
 * Every interactive open - File > Open, Start Center, recent documents, drag and drop, and files
 * passed on the command line (Explorer) - goes through framework's LoadDispatcher, and LoadEnv asks
 * content handlers before frame loaders. Hybrid PDFs (an ODF document with a PDF view) and installs
 * without jazpdf.exe are opened as before (Draw or the module of the hybrid document).
 * Hidden loading (printing, conversion, macros with Hidden=true) does not use content handlers.
 *
 * Copyright (c) 2026 Jaz Office.
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#include <sal/config.h>

#include <config_folders.h>

#include <com/sun/star/beans/PropertyValue.hpp>
#include <com/sun/star/frame/Desktop.hpp>
#include <com/sun/star/frame/DispatchResultEvent.hpp>
#include <com/sun/star/frame/DispatchResultState.hpp>
#include <com/sun/star/frame/XDispatchResultListener.hpp>
#include <com/sun/star/frame/XNotifyingDispatch.hpp>
#include <com/sun/star/frame/XStatusListener.hpp>
#include <com/sun/star/lang/XComponent.hpp>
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
/// System path of program/jazpdf.exe next to soffice, or empty if Jaz PDF is not installed.
OUString jazPdfProgram()
{
    OUString aURL(u"$BRAND_BASE_DIR/" LIBO_BIN_FOLDER "/jazpdf.exe"_ustr);
    rtl::Bootstrap::expandMacros(aURL);
    osl::DirectoryItem aItem;
    if (osl::DirectoryItem::get(aURL, aItem) != osl::FileBase::E_None)
        return OUString();
    OUString aPath;
    if (osl::FileBase::getSystemPathFromFileURL(aURL, aPath) != osl::FileBase::E_None)
        return OUString();
    return aPath;
}

class JazPdfHandler final
    : public cppu::WeakImplHelper<css::lang::XServiceInfo, css::frame::XNotifyingDispatch>
{
public:
    explicit JazPdfHandler(css::uno::Reference<css::uno::XComponentContext> xContext)
        : m_xContext(std::move(xContext))
    {
    }

    // XServiceInfo
    OUString SAL_CALL getImplementationName() override
    {
        return u"org.jazoffice.comp.framework.JazPdfHandler"_ustr;
    }
    sal_Bool SAL_CALL supportsService(const OUString& rServiceName) override
    {
        return cppu::supportsService(this, rServiceName);
    }
    css::uno::Sequence<OUString> SAL_CALL getSupportedServiceNames() override
    {
        return { u"com.sun.star.frame.ContentHandler"_ustr };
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
    bool openInJazPdf(const OUString& rDocURL);
    bool openAsBefore(const css::util::URL& rURL,
                      const css::uno::Sequence<css::beans::PropertyValue>& rArgs);

    css::uno::Reference<css::uno::XComponentContext> m_xContext;
};

void JazPdfHandler::dispatchWithNotification(
    const css::util::URL& rURL, const css::uno::Sequence<css::beans::PropertyValue>& rArgs,
    const css::uno::Reference<css::frame::XDispatchResultListener>& xListener)
{
    comphelper::SequenceAsHashMap aDescriptor(rArgs);
    const OUString aFilter
        = aDescriptor.getUnpackedValueOrDefault(utl::MediaDescriptor::PROP_FILTERNAME, OUString());
    const OUString aDocURL
        = aDescriptor.getUnpackedValueOrDefault(utl::MediaDescriptor::PROP_URL, rURL.Complete);

    // A hybrid PDF carries an ODF document: open that document, as LibreOffice always did.
    const bool bHybrid = aFilter.indexOf("_pdf_addstream_import") >= 0;
    bool bDone = !bHybrid && openInJazPdf(aDocURL);
    if (!bDone)
        bDone = openAsBefore(rURL, rArgs);

    if (xListener.is())
    {
        css::frame::DispatchResultEvent aEvent;
        aEvent.Source = getXWeak();
        aEvent.State = bDone ? css::frame::DispatchResultState::SUCCESS
                             : css::frame::DispatchResultState::FAILURE;
        xListener->dispatchFinished(aEvent);
    }
}

bool JazPdfHandler::openInJazPdf(const OUString& rDocURL)
{
    const OUString aProgram = jazPdfProgram();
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
        TOOLS_WARN_EXCEPTION("fwk.dispatch", "Jaz PDF could not be started");
    }
    return false;
}

bool JazPdfHandler::openAsBefore(const css::util::URL& rURL,
                                 const css::uno::Sequence<css::beans::PropertyValue>& rArgs)
{
    try
    {
        // Desktop::loadComponentFromURL does not ask content handlers, so this goes to Draw
        // (or to the module of a hybrid PDF) and does not come back here.
        css::uno::Reference<css::frame::XDesktop2> xDesktop
            = css::frame::Desktop::create(m_xContext);
        css::uno::Reference<css::lang::XComponent> xDoc
            = xDesktop->loadComponentFromURL(rURL.Complete, u"_default"_ustr, 0, rArgs);
        return xDoc.is();
    }
    catch (const css::uno::Exception&)
    {
        TOOLS_WARN_EXCEPTION("fwk.dispatch", "PDF could not be opened");
    }
    return false;
}
}

extern "C" SAL_DLLPUBLIC_EXPORT css::uno::XInterface*
framework_JazPdfHandler_get_implementation(css::uno::XComponentContext* context,
                                           css::uno::Sequence<css::uno::Any> const&)
{
    return cppu::acquire(new JazPdfHandler(context));
}

/* vim:set shiftwidth=4 softtabstop=4 expandtab: */
