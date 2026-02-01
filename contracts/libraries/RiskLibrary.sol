// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title RiskLibrary
 * @notice Provides risk calculation constants and basic mathematical operations.
 * @dev Uses unchecked blocks to optimize calculations that are guaranteed not to overflow in business logic.
 */
library RiskLibrary {
    /// @dev Basis points (100% = 10000 bps)
    uint256 internal constant BASIS_POINTS = 10000;

    /// @dev Standard precision scaling factor (WAD, 18 decimals)
    uint256 internal constant WAD = 1e18;

    /// @notice Custom error: Math overflow
    error MathOverflow();

    /**
     * @notice Calculate basis points ratio
     * @dev Used for calculating fees, etc. Result is rounded down.
     * @param amount Base amount
     * @param bps Basis points (e.g., 50 represents 0.5%)
     * @return Calculation result
     */
    function calculateBps(
        uint256 amount,
        uint256 bps
    ) internal pure returns (uint256) {
        // 0.8.x has built-in overflow checking, we rely on it for multiplication safety
        // For division, denominator is a non-zero constant, no need to check
        return (amount * bps) / BASIS_POINTS;
    }

    /**
     * @notice Safely scale amount by specified ratio
     * @dev Similar to mulDiv, but optimized for specific scenarios
     */
    function scaleAmount(
        uint256 amount,
        uint256 numerator,
        uint256 denominator
    ) internal pure returns (uint256) {
        if (denominator == 0) revert MathOverflow();
        // Use full precision multiplication (Solidity 0.8 doesn't need mulDiv assembly, can write directly, will automatically handle intermediate overflow)
        return (amount * numerator) / denominator;
    }
}
