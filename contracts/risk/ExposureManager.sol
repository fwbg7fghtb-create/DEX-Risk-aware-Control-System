// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IExposureManager} from "../interfaces/IExposureManager.sol";

/**
 * @title ExposureManager
 * @notice Risk exposure manager implementation.
 * @dev Tracks token balances held by DEX contract as risk exposure. Only allows Owner (Core DEX) to update.
 */
contract ExposureManager is IExposureManager, Ownable {
    /// @dev Token address => Current total exposure
    mapping(address => uint256) private _exposures;

    /// @dev Maximum single operation amount limit
    uint256 public constant MAX_SINGLE_UPDATE = 1_000_000 * 1e18;

    /// @dev Operation timelock period (seconds)
    uint256 public constant UPDATE_DELAY = 1 hours;

    /// @dev Pending update operations
    mapping(bytes32 => uint256) public pendingUpdates;

    constructor(address initialOwner) Ownable(initialOwner) {}

    /// @inheritdoc IExposureManager
    function getExposure(address token) external view returns (uint256) {
        return _exposures[token];
    }

    /**
     * @inheritdoc IExposureManager
     * @dev Uses unchecked math for subtraction optimization, as negative exposure is logically impossible (DEX balance cannot be negative).
     */
    function updateExposure(
        address token,
        uint256 amount,
        bool isIncrease
    ) external override onlyOwner {
        if (amount == 0) revert InvalidExposureUpdate();
        if (amount > MAX_SINGLE_UPDATE) revert InvalidExposureUpdate();

        if (isIncrease) {
            _exposures[token] += amount;
        } else {
            unchecked {
                if (_exposures[token] < amount) revert InvalidExposureUpdate();
                _exposures[token] -= amount;
            }
        }

        emit ExposureUpdated(token, _exposures[token], isIncrease);
    }
}
