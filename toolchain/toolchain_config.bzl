load(
    "@bazel_tools//tools/cpp:cc_toolchain_config_lib.bzl",
    "action_config",
    "artifact_name_pattern",
    "env_entry",
    "feature",
    "feature_set",
    "flag_group",
    "flag_set",
    "tool",
    "tool_path",
)

load("@bazel_tools//tools/build_defs/cc:action_names.bzl", "ACTION_NAMES")

def _impl(ctx):
    tool_paths = [
    tool_path(
        name = "ar",
        path = "/usr/bin/riscv64-linux-gnu-ar",
    ),
    tool_path(
        name = "cpp",
        path = "/usr/bin/riscv64-linux-gnu-cpp",
    ),
    tool_path(
        name = "gcc",
        path = "/usr/bin/riscv64-linux-gnu-gcc",
    ),
    tool_path(
        name = "gcov",
        path = "/usr/bin/riscv64-linux-gnu-gcov",
    ),
    tool_path(
        name = "ld",
        path = "/usr/bin/riscv64-linux-gnu-ld",
    ),
    tool_path(
        name = "nm",
        path = "/usr/bin/riscv64-linux-gnu-nm",
    ),
    tool_path(
        name = "objcopy",
        path = "/usr/bin/riscv64-linux-gnu-objcopy",
    ),
    tool_path(
        name = "objdump",
        path = "/usr/bin/riscv64-linux-gnu-objdump",
    ),
    tool_path(
        name = "strip",
        path = "/usr/bin/riscv64-linux-gnu-strip",
    ),
]

    return cc_common.create_cc_toolchain_config_info(
        ctx = ctx,
      toolchain_identifier = "xv6-riscv-toolchain",
        host_system_name = "local",
        target_system_name = "riscv64",
        target_cpu = "riscv64",
        target_libc = "unknown",
        compiler = "gcc",
        abi_version = "unknown",
        abi_libc_version = "unknown",
        tool_paths = tool_paths,
        cxx_builtin_include_directories = [
            "/usr/lib/gcc-cross/riscv64-linux-gnu/13/include",
            "/usr/riscv64-linux-gnu/include",
            "/usr/include",],        
        features = [],
        action_configs = [],
        artifact_name_patterns = [],
    )

cc_toolchain_config = rule(
    implementation = _impl,
    provides = [CcToolchainConfigInfo],
)