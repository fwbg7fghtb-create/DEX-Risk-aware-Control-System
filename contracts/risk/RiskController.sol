// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IRiskController} from "../interfaces/IRiskController.sol";
import {IExposureManager} from "../interfaces/IExposureManager.sol";
import {RiskMath} from "./RiskMath.sol";

contract RiskController is IRiskController, Ownable {
    IExposureManager public immutable EXPOSURE_MANAGER;
    RiskState public currentState;

    // State variables for testing and fee calculation
    uint256 public baseFeeBps = 30;
    uint256 public riskThreshold = 0.5e18; // 50% threshold

    constructor(
        address _exposureManager,
        address initialOwner
    ) Ownable(initialOwner) {
        EXPOSURE_MANAGER = IExposureManager(_exposureManager);
    }

    // Set risk state (covers switching branches)
    function setRiskState(RiskState newState) external onlyOwner {
        currentState = newState;
    }

    // Core evaluation logic implementation
    function evaluateTrade(
        address,
        address tokenIn,
        address,
        uint256 amountIn
    )
        external
        view
        override
        returns (bool isAllowed, uint256 maxAllowedAmount, uint256 feeBps)
    {
        // Cover EMERGENCY error branch
        if (currentState == RiskState.EMERGENCY)
            revert TradeBlockedByRisk("EMERGENCY");

        uint256 currentExposure = EXPOSURE_MANAGER.getExposure(tokenIn);

        // Call library function to calculate impact (covers RiskMath.sol zero exposure branch)
        uint256 impact = RiskMath.calculateImpact(amountIn, currentExposure);

        uint256 finalFee = baseFeeBps;
        // Cover high impact fee increase branch
        if (impact > riskThreshold) {
            finalFee += 100;
        }

        return (true, 1_000_000 * 1e18, finalFee);
    }

    function getRiskState() external view override returns (RiskState) {
        return currentState;
    }

    // Cover require limit branch
    function updateBaseFee(uint256 newFeeBps) external onlyOwner {
        require(newFeeBps <= 1000, "Fee too high");
        baseFeeBps = newFeeBps;
    }

    function updateRiskThreshold(uint256 newThreshold) external onlyOwner {
        require(newThreshold <= 1e18, "Threshold too high");
        riskThreshold = newThreshold;
    }
}
