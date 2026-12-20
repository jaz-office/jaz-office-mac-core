# Jaz Office for macOS — core

Jaz Office is a Kazakhstan office suite based on [LibreOffice](https://www.libreoffice.org) (The Document Foundation).
This repository builds the Jaz Office core for macOS in GitHub Actions: LibreOffice 26.8.3.1 with the Jaz Office
changes.

- `core-patches/*.patch` — changes to LibreOffice files, applied in the order of their numbers (`patch -p1`);
  `core-patches/overlay` — files copied over the LibreOffice source; `core-patches/branding` — brand pictures.
  Changes to LibreOffice files are distributed under the Mozilla Public License 2.0, like LibreOffice itself.
- `build/mac` — macOS build scripts; `.github/workflows/core.yml` — the build.
- The Jaz Office name, logo and icons are the brand of BIGVIA LLP (Kazakhstan) and are not licensed for other products.
- The programs and extensions of Jaz Office that are not part of LibreOffice are separate works of the right holder
  and are not in this repository.

Rights holder and seller of Jaz Office: BIGVIA LLP, Astana, Kazakhstan — https://jazhub.kz
