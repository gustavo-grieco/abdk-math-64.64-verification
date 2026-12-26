# The Great Verification of ABDK Math 64.64

This project checks [ABDK Math 64.64](https://github.com/abdk-consulting/abdk-libraries-solidity)
using [Solidity invariants](src/ABDKMath64x64PropertyTests.sol) adapted from
[crytic/properties](https://github.com/crytic/properties/tree/main/contracts/Math/ABDKMath64x64).

## Status

On 26 December 2026, [hevm `e2bf379b`](https://github.com/argotorg/hevm/commit/e2bf379b9facc35f665f479253d5db632f64aec8)
verified **43 of 64 invariants**. [Echidna `d55c704b`](https://github.com/crytic/echidna/commit/d55c704b4b4fdc25615206819e644c070f991f38)
also verified `prove_pow_base_one`. All 11 reverts Echidna reported came
from input checks when replayed with Forge.

The [hevm/Echidna results](logs/hevm-echidna-2026-12-26/results.csv) count a proof
from either merged revision. Echidna’s `passing` status alone is inconclusive.
Comments identify the changes that verified 13 more invariants in
[separate runs](logs/hevm-echidna-2026-12-26/followup.csv).
The [Certora](https://www.certora.com/) results are from earlier runs.

✅ Verified · ⏳ Time limit · ❓ Unresolved solver query · ❌ Tool error · — No recorded result

| Invariant | hevm/Echidna | Comment | Certora |
| --- | :---: | --- | :---: |
| `prove_abs_negative(int128)` | ✅ |  | ✅ |
| `prove_abs_positive(int128)` | ✅ |  | ✅ |
| `prove_abs_subadditivity(int128,int128)` | ✅ |  | ✅ |
| `prove_abs_multiplicativeness(int128,int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_add_commutative(int128,int128)` | ✅ |  | ✅ |
| `prove_add_associative(int128,int128,int128)` | ✅ |  | ✅ |
| `prove_add_identity(int128)` | ✅ |  | ✅ |
| `prove_add_values(int128,int128)` | ✅ |  | ✅ |
| `prove_add_range(int128,int128)` | ✅ |  | ✅ |
| `prove_sub_equivalence_to_addition(int128,int128)` | ✅ |  | ✅ |
| `prove_sub_non_commutative(int128,int128)` | ✅ |  | ✅ |
| `prove_sub_identity(int128)` | ✅ |  | ✅ |
| `prove_sub_neutrality(int128,int128)` | ✅ |  | ✅ |
| `prove_sub_values(int128,int128)` | ✅ |  | ✅ |
| `prove_sub_range(int128,int128)` | ✅ |  | ✅ |
| `prove_neg_double_negation(int128)` | ✅ |  | ✅ |
| `prove_neg_identity(int128)` | ✅ |  | ✅ |
| `prove_mul_commutative(int128,int128)` | ✅ |  | ✅ |
| `prove_mul_identity(int128)` | ✅ |  | ✅ |
| `prove_mul_range(int128,int128)` | ✅ |  | ✅ |
| `prove_mul_values(int128,int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_mul_associative(int128,int128,int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_mul_distributive(int128,int128,int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_div_div_by_zero(int128)` | ✅ |  | ✅ |
| `prove_div_division_identity(int128)` | ✅ |  | ✅ |
| `prove_div_division_num_zero(int128)` | ✅ |  | ✅ |
| `prove_div_maximum_denominator(int128)` | ✅ |  | ✅ |
| `prove_div_maximum_numerator(int128)` | ✅ |  | ✅ |
| `prove_div_range(int128,int128)` | ✅ |  | ✅ |
| `prove_div_negative_divisor(int128,int128)` | ✅ |  | ✅ |
| `prove_div_values(int128,int128)` | ✅ |  | ✅ |
| `prove_inv_division(int128)` | ✅ |  | ✅ |
| `prove_inv_sign(int128)` | ✅ |  | ✅ |
| `prove_inv_values(int128)` | ✅ |  | ✅ |
| `prove_inv_double_inverse(int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_inv_identity(int128)` | ⏳ | [hevm #1296][pr1296] | ✅ |
| `prove_inv_division_noncommutativity(int128,int128)` | ⏳ | [hevm #1296][pr1296] | — |
| `prove_inv_multiplication(int128,int128)` | ⏳ | [hevm #1296][pr1296] | — |
| `prove_avg_one_value(int128)` | ✅ |  | ✅ |
| `prove_avg_operand_order(int128,int128)` | ✅ |  | ✅ |
| `prove_avg_values_in_range(int128,int128)` | ✅ |  | ✅ |
| `prove_gavg_one_value(int128)` | ❓ | [hevm #1296][pr1296] + weighted divisor bounds (no PR yet) | ⏳ |
| `prove_gavg_operand_order(int128,int128)` | ✅ |  | ✅ |
| `prove_gavg_values_in_range(int128,int128)` | ⏳ | [hevm #1296][pr1296] + weighted divisor bounds (no PR yet) | ⏳ |
| `prove_pow_zero_exponent(int128)` | ✅ |  | ✅ |
| `prove_pow_zero_base(uint256)` | ✅ |  | ✅ |
| `prove_pow_one_exponent(int128)` | ✅ |  | ✅ |
| `prove_pow_base_one(uint256)` | ✅ |  | ✅ |
| `prove_pow_maximum_base(uint256)` | ✅ |  | ✅ |
| `prove_pow_high_exponent(int128,uint256)` | ⏳ | [hevm #1298][pr1298] | — |
| `prove_pow_values(int128,uint256)` | ⏳ | [hevm #1298][pr1298] | ⏳ |
| `prove_pow_sign(int128,uint256)` | ⏳ | [hevm #1298][pr1298] | ⏳ |
| `prove_sqrt_negative(int128)` | ✅ |  | ✅ |
| `prove_sqrt_inverse_mul(int128)` | ⏳ |  | ⏳ |
| `prove_sqrt_inverse_pow(int128)` | ⏳ |  | ⏳ |
| `prove_sqrt_distributive(int128,int128)` | ⏳ |  | ⏳ |
| `prove_log2_negative(int128)` | ✅ |  | ✅ |
| `prove_log2_distributive_mul(int128,int128)` | ⏳ |  | — |
| `prove_ln_negative(int128)` | ✅ |  | ✅ |
| `prove_ln_power(int128,uint256)` | ⏳ |  | — |
| `prove_exp2_equivalence_pow(uint256)` | ✅ |  | ❌ |
| `prove_exp2_inverse(int128)` | ⏳ |  | ❌ |
| `prove_exp2_negative_exponent(int128)` | ❓ |  | ❌ |
| `prove_exp_inverse(int128)` | ⏳ |  | — |

[pr1296]: https://github.com/argotorg/hevm/pull/1296
[pr1298]: https://github.com/argotorg/hevm/pull/1298

## How to run

Run one invariant with either tool, or run the [rounding regressions](test/Rounding.t.sol) with Forge.

```sh
make verify-hevm T=prove_pow_base_one
make verify T=prove_pow_base_one
forge test --match-contract '^RoundingTest$' --use 0.8.35
```

Without `T`, `make verify` runs the targets in [test/verify.yaml](test/verify.yaml).
The [run archive](logs/hevm-echidna-2026-12-26/evidence.zip) contains the commands,
configuration and logs for all 64 invariants.
