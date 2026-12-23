# All tools that build the book. The Makefile builds this image and runs every step in it.
# Ubuntu 26.04 LTS with its normal packages. Use only LTS releases here.
FROM docker.io/library/ubuntu:26.04

# The diagrams ask for Helvetica or Arial: Liberation Sans has the same letter widths
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      fonts-dejavu fonts-liberation librsvg2-bin lmodern pandoc python3 \
      texlive-fonts-recommended texlive-lang-german texlive-latex-extra texlive-xetex \
 && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8
WORKDIR /book
