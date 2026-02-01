// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IRiskController} from "../interfaces/IRiskController.sol";

/**
 * @title MockRiskController
 * @dev 用于单元测试的 Mock Controller，可以强制设置评估结果。
 */
contract MockRiskController is IRiskController {
    RiskState public mockState = RiskState.NORMAL;
    bool public mockIsAllowed = true;
    uint256 public mockMaxAllowed = type(uint256).max;
    uint256 public mockFeeBps = 30;

    function setMockValues(
        bool _isAllowed,
        uint256 _maxAllowed,
        uint256 _feeBps
    ) external {
        mockIsAllowed = _isAllowed;
        mockMaxAllowed = _maxAllowed;
        mockFeeBps = _feeBps;
    }

    function setRiskState(RiskState _state) external {
        mockState = _state;
    }

    function getRiskState() external view override returns (RiskState) {
        return mockState;
    }

    function evaluateTrade(
        address,
        address,
        address,
        uint256 amountIn
    ) external view override returns (bool, uint256, uint256) {
        // 如果设置了特定状态，模拟 revert
        if (mockState == RiskState.EMERGENCY) {
            revert TradeBlockedByRisk("Mock Emergency");
        }
        // 简单的模拟逻辑：如果输入超过了 mock 的最大值，则不允许
        if (amountIn > mockMaxAllowed) {
            return (false, mockMaxAllowed, mockFeeBps);
        }
        return (mockIsAllowed, mockMaxAllowed, mockFeeBps);
    }
}
