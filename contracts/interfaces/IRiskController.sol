// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IRiskController
 * @notice 定义核心风控控制器的接口。
 * @dev 负责交易前的风险评估和动态参数返回。
 */
interface IRiskController {
    /// @notice 系统风险状态枚举
    enum RiskState {
        NORMAL, // 正常模式：标准限制和费用
        PROTECTED, // 保护模式：更严格的限制，更高的费用
        EMERGENCY // 紧急模式：暂停所有交易
    }

    // events
    event RiskStateChanged(RiskState previousState, RiskState newState);
    event RiskParamUpdated(bytes32 indexed paramKey, uint256 newValue);

    // errors
    error TradeBlockedByRisk(string reason);
    error ExceedsMaxRiskLimit(uint256 requested, uint256 allowed);

    /**
     * @notice 评估一笔即将发生的交易风险
     * @dev 在执行 swap 前必须调用此函数。
     * @param trader 交易者地址
     * @param tokenIn 输入代币
     * @param tokenOut 输出代币
     * @param amountIn 输入金额
     * @return isAllowed 是否允许交易
     * @return maxAllowedAmount 当前状态下允许的最大交易额（针对 amountIn）
     * @return feeBps 动态计算的交易手续费率 (基点)
     */
    function evaluateTrade(
        address trader,
        address tokenIn,
        address tokenOut,
        uint256 amountIn
    )
        external
        view
        returns (bool isAllowed, uint256 maxAllowedAmount, uint256 feeBps);

    /**
     * @notice 获取当前系统风险状态
     */
    function getRiskState() external view returns (RiskState);
}
