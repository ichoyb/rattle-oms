"""Shared discovery and resource checks for SPLIT verification."""

import os
from pathlib import Path
import re
import subprocess


def antt_root():
    candidates = ("target/split-proof-16/upstream/antt", "target/split-tools/antt", "../rattle/antt")
    if "ANTT_ROOT" in os.environ:
        candidates = (os.environ["ANTT_ROOT"],)
    for name in candidates:
        root = Path(name)
        exe = root / "target/release/antt"
        if (name and exe.is_file() and os.access(exe, os.X_OK)
                and (root / "lib/native").is_dir() and (root / "lib/src").is_dir()):
            return root.resolve()
    raise SystemExit("Missing executable: antt or incomplete libraries under " + ", ".join(candidates))


def limits(cpus, memory_bytes, env):
    cpu = env.get("SPLIT_DOCKER_CPUS", str(min(6, cpus)))
    memory = env.get("SPLIT_DOCKER_MEM", "12g").lower()
    if not re.fullmatch("[1-9][0-9]*", cpu) or int(cpu) > cpus:
        raise SystemExit(f"SPLIT_DOCKER_CPUS must be a whole number from 1 to {cpus}")
    if not re.fullmatch("[1-9][0-9]*[mg]", memory):
        raise SystemExit("SPLIT_DOCKER_MEM requires a positive integer followed by m or g")
    size = int(memory[:-1]) * (1024 ** (2 if memory[-1] == "m" else 3))
    if size < 6 * 1024**2 or size > memory_bytes:
        raise SystemExit(f"SPLIT_DOCKER_MEM={memory} outside Docker limits (engine bytes={memory_bytes})")
    return cpu, memory


def bazel_volume():
    name = os.environ.get("SPLIT_BAZEL_VOLUME", "oms-split-proof16")
    if not re.fullmatch(r"oms-split-[a-zA-Z0-9_.-]+", name):
        raise SystemExit("SPLIT_BAZEL_VOLUME must be an oms-split-* Docker volume name")
    return name


def proof_limits():
    output = subprocess.check_output(
        ["docker", "info", "--format", "{{.NCPU}} {{.MemTotal}}"], text=True)
    cpus, memory = map(int, output.split())
    return limits(cpus, memory, os.environ)


if __name__ == "__main__":
    print(*proof_limits())
