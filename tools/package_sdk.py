"""Package the three installed SDKs as reproducible, portable ZIP files."""

import argparse
import hashlib
from pathlib import Path
import stat
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

PLATFORMS = {
    "linux-x86_64": "libWithlandCore.a",
    "macos-universal": "libWithlandCore.a",
    "windows-x64": "WithlandCore.lib",
}


def package(source: Path, output: Path) -> None:
    output.mkdir(parents=True, exist_ok=True)
    names = []
    for platform, library in PLATFORMS.items():
        name = f"withland-core-sdk-{platform}"
        sdk = source / name
        files = sorted(sdk.rglob("*"))
        paths = {path.name for path in files if path.is_file()}
        if not {library, "colonist.hpp", "WithlandCoreConfig.cmake", "LICENSE"} <= paths:
            raise ValueError(f"{name}: required installed SDK files are missing")
        target = output / f"{name}.zip"
        with ZipFile(target, "x", compression=ZIP_DEFLATED) as archive:
            for path in files:
                if path.is_symlink():
                    raise ValueError(f"{name}: symlinks are not allowed")
                if path.is_file():
                    entry = ZipInfo(f"{name}/{path.relative_to(sdk).as_posix()}")
                    entry.create_system = 3
                    entry.external_attr = (stat.S_IFREG | 0o644) << 16
                    archive.writestr(entry, path.read_bytes(), compress_type=ZIP_DEFLATED)
        with ZipFile(target) as archive:
            if archive.testzip() is not None:
                raise ValueError(f"{name}: archive integrity check failed")
        names.append(target)
    with (output / "SHA256SUMS.txt").open("x", encoding="ascii", newline="\n") as manifest:
        for path in names:
            manifest.write(f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    package(args.source, args.output)
