// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IRiskController} from "../interfaces/IRiskController.sol";
import {IExposureManager} from "../interfaces/IExposureManager.sol";
import {RiskLibrary} from "../libraries/RiskLibrary.sol";

contract RiskAwareDEX is ReentrancyGuard, Ownable {
    using SafeERC20 for IERC20;

    IRiskController public immutable riskController;
    IExposureManager public immutable exposureManager;

    event SwapExecuted(
        address indexed trader,
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut,
        uint256 feeAmount
    );

    error ZeroAmount();
    error SlippageExceeded(uint256 minAmountOut, uint256 actualAmountOut);
    error RiskRejection(string reason);
    error InsufficientLiquidity(uint256 required, uint256 available);

    constructor(
        address _riskController,
        address _exposureManager
    ) Ownable(msg.sender) {
        riskController = IRiskController(_riskController);
        exposureManager = IExposureManager(_exposureManager);
    }

    function swap(
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minAmountOut
    ) external nonReentrant {
        if (amountIn == 0) revert ZeroAmount();

        (bool isAllowed, uint256 maxAllowed, uint256 feeBps) = riskController
            .evaluateTrade(msg.sender, tokenIn, tokenOut, amountIn);
        if (!isAllowed || amountIn > maxAllowed)
            revert RiskRejection("Risk check failed");

        // 1:1 exchange rate + fee calculation
        uint256 grossAmountOut = amountIn; // 1:1 exchange rate
        uint256 feeAmount = RiskLibrary.calculateBps(grossAmountOut, feeBps);
        uint256 amountOut = grossAmountOut - feeAmount;

        // Check liquidity
        uint256 availableLiquidity = IERC20(tokenOut).balanceOf(address(this));
        if (amountOut > availableLiquidity)
            revert InsufficientLiquidity(amountOut, availableLiquidity);

        if (amountOut < minAmountOut)
            revert SlippageExceeded(minAmountOut, amountOut);

        // Execute transfers first (CEI pattern)
        IERC20(tokenIn).safeTransferFrom(msg.sender, address(this), amountIn);
        IERC20(tokenOut).safeTransfer(msg.sender, amountOut);

        // Update state after transfers
        exposureManager.updateExposure(tokenIn, amountIn, true);
        exposureManager.updateExposure(tokenOut, amountOut, false);

        emit SwapExecuted(
            msg.sender,
            tokenIn,
            tokenOut,
            amountIn,
            amountOut,
            feeAmount
        );
    }
}
