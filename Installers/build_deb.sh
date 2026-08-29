#!/usr/bin/env bash
# Build the cif-fixnigrpcpath Ubuntu package.
#
# dpkg-deb requires DEBIAN/ mode 0755-0775. WSL's Windows mounts (/mnt/d)
# report 777 and ignore chmod, so the template is copied to a native Linux
# staging directory before packaging.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEB_TEMPLATE="${SCRIPT_DIR}/cif_fix_nigrpc_path_deb"
GRPC_SO="${DEB_TEMPLATE}/usr/local/natinst/lib/liblabview_grpc_server.so"

if [[ ! -d "${DEB_TEMPLATE}/DEBIAN" ]]; then
  echo "Error: deb template not found at ${DEB_TEMPLATE}" >&2
  exit 1
fi

if [[ ! -f "${GRPC_SO}" ]]; then
  echo "Error: Missing ${GRPC_SO}" >&2
  echo "Copy liblabview_grpc_server.so into the template before building." >&2
  exit 1
fi

PKG_VERSION="$(grep "^Version:" "${DEB_TEMPLATE}/DEBIAN/control" | awk '{print $2}')"
if [[ -z "${PKG_VERSION}" ]]; then
  echo "Error: Could not find version in ${DEB_TEMPLATE}/DEBIAN/control" >&2
  exit 1
fi

STAGING="$(mktemp -d)"
trap 'rm -rf "${STAGING}"' EXIT
cp -a "${DEB_TEMPLATE}/." "${STAGING}/"

# Empty maintainer scripts are invalid; the template may contain placeholders.
for script in preinst postinst prerm postrm; do
  if [[ -e "${STAGING}/DEBIAN/${script}" && ! -s "${STAGING}/DEBIAN/${script}" ]]; then
    rm -f "${STAGING}/DEBIAN/${script}"
  fi
done

chmod 0755 "${STAGING}/DEBIAN"
chmod 0644 "${STAGING}/DEBIAN/control"
for script in preinst postinst prerm postrm; do
  if [[ -f "${STAGING}/DEBIAN/${script}" ]]; then
    chmod 0755 "${STAGING}/DEBIAN/${script}"
  fi
done

OUT="${SCRIPT_DIR}/cif-fixnigrpcpath.${PKG_VERSION}.deb"
dpkg-deb --build --root-owner-group "${STAGING}" "${OUT}"
echo "Successfully created ${OUT}"
