"""Create a deterministic source archive for the two SPLIT gates from reviewed paths."""

import io
from pathlib import Path
import sys
import tarfile

from preflight_split import manifest, sha


def freeze(dest):
    inputs = manifest()
    paths = {Path(line.split("  ", 1)[1]) for line in inputs.splitlines()}
    paths.update(Path(x) for x in ("README.md", "LICENSE", "AGENTS.md", "CLAUDE.md", ".gitignore"))
    paths.update(Path("spec").glob("*.md"))
    paths.update(p for p in Path("spec/evidence").glob("split-*")
                 if not p.name.startswith("split-bench"))
    with tarfile.open(dest, mode="x", format=tarfile.USTAR_FORMAT) as archive:
        for path in sorted(paths):
            if path.is_symlink() or not path.is_file() or path.resolve() != Path.cwd() / path:
                raise ValueError(f"Expected a regular source file: {path}")
            data = path.read_bytes()
            entry = tarfile.TarInfo(str(path))
            entry.size = len(data)
            entry.mode = 0o755 if path.suffix == ".sh" else 0o644
            archive.addfile(entry, io.BytesIO(data))
    if manifest() != inputs:
        raise ValueError("Source changed during freeze")
    print(sha(dest), dest.name, sep="  ")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: freeze_split.py NEW_TAR")
    freeze(Path(sys.argv[1]))
