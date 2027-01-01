# Kolla flavoured image for prometheus-libvirt-exporter.
# Build context: a checkout of the exporter source (see build.sh).
ARG GO_IMAGE=golang:1.27-bookworm
ARG BASE_IMAGE

FROM ${GO_IMAGE} AS build
WORKDIR /src
COPY . .
ARG REVISION=unknown
RUN CGO_ENABLED=0 go build -trimpath -mod=vendor \
      -ldflags="-s -w -X main.revision=${REVISION}" -o /exporter .

# Any image that carries the Kolla runtime (kolla_start, kolla_set_configs)
# and the prometheus user works here.
FROM ${BASE_IMAGE}
USER root
# apache2-utils (htpasswd) and openssl prepare the password and certificate for
# web.yml, so nothing has to be installed on a host.
# Empty: the ceph-common that BASE_IMAGE's repositories offer by default.
# X.Y.Z or a full package version: exactly that one, taken from BASE_IMAGE's
# repositories when they have it, otherwise from CEPH_REPO.
ARG CEPH_VERSION=""
# Empty: https://download.ceph.com/debian-<X.Y.Z>
ARG CEPH_REPO=""
ARG CEPH_KEY_URL=https://download.ceph.com/keys/release.asc
ARG CEPH_KEY_FINGERPRINT=08B73419AC32B4E966C1A330E84AC2C0460F3994
RUN set -eu; \
    list=/etc/apt/sources.list.d/ceph-build.list; \
    pin=/etc/apt/preferences.d/ceph-build; \
    key=/usr/share/keyrings/ceph-build.asc; \
    find_package() { apt-cache madison ceph-common | awk -v want="$CEPH_VERSION" \
      '!found && ($3 == want || index($3, want "-") == 1) { print $3; found = 1 }'; }; \
    apt-get -o APT::Update::Error-Mode=any update; \
    if [ -n "$CEPH_VERSION" ]; then \
      package=$(find_package); \
      if [ -z "$package" ] || [ -n "$CEPH_REPO" ]; then \
        repo=${CEPH_REPO:-https://download.ceph.com/debian-${CEPH_VERSION%%-*}}; \
        . /etc/os-release; \
        echo "Adding Ceph repository $repo ($VERSION_CODENAME)"; \
        curl -fsSL --retry 3 -o "$key" "$CEPH_KEY_URL"; \
        export GNUPGHOME=$(mktemp -d); \
        gpg --batch --quiet --show-keys --with-colons "$key" \
          | grep -q "^fpr:.*:$CEPH_KEY_FINGERPRINT:" \
          || { echo "ERROR: unexpected Ceph signing key" >&2; exit 1; }; \
        rm -rf "$GNUPGHOME"; \
        echo "deb [signed-by=$key] $repo $VERSION_CODENAME main" > "$list"; \
        apt-get -o APT::Update::Error-Mode=any update \
          || { echo "ERROR: no usable Ceph repository for $VERSION_CODENAME at $repo" >&2; exit 1; }; \
        package=$(find_package); \
      fi; \
      [ -n "$package" ] || { echo "ERROR: ceph-common $CEPH_VERSION not found, available:" >&2; \
        apt-cache madison ceph-common >&2; exit 1; }; \
      printf 'Package: src:ceph\nPin: version %s\nPin-Priority: 1001\n' "$package" > "$pin"; \
    fi; \
    apt-get install -y --no-install-recommends --allow-downgrades ceph-common \
      apache2-utils openssl; \
    rm -rf /var/lib/apt/lists/* "$list" "$pin" "$key"; \
    rbd --version; ceph-conf --version; \
    command -v kolla_start htpasswd openssl; id prometheus
COPY --from=build /exporter /usr/bin/prometheus-libvirt-exporter
ARG REVISION=unknown
LABEL name="libvirt-exporter" \
      org.opencontainers.image.title="libvirt-exporter" \
      org.opencontainers.image.description="prometheus-libvirt-exporter with the Kolla runtime and Ceph RBD tools" \
      org.opencontainers.image.source="https://github.com/nguyenhuukhoi/prometheus-libvirt-exporter" \
      org.opencontainers.image.revision="${REVISION}"
USER prometheus
