"""Capture the benchmark functions from the actual x86-64 binaries before sampling."""

import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys

TARGETS = {"safe": "run_split", "unchecked": "run_split",
           "optimized/split_replay/split_bench": "split_bench::main"}
FLAGS = ["-d", "-C", "--no-show-raw-insn"]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def extract(text, symbol):
    entries = re.split(r"(?m)(?=^[\da-fA-F]+ <.*>:$)", text)
    blocks = [s.strip() for s in entries if re.match(r"^[\da-fA-F]+ <.*>:", s)
              and symbol in s.splitlines()[0]]
    if len(blocks) != 1:
        raise ValueError(f"Expected one {symbol} function, found {len(blocks)}. Check symbols and objdump.")
    return blocks[0] + "\n"


def describe(code):
    ops = re.findall(r"(?m)^\s*[\da-f]+:\s+([a-z0-9.]+)", code)
    if not ops or "(bad)" in code or "<unknown>" in code:
        raise ValueError("Incomplete x86-64 disassembly")
    return dict(symbol=code.splitlines()[0], assembly_sha256=digest(code.encode()),
                instructions=len(ops), conditional_moves=sum(op.startswith("cmov") for op in ops))


def capture(root):
    tool = os.environ.get("OBJDUMP", "objdump")
    version = subprocess.check_output([tool, "--version"], text=True).splitlines()[0]
    print("Disassembly:", version, *FLAGS)
    report = dict(version=version, flags=FLAGS, functions={})
    folder = root / "assembly"
    folder.mkdir()
    for file, symbol in TARGETS.items():
        binary = root / file
        data = binary.read_bytes()
        if data[:6] != b"\x7fELF\x02\x01" or data[18:20] != b"\x3e\x00":
            raise ValueError(f"Expected x86-64 ELF: {file}")
        raw = subprocess.check_output([tool, *FLAGS, binary], text=True)
        code = extract(raw, symbol)
        entry = dict(elf_sha256=digest(data), **describe(code))
        (folder / (binary.name + ".asm")).write_text(code)
        print(file, entry)
        report["functions"][file] = entry
    (root / "machine-code.json").write_text(json.dumps(report, indent=2) + "\n")


def verify(root):
    report = json.loads((root / "machine-code.json").read_text())
    if report["flags"] != FLAGS or set(report["functions"]) != set(TARGETS):
        raise ValueError("Disassembly targets changed")
    for file, symbol in TARGETS.items():
        binary = root / file
        code = (root / "assembly" / (binary.name + ".asm")).read_text()
        if (symbol not in code.splitlines()[0] or
                report["functions"][file] != dict(elf_sha256=digest(binary.read_bytes()), **describe(code))):
            raise ValueError(f"Disassembly or binary changed: {file}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: inspect_split.py RUN_DIR")
    capture(Path(sys.argv[1]))
