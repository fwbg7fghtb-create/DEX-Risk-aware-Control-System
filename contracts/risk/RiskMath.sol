// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library RiskMath {
    uint256 internal constant WAD = 1e18;

    /**
     * @dev 计算交易对敞口的影响占比。
     * 当 totalExposure 为 0 时，返回 1e18 (100%) 以触发高费率分支。
     */
    function calculateImpact(
        uint256 amount,
        uint256 totalExposure
    ) internal pure returns (uint256) {
        if (totalExposure == 0) return WAD;
        return (amount * WAD) / (totalExposure + amount);
    }
}
