# SPDX-FileCopyrightText: © 2025 VEXXHOST, Inc.
# SPDX-License-Identifier: GPL-3.0-or-later
# Atmosphere-Rebuild-Time: 2024-06-25T22:49:25Z

FROM ghcr.io/vexxhost/openstack-venv-builder:2024.1@sha256:fa4b9dd0b5a3e2f0add3a1078e7b000259e70d6134710fe0c3d3db6b2be94f91 AS build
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

FROM ghcr.io/vexxhost/python-base:2024.1@sha256:e8325a11a5f7987c0705a906108b98204b4f7fefaef837edec97bf0e4dc4c8a1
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
