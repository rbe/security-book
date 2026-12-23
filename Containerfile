# All tools that build the book. The Makefile builds this image and runs every step in it.
# Ubuntu 24.04 LTS (noble). Use only LTS releases here.
# Pinned: the base image by its digest (amd64 and arm64), all packages by the date of the Ubuntu snapshot.
# To update, change the digest, SNAPSHOT and the ca-certificates package below, then compare the results.
FROM docker.io/library/ubuntu:noble-20261214@sha256:541f4bc68ba6724c7bbf055e3f8e9fd1be134f690a5521a22e7904249ed82f09

ARG SNAPSHOT=20261220T000000Z

# The snapshot server speaks HTTPS, but the base image has no CA certificates: take them from the package
ADD https://snapshot.ubuntu.com/ubuntu/${SNAPSHOT}/pool/main/c/ca-certificates/ca-certificates_20261130ubuntu0.24.04.1_all.deb /tmp/ca.deb
RUN echo "6feae1120bdccd6ed2c8895b965f83868e6d9bbe02ea95a37c1546ac86608364  /tmp/ca.deb" | sha256sum -c \
 && dpkg-deb -x /tmp/ca.deb /tmp/ca \
 && mkdir -p /etc/ssl/certs \
 && cat /tmp/ca/usr/share/ca-certificates/mozilla/*.crt > /etc/ssl/certs/ca-certificates.crt \
 && rm -r /tmp/ca /tmp/ca.deb \
 && printf '%s\n' 'Types: deb' "URIs: https://snapshot.ubuntu.com/ubuntu/${SNAPSHOT}/" \
      'Suites: noble noble-updates noble-security' 'Components: main universe' \
      'Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg' > /etc/apt/sources.list.d/ubuntu.sources

# The diagrams ask for Helvetica or Arial: Liberation Sans has the same letter widths
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      fonts-dejavu fonts-liberation librsvg2-bin lmodern pandoc python3 \
      texlive-fonts-recommended texlive-lang-german texlive-latex-extra texlive-xetex \
 && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8
WORKDIR /book
