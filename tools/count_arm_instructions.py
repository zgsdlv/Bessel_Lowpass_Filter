#!/usr/bin/env python3
"""
Count guest ARM instructions executed by a binary running under qemu-arm.

Why this exists
---------------
Valgrind runs only binaries built for the host architecture, so its Callgrind
tool cannot profile an ARM binary on an x86 machine. Wrapping qemu in Valgrind
profiles qemu's JIT compiler rather than the guest program, which
inflates the count by roughly three orders of magnitude and attributes almost
all of it to tcg/optimize.c. The qemu TCG plugin that would count guest
instructions directly is not compiled into the packaged qemu on this machine
(qemu-arm reports "unknown option 'plugin'").

This script recovers exact guest instruction counts from qemu's own trace
output instead:

  1. "-d in_asm" emits, once per translation block, the block's start address
     and an OBJD-T hex dump of its bytes. The byte count gives the block extent.
  2. "-d exec" emits one Trace line per block execution. "-d nochain" prevents
     block chaining so that every execution is logged.
  3. objdump gives the exact instruction boundaries inside each block, which
     matters because the toolchain emits Thumb-2 where instructions are either
     two or four bytes.

Multiplying instructions-per-block by executions-per-block and summing gives
the exact dynamic guest instruction count.

Usage
-----
    CC=arm-none-linux-gnueabihf-gcc
    $CC -O2 -mcpu=cortex-a7 -marm -static FIR_opt4_neon.c -o prog -lm
    qemu-arm -d in_asm,exec,nochain -D trace.log ./prog > /dev/null
    ./count_arm_instructions.py trace.log ./prog

The count above includes process startup and the per-sample printing, which
costs far more than the filter it reports on. To measure the filter alone,
suppress the printing, wrap the sample loop in a repeat loop, and build at two
different repeat counts:

    per_pass = (count at N reps - count at 1 rep) / (N - 1)

Place a memory barrier at the end of each repetition, otherwise the compiler
deletes the repeated work as dead code and the measurement collapses to zero:

    __asm__ __volatile__("" : : "r"(X), "r"(Y) : "memory");

Caveats
-------
The trace log grows quickly because nochain defeats block chaining. Keep the
repetition count small. This measures instruction *count*, not cycles. A
Cortex-A7 is dual-issue and in-order, so cycles will not track instructions
exactly, and only real hardware or a cycle-accurate model gives true timing.
"""

import bisect
import collections
import os
import re
import subprocess
import sys

OBJDUMP = os.environ.get(
    "ARM_OBJDUMP",
    "/home/zgsdlv/toolchains/arm-gnu-toolchain-14.2.rel1-x86_64-arm-none-linux-gnueabihf"
    "/bin/arm-none-linux-gnueabihf-objdump",
)


def parse_trace(path):
    """Return (block_extent_bytes, execution_counts) keyed by block address."""
    extents = {}
    executions = collections.Counter()
    current = None

    with open(path, errors="ignore") as handle:
        for line in handle:
            match = re.match(r"^0x([0-9a-f]+):\s*$", line)
            if match:
                current = int(match.group(1), 16)
                extents.setdefault(current, 0)
                continue

            match = re.match(r"^OBJD-T:\s*([0-9a-f]+)", line)
            if match and current is not None:
                extents[current] += len(match.group(1)) // 2
                continue

            match = re.match(r"^Trace \d+: 0x[0-9a-f]+ \[[^/]*/0*([0-9a-f]+)/", line)
            if match:
                executions[int(match.group(1), 16)] += 1

    return extents, executions


def instruction_addresses(binary):
    """Sorted list of every instruction address in the binary."""
    disassembly = subprocess.run(
        [OBJDUMP, "-d", binary], capture_output=True, text=True
    ).stdout
    return sorted(
        int(m.group(1), 16)
        for m in re.finditer(r"^\s+([0-9a-f]+):\s", disassembly, re.M)
    )


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: count_arm_instructions.py <qemu-trace.log> <arm-binary>")

    trace, binary = sys.argv[1], sys.argv[2]
    extents, executions = parse_trace(trace)
    addresses = instruction_addresses(binary)

    total = 0
    unresolved = 0

    for block, count in executions.items():
        size = extents.get(block)
        if not size:
            unresolved += count
            continue
        low = bisect.bisect_left(addresses, block)
        high = bisect.bisect_left(addresses, block + size)
        total += (high - low) * count

    print("  guest ARM instructions executed : %d" % total)
    print(
        "  translation blocks executed     : %d  (%d distinct)"
        % (sum(executions.values()), len(executions))
    )
    if unresolved:
        print("  unresolved block executions     : %d" % unresolved)


if __name__ == "__main__":
    main()
