Instructions to build installers for RT (ipk), Windows (NSIS), and Ubuntu (deb)

## cif_fix_nigrpc_path_ipk (LabVIEW RT)

1. Update the version in `Installers/cif_fix_nigrpc_path_ipk/CONTROL/control` when needed.
2. Copy `liblabview_grpc_server.so` into `Installers/cif_fix_nigrpc_path_ipk/usr/local/natinst/lib/` before building (the `.so` is gitignored).
3. Build host needs `binutils`, `tar`, `gzip`, and `python3` (e.g. `sudo apt install binutils tar gzip python3`). The build uses the bundled `Installers/opkg-utils/opkg-build` script; Ubuntu/WSL does not provide an `opkg-utils` apt package.
4. From Windows, run:

   `Installers\build_cif_fix_nigrpc_path_ipk.bat`

   Or from WSL/Linux:

   `bash Installers/build_cif_fix_nigrpc_path_ipk.sh`

The build stages `Installers/cif_fix_nigrpc_path_ipk/`, normalizes text files to LF line endings, packages with `opkg-build`, and writes `cif-fixnigrpcpath_<version>_<arch>.ipk` to `Installers/output/`.

## cif_fix_nigrpc_path Windows (NSIS)

Run `Installers\Windows\build_nsis.bat`.

## cif_fix_nigrpc_path_deb (Ubuntu)

Update the version in `Installers/cif_fix_nigrpc_path_deb/DEBIAN/control`.

From WSL/Linux:

`bash Installers/build_deb.sh`

The `.deb` is created in `Installers/`.
