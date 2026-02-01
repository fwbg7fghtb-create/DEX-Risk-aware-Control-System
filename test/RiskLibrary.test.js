const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("RiskLibrary Coverage", function () {
    let testContract;

    beforeEach(async function () {
        // 创建一个测试合约来调用 library 函数
        const TestRiskLibrary = await ethers.getContractFactory("TestRiskLibrary");
        testContract = await TestRiskLibrary.deploy();
    });

    describe("calculateBps", function () {
        it("Should calculate basis points correctly", async function () {
            expect(await testContract.testCalculateBps(1000, 50)).to.equal(5n); // 0.5%
            expect(await testContract.testCalculateBps(10000, 100)).to.equal(100n); // 1%
            expect(await testContract.testCalculateBps(0, 50)).to.equal(0n);
        });
    });

    describe("scaleAmount", function () {
        it("Should scale amount correctly", async function () {
            expect(await testContract.testScaleAmount(1000, 2, 1)).to.equal(2000n);
            expect(await testContract.testScaleAmount(100, 3, 2)).to.equal(150n);
        });

        it("Should revert on zero denominator", async function () {
            try {
                await testContract.testScaleAmount(1000, 2, 0);
                expect.fail("Should have reverted");
            } catch (error) {
                expect(error.message).to.include("MathOverflow");
            }
        });
    });
});