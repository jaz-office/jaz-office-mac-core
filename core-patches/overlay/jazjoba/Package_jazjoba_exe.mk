# -*- Mode: makefile-gmake; tab-width: 4; indent-tabs-mode: t -*-
#
# Jaz Office: jazjoba.exe goes to instdir/program; the installer takes it from there
# through gid_File_Exe_Jazjoba (scp2/source/ooo/file_ooo.scp), which the Start menu shortcut uses.

$(eval $(call gb_Package_Package,jazjoba_exe,$(SRCDIR)/jazjoba/files))

$(eval $(call gb_Package_add_file,jazjoba_exe,$(LIBO_BIN_FOLDER)/jazjoba.exe,jazjoba.exe))

# vim: set noet sw=4 ts=4:
