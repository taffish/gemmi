FROM debian:12-slim AS builder

ARG TARGETARCH
ARG GEMMI_VERSION=0.7.5
ARG GEMMI_TAG=v0.7.5
ARG GEMMI_COMMIT=f73148f53f779fa9d9e78b014667928243b5c2a8
ARG GEMMI_SOURCE_URL=https://github.com/project-gemmi/gemmi/archive/refs/tags/v0.7.5.tar.gz
ARG GEMMI_SOURCE_SHA256=9e2a8a51e62c69bf43f62aadf527ca4312860de8a36c12a8747d3e8ae556f0b3
ARG GEMMI_PYTHON_AMD64_WHEEL_URL=https://files.pythonhosted.org/packages/48/eb/46e443fc70b4aabe6e775521ff476aefb051db9acabb16a5cb51f04e3e2b/gemmi-0.7.5-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl
ARG GEMMI_PYTHON_AMD64_WHEEL_SHA256=895c63c7bcf30cffba97cf12c89dc3905f4645f838c17009b4534459a6c53a1e
ARG GEMMI_PYTHON_ARM64_WHEEL_URL=https://files.pythonhosted.org/packages/2a/42/a60fd259b99785f04fe5c7fdbda1ec9c10aa9641d4efe9186c019a1689d9/gemmi-0.7.5-cp311-cp311-manylinux_2_27_aarch64.manylinux_2_28_aarch64.whl
ARG GEMMI_PYTHON_ARM64_WHEEL_SHA256=fcd6b82ce6b33049aa43d2aaed167090a77eaa1370f51f5422a683edfe2eec97

ENV DEBIAN_FRONTEND=noninteractive

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            build-essential \
            ca-certificates \
            cmake \
            curl \
            ninja-build \
            unzip; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      sleep 5; \
    done; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb

WORKDIR /tmp/gemmi-build

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors \
      --connect-timeout 20 --max-time 1800 -fsSL \
      "${GEMMI_SOURCE_URL}" -o "gemmi-${GEMMI_VERSION}.tar.gz"; \
    echo "${GEMMI_SOURCE_SHA256}  gemmi-${GEMMI_VERSION}.tar.gz" | sha256sum -c -; \
    case "${TARGETARCH}" in \
      amd64) \
        python_wheel_url="${GEMMI_PYTHON_AMD64_WHEEL_URL}"; \
        python_wheel_sha256="${GEMMI_PYTHON_AMD64_WHEEL_SHA256}"; \
        ;; \
      arm64) \
        python_wheel_url="${GEMMI_PYTHON_ARM64_WHEEL_URL}"; \
        python_wheel_sha256="${GEMMI_PYTHON_ARM64_WHEEL_SHA256}"; \
        ;; \
      *) \
        echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; \
        exit 1; \
        ;; \
    esac; \
    curl --retry 5 --retry-delay 2 --retry-all-errors \
      --connect-timeout 20 --max-time 1800 -fsSL \
      "${python_wheel_url}" -o gemmi-python.whl; \
    echo "${python_wheel_sha256}  gemmi-python.whl" | sha256sum -c -; \
    mkdir -p source /opt/gemmi/python; \
    tar --no-same-owner -xzf "gemmi-${GEMMI_VERSION}.tar.gz" \
      -C source --strip-components=1; \
    unzip -q gemmi-python.whl -d /opt/gemmi/python; \
    grep -Fx "#define GEMMI_VERSION \"${GEMMI_VERSION}\"" \
      source/include/gemmi/version.hpp >/dev/null; \
    cmake -S source -B build -G Ninja \
      -DBUILD_GEMMI_PROGRAM=ON \
      -DBUILD_SHARED_LIBS=OFF \
      -DCMAKE_BUILD_TYPE=MinSizeRel \
      -DCMAKE_INSTALL_PREFIX=/opt/gemmi \
      -DFETCH_ZLIB_NG=OFF \
      -DINSTALL_DEV_FILES=OFF \
      -DINTERNAL_ZLIB=ON \
      -DSTRIP_BINARY=ON \
      -DUSE_FORTRAN=OFF \
      -DUSE_PYTHON=OFF \
      -DUSE_ZLIB_NG=OFF \
      2>&1 | tee cmake-configure.log; \
    cmake --build build --parallel "$(nproc)" --target gemmi_prog; \
    cmake --install build --strip; \
    mkdir -p \
      /opt/gemmi/share/doc/gemmi \
      /opt/gemmi/share/licenses/gemmi \
      /opt/gemmi/share/provenance/gemmi \
      /opt/gemmi/share/source/gemmi \
      /opt/gemmi/share/testdata; \
    install -m 0644 source/README.md \
      /opt/gemmi/share/doc/gemmi/README-upstream.md; \
    install -m 0644 source/LICENSE.txt \
      /opt/gemmi/share/licenses/gemmi/LICENSE.txt; \
    install -m 0644 source/third_party/README \
      /opt/gemmi/share/licenses/gemmi/THIRD-PARTY.txt; \
    install -m 0644 source/third_party/zlib/LICENSE \
      /opt/gemmi/share/licenses/gemmi/ZLIB-LICENSE.txt; \
    install -m 0644 source/include/gemmi/third_party/tao/LICENSE \
      /opt/gemmi/share/licenses/gemmi/TAOCPP-PEGTL-LICENSE.txt; \
    install -m 0644 "gemmi-${GEMMI_VERSION}.tar.gz" \
      "/opt/gemmi/share/source/gemmi/gemmi-${GEMMI_VERSION}.tar.gz"; \
    install -m 0644 cmake-configure.log \
      /opt/gemmi/share/provenance/gemmi/cmake-configure.log; \
    dpkg-query -W -f='${binary:Package}\t${Version}\n' | sort \
      > /opt/gemmi/share/provenance/gemmi/build-packages.tsv; \
    { \
      printf 'upstream_name=Gemmi\n'; \
      printf 'upstream_repo=https://github.com/project-gemmi/gemmi\n'; \
      printf 'upstream_tag=%s\n' "${GEMMI_TAG}"; \
      printf 'upstream_version=%s\n' "${GEMMI_VERSION}"; \
      printf 'upstream_commit=%s\n' "${GEMMI_COMMIT}"; \
      printf 'source_url=%s\n' "${GEMMI_SOURCE_URL}"; \
      printf 'source_sha256=%s\n' "${GEMMI_SOURCE_SHA256}"; \
      printf 'python_wheel_url=%s\n' "${python_wheel_url}"; \
      printf 'python_wheel_sha256=%s\n' "${python_wheel_sha256}"; \
      printf 'build_arch=%s\n' "${TARGETARCH}"; \
      printf 'build=source CMake MinSizeRel static internal zlib\n'; \
      printf 'included=complete gemmi CLI program and official CPython 3.11 API wheel\n'; \
      printf 'excluded=C++ development SDK, Fortran bindings, WebAssembly, tests, and external CCP4 data\n'; \
    } > /opt/gemmi/share/provenance/gemmi/source.txt; \
    find /opt/gemmi -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    find /opt/gemmi -type f \( -name '*.pyc' -o -name '*.pyo' -o -name '*.a' \) -delete; \
    chmod -R a+rX /opt/gemmi

