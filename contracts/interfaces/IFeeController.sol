// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IFeeController {
    /**
     * @notice 根据风险评估结果计算动态手续费
     */
    function getDynamicFee(
        address token,
        uint256 amount,
        uint256 riskLevel
    ) external view returns (uint256 feeBps);
}
