# Fonts

**Plus Jakarta Sans** — three static weights, bundled for deterministic,
offline rendering (important on constrained Nigerian connectivity; avoids the
runtime fetch and flash-of-unstyled-text that `google_fonts` would introduce).

| File                          | Weight        |
| ----------------------------- | ------------- |
| `PlusJakartaSans-Regular.ttf` | 400 (body)    |
| `PlusJakartaSans-Medium.ttf`  | 500 (labels)  |
| `PlusJakartaSans-SemiBold.ttf`| 600 (headings, scores, wordmark) |

Declared in `pubspec.yaml` under the `PlusJakartaSans` family and consumed via
`AppTypography`.

**License:** SIL Open Font License 1.1.
**Source:** https://github.com/tokotype/PlusJakartaSans (`fonts/ttf/`).

To refresh:

```sh
base=https://raw.githubusercontent.com/tokotype/PlusJakartaSans/master/fonts/ttf
for w in Regular Medium SemiBold; do
  curl -fsSL -o "PlusJakartaSans-$w.ttf" "$base/PlusJakartaSans-$w.ttf"
done
```
