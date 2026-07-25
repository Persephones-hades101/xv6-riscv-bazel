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

XPACK = "/home/sudh_iit2022177/tools/xpack-riscv-none-elf-gcc-15.2.0-1/bin"

def _impl(ctx):
    tool_paths = [
    tool_path(name = "ar",       path = XPACK + "/riscv-none-elf-ar"),
    tool_path(name = "cpp",      path = XPACK + "/riscv-none-elf-cpp"),
    tool_path(name = "gcc",      path = XPACK + "/riscv-none-elf-gcc"),
    tool_path(name = "gcov",     path = XPACK + "/riscv-none-elf-gcov"),
    tool_path(name = "ld",       path = XPACK + "/riscv-none-elf-ld"),
    tool_path(name = "nm",       path = XPACK + "/riscv-none-elf-nm"),
    tool_path(name = "objcopy",  path = XPACK + "/riscv-none-elf-objcopy"),
    tool_path(name = "objdump",  path = XPACK + "/riscv-none-elf-objdump"),
    tool_path(name = "strip",    path = XPACK + "/riscv-none-elf-strip"),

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
            "/home/sudh_iit2022177/tools/xpack-riscv-none-elf-gcc-15.2.0-1/lib/gcc/riscv-none-elf/15.2.0/include",
            "/home/sudh_iit2022177/tools/xpack-riscv-none-elf-gcc-15.2.0-1/lib/gcc/riscv-none-elf/15.2.0/include-fixed",
            "/home/sudh_iit2022177/tools/xpack-riscv-none-elf-gcc-15.2.0-1/riscv-none-elf/include",
        ],        
        features = [],
        action_configs = [],
        artifact_name_patterns = [],
    )

cc_toolchain_config = rule(
    implementation = _impl,
    provides = [CcToolchainConfigInfo],
)