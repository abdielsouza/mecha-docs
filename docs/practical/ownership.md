# Allocation and ownership in composed grammars

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

Use a parse-scoped arena when a grammar builds many temporary values or tries allocating alternatives. Keep the input alive independently of the arena whenever values borrow input bytes.

```zig
var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arena.deinit();
const p = m.ascii.digit(10).many(.{});
const r = try p.parse(arena.allocator(), "123");
try std.testing.expect(r.value == .ok);
```

| Value source | Ownership |
|---|---|
| string | configured literal |
| rest, asStr, non-collecting many | borrowed input |
| collecting many | allocated outer slice |
| manyN | inline array; children may own allocations |

An arena is a lifetime policy, not transactional rollback: allocations from unsuccessful branches remain until reset or deinit. Do not return arena-backed data after deinit. With a general allocator, design explicit cleanup for nested values and failure paths. Non-collecting many avoids its own collection allocation, not necessarily allocations made by its child.

## Related API

[many](../api/root/many.md) · [discard](../api/root/discard.md) · [mapConst](../api/root/mapConst.md) · [asStr](../api/root/asStr.md) · [convert](../api/root/convert.md) · [oneOf](../api/root/oneOf.md)
