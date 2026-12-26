# Failure offsets and diagnostic policy

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

```zig
const seq = m.combine(.{ m.string("ab"), m.string("cd") });
```

| Parser | Input | Result |
|---|---|---|
| seq | abX | err(2) |
| seq.asStr() | abX | err(0) |
| seq.opt() | abX | ok(0, null) |

A result index is relative to the supplied input slice. Sequence adds child offsets; choice keeps the largest mismatch offset; optional converts mismatch to zero-width success. `asStr` resets mismatch offsets. Do not promise that the final index always identifies the furthest attempted character. To present line and column, count newline bytes before the index and explicitly choose byte or Unicode columns. Handle `OutOfMemory` and `OtherError` separately from syntax mismatch.

## Related API

[Result](../api/root/Result.md) · [Error](../api/root/Error.md) · [opt](../api/root/opt.md) · [asStr](../api/root/asStr.md) · [convert](../api/root/convert.md) · [oneOf](../api/root/oneOf.md) · [combine](../api/root/combine.md)
