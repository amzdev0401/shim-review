# run "docker pull ubuntu:jammy" before building.
FROM ubuntu:jammy

RUN sed -i 's/# deb-src/deb-src/' /etc/apt/sources.list && \
    apt update -y && \
    DEBIAN_FRONTEND=noninteractive apt install -y \
        devscripts \
        git-buildpackage \
        software-properties-common \
        tar \
        wget \
        git \
        curl \
        bsdmainutils \
        dos2unix \
        build-essential && \
    apt build-dep -y shim

LABEL MAINTAINER="AmZetta Technologies <sales@amzetta.com>"
LABEL VERSION="1.0"
LABEL DESCRIPTION="Docker Image To build Shim 16.1 for AmZetta Technologies."

# Get source code from release tarball and verify SHA-256 checksum
WORKDIR /opt
RUN curl -fL -O https://github.com/rhboot/shim/releases/download/16.1/shim-16.1.tar.bz2 && \
    echo "46319cd228d8f2c06c744241c0f342412329a7c630436fce7f82cf6936b1d603  shim-16.1.tar.bz2" | sha256sum -c -
RUN tar -xjf shim-16.1.tar.bz2
WORKDIR /opt/shim-16.1

# Copy vendor SBAT, certificate, and reference shim binary to docker
COPY sbat.amzetta.csv /opt/shim-16.1/data/
COPY amzetta.der /opt/shim-16.1/
COPY shimx64.efi /opt/shim-16.1/

# Collect original SHIM data (.sbat and automatic SBAT policy)
RUN objdump -s -j .sbat shimx64.efi > original_sbatdump
RUN strings -n 6 shimx64.efi | grep -A2 "2025021800" > original_sbat_auto
RUN sha256sum shimx64.efi > original_shim_hash
RUN hexdump -Cv shimx64.efi > original_shim_hexdump

RUN cp shimx64.efi shimx64.efi.orig

# Build the AmZetta SHIM from scratch with SBAT_AUTOMATIC_DATE=2025021800
RUN make VENDOR_CERT_FILE=amzetta.der VENDOR_SBAT_FILE=data/sbat.amzetta.csv SBAT_AUTOMATIC_DATE=2025021800

# Collect compiled SHIM data
RUN objdump -s -j .sbat shimx64.efi > builded_sbatdump
RUN strings -n 6 shimx64.efi | grep -A2 "2025021800" > builded_sbat_auto
RUN sha256sum shimx64.efi > builded_shim_hash
RUN hexdump -Cv shimx64.efi > builded_shim_hexdump

# Verify expected automatic SBAT level (sbat,1,2025021800 / shim,4 / grub,5)
RUN printf "sbat,1,2025021800\nshim,4\ngrub,5\n" > expected_sbat_auto && \
    diff -u expected_sbat_auto builded_sbat_auto

# Display hash built shim and original shim
RUN cat builded_shim_hash
RUN cat original_shim_hash

# Display sbat and automatic SBAT policy of built shim and original shim
RUN cat builded_sbatdump
RUN cat original_sbatdump
RUN cat builded_sbat_auto

# Compare the SHIM content against reference binary
RUN diff builded_sbat_auto original_sbat_auto
RUN diff builded_shim_hash original_shim_hash
RUN diff builded_shim_hexdump original_shim_hexdump
RUN diff builded_sbatdump original_sbatdump
