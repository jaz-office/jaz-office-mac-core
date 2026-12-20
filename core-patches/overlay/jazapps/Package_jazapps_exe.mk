# -*- Mode: makefile-gmake; tab-width: 4; indent-tabs-mode: t -*-
#
# Jaz Office: jazsyzba.exe and jazsuret.exe go to instdir/program; the installer takes them from there
# through gid_File_Exe_Jazsyzba and gid_File_Exe_Jazsuret (scp2/source/ooo/file_ooo.scp).

$(eval $(call gb_Package_Package,jazapps_exe,$(SRCDIR)/jazapps/files))

$(eval $(call gb_Package_add_file,jazapps_exe,$(LIBO_BIN_FOLDER)/jazsyzba.exe,jazsyzba.exe))
$(eval $(call gb_Package_add_file,jazapps_exe,$(LIBO_BIN_FOLDER)/jazsuret.exe,jazsuret.exe))

# vim: set noet sw=4 ts=4:
