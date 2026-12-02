"""Keep the previous i3status disk and memory percentages at one decimal place."""

import json
import os
from pathlib import Path
import sys


def disk():
    stats = os.statvfs("/")
    used = 100 * (stats.f_blocks - stats.f_bfree) / stats.f_blocks
    return {"text": f"disk: {used:.1f}%"}


def memory():
    values = {
        name: int(amount.split()[0])
        for name, amount in (
            line.split(":", 1)
            for line in Path("/proc/meminfo").read_text().splitlines()
        )
    }
    total = values["MemTotal"]
    used = 100 * (
        total - values["MemFree"] - values["Buffers"] - values["Cached"]
    ) / total
    return {
        "text": f"mem: {used:.1f}%",
        "class": "warning" if values["MemAvailable"] < total * 0.1 else "normal",
    }


if __name__ == "__main__":
    modules = {"disk": disk, "memory": memory}
    if len(sys.argv) != 2 or sys.argv[1] not in modules:
        raise SystemExit("usage: waybar_status.py {disk|memory}")
    print(json.dumps(modules[sys.argv[1]]()))
