"""Validate the pinned public inputs for the Docker rehearsal before running any proofs."""

import hashlib
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys

import verify_upstream
from split_environment import antt_root, bazel_volume, proof_limits


TOOLS = Path("target/split-tools")
SOURCE = Path("target/split-proof-16/upstream/rattle")
BAZEL = TOOLS / "downloads/bazel-9.3.1-linux-x86_64"
COMPILER = SOURCE / "build/rattle"
PINS = {
    TOOLS / "downloads/rattle-src.tar.gz": "4e5d430bc3da0ac290af65d97899923e08cb2941e95258d198666c8b752446f0",
    TOOLS / "downloads/compiler.tar.gz": "5839afeabfed76712ef7ad3cb74ba0469b19f2681ea384dd570c9beedfcd43fc",
    BAZEL: "7f775b54bbec487efaf0f49ccda1d2ed02cd34f582edfdd6aeeec76e39ef585c",
    COMPILER: "f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0",
    SOURCE / "bazel/rules.bzl": "3d00293faee8817744c4a83e73daf2c01646e1b562a913e0c9623bbff8c2bd32",
    Path("target/upstream") / (verify_upstream.REV + ".tar.gz"): verify_upstream.SHA,
}


def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as src:
        for block in iter(lambda: src.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def query(*command):
    return subprocess.check_output(command, text=True).strip()


def manifest():
    paths = [Path(name) for name in ("Makefile", "Cargo.toml", "Cargo.lock", "spec/SPECIFICATION.md", ".github/workflows/split.yml")]
    for folder in ("rust", "scripts", "reference", "tests", "rattle"):
        for path in Path(folder).rglob("*"):
            if (path.is_file() and "__pycache__" not in path.parts
                    and not any(part.startswith("bazel-") for part in path.parts)
                    and path.name != ".DS_Store"):
                paths.append(path)
    return "".join(f"{sha(p)}  {p}\n" for p in sorted(paths))


def main():
    output = Path(os.environ["SPLIT_RESULT_DIR"]) / "inputs.sha256"
    current = manifest()
    if sys.argv[1:] == ["--recheck"]:
        if current != output.read_text():
            raise SystemExit("Source changed during the gate. Repeat with stable inputs.")
        print("Source hashes unchanged across all stages.")
        return
    output.write_text(current)
    print("Source manifest SHA256", sha(output))
    if sys.version_info < (3, 9):
        raise SystemExit("Need Python 3.9 or later")
    print("Host", platform.system(), platform.machine(), "Python", platform.python_version(),
          "free_disk_bytes", shutil.disk_usage(".").free)
    for tool in ("rustc", "cargo", "docker"):
        print(query(tool, "--version"))
    if Path("rattle/.bazelversion").read_text().strip() != "9.3.1":
        raise SystemExit("Unexpected Bazel version")
    print("Rattle 3237c1496bb7566637d2bacf51c67d8c984d4e56, unofficial Abreto prebuilt")
    for path, digest in PINS.items():
        if not path.is_file() or sha(path) != digest:
            raise SystemExit(f"Missing or modified pinned input: {path}")
        print(digest, path)
    antt = antt_root() / "target/release/antt"
    print("Standalone AnTT path", antt)
    for executable in (antt, BAZEL, COMPILER):
        if not executable.is_file() or not os.access(executable, os.X_OK):
            raise SystemExit(f"Missing executable: {executable.name}")
    print("Standalone AnTT SHA256", sha(antt))
    for name in ("split_kernel", "split3", "split_replay"):
        rule = Path("rattle", name, "BUILD.bazel").read_text()
        if re.search(r"\baxioms\s*=", rule):
            raise SystemExit(f"Unexpected axioms: {name}")
        rule = rule.split('name = "split_bench"')[0]
        if not re.search(r"(?m)^\s*proved = True,", rule):
            raise SystemExit(f"Expected a proved target without additional axioms: {name}")
        if name != "split_kernel" and not re.search(r"(?m)^\s*fallback = False,", rule):
            raise SystemExit(f"Optimization fallback must be disabled: {name}")
    bench_rule = Path("rattle/split_replay/BUILD.bazel").read_text()
    optimized = re.findall(r'(?ms)^rattle_binary\(\s*name = "split_bench",(.+?)^\)', bench_rule)
    if len(optimized) != 1 or any(not re.search(r"(?m)^    " + key + r",$", optimized[0])
                                  for key in ("o3 = True", "proved = True", "fallback = False")):
        raise SystemExit("Expected proved SPLIT O3 without fallback")
    print("split_bench: proved=True o3=True fallback=False checked=off (driver)")
    print(query("docker", "info", "--format",
                "Docker {{.Architecture}} CPUs={{.NCPU}} MemTotal={{.MemTotal}}"))
    cpus, memory = proof_limits()
    print(f"Proof container limits: CPUs={cpus} memory={memory}")
    query("docker", "volume", "inspect", bazel_volume(), "--format", "{{.Name}}")
    for image in ("oms-split-bazel:bookworm", os.environ["RATTLE_IMAGE"]):
        print(image, query("docker", "image", "inspect", image, "--format", "{{.Id}}"))
        # A multi-architecture manifest can have no top-level Architecture field.
        print(query("docker", "run", "--rm", "--pull=never", "--platform=linux/amd64", "--network=none",
                    "--cap-drop=ALL", "--read-only", "--security-opt=no-new-privileges", "--user=65534:65534",
                    "--entrypoint=/bin/sh", image, "-ec",
                    'test "$(uname -sm)" = "Linux x86_64" && grep -qw avx2 /proc/cpuinfo || exit 2; '
                    'echo "Linux x86_64 with AVX2 exposed"; python3 --version'))
    query("cargo", "metadata", "--offline", "--locked", "--format-version", "1")
    print("SPLIT preflight passed. This does not compile or check a theorem.")


if __name__ == "__main__":
    main()
