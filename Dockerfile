FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PATH="/opt/tools/bin:${PATH}" \
    ARTEX_JWT_KEY_DIR=/opt/artex/keys

# postgresql-16 (noble default) + scanner toolchain.
# Chromium/Playwright intentionally NOT installed: 1 GB RAM cgroup cannot host a browser.
RUN apt-get update && apt-get install -y --no-install-recommends \
      postgresql-16 postgresql-client-16 \
      nmap sqlmap python3 python3-pip curl wget ca-certificates git jq \
      unzip xz-utils less tzdata procps \
 && rm -rf /var/lib/apt/lists/*

# uid 10001 = default ARTEX agent-exec drop target (-exec-uid/-exec-gid)
RUN (id -u 10001 >/dev/null 2>&1 || useradd -m -u 10001 -s /bin/bash artex) \
 && mkdir -p /opt/tools/bin /opt/boot

COPY artex/ /opt/artex/
COPY install_tools.sh /opt/boot/install_tools.sh
COPY entrypoint.sh /opt/boot/entrypoint.sh

RUN bash /opt/boot/install_tools.sh \
 && chmod +x /opt/boot/entrypoint.sh \
 && chmod -R a+rX /opt/artex \
 && echo "artex-image-build-ok"

EXPOSE 8787 8788
CMD ["/opt/boot/entrypoint.sh"]
