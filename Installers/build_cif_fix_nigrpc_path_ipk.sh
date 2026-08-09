#!/usr/bin/env bash
# End-to-end build for the cif_fix_nigrpc_path_ipk LabVIEW RT package.
#
# Workflow:
#   1. Copy the checked-in IPK template into a staging directory
#   2. Normalize text files to LF line endings for Linux/RT
#   3. Create the .ipk archive with opkg-build and move it to Installers/output/
#
# Place liblabview_grpc_server.so in the template at
# cif_fix_nigrpc_path_ipk/usr/local/natinst/lib/ before building.
#
# Uses Installers/opkg-utils/opkg-build when opkg-build is not installed system-wide.
# Requires binutils (ar), tar, gzip, and python3.
#
# Usage:
#   bash Installers/build_cif_fix_nigrpc_path_ipk.sh
#
# On Windows, prefer Installers/build_cif_fix_nigrpc_path_ipk.bat which invokes this
# script through WSL.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IPK_TEMPLATE="${SCRIPT_DIR}/cif_fix_nigrpc_path_ipk"
STAGING_DIR="${SCRIPT_DIR}/staging/cif_fix_nigrpc_path_ipk"
OUTPUT_DIR="${SCRIPT_DIR}/output"
BUILD_IPK="${SCRIPT_DIR}/build_ipk.sh"
GRPC_SO="${IPK_TEMPLATE}/usr/local/natinst/lib/liblabview_grpc_server.so"

if [[ ! -d "${IPK_TEMPLATE}" ]]; then
  echo "Error: IPK template not found at ${IPK_TEMPLATE}" >&2
  exit 1
fi

if [[ ! -f "${GRPC_SO}" ]]; then
  echo "Error: Missing ${GRPC_SO}" >&2
  echo "Copy liblabview_grpc_server.so into the template before building." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required for line-ending normalization." >&2
  exit 1
fi

if ! command -v ar >/dev/null 2>&1; then
  echo "Error: ar not found. Install binutils (e.g. apt install binutils)." >&2
  exit 1
fi

BUNDLED_OPKG_BUILD="${SCRIPT_DIR}/opkg-utils/opkg-build"
if ! command -v opkg-build >/dev/null 2>&1 && [[ ! -f "${BUNDLED_OPKG_BUILD}" ]]; then
  echo "Error: opkg-build not found and bundled script missing at ${BUNDLED_OPKG_BUILD}" >&2
  exit 1
fi

echo "Staging IPK template..."
rm -rf "$(dirname "${STAGING_DIR}")"
mkdir -p "${STAGING_DIR}"
cp -a "${IPK_TEMPLATE}/." "${STAGING_DIR}/"

echo "Normalizing line endings to LF..."
python3 "${SCRIPT_DIR}/normalize_ipk_line_endings.py" "${STAGING_DIR}"

echo "Building IPK..."
OUTPUT_PARENT="$(dirname "${STAGING_DIR}")"
IPK_PATH="$(
  bash "${BUILD_IPK}" "${STAGING_DIR}" "${OUTPUT_PARENT}"
)"

mkdir -p "${OUTPUT_DIR}"
FINAL_IPK="${OUTPUT_DIR}/$(basename "${IPK_PATH}")"
mv -f "${IPK_PATH}" "${FINAL_IPK}"

echo "Successfully created ${FINAL_IPK}"
