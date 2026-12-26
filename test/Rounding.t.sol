// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.0;

import "../src/ABDKMath64x64PropertyTests.sol";

contract RoundingTest {
    bool public constant IS_TEST = true;
    int128 constant ONE = 1 << 64;
    CryticABDKMath64x64Properties props;

    function setUp() public {
        props = new CryticABDKMath64x64Properties();
    }

    function test_rounding_precision_count() public view {
        assert(props.significant_bits_after_mult(ONE, ONE) == 63);
        assert(props.significant_bits_after_mult(ONE, 2) == 0);
        assert(props.significant_bits_after_mult(ONE, 1) == 0);
        assert(props.significant_bits_after_mult(0, ONE) == 0);
        assert(props.significant_bits_after_mult(type(int128).min, ONE) == 126);
    }

    function test_rounding_msb(int128 x) public view {
        uint256 integer = uint256(x < 0 ? -int256(x) : int256(x)) >> 64;
        uint256 shift = props.msb64x64(x);
        assert(integer == 0 ? shift == 0 : integer >> shift == 1);
    }

    function test_rounding_reciprocal_division() public view {
        props.prove_inv_division_noncommutativity(-ONE, 3 * ONE);
        props.prove_inv_division_noncommutativity(
            -0x10000000000000001, -0x5555555555555555aaaaaaaaaaaaaaab
        );
    }

    function test_rounding_inverse_product() public view {
        int128 x = ONE / 10;
        props.prove_inv_multiplication(x, x);
        props.prove_inv_multiplication(-x, x);
    }

    function test_rounding_log_product() public view {
        int128 x = 3 * ONE / 4;
        props.prove_log2_distributive_mul(x, x);
    }

    function test_rounding_exp_inverse() public view {
        int128 x = 3 * ONE;
        assert(props.exp(props.ln(x)) == x - 4);
        props.prove_exp_inverse(x);
    }

    function test_rounding_ln_power() public view {
        int128 x = 50143449209799256683;
        assert(props.mulu(props.ln(x), 2) == 1);
        assert(props.toUInt(props.ln(props.pow(x, 2))) == 2);
        props.prove_ln_power(x, 2);
        props.prove_ln_power(9 * ONE / 10, 10);
        props.prove_ln_power(63 * ONE, 10);
    }

    // p is y times the ideal log rounded down with ABDK's ln(2) coefficient.
    // Allow full-byte errors on each side. See the derivation in the README.
    function test_rounding_ln_interval(int80 p, uint8 carry, uint8 powerLoss, uint8 productLoss) public view {
        if (p > -(1 << 60) && p < 1 << 60) return;
        int128 a = int128(p) + int128(uint128(carry)) - int128(uint128(powerLoss));
        int128 b = int128(p) - int128(uint128(productLoss));
        assert(props.equal_within_tolerance(a, b, ONE / 10));
    }
}
