# cross-toolchain-lab

> Mini cross-compilation laboratory: one C codebase, three target architectures,
> all orchestrated by a Makefile.

## What

My lab for **chapter 2 of _Mastering Embedded Linux Programming_** by Chris
Simmonds. It demonstrates cross-compilation by compiling three C programs for
three different architectures (`x86_64`, `arm`, `aarch64`) from a single
x86_64 laptop.

Bonus: I also built my own `arm-cortex_a8-linux-gnueabi` toolchain from source
with crosstool-ng (gcc 15.2.0, glibc 2.42, binutils 2.45) to gain a deep
understanding of how a compilation chain is built.

## Why

To concretely understand what a **cross-toolchain** is and how it plugs into a project, starting from standard Debian packages.

## How

### 1. Install dependencies

```bash
bash scripts/install-toolchain.sh
```

Installs `build-essential`, `gcc-arm-linux-gnueabihf`, `gcc-aarch64-linux-gnu`,
`qemu-user-static`, and the ELF inspection tools.

### 2. Compile for all 3 architectures

```bash
make all
```

Produces 9 binaries in `build/x86/`, `build/arm/`, and `build/arm64/`.

### 3. Verify each binary has the correct architecture

```bash
make verify
```

Runs `file` and `readelf -h` on each binary and compares the expected
architecture to the detected one.

### 4. Run the binaries

```bash
make run-x86       # natively on the laptop
make run-arm64     # through qemu-aarch64-static (emulation)
```

## What I learned

- Distinguishing **native toolchain** from **cross-toolchain**, understanding
  the 4 components (binutils, GCC, libc, kernel headers)
- Mastering **GNU tuples** (`x86_64-linux-gnu`, `arm-linux-gnueabihf`,
  `aarch64-linux-gnu`)
- Using **conditional compilation macros** (`__x86_64__`, `__aarch64__`,
  `__arm__`) so the same source file produces different binaries
- Writing a **multi-architecture Makefile** with pattern rules, automatic
  variables (`$@`, `$<`, `$^`), and order-only dependencies
- Inspecting binaries with `file`, `readelf -h`, `nm`
- Running an ARM binary on an x86_64 laptop via `qemu-user-static`
- Building a full toolchain with **crosstool-ng**: observing the GCC bootstrap
  (binutils → kernel headers → core GCC → glibc → final GCC)
- Writing a robust bash script with `set -euo pipefail`, arrays, functions,
  and error handling

## Project layout

```
cross-toolchain-lab/
├── src/
│   ├── hello.c              # classic printf with architecture macros
│   ├── system-info.c        # uname, gethostname, getpid → system info
│   └── compute.c            # loop benchmark with clock_gettime
├── scripts/
│   ├── install-toolchain.sh # installs apt packages
│   ├── verify.sh            # checks the architecture of each binary
│   └── clean.sh             # cleanup with confirmation
├── Makefile                 # orchestrated build x86 / arm / arm64
├── .gitignore
└── README.md
```

## References

- Chris Simmonds, _Mastering Embedded Linux Programming_, chapter 2 (Packt, 2015)
- [Debian Cross Toolchains wiki](https://wiki.debian.org/CrossToolchains)
- [crosstool-NG documentation](https://crosstool-ng.github.io/docs/)

