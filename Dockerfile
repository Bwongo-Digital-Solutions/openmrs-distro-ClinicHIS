# syntax=docker/dockerfile:1

### Dev Stage
FROM openmrs/openmrs-core:2.8.x-dev-amazoncorretto-21 AS dev
WORKDIR /openmrs_distro

ARG MVN_ARGS="-s /usr/share/maven/ref/settings-docker.xml -U -P distro"
ARG MVN_COMMAND="install"

# Pin the UgandaEMR Sync OMOD bundled into every ClinicHIS backend image.
ARG UGANDAEMRSYNC_VERSION=3.0.7
ARG UGANDAEMRSYNC_SHA256=7ad0c73d761895eb0da05415f173c33bec97b0da4feac6754b20fcf6b1ca32c8

# Copy build files
COPY pom.xml ./
COPY distro ./distro/

ARG CACHE_BUST
# Build the distro, but only deploy from the amd64 build
RUN --mount=type=secret,id=m2settings,target=/usr/share/maven/ref/settings-docker.xml \
    if [ "$(arch)" != "x86_64" ]; then MVN_ARGS="$MVN_ARGS -Dmaven.deploy.skip=true"; fi && \
    mvn $MVN_ARGS $MVN_COMMAND

RUN cp /openmrs_distro/distro/target/sdk-distro/web/openmrs_core/openmrs.war /openmrs/distribution/openmrs_core/

RUN cp /openmrs_distro/distro/target/sdk-distro/web/openmrs-distro.properties /openmrs/distribution/
RUN cp -R /openmrs_distro/distro/target/sdk-distro/web/openmrs_modules /openmrs/distribution/openmrs_modules/

# Add UgandaEMR Sync as a bundled backend OMOD, alongside the SDK-resolved modules.
RUN curl --fail --location --retry 3 \\
    "https://github.com/Bwongo-Digital-Solutions/openmrs-module-ugandaemr-sync/releases/download/v${UGANDAEMRSYNC_VERSION}/ugandaemrsync-${UGANDAEMRSYNC_VERSION}.omod" \\
    --output "/openmrs/distribution/openmrs_modules/ugandaemrsync-${UGANDAEMRSYNC_VERSION}.omod" && \\
    echo "${UGANDAEMRSYNC_SHA256}  /openmrs/distribution/openmrs_modules/ugandaemrsync-${UGANDAEMRSYNC_VERSION}.omod" | sha256sum --check --strict
RUN cp -R /openmrs_distro/distro/target/sdk-distro/web/openmrs_owas /openmrs/distribution/openmrs_owas/
RUN cp -R /openmrs_distro/distro/target/sdk-distro/web/openmrs_config /openmrs/distribution/openmrs_config/

# Clean up after copying needed artifacts
RUN mvn $MVN_ARGS clean

### Run Stage
# Replace '2.7.x' with the exact version of openmrs-core built for production (if available)
FROM openmrs/openmrs-core:2.8.x-amazoncorretto-21

# Do not copy the war if using the correct openmrs-core image version
COPY --from=dev /openmrs/distribution/openmrs_core/openmrs.war /openmrs/distribution/openmrs_core/

COPY --from=dev /openmrs/distribution/openmrs-distro.properties /openmrs/distribution/
COPY --from=dev /openmrs/distribution/openmrs_modules /openmrs/distribution/openmrs_modules
COPY --from=dev /openmrs/distribution/openmrs_owas /openmrs/distribution/openmrs_owas
COPY --from=dev  /openmrs/distribution/openmrs_config /openmrs/distribution/openmrs_config