FROM debian:12-slim AS runtime

ARG GEMMI_VERSION=0.7.5
ARG GEMMI_TAG=v0.7.5
ARG GEMMI_COMMIT=f73148f53f779fa9d9e78b014667928243b5c2a8
ARG GEMMI_SOURCE_SHA256=9e2a8a51e62c69bf43f62aadf527ca4312860de8a36c12a8747d3e8ae556f0b3

ENV DEBIAN_FRONTEND=noninteractive

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

LABEL org.opencontainers.image.title="Gemmi" \
      org.opencontainers.image.description="TAFFISH runtime for Gemmi structural biology CLI and Python API" \
      org.opencontainers.image.source="https://github.com/project-gemmi/gemmi" \
      org.opencontainers.image.licenses="MPL-2.0 OR LGPL-3.0-only"

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            ca-certificates \
            coreutils \
            findutils \
            grep \
            libc-bin \
            libstdc++6 \
            python3; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      sleep 5; \
    done; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb /tmp/* /var/tmp/*

COPY --from=builder /opt/gemmi /opt/gemmi
COPY docker/gemmi-smoke.sh /opt/gemmi/share/testdata/gemmi-smoke.sh

ENV PATH=/opt/gemmi/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    PYTHONPATH=/opt/gemmi/python \
    PYTHONNOUSERSITE=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=gemmi \
    TAFFISH_VERSION=${GEMMI_VERSION} \
    TAFFISH_RELEASE=1

FROM runtime AS final

RUN set -eux; \
    chmod 0755 /opt/gemmi/share/testdata/gemmi-smoke.sh; \
    dpkg-query -W -f='${binary:Package}\t${Version}\n' | sort \
      > /opt/gemmi/share/provenance/gemmi/runtime-packages.tsv; \
    /opt/gemmi/share/testdata/gemmi-smoke.sh buildtime; \
    ldd /opt/gemmi/bin/gemmi > /tmp/gemmi-ldd.txt; \
    find /opt/gemmi/python -type f -name '*.so' -print0 \
      | xargs -0 -r ldd >> /tmp/gemmi-ldd.txt; \
    if grep -F 'not found' /tmp/gemmi-ldd.txt; then exit 1; fi; \
    echo "${GEMMI_SOURCE_SHA256}  /opt/gemmi/share/source/gemmi/gemmi-${GEMMI_VERSION}.tar.gz" \
      | sha256sum -c -; \
    grep -Fx "upstream_tag=${GEMMI_TAG}" \
      /opt/gemmi/share/provenance/gemmi/source.txt >/dev/null; \
    grep -Fx "upstream_commit=${GEMMI_COMMIT}" \
      /opt/gemmi/share/provenance/gemmi/source.txt >/dev/null; \
    rm -rf /tmp/taf-gemmi-* /tmp/gemmi-ldd.txt /root/.cache

WORKDIR /root
