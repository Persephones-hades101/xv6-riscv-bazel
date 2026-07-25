load("//:defs.bzl", "COPTS", "LDFLAGS")
ULIB = [
  "ulib.c",
  ":generate_usys",
  "printf.c",
  "umalloc.c"
]


def xv6_user_binary(name):
  ulib = ULIB
  linkopts = LDFLAGS
  # forktest has less library code linked in - needs to be small
  # in order to be able to max out the proc table.
  if name != "forktest":
    linkopts = LDFLAGS + [
       "-T",
       "$(location :user.ld)",  # 1. Uses $(location) so Bazel finds it in the sandbox
    ]
  if name == "forktest":
    ulib = ["ulib.c", ":generate_usys",]
    linkopts = LDFLAGS + [
       "-N",
       "-e", "main",
       "-Ttext", "0",
    ]
  native.cc_binary(
    name = "_" + name,
    srcs =  [name + ".c",] + ulib,
    copts = COPTS,
    linkopts = linkopts,
    additional_linker_inputs = ["user.ld",], 
    deps = [
      ":user_headers",
      "//kernel:kernel_headers",
      ], 
  )


def xv6_user_binaries(programs):
    for prog in programs:
        xv6_user_binary(prog)

