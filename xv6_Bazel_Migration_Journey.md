# xv6-riscv Migration from Make to Bazel

## Overview

This document summarizes the migration of the **xv6-riscv kernel build**
from the original GNU Make build system to **Bazel**, including the
problems encountered, incorrect approaches explored, debugging process,
and the final validation.

------------------------------------------------------------------------

# Phase 1 -- Understanding the Existing Build

The migration started by studying how xv6 is built.

The original Makefile performs much more than compiling the kernel:

``` text
kernel sources
        │
        ▼
   kernel ELF

user programs
        │
        ▼
      mkfs
        │
        ▼
      fs.img
        │
        ▼
       QEMU
```

The initial goal was intentionally limited to **migrating only the
kernel build**, not the complete xv6 build system.

------------------------------------------------------------------------

# Phase 2 -- Bazel Toolchain

A custom Bazel C++ toolchain was created using the GNU RISC-V cross
compiler.

The toolchain intentionally stayed minimal.

It only contained:

-   compiler paths
-   linker paths
-   builtin include directories

No custom Bazel features were added.

The kernel was built using `cc_binary` together with the original linker
script.

------------------------------------------------------------------------

# Phase 3 -- First Successful Kernel Build

The kernel successfully compiled under Bazel.

However, simply obtaining a kernel binary was not sufficient.

Questions included:

-   Is the ELF valid?
-   Is the linker script respected?
-   Is the entry point correct?
-   Will QEMU boot it?

------------------------------------------------------------------------

# Phase 4 -- Initial Binary Comparison

A comparison script was written to compare the Make and Bazel kernels.

It compared:

-   ELF header
-   Program headers
-   Section headers
-   Section sizes
-   Symbol tables
-   Relocations
-   Notes
-   Disassembly
-   SHA256 hashes

This immediately showed that the kernels were very similar but not
identical.

------------------------------------------------------------------------

# Phase 5 -- First Wrong Direction

Initially the larger Bazel binary appeared suspicious.

The investigation focused on:

-   debug sections
-   `.debug_str`
-   `.debug_frame`
-   section ordering

At first these differences looked like potential runtime problems.

Later it became clear that most of them only affected debugging
information and not execution.

------------------------------------------------------------------------

# Phase 6 -- Strip Investigation

One major discovery was that Bazel was stripping symbols during linking.

Using

``` bash
bazel aquery 'mnemonic("CppLink", //kernel:kernel)'
```

revealed that Bazel injected

``` text
-Wl,-S
```

through its legacy strip feature.

The solution was

``` bash
bazel build //kernel:kernel --strip=never
```

or

``` bazelrc
build --strip=never
```

This restored DWARF information.

------------------------------------------------------------------------

# Phase 7 -- Unwind Tables

Initially the compilation disabled unwind information using

``` text
-fno-asynchronous-unwind-tables
-fno-unwind-tables
```

These flags were later removed.

After rebuilding:

-   `.eh_frame` matched much more closely
-   binary size decreased
-   ELF became closer to the Make build

------------------------------------------------------------------------

# Phase 8 -- Comparing Runtime Sections

The important runtime sections were compared.

Results:

  Section       Result
  ------------- ------------------
  `.text`       identical size
  `.bss`        identical
  `.data`       nearly identical
  Entry point   identical
  Relocations   none

This indicated that executable code was effectively equivalent.

------------------------------------------------------------------------

# Phase 9 -- Entry Point Verification

A critical check was ensuring that both kernels start execution from the
same location.

Both ELF files contained

``` text
Entry point address: 0x80000000
```

and

``` text
0000000080000000 T _entry
```

Meaning QEMU begins execution at exactly the same instruction.

Execution flow:

``` text
ELF entry
    │
    ▼
_entry
    │
    ▼
start()
    │
    ▼
main()
```

------------------------------------------------------------------------

# Phase 10 -- Considering How to Boot

At this point only the kernel had been migrated.

The following components were still produced by Make:

-   user programs
-   mkfs
-   fs.img
-   QEMU launcher

Initially it seemed that everything would have to be migrated before
testing.

That turned out to be unnecessary.

------------------------------------------------------------------------

# Phase 11 -- Booting the Bazel Kernel

Instead, the Bazel-built kernel replaced the Make-built kernel.

``` bash
cp bazel-bin/kernel/kernel kernel/kernel
```

Then

``` bash
make qemu
```

was executed.

At first there was uncertainty whether Make silently rebuilt the kernel.

To verify this:

``` bash
make -n qemu
```

Output contained only

``` text
qemu-system-riscv64 ... -kernel kernel/kernel
```

No compilation commands appeared.

This confirmed Make was simply launching QEMU.

------------------------------------------------------------------------

# Phase 12 -- Final Verification

The copied kernel was verified using SHA256.

``` bash
sha256sum kernel/kernel bazel-bin/kernel/kernel
```

Output:

``` text
5e91c8f8... kernel/kernel
5e91c8f8... bazel-bin/kernel/kernel
```

The hashes were identical.

Therefore QEMU was executing the Bazel-built kernel.

------------------------------------------------------------------------

# Phase 13 -- Successful Boot

The kernel booted successfully.

Observed output:

``` text
xv6 kernel is booting

hart 2 starting
hart 1 starting

init: starting sh

$
```

The shell launched successfully.

Existing user programs also executed correctly:

``` text
ls
cat
grep
sh
testyear
...
```

This demonstrated that the Bazel-built kernel was functionally
compatible with the existing filesystem image and user-space programs.

------------------------------------------------------------------------

# Important Lessons Learned

## Things that actually mattered

-   Correct linker script
-   Correct entry point
-   Correct load address
-   Correct `.text`
-   Correct loadable segments
-   Successful boot in QEMU

## Things that looked important but were mostly debug metadata

-   `.debug_str`
-   symbol ordering
-   section ordering
-   DWARF layout
-   file size differences

These explain why two valid ELF files may not be byte-for-byte
identical.

------------------------------------------------------------------------

# Current Migration Status

## Completed

-   Kernel compilation
-   Custom Bazel toolchain
-   Kernel linking
-   ELF validation
-   Runtime comparison
-   Entry-point verification
-   Boot validation in QEMU

## Remaining

-   Build user programs
-   Build `mkfs`
-   Generate `fs.img`
-   Create Bazel QEMU run target
-   Replace the Makefile entirely

------------------------------------------------------------------------

# Conclusion

The migration successfully replaced the original Make-based kernel build
with a Bazel-based build while preserving runtime behaviour.

Validation included:

-   structural ELF comparison,
-   linker verification,
-   runtime section comparison,
-   identical entry point,
-   identical load address,
-   successful boot under QEMU,
-   successful execution of xv6 user-space.

At this stage, the kernel migration can be considered functionally
complete. The remaining work concerns migrating the auxiliary build
targets rather than the kernel itself.
