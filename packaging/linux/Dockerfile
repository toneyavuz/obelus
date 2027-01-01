# The oldest system the packages are built on decides the oldest one they run on.
FROM ubuntu:22.04

ARG FLUTTER_VERSION=3.50.1

RUN apt-get update \
  && apt-get install --yes --no-install-recommends \
    ca-certificates clang cmake curl file git libgtk-3-dev ninja-build pkg-config rpm unzip xz-utils zip \
  && rm -rf /var/lib/apt/lists/*

RUN git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter /flutter \
  && git config --system --add safe.directory '*'

ENV PATH="/flutter/bin:$PATH" CI=true

RUN flutter precache --linux && flutter --version
