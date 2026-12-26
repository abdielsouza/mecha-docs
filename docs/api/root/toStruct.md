# root.toStruct

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns a generic mapping function. Matching-length tuples/arrays are copied positionally into fields.

## Declaration

```zig
pub fn toStruct(comptime T: type) ToStructResult(T)
```

Source: `mecha.zig:854` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Otherwise assigns the entire value to the first field; remaining fields can stay undefined if assignment compiles. Use exact arity or explicit mapping.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn toStruct(comptime T: type) ToStructResult(T) {
    return struct {
        fn func(value: anytype) T {
            const struct_field_names = @typeInfo(T).@"struct".field_names;
            const copy_many = switch (@typeInfo(@TypeOf(value))) {
                .@"struct" => |info| info.is_tuple and info.field_names.len == struct_field_names.len,
                .array => |info| info.len == struct_field_names.len,
                else => false,
            };
            var res: T = undefined;
            if (copy_many) {
                inline for (struct_field_names, 0..) |field_name, i|
                    @field(res, field_name) = value[i];
                return res;
            } else {
                if (struct_field_names.len == 0)
                    @compileError("Cannot map " ++ @typeName(@TypeOf(value)) ++ " to " ++ @typeName(T));
                @field(res, struct_field_names[0]) = value;
                return res;
            }
        }
    }.func;
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).
