# Docker daemon for ZeroClaw's per-command sandboxes, with gVisor (runsc) as the default runtime.
FROM docker:29-dind

LABEL org.opencontainers.image.source=https://github.com/wo88le/dind-gvisor

#ARG GVISOR_RELEASE=latest
ARG GVISOR_RELEASE=20261207.3

# gVisor ships as a tarball now: runsc, containerd-shim-runsc-v1, and gvisor-bin/ (must stay next to runsc).
RUN set -eux; \
    apk add --no-cache curl tar zstd; \
    arch="$(uname -m)"; \
    url="https://storage.googleapis.com/gvisor/releases/release/${GVISOR_RELEASE}/${arch}"; \
    cd /tmp; \
    curl -fsSLO "${url}/gvisor.tar.zstd"; \
    curl -fsSLO "${url}/gvisor.tar.zstd.sha512"; \
    sha512sum -c gvisor.tar.zstd.sha512; \
    tar --zstd -xf gvisor.tar.zstd -C /usr/local/bin; \
    rm -f gvisor.tar.zstd gvisor.tar.zstd.sha512; \
    chmod a+rx /usr/local/bin/runsc; \
    runsc --version; \
    addgroup -g 2376 docker-agent

COPY daemon.json /etc/docker/daemon.json

# Plain `dockerd` (no flags) so the entrypoint doesn't add its own --host flags,
# which would conflict with "hosts" in daemon.json. It still adds tini and the dind cgroup setup.
ENV DOCKER_TLS_CERTDIR=""
CMD ["dockerd"]
