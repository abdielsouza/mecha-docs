# Repetition, separators and progress

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

```zig
const digits = m.ascii.digit(10).many(.{
    .collect = false, .min = 1,
    .separator = m.ascii.char(',').discard(),
});
const exact = m.ascii.digit(10).manyN(2, .{ .separator = m.ascii.char(',').discard() });
```

| Input | digits | exact |
|---|---|---|
| `1,2,` | ok(3, "1,2") | ok(3, array of bytes 1 and 2) |
| `1,` | ok(1, "1") | err(2) |
| empty | err(0) | err(0) |

```text
committed=1 after first digit
try comma -> candidate=2
try next digit -> mismatch
return committed=1 (comma remains unconsumed)
```

`many` commits an iteration only after both separator and element succeed. `manyN` instead propagates failure with the accumulated index. Non-collecting repetition returns the consumed source including separators, not a list of child values. Collecting repetition owns its outer slice; nested allocations require their own cleanup. Never use unbounded `many` with a child and separator that can both succeed without progress. A finite max bounds the iteration count even for nullable parsers.

## Related API

[many](../api/root/many.md) · [manyN](../api/root/manyN.md) · [ManyOptions](../api/root/ManyOptions.md) · [ManyNOptions](../api/root/ManyNOptions.md) · [noop](../api/root/noop.md)
