// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IExposureManager
 * @notice 定义风险敞口管理的接口。
 * @dev 负责追踪系统中各类资产的总敞口。
 */
interface IExposureManager {
    // events
    event ExposureUpdated(
        address indexed token,
        uint256 newExposure,
        bool isIncrease
    );

    // errors
    error InvalidExposureUpdate();

    /**
     * @notice 获取指定代币的当前系统总敞口
     * @param token 代币地址
     * @return 当前持有量
     */
    function getExposure(address token) external view returns (uint256);

    /**
     * @notice 更新代币敞口（仅限授权调用者）
     * @param token 代币地址
     * @param amount 变动金额
     * @param isIncrease true为增加敞口，false为减少
     */
    function updateExposure(
        address token,
        uint256 amount,
        bool isIncrease
    ) external;
}
