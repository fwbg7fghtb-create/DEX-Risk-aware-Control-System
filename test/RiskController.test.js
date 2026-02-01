const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("RiskController Final Coverage", function () {
    let riskController, exposureManager, tokenA, owner, user;

    beforeEach(async function () {
        [owner, user] = await ethers.getSigners();
        const MockERC20 = await ethers.getContractFactory("MockERC20");
        tokenA = await MockERC20.deploy("T", "T");
        const ExposureManager = await ethers.getContractFactory("ExposureManager");
        exposureManager = await ExposureManager.deploy(owner.address);
        const RiskController = await ethers.getContractFactory("RiskController");
        riskController = await RiskController.deploy(await exposureManager.getAddress(), owner.address);
    });

    it("High Impact Fee (RiskMath Line 16 & RiskController Line 53)", async function () {
        const tokenAddr = await tokenA.getAddress();
        // 敞口为 0 时，impact 为 100%，触发惩罚费率
        const [, , feeBps] = await riskController.evaluateTrade(user.address, tokenAddr, tokenAddr, 100);
        expect(feeBps).to.equal(130n);
    });

    it("Fee Limits (Line 57)", async function () {
        try {
            await riskController.updateBaseFee(2000);
            expect.fail("Should have reverted");
        } catch (error) {
            expect(error.message).to.include("Fee too high");
        }
    });

    it("Emergency Block", async function () {
        await riskController.setRiskState(2); // EMERGENCY
        try {
            await riskController.evaluateTrade(user.address, await tokenA.getAddress(), owner.address, 100);
            expect.fail("Should have reverted");
        } catch (error) {
            expect(error.message).to.include("EMERGENCY");
        }
    });
});