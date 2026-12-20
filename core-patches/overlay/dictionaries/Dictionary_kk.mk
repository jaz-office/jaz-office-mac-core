# -*- Mode: makefile-gmake; tab-width: 4; indent-tabs-mode: t -*-
#
# This file is part of Jaz Office, based on the LibreOffice project.
#
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.
#

$(eval $(call gb_Dictionary_Dictionary,dict-kk,dictionaries/kk_KZ))

$(eval $(call gb_Dictionary_add_root_files,dict-kk,\
	dictionaries/kk_KZ/hyph_kk_KZ.dic \
	dictionaries/kk_KZ/kk_KZ.aff \
	dictionaries/kk_KZ/kk_KZ.dic \
	dictionaries/kk_KZ/README_kk_KZ.txt \
))

# vim: set noet sw=4 ts=4:
