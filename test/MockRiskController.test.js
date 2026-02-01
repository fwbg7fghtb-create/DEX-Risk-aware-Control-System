const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MockRiskController Coverage", function () {
    let mockRiskController, owner, user;

    beforeEach(async function () {
        [owner, user] = await ethers.getSigners();
        const MockRiskController = await ethers.getContractFactory("MockRiskController");
        mockRiskController = await MockRiskController.deploy();
    });

    it("Should set mock values", async function () {
        await mockRiskController.setMockValues(false, 1000, 50);
        expect(await mockRiskController.mockIsAllowed()).to.equal(false);
        expect(await mockRiskController.mockMaxAllowed()).to.equal(1000n);
        expect(await mockRiskController.mockFeeBps()).to.equal(50n);
    });

    it("Should set and get risk state", async function () {
        await mockRiskController.setRiskState(1); // HIGH
        expect(await mockRiskController.getRiskState()).to.equal(1n);
    });

    it("Should evaluate trade - normal case", async function () {
        const [isAllowed, maxAllowed, feeBps] = await mockRiskController.evaluateTrade(
            user.address, ethers.ZeroAddress, ethers.ZeroAddress, 100
        );
        expect(isAllowed).to.equal(true);
        expect(maxAllowed).to.equal(ethers.MaxUint256);
        expect(feeBps).to.equal(30n);
    });

    it("Should evaluate trade - amount exceeds max", async function () {
        await mockRiskController.setMockValues(true, 50, 30);
        const [isAllowed, maxAllowed, feeBps] = await mockRiskController.evaluateTrade(
            user.address, ethers.ZeroAddress, ethers.ZeroAddress, 100
        );
        expect(isAllowed).to.equal(false);
        expect(maxAllowed).to.equal(50n);
        expect(feeBps).to.equal(30n);
    });

    it("Should revert on emergency state", async function () {
        await mockRiskController.setRiskState(2); // EMERGENCY
        try {
            await mockRiskController.evaluateTrade(user.address, ethers.ZeroAddress, ethers.ZeroAddress, 100);
            expect.fail("Should have reverted");
        } catch (error) {
            expect(error.message).to.include("Mock Emergency");
        }
    });
});