# Installation

The supplied manifest declares Zig 0.17.0 minimum. Match the compiler to the pinned source rather than assuming compatibility with an older release.

```sh
zig version
zig fetch --save git+https://github.com/Hejsil/mecha
```

The upstream command tracks the repository; for reproducibility use the supplied snapshot as a local dependency or pin its commit. In your build script, after creating your executable or test module:

```zig
const mecha = b.dependency("mecha", .{});
exe.root_module.addImport("mecha", mecha.module("mecha"));
```

Run `zig build test` in the upstream repository to execute root, RGB, JSON and math tests. To run the new documentation tests, copy `tests/docs.zig` into the upstream `example/` directory and add its path to the test file list in build.zig. The website build is independent of the Zig toolchain.
