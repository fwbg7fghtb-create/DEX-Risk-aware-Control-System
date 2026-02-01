// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MockERC20
 * @dev 用于测试的标准 ERC20 代币，带有公开的 mint 方法。
 */
contract MockERC20 is ERC20 {
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {
        _mint(msg.sender, 1_000_000 * 1e18); // 初始给部署者铸造一些
    }

    function mint(address to, uint256 amount) public {
        _mint(to, amount);
    }
}
