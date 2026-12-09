# ClinicHIS branding assets

This directory contains the ClinicHIS and Eron Medical Services artwork used by the frontend.

## Active frontend logos

- `logo.svg` — ClinicHIS full-colour logo used on login screens and light backgrounds.
- `logo-white.svg` — white ClinicHIS logo for the primary navigation bar and dark backgrounds.

The OpenMRS frontend configuration references these files at `/openmrs/spa/logo.svg` and `/openmrs/spa/logo-white.svg`.

## Additional ClinicHIS images

- `clinichis.png` — ClinicHIS image asset.
- `eron-logo.png` — Eron Medical Services logo asset.

All files in this directory are copied into the frontend web root by `frontend/Dockerfile`. They can be referenced by the frontend at their deployed asset paths.

## Replacing branding

Replace `logo.svg` and `logo-white.svg` together when changing the frontend logo. Keep the filenames unchanged unless the corresponding paths in `frontend/config-core_demo.json` are also updated. Rebuild the frontend image after changing assets.
