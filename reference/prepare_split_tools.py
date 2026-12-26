"""Prepare only the pinned public SPLIT archives in a project-local directory."""

from pathlib import Path
import subprocess
import tempfile

from preflight_split import BAZEL, COMPILER, PINS, SOURCE, TOOLS, sha

ARCHIVES = {
    TOOLS / "downloads/rattle-src.tar.gz":
        "https://codeload.github.com/anthropics/rattle/tar.gz/3237c1496bb7566637d2bacf51c67d8c984d4e56",
    TOOLS / "downloads/compiler.tar.gz":
        "https://github.com/Abreto/rattle-prebuilt/releases/download/build-3237c1496/rattle-3237c1496-x86_64-linux.tar.gz",
    BAZEL: "https://releases.bazel.build/9.3.1/release/bazel-9.3.1-linux-x86_64",
}


def prepare():
    BAZEL.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=BAZEL.parent) as folder:
        for dest, url in ARCHIVES.items():
            tmp = Path(folder) / dest.name
            if not dest.exists():
                subprocess.run(["curl", "--retry", "3", "-fsSL", url, "-o", tmp], check=True)
            candidate = tmp if tmp.exists() else dest
            if candidate.is_symlink() or sha(candidate) != PINS[dest]:
                raise ValueError(f"Unexpected archive hash for {dest}")
            if candidate == tmp:
                tmp.rename(dest)
            print(PINS[dest], dest)
    BAZEL.chmod(0o755)
    tree = SOURCE.parent
    tree.parent.mkdir(exist_ok=True, parents=True)
    if not tree.exists():
        with tempfile.TemporaryDirectory(dir=tree.parent) as folder:
            staging = Path(folder) / "source"
            staging.mkdir()
            subprocess.run(["tar", "-xzf", BAZEL.parent / "rattle-src.tar.gz",
                            "--strip-components=1", "-C", staging], check=True)
            staging.rename(tree)
    if not COMPILER.exists():
        COMPILER.parent.mkdir(exist_ok=True, parents=True)
        subprocess.run(["tar", "-xzf", BAZEL.parent / "compiler.tar.gz", "-C", COMPILER.parent], check=True)
    for path in (COMPILER, SOURCE / "bazel/rules.bzl"):
        if sha(path) != PINS[path]:
            raise ValueError(f"Unexpected prepared tool hash for {path}")
        print(PINS[path], path)


if __name__ == "__main__":
    prepare()
