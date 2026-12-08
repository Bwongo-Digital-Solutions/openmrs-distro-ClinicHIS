# ClinicHIS frontend packages

The ClinicHIS patient test-results microfrontend is built from the maintained fork:

- Repository: https://github.com/Bwongo-Digital-Solutions/openmrs-esm-patient-chart
- Branch: `eron-clinichis-lab-print`
- Package: `@openmrs/esm-patient-tests-app@11.3.0-eron.1`
- Release asset: `openmrs-esm-patient-tests-app-11.3.0-eron.1.tgz`

The frontend Dockerfile downloads this versioned release asset into this build-stage directory before running OpenMRS SPA assembly. The SPA assembly configuration maps the existing `@openmrs/esm-patient-tests-app` module to that local tarball, so the ClinicHIS package replaces the upstream print implementation without adding a second patient-tests app.

To build a new package version, update the fork's package version and release tag, then update the asset version in `frontend/Dockerfile` and `frontend/spa-assemble-config.json`.
