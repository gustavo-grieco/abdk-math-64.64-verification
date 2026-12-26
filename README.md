# The Great Verification of ABDK Math 64.64

This repository contains an ongoing effort to verify the key mathematical properties implemented by [ABDK Math 64x64](https://github.com/abdk-consulting/abdk-libraries-solidity) using [Echidna](https://github.com/crytic/echidna) (powered by [hevm](https://github.com/argotorg/hevm/)). The invariants were directly extracted from the [crytic-properties repository](https://github.com/crytic/properties/tree/main/contracts/Math/ABDKMath64x64).

## Status

On 19 December 2026, the combined hevm build verified **56 of 64 compiled properties**
in [direct runs](logs/hevm-word-envelopes-2026-12-19/results.csv). The 56 proofs
covered 2,432 paths, including 666 successful paths.
A pass requires at least one successful path, complete exploration and
no unresolved queries.

The new [divisor bounds](#weighted-divisor-bounds) proved both remaining
geometric mean properties and preserved
[all 54 previous proofs](logs/hevm-word-roundoff-2026-12-18/results.csv).
Eight properties remain open. In the [earlier 5 GiB runs](logs/hevm-5g-2026-12-18/results.csv),
seven reached the 30-second limit and `prove_exp2_negative_exponent`
finished with unresolved solver queries.

In [three follow-up runs](logs/hevm-5g-2026-12-18/followup.csv), we gave
both exponential inverse properties 75 seconds. `prove_exp2_inverse`
hit the 5 GiB limit after 36 seconds and `prove_exp_inverse` timed out.
With `--no-abstract-arith`, `prove_sqrt_distributive` resolved eight
queries before the 30-second limit interrupted the ninth. None of the
reruns produced a proof or a validated counterexample.

The combined build uses general EVM rules. It excludes the earlier fixed-point,
integer root, logarithm and exponential recognizers.

* [Upstream hevm at 29df2d37](https://github.com/argotorg/hevm/commit/29df2d376cd7e32f4356559d7b5823cfd0484428)
  verified 41 of the 61 properties in the original comparison. The table
  also includes three properties with [historical counterexamples](#historical-counterexamples).
* **Word bounds** records the earlier build at `c58d4fa8` with
  [expression sharing][sharing], [loop merging][loop] and general EVM word
  bounds. It [verified 44 properties](logs/hevm-word-bounds-2026-12-18/results.csv),
  including all 41 upstream passes.
* **Combined hevm** includes [expression sharing][sharing] at `29e9bfb5`,
  [loop merging][loop] at `628afb3e`, [signed arithmetic][signed] at `d0f17d6f`
  and [shift-loop summaries][shift] at `952ccd5d`. The combined build adds
  [quotient comparisons](#quotient-comparisons) from `dfac458d`,
  [multiplication rules](#multiplication-rules) from `0d1ffc03` and
  [rounding error bounds](#rounding-error-bounds) from `c6162f81`.
  [hevm #1296][signed] now includes those same three changes as
  [`d0f95a72`](https://github.com/argotorg/hevm/commit/d0f95a729b7142d592c045738296dfd2e3dc7487) (quotients),
  [`1c9ac18a`](https://github.com/argotorg/hevm/commit/1c9ac18adae46df54e41d7715f180ec718c1c2db) (products) and
  [`6282c6a6`](https://github.com/argotorg/hevm/commit/6282c6a6dc2e8fb64f8e614bf54a866473fb7588) (rounding).
  The local branch `experiment/word-envelopes` at `c664fdd9` adds
  [weighted divisor bounds](#weighted-divisor-bounds), divisor sharing
  (`67a678d4`) and a limit on pairwise shift bounds (`60424156`).
  Only `prove_pow_sign`, `prove_pow_values` and `prove_pow_high_exponent` used the opt-in loop
  analysis. All three passed with arithmetic abstraction disabled.

### Results by property

* ✅ Verified on all explored paths with no incomplete paths or unresolved queries.
* ⏳ Exploration or solving reached a time or memory limit.
* 🚧 Exploration stopped at the branch depth limit. The result is inconclusive.
* ❓ hevm left one or more queries unresolved or the upstream run was inconclusive.
* ❌ The tool reported an error.
* — No recorded result for that tool, or no additional hevm change identified.

The main `hevm test` runs used solc 0.8.35, ABDK v3.2, one Bitwuzla solver,
`StackBased`, 255 iterations and depth 70. The **Combined hevm** column includes
56 proofs on this build and eight inconclusive results carried forward from
earlier runs. The 56 properties ran sequentially with a 5 GiB memory cap and
`--smt-timeout 10`. We allowed 60 seconds each for `prove_mul_associative`
and `prove_mul_distributive` and 30 seconds each for the other 54.

The [Certora](https://www.certora.com/) column records earlier results. The CVL
rules for the three revised rounding properties still describe the previous assertions.

| Invariant | Upstream | Word bounds | Combined hevm | Relevant change | Certora |
| --- | :---: | :---: | :---: | --- | :---: |
| `prove_abs_negative(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_abs_positive(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_abs_subadditivity(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_abs_multiplicativeness(int128, int128)` | ⏳ | ⏳ | ✅ | [#1296][signed] multiplication by a negation | ✅ |
| `prove_add_commutative(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_add_associative(int128,int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_add_identity(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_add_values(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_add_range(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_equivalence_to_addition(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_non_commutative(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_identity(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_neutrality(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_values(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sub_range(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_neg_double_negation(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_neg_identity(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_mul_commutative(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_mul_identity(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_mul_range(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_mul_values(int128, int128)` | ⏳ | ✅ | ✅ | [#1296][signed] signed multiplication order | ✅ |
| `prove_mul_associative(int128, int128, int128)` | ⏳ | ⏳ | ✅ | [#1296][signed] [quotient remainders](#multiplication-rules) | ✅ |
| `prove_mul_distributive(int128, int128, int128)` | ⏳ | ⏳ | ✅ | [#1296][signed] [linearity of MUL](#multiplication-rules) | ✅ |
| `prove_div_div_by_zero(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_division_identity(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_division_num_zero(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_maximum_denominator(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_maximum_numerator(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_range(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_negative_divisor(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_div_values(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_inv_division(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_inv_sign(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_inv_values(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_inv_double_inverse(int128)` | ⏳ | ⏳ | ✅ | [#1296][signed] [common dividend bounds](#quotient-comparisons) | ✅ |
| `prove_inv_identity(int128)` | ⏳ | ⏳ | ✅ | [#1296][signed] signed remainder bound | ✅ |
| `prove_inv_division_noncommutativity(int128, int128)` | ❓ | ⏳ | ✅ | [#1296][signed] [ratio comparison](#quotient-comparisons) | — |
| `prove_inv_multiplication(int128, int128)` | ❓ | ⏳ | ✅ | [#1296][signed] [rounding error bounds](#rounding-error-bounds) | — |
| `prove_avg_one_value(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_avg_operand_order(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_avg_values_in_range(int128,int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_gavg_one_value(int128)` | ⏳ | ⏳ | ✅ | [Weighted divisor bounds](#weighted-divisor-bounds) | ⏳ |
| `prove_gavg_operand_order(int128, int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_gavg_values_in_range(int128, int128)` | ⏳ | ⏳ | ✅ | [Weighted divisor bounds](#weighted-divisor-bounds) | ⏳ |
| `prove_pow_zero_exponent(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_pow_zero_base(uint256)` | 🚧 | ✅ | ✅ | [#1295][loop] | ✅ |
| `prove_pow_one_exponent(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_pow_base_one(uint256)` | 🚧 | ✅ | ✅ | [#1295][loop] | ✅ |
| `prove_pow_maximum_base(uint256)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_pow_high_exponent(int128, uint256)` | — | ⏳ | ✅ | [#1298][shift] | — |
| `prove_pow_values(int128, uint256)` | ⏳ | ⏳ | ✅ | [#1298][shift] | ⏳ |
| `prove_pow_sign(int128, uint256)` | ⏳ | ⏳ | ✅ | [#1298][shift] | ⏳ |
| `prove_sqrt_negative(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_sqrt_inverse_mul(int128)` | ⏳ | ⏳ | ⏳ | — | ⏳ |
| `prove_sqrt_inverse_pow(int128)` | ⏳ | ⏳ | ⏳ | — | ⏳ |
| `prove_sqrt_distributive(int128, int128)` | ⏳ | ⏳ | ⏳ | — | ⏳ |
| `prove_log2_negative(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_log2_distributive_mul(int128, int128)` | ❓ | ⏳ | ⏳ | — | — |
| `prove_ln_negative(int128)` | ✅ | ✅ | ✅ | — | ✅ |
| `prove_ln_power(int128, uint256)` | — | ⏳ | ⏳ | — | — |
| `prove_exp2_equivalence_pow(uint256)` | ✅ | ✅ | ✅ | — | ❌ |
| `prove_exp2_inverse(int128)` | ⏳ | ⏳ | ⏳ | — | ❌ |
| `prove_exp2_negative_exponent(int128)` | ⏳ | ⏳ | ❓ | — | ❌ |
| `prove_exp_inverse(int128)` | — | ⏳ | ⏳ | — | — |

[sharing]: https://github.com/argotorg/hevm/pull/1286
[loop]: https://github.com/argotorg/hevm/pull/1295
[signed]: https://github.com/argotorg/hevm/pull/1296
[shift]: https://github.com/argotorg/hevm/pull/1298

### Signed arithmetic

[Bitwuzla and Z3](logs/hevm-generic-2026-12-18/standalone.csv) each verified both
properties below on [#1296][signed] with the original Solidity assertions and preconditions.
On the earlier build, the [first Z3 run](logs/hevm-word-arith-2026-12-18/z3-initial.csv) of
`prove_inv_identity` reached the 390 MiB memory limit. A repeat with a
700 MiB cap passed at 432 MiB. Bitwuzla passed under the original limits.

* `prove_abs_multiplicativeness` covered 42 paths. Negating one factor
  negates the product modulo 2²⁵⁶. Negating both leaves it unchanged.
  The solver checks the shifts and the allowed rounding difference.
* `prove_inv_identity` covered 67 paths. For a nonzero divisor `b` and
  `q = SDIV(a, b)`, the remainder `a - q*b` has magnitude below `|b|`.
  A nonzero remainder has the sign of `a`. The solver uses these bounds
  to check the tolerance in the contract.

Both rules require any intervening sign extension to preserve the value.

For `prove_mul_values`, the compiler sign-extends each `int128` factor
before multiplication. The full product fits in a signed EVM word.
hevm checks the range of both products before it preserves or reverses
their order based on the multiplier's sign. This ruled out all four
potential assertion failures.

### Multiplication rules

Both proofs use the unchanged Solidity code, input conditions and 0.1% tolerance.
The solver checks the rounding and the tolerance calculation in the compiled
code. The new rules concern individual EVM word operations.

* For a nonzero product that fits in a signed word, the highest set bit of
  its magnitude is at least the sum of the corresponding bit indices of its
  factors. This bounds the size of the products in both proofs.
* `prove_mul_distributive` covered 1,075 paths. EVM multiplication preserves
  sums and differences modulo 2²⁵⁶. If the code narrows a sum or difference,
  hevm checks that the cast preserves it before using the equality.
* `prove_mul_associative` covered 529 paths. For division by a positive constant
  or a right shift, write `v = q*d + r` with `0 <= r < d`. Multiplying by
  `x` leaves a difference of `x*r` between `x*v` and `(x*q)*d` modulo 2²⁵⁶.
  hevm bounds this difference using the sign of `x` when `|x|*d` fits in
  an unsigned word. Products with the same factors can share a full product
  even if the operations group those factors differently.

Bitwuzla ruled out all 256 potential assertion failures for distributivity
and all 128 for associativity in the abstract phase. The earlier attempts
each had two unresolved solver queries when the 30-second limit interrupted
a third. The new runs kept the same 10-second limit per solver query.

We also repeated four abstract queries, one with three nonnegative inputs
and one with three negative inputs for each property. Removing the product
relation allowed a model on all four paths. Removing only the magnitude
bound allowed a model on the two negative paths. These are models of the
weaker abstraction. The [archive](logs/hevm-word-products-2026-12-18/evidence.zip)
includes the queries and the comparison script.

### Quotient comparisons

The local hevm change compares the magnitudes of signed and unsigned EVM
quotients. It skips comparisons with zero divisors and only factors products
when the operand ranges rule out overflow. The Solidity assertions and input
conditions are unchanged.

* `prove_inv_double_inverse` covered nine paths. For `q = floor(a/b)` and
  `r = floor(a/c)`, both `q >= c` and `r >= b` test whether `b*c <= a`.
  When `q <= c` and `r > b`, the gap satisfies `(r-b)*c < b`. The solver
  uses the leading bit of the divisor to bound that gap and checks the
  contract's precision requirement.
* `prove_inv_division_noncommutativity` covered 14 paths. To compare `a/b`
  with `c/d`, hevm can reuse a division that already computes `floor(c*b/a)`.
  Comparing `d` with that result orders the two ratios. Rounding down
  preserves the weak order. The solver checked both signs of the result.

In [earlier follow-up runs](logs/hevm-word-relations-2026-12-18/followup.csv),
`prove_gavg_one_value` completed all 18 paths with two unresolved solver queries.
`prove_inv_multiplication` reached the 30-second limit with two unresolved
queries and a third pending.

### Rounding error bounds

The combined build proved `prove_inv_multiplication` in 3.72 seconds with
332.7 MiB peak sampled memory. hevm explored 28 paths, including two successful
returns. Bitwuzla ruled out both assertion failures in the abstract phase.
The Solidity inputs, precision checks and assertion were unchanged.

For each side of a subtraction, hevm tracks the exact rational expression
and accumulates an error bound through multiplication, signed division and
arithmetic right shifts. For example, `7 * (x / 3)` and `(7 * x) / 3` have
the same exact value. The first can lose less than seven units and the second
less than one, so their integer results differ by at most seven units.

The rule compares the exact expressions before combining the two error bounds.
It checks for overflow, requires intermediate casts to preserve their values
and keeps divisors away from zero by more than their rounding error. Here it
derives the same bound as the assertion from the two computations alone.
Removing just this bound allowed a model in both abstract queries. The
[archive](logs/hevm-word-roundoff-2026-12-18/evidence.zip) includes the
queries, the comparison script and checks of 13 instances of the rule.

### Weighted divisor bounds

The two geometric mean proofs use unchanged Solidity. The rules reason about
individual EVM expressions. The solver checks the initial divisor, each cast,
the final choice between the divisor and quotient, and the assertion.

| Property | Paths | Successful returns | Time | Peak sampled memory |
| --- | ---: | ---: | ---: | ---: |
| `prove_gavg_one_value` | 18 | 2 | 2.32 s | 425.3 MiB |
| `prove_gavg_values_in_range` | 32 | 6 | 18.87 s | 886.1 MiB |

Let `p = m*M` be an unwrapped product with positive factor magnitudes
`m <= M`. For a positive divisor `d` and `q = floor(p/d)`, the inequality
`(d-m)² >= 0` gives `d + q >= 2m`. For any nonnegative weights `a` and `b`,
the function `a*d + b*p/d` is convex. Evaluating it at the endpoints of
the current divisor interval gives an upper bound on `a*d + b*q`.
hevm propagates both bounds through constant divisions and right shifts
when the intermediate values fit in a word.

For example, one regression test checks `floor((3*d + 2*q)/2)` with
`d` between `m/2` and `2M`. Its result lies between `2m` and `4M`.
The test also checks an input outside the required interval.

The encoder names composite divisors so their expressions can be reused.
When more than four divisions of the same kind share a dividend, hevm keeps
their pairwise comparisons and omits the extra shift bounds. This reduced
solver work here but can make other proofs inconclusive.

We replayed [one abstract query from each proof](logs/hevm-word-envelopes-2026-12-19/evidence.zip).
Both were unsatisfiable. Removing either the weighted bounds or the factor
comparisons allowed a model in both queries. These models reflect the weaker
arithmetic assumptions and do not establish a Solidity counterexample.

### Power proofs

| Property | Paths | What made the proof finish |
| --- | ---: | --- |
| `prove_pow_zero_base` | 173 | Merge the four exponent bit checks again after the loop condition forks. |
| `prove_pow_base_one` | 80 | The same change keeps the number of forks within the depth budget. |
| `prove_pow_sign` | 23 | Preserve the sign flag while allowing the magnitude to vary at loop exit. |
| `prove_pow_values` | 26 | Bound the magnitude on each side of one, including values exactly equal to one. |
| `prove_pow_high_exponent` | 12 | Track the minimum number of iterations and the last nonzero group of exponent bits. |

For bases zero and one, the exponent loop consumes four bits per iteration,
so it needs at most 64 iterations. On the upstream revision, the four bit
checks accounted for 67 of the first 70 forks. Raising the depth alone leaves
that branching in place.

The shift-loop analysis uses the largest constant right shift in the loop
body to split input ranges. The counter’s lower bound determines the
minimum number of iterations. [Bitwuzla and Z3](logs/hevm-generic-2026-12-18/standalone.csv)
each ruled out all 14 potential assertion failures on [#1298][shift] with
`--abstract-shift-loops --no-abstract-arith`. The analysis can admit extra
outcomes, so counterexamples still need concrete replay.

### Rounding regressions

[The regression tests](test/Rounding.t.sol) replay three inputs that exposed
incorrect error bounds. The combined build verified both revised reciprocal
properties. The logarithm property remains open. Passing the concrete
regressions covers only those inputs.

| Property | Input | Correction |
| --- | --- | --- |
| `prove_inv_division_noncommutativity` | Certora's reciprocal division example | Bound the quotient between the reciprocals of adjacent fixed-point values. |
| `prove_inv_multiplication` | Both arguments equal the fixed-point representation of 0.1 | Account for rounding the product before inversion and both inverses before multiplication. |
| `prove_log2_distributive_mul` | Both arguments equal 0.75 | Include the error from rounding the product and each logarithm. |

The precision helper uses the highest set bits of the raw operand magnitudes.
For nonzero operands with bit indices `i` and `j`, it returns `max(0, i + j - 65)`.
This preserves the guard bit and avoids computing two logarithms. The old unsigned
conversion caused an overflow for precision estimates from −64 through −1.
We chose the last two inputs by hand and reproduced the assertion failures with
hevm after correcting that conversion.

### Historical counterexamples

Echidna reported failures against earlier versions of the tests.
The [old high-exponent property](https://github.com/gustavo-grieco/abdk-math-64.64-verification/commit/bd6aebc823c7efd0191a2f3c5b6f61556ac8f262)
required `a > 2**64`. hevm reproduced the failure with raw base
`2**64 - 1` and exponent `2**64 + 1`. The [revised property](https://github.com/gustavo-grieco/abdk-math-64.64-verification/commit/e8459f5c2ba404de783a3af6596d37cc3b819d30)
requires `a > 2**128`. For a base of magnitude below one, the loop consumes
four exponent bits per iteration. Even the largest allowed magnitude rounds
to zero after 71 squarings. The last iteration starts after at least 128
squarings, and its nonzero exponent bits force a multiplication by zero.

We reconstructed two examples for the [original tests at
`70f442a`](https://github.com/gustavo-grieco/abdk-math-64.64-verification/commit/70f442aa0c16db586b071ed73b44313193a8a13e).
The historical logs do not give the original inputs. hevm confirmed an
assertion panic (0x01) in both old tests and a successful return in both
current tests. The [regressions](test/Rounding.t.sol) use the same inputs.

* With `x = 3 << 64`, `exp(ln(x))` falls four raw units short of `x`.
  The old leading-bit comparison failed at that boundary.
* With raw `x = 50143449209799256683` and `y = 2`, the old power test
  truncated `2 * ln(x)` to 1 and `ln(x²)` to 2.

Both current assertions use a 0.1% tolerance. The helper divides its
percentage argument by 100. All eight [rounding tests](test/Rounding.t.sol)
passed with both hevm and Forge.

Five other properties with historical counterexamples remain disabled and
are excluded from the compiled count. They are `prove_pow_product_same_base`,
`prove_pow_power_of_an_exponentiation`, `prove_pow_distributive`,
`prove_log2_power` and `prove_ln_distributive_mul`.

`prove_exp_negative_exponent` is also commented out and has no recorded counterexample.

## How To Run

Run one property with hevm after building with Foundry. Anchoring the name avoids
selecting other properties with the same prefix.

```sh
forge build --ast --use 0.8.35
hevm test --match '^prove_div_values$' --solver bitwuzla --num-solvers 1 \
  --max-buf-size 12 --loop-detection-heuristic StackBased \
  --max-iterations 255 --max-depth 70 --smt-timeout 10
```

To reproduce the combined build, apply `hevm.patch` from the
[run archive](logs/hevm-word-envelopes-2026-12-19/evidence.zip) to upstream
hevm `29df2d37`. The archive contains the Solidity sources, commands, hevm
output and progress logs. The [run settings](logs/hevm-word-envelopes-2026-12-19/results.csv)
give the flags and resource limits for the 56 proofs. The archive also
contains a separate check of the emitted arithmetic constraints on 10,000
random inputs and 1,024 boundary cases. The
[5 GiB archive](logs/hevm-5g-2026-12-18/evidence.zip) contains the commands,
output and progress logs for the reruns.

For the two loop-merging tests, use `--match '^prove_pow_(zero_base|base_one)$'`.
For the three shift-loop tests, use `--match '^prove_pow_(sign|values|high_exponent)$'`
and add `--abstract-shift-loops --no-abstract-arith --no-early-abort`.

`--smt-timeout` limits each solver query. Long explorations need a separate time
and memory limit. To run just the rounding regressions, use the same build and run
`hevm test --prefix test_rounding_ --num-solvers 1`.

The Makefile also supports the configured Echidna targets, fuzzing and individual Certora rules.

```sh
make verify
make verify T=prove_abs_negative
make verify-hevm T=prove_abs_negative
make fuzz
make verify-certora T=prove_abs_negative
```

## Changes

We made a few small modifications to this codebase:

* Adapted the header for using Foundry libraries and remappings.
* Commented out properties without arguments. These are actually unit tests and will be converted into Foundry tests.
* Applied minor formatting changes.
* Replaced some auxiliary functions such as `most_significant_bits` with loop-less equivalents.

## Oh, Just One More Thing

If an emergency arises and an invariant does not hold, please [open an issue](https://github.com/gustavo-grieco/abdk-math-64.64-verification/issues) in our tracker (even verified invariants can still reveal bugs). To contact the author directly, please use [this form](https://forms.gle/V3jt7C2JQgZhoXfe9).
