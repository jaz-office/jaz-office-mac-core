# -*- Mode: makefile-gmake; tab-width: 4; indent-tabs-mode: t -*-
#
# Jaz Office: jazpdf.exe goes to instdir/program; the installer takes it from there
# through gid_File_Exe_Jazpdf (scp2/source/ooo/file_ooo.scp), which the Start menu shortcut uses.

$(eval $(call gb_Package_Package,jazpdf_exe,$(SRCDIR)/jazpdf/files))

$(eval $(call gb_Package_add_file,jazpdf_exe,$(LIBO_BIN_FOLDER)/jazpdf.exe,jazpdf.exe))

# vim: set noet sw=4 ts=4:
