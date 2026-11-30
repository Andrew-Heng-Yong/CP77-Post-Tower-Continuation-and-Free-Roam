"""Compare game call frames in the three matching villa crash dumps using the installed PE image."""
from bisect import bisect_right
import json
from pathlib import Path
import struct
import sys

from capture import GAME, HERE, OUT, sha

ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "research/finalboards_dismissal/tooling/python")]
import pefile
from inspect_native_crash import Dump

REGS = "rax rcx rdx rbx rsp rbp rsi rdi r8 r9 r10 r11 r12 r13 r14 r15".split()
EXE = GAME / "bin/x64/Cyberpunk2077.exe"


class Image:
    def __init__(self):
        assert sha(EXE) == "D36E74C47592E9C656AE250078CB40B2BE63C782AF5BFBEFF2280D43E653FAB4"
        self.pe = pefile.PE(str(EXE), fast_load=True)
        table = self.pe.OPTIONAL_HEADER.DATA_DIRECTORY[3]
        self.functions = list(struct.iter_unpack("<III", self.pe.get_data(table.VirtualAddress, table.Size)))
        self.starts = [f[0] for f in self.functions]
        assert self.starts == sorted(self.starts)

    def function(self, rva):
        i = bisect_right(self.starts, rva) - 1
        if i >= 0 and rva < self.functions[i][1]:
            return self.functions[i]


def unwind(image, dump):
    regs = {k: int(v, 16) for k, v in dump.report()["registers"].items()}
    base, size, _ = next(m for m in dump.modules if m[2] == EXE.name)

    def q(addr):
        data = dump.read(addr, 8)
        if data is None:
            raise ValueError("Stack leaves captured memory")
        return int.from_bytes(data, "little")

    def restore(function, control):
        start, end, unwind_data = function
        version, _, count, frame = image.pe.get_data(unwind_data, 4)
        if version & 7 != 1:
            raise ValueError("Unsupported unwind version")
        length = 2 * ((count + 1) & ~1)
        code = image.pe.get_data(unwind_data + 4, length + 12)
        i = 0
        while i < count:
            offset, operation = code[2 * i:2 * i + 2]
            info, op = divmod(operation, 16)
            i += 1
            value = 0
            if op in (1, 4, 5, 8, 9):
                span = 2 if op in (5, 9) or op == 1 and info == 1 else 1
                value = int.from_bytes(code[2 * i:2 * (i + span)], "little")
                i += span
            if control - start < offset:
                continue
            if op == 0:
                regs[REGS[info]] = q(regs["rsp"])
                regs["rsp"] += 8
            elif op == 1:
                regs["rsp"] += value * 8 if info == 0 else value
            elif op == 2:
                regs["rsp"] += info * 8 + 8
            elif op == 3:
                regs["rsp"] = regs[REGS[frame & 15]] - (frame >> 4) * 16
            elif op in (4, 5):
                regs[REGS[info]] = q(regs["rsp"] + (value * 8 if op == 4 else value))
            elif op not in (8, 9):
                raise ValueError(f"Unsupported unwind operation {op}")
        if version >> 3 & 4:
            restore(struct.unpack_from("<III", code, length), 2**32)

    frames = []
    stop = None
    for _ in range(50):
        rva = regs["rip"] - base
        if not 0 <= rva < size:
            stop = dump.module(regs["rip"]) or "outside known modules"
            break
        function = image.function(rva if not frames else rva - 1)
        frames.append({"rva": rva, "function": function[0] if function else None, "regs": regs.copy()})
        try:
            if function:
                restore(function, rva)
            regs["rip"] = q(regs["rsp"])
            regs["rsp"] += 8
        except ValueError as error:
            stop = str(error)
            break
    return {"frames": frames, "stop": stop}


def main():
    image = Image()
    cases = {"new": OUT / "report/Cyberpunk2077.dmp"}
    for i in (1, 2):
        cases[f"gate_{i}"] = ROOT / f"recovery/kerry_house_crash_20261120_0{i}/crash/Cyberpunk2077.dmp"
    results = {}
    for name, f in cases.items():
        dump = Dump(f)
        try:
            results[name] = unwind(image, dump)
        finally:
            dump.data.close()
            dump.file.close()
        print(name, [hex(r["rva"]) for r in results[name]["frames"]], results[name]["stop"])
    (HERE / "work/frames.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
