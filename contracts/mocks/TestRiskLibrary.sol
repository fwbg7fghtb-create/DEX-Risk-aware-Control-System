// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {RiskLibrary} from "../libraries/RiskLibrary.sol";

contract TestRiskLibrary {
    function testCalculateBps(uint256 amount, uint256 bps) external pure returns (uint256) {
        return RiskLibrary.calculateBps(amount, bps);
    }

    function testScaleAmount(
        uint256 amount,
        uint256 numerator,
        uint256 denominator
    ) external pure returns (uint256) {
        return RiskLibrary.scaleAmount(amount, numerator, denominator);
    }
}