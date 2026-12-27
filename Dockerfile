# SPDX-FileCopyrightText: © 2025 VEXXHOST, Inc.
# SPDX-License-Identifier: GPL-3.0-or-later
# Atmosphere-Rebuild-Time: 2024-06-25T22:49:25Z

FROM ghcr.io/vexxhost/openstack-venv-builder:2024.1@sha256:eebb8febe7acfec6a23b5b4700b44e83f30ea01a0cc02d357fa8522cb5644e4f AS build
ARG IRONIC_VERSION=24.1.5+a8e.35.2
# vexxhost/requirements pins upstream sushy, which packages.vexxhost.com does
# not serve. Install the VEXXHOST build of sushy that this release ships.
RUN <<EOF bash -xe
grep -vE '^sushy===' /upper-constraints.txt > /tmp/upper-constraints.txt
uv pip install \
    --constraint /tmp/upper-constraints.txt \
        "ironic==${IRONIC_VERSION}" \
        python-dracclient \
        sushy==5.0.1+a8e.1.0
EOF

FROM ghcr.io/vexxhost/python-base:2024.1@sha256:6a992c8a0f9b0df1d4db5695f9f93def9223a7fed5c61c178cc5079d96b45cef
RUN \
    groupadd -g 42424 ironic && \
    useradd -u 42424 -g 42424 -M -d /var/lib/ironic -s /usr/sbin/nologin -c "Ironic User" ironic && \
    mkdir -p /etc/ironic /var/log/ironic /var/lib/ironic /var/cache/ironic && \
    chown -Rv ironic:ironic /etc/ironic /var/log/ironic /var/lib/ironic /var/cache/ironic
RUN <<EOF bash -xe
apt-get update -qq
apt-get install -qq -y --no-install-recommends \
    ethtool ipmitool iproute2 ipxe lshw qemu-block-extra qemu-utils tftpd-hpa
apt-get clean
rm -rf /var/lib/apt/lists/*
EOF
COPY --from=build --link /var/lib/openstack /var/lib/openstack
