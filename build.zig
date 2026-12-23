const std = @import("std");

pub const version = "0.1.0";

pub fn build(b: *std.Build) void {
    // Fully static (musl) and baseline x86-64, so one file runs on any distro.
    const target = b.standardTargetOptions(.{ .default_target = .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .musl } });
    const optimize = b.standardOptimizeOption(.{});
    const opts = b.addOptions();
    opts.addOption([]const u8, "version", version);
    const mk = struct {
        fn module(bb: *std.Build, root: []const u8, t: std.Build.ResolvedTarget, o: std.builtin.OptimizeMode, op: *std.Build.Step.Options) *std.Build.Module {
            const m = bb.createModule(.{ .root_source_file = bb.path(root), .target = t, .optimize = o, .strip = o != .Debug, .link_libc = true, .single_threaded = true });
            m.addOptions("options", op);
            // Swap this one file to change the logo everywhere.
            m.addAnonymousImport("logo", .{ .root_source_file = bb.path("art/logo.png") });
            m.addAnonymousImport("scene", .{ .root_source_file = bb.path("art/scene.jpg") });
            m.addCSourceFile(.{ .file = bb.path("vendor/stb.c"), .flags = &.{ "-O2", "-fno-sanitize=undefined" } });
            return m;
        }
    }.module;
    const exe = b.addExecutable(.{ .name = "den-task-manager", .root_module = mk(b, "src/main.zig", target, optimize, opts) });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    if (b.args) |a| run.addArgs(a);
    b.step("run", "Run Den Task Manager").dependOn(&run.step);

    const tests = b.addTest(.{ .root_module = mk(b, "src/tests.zig", target, optimize, opts) });
    b.step("test", "Run the tests").dependOn(&b.addRunArtifact(tests).step);
}
