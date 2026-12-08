# syntax=docker/dockerfile:1

### Dev Stage
FROM openmrs/openmrs-core:2.8.x-dev-amazoncorretto-21 AS dev
WORKDIR /openmrs_distro

ARG MVN_ARGS="-s /usr/share/maven/ref/settings-docker.xml -U -P distro"
ARG MVN_COMMAND="install"

# Copy build files
COPY pom.xml ./
COPY distro ./distro/

# Build the ClinicHIS billing module at the exact merged source commit and install
# its OMOD into the local Maven repository before the distro SDK resolves modules.
ARG BILLING_MODULE_COMMIT=e6477f002cf76e982c071c0b6df4973657ddf0e0
ADD https://codeload.github.com/Bwongo-Digital-Solutions/openmrs-module-billing/tar.gz/${BILLING_MODULE_COMMIT} /tmp/openmrs-module-billing.tar.gz
RUN mkdir -p /tmp/openmrs-module-billing && \
    tar -xzf /tmp/openmrs-module-billing.tar.gz --strip-components=1 -C /tmp/openmrs-module-billing && \
    rm /tmp/openmrs-module-billing.tar.gz
RUN --mount=type=secret,id=m2settings,target=/usr/share/maven/ref/settings-docker.xml \
    mvn -s /usr/share/maven/ref/settings-docker.xml \
      -f /tmp/openmrs-module-billing/pom.xml \
      -DskipTests install

ARG CACHE_BUST
# Build the distro, but only deploy from the amd64 build
RUN --mount=type=secret,id=m2settings,target=/usr/share/maven/ref/settings-docker.xml \
    if [ "$(arch)" != "x86_64" ]; then MVN_ARGS="$MVN_ARGS -Dmaven.deploy.skip=true"; fi && \
    mvn $MVN_ARGS $MVN_COMMAND

RUN cp /openmrs_distro/distro/target/sdk-distro/web/openmrs_core/openmrs.war /openmrs/distribution/openmrs_core/

RUN cp /openmrs_distro/distro/target/sdk-distro/web/openmrs-distro.properties /openmrs/distribution/
RUN cp -R /openmrs_distro/distro/target/sdk-distro/web/openmrs_modules /openmrs/distribution/openmrs_modules/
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

# ClinicHIS Patient Documents: Initializer settings and facility logo for Visit Summary PDFs.
COPY distro/src/main/resources/openmrs_config/globalproperties/zz-patientdocuments.xml /openmrs/distribution/openmrs_config/globalproperties/zz-patientdocuments.xml
COPY frontend/assets/eron-logo.png /openmrs/distribution/openmrs_config/printing/eron-logo.png
