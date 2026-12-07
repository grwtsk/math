# Centered Weil pairing with Zeta23

The two linked modules join Zeta23's complex explicit formula to the native signed arithmetic form and its odd-window and atlas consumers. The joint environment uses Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The original Zeta23 package for its own toolchain is adjacent. [Canonical source](../../../../../GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilCenteredExplicitFormula.lean) · [Upstream edition](https://github.com/anthropics/formal-math/tree/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23)

The patch changes eight applications of four Mathlib lemmas in the upstream proof bodies. It selects the versions of finite-product inequalities for ordered groups with zero and the pointwise-function versions of logarithmic derivative identities. It preserves every upstream statement. Upstream Zeta23 is © Anthropic, PBC under Apache-2.0. [License](../zeta23/UPSTREAM-LICENSE) · [Notice](../zeta23/UPSTREAM-NOTICE)

## Reproduce with the root dependency cache

Run in the repository's root checkout using its Lean toolchain. The `LEAN_PATH` extension is local to the subshell. The exact upstream archive and its patched sources stay in a temporary directory.

```sh
set -eu
root=$(git rev-parse --show-toplevel)
slice="$root/docs/adaptations/environments/anthropic-math/zeta23-centered"
work=$(mktemp -d)
pin=16a5ce41304fcdaea4e0be7c132e1c361dc26da5
git init -q "$work/upstream"
git -C "$work/upstream" fetch -q --filter=blob:none --depth=1 https://github.com/anthropics/formal-math.git "$pin"
mkdir "$work/joint"
git -C "$work/upstream" archive "$pin:zeta23" | tar -x -C "$work/joint"
(cd "$work/joint" && patch -p1 < "$slice/mathlib-v4.34.1.patch")
cp "$slice/lakefile.toml" "$root/lean-toolchain" "$work/joint/"
cp "$root/lake-manifest.json" "$work/joint/"

ns=GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory
lake build "$ns.WeilCenteredHermitian" "$ns.WeilOddLiteralCofinal" \
  "$ns.WeilOddWindowPoleReturn" "$ns.WeilGammaFourierReturn"
mkdir -p "$work/joint/.lake"
ln -s "$root/.lake/packages" "$work/joint/.lake/packages"
(cd "$work/joint" && lake build Zeta23.WeilEF.Main)
rootpath=$(lake env printenv LEAN_PATH)
out="$root/.lake/build/lib/lean"
prefix=GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory
(
  cd "$root"
  export LEAN_PATH="$work/joint/.lake/build/lib/lean:$rootpath"
  for m in WeilZetaExplicitFormula WeilCenteredExplicitFormula
  do
    lean -o "$out/$prefix/$m.olean" "$prefix/$m.lean"
  done
  leanchecker "$ns.WeilCenteredExplicitFormula"
)
```

The seven public theorems in the centered module were elaborated with this source pairing. `leanchecker` checked the resulting module, and `#print axioms` for each theorem returned only `propext`, `Classical.choice`, and `Quot.sound`. This is a module-level recheck against imported dependencies. Independent full-dependency kernel replay and independent mathematical review are `NOT_RUN`.
