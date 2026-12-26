# Precedence and left associativity

The parser uses a non-left-recursive grammar and folds operator tails from left to right. This avoids the need for `recursiveRef` in arithmetic rules. `product` consumes unary expressions before `sum` sees addition or subtraction.

```text
8 - 3 - 2 * 4
sum: first=8, tails=[(-,3),(-, product(2,*,4))]
fold step 1: (- 8 3)
fold step 2: (- (- 8 3) (* 2 4))
```

| Expression | Expected tree |
|---|---|
| `1+2*3` | `(+ 1 (* 2 3))` |
| `(1+2)*3` | `(* (+ 1 2) 3)` |
| `8/4/2` | `(/ (/ 8 4) 2)` |
| `--x` | `(- (- x))` |
| `1- -2` | `(- 1 (- 2))` |

The parser does not evaluate arithmetic: division by zero and overflow during evaluation are separate semantic concerns. A malformed operator tail can be rolled back by `many`; the outer delimiter or `eos` then rejects the leftover operator. This can reduce diagnostic precision.

Compare the upstream [math example](/examples/math.zig), which uses `recursiveRef` and evaluates directly.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
