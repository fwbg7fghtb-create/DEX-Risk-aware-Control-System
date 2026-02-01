const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ExposureManager Final Coverage", function () {
    let exposureManager, owner, other;

    beforeEach(async function () {
        [owner, other] = await ethers.getSigners();
        const ExposureManager = await ethers.getContractFactory("ExposureManager");
        exposureManager = await ExposureManager.deploy(owner.address);
    });

    it("Should revert on negative exposure update", async function () {
        const token = await other.getAddress();
        try {
            await exposureManager.updateExposure(token, 100, false);
            expect.fail("Should have reverted");
        } catch (error) {
            expect(error.message).to.include("InvalidExposureUpdate");
        }
    });
});