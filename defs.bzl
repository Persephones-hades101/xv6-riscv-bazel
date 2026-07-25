RISCV64_FLAGS = [
    "-march=rv64gc",
    "-mabi=lp64d",
]

COPTS = RISCV64_FLAGS + [
    "-Wall",
    "-Werror",

    "-O",              # instead of -O2

    "-fno-omit-frame-pointer",
    "-fno-builtin",
    "-fno-pic",
    "-fno-stack-protector",
    "-fno-common",
    "-ffreestanding",
    "-mcmodel=medany",

    "-std=gnu99",

    "-ggdb",
    "-gdwarf-2",

    "-Wno-unknown-attributes",

]


LDFLAGS = RISCV64_FLAGS + [
    "-z",
    "max-page-size=4096",
    "-no-pie",
    "-nostdlib",
    "-Wl,--build-id=none",
    # "-Wl,--no-eh-frame-hdr",
]
