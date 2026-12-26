# Failure handling and validation

The outer error union represents allocation failure or OtherError; the inner result union represents ordinary syntax failure. Always handle both. `program` includes `eos`, so a valid prefix cannot silently pass as a complete program.

```zig
const r = try program.parse(arena.allocator(), source);
switch (r.value) {
    .ok => |tree| { _ = tree; },
    .err => { /* r.index is a byte offset, not a guaranteed farthest error */ },
}
```

`oneOf` keeps the maximum failed offset when all alternatives fail, while `many` can turn a failed iteration into successful termination. Thus a malformed statement after valid statements may be reported at the start of the malformed statement. `convert` can reset a conversion failure to zero. Do not claim precise expected-token diagnostics from these offsets.

For improved diagnostics, parse statements individually in a custom loop, stop at the first failure and translate the local offset to the original source. A richer error model would require tracking expected tokens separately. See [diagnostics](../practical/diagnostics.md).

[Handbook index](index.md) · [Complete example](/examples/language.zig)
