const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("DEX Ultimate Coverage", function () {
    let dex, riskController, exposureManager, tokenA, tokenB, owner, user;

    beforeEach(async function () {
        [owner, user] = await ethers.getSigners();
        const MockERC20 = await ethers.getContractFactory("MockERC20");
        tokenA = await MockERC20.deploy("Token A", "TKNA");
        tokenB = await MockERC20.deploy("Token B", "TKNB");

        const ExposureManager = await ethers.getContractFactory("ExposureManager");
        exposureManager = await ExposureManager.deploy(owner.address);
        const RiskController = await ethers.getContractFactory("RiskController");
        riskController = await RiskController.deploy(await exposureManager.getAddress(), owner.address);
        const RiskAwareDEX = await ethers.getContractFactory("RiskAwareDEX");
        dex = await RiskAwareDEX.deploy(await riskController.getAddress(), await exposureManager.getAddress());

        // 初始注入流动性
        const liq = ethers.parseEther("1000");
        await tokenB.mint(await dex.getAddress(), liq);
        await exposureManager.updateExposure(await tokenB.getAddress(), liq, true);
        await exposureManager.transferOwnership(await dex.getAddress());
        await tokenA.mint(user.address, ethers.parseEther("100"));
    });

    it("1. Should revert on Zero Amount (Covers Line 51)", async function () {
        try {
            await dex.connect(user).swap(await tokenA.getAddress(), await tokenB.getAddress(), 0, 0);
            expect.fail("Should have reverted");
        } catch (error) {
            expect(error.message).to.include("ZeroAmount");
        }
    });

    it("2. Full Success Path (Covers RiskLibrary & ExposureManager)", async function () {
        const amount = ethers.parseEther("10");
        await tokenA.connect(user).approve(await dex.getAddress(), amount);
        await dex.connect(user).swap(await tokenA.getAddress(), await tokenB.getAddress(), amount, 0);

        // 验证敞口已更新
        expect(await exposureManager.getExposure(await tokenA.getAddress())).to.equal(amount);
    });

    it("3. Impact Calculation with Existing Exposure (Covers RiskMath Line 16)", async function () {
        const amount = ethers.parseEther("10");
        await tokenA.connect(user).approve(await dex.getAddress(), amount);

        // 第一次交易，敞口从 0 变 10 (走 Line 15)
        await dex.connect(user).swap(await tokenA.getAddress(), await tokenB.getAddress(), amount, 0);

        // 第二次交易，敞口不为 0 (走 Line 16)
        await tokenA.connect(user).approve(await dex.getAddress(), amount);
        await dex.connect(user).swap(await tokenA.getAddress(), await tokenB.getAddress(), amount, 0);
    });
});