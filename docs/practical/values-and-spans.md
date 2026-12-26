# Semantic values and source spans

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

```zig
const Kind = enum { plus, minus };
const op = m.oneOf(.{
    m.ascii.char('+').mapConst(Kind.plus),
    m.ascii.char('-').mapConst(Kind.minus),
});
const pair = m.combine(.{ m.ascii.char('(').discard(), op, m.ascii.char(')').discard() });
```

`pair` returns a Kind, not a one-field tuple: combine drops void values and collapses a single surviving value. With two surviving values it returns a tuple. Use `map` for infallible transformation and `convert` for fallible validation. `asStr` returns the original consumed bytes, not a serialization of the semantic value. `discard` and `mapConst` do not automatically free child allocations. When mapping a tuple into a struct, explicitly verify field count and order; do not rely on missing fields being diagnosed.

## Related API

[map](../api/root/map.md) · [mapConst](../api/root/mapConst.md) · [discard](../api/root/discard.md) · [asStr](../api/root/asStr.md) · [toStruct](../api/root/toStruct.md) · [unionInit](../api/root/unionInit.md) · [combine](../api/root/combine.md)
