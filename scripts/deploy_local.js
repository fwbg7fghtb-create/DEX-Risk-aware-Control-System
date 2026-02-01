const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // 1. 部署 ExposureManager
  const ExposureManager = await hre.ethers.getContractFactory("ExposureManager");
  const exposureManager = await ExposureManager.deploy(deployer.address);
  await exposureManager.waitForDeployment();
  console.log("ExposureManager deployed to:", await exposureManager.getAddress());

  // 2. 部署 RiskController
  const RiskController = await hre.ethers.getContractFactory("RiskController");
  const riskController = await RiskController.deploy(await exposureManager.getAddress(), deployer.address);
  await riskController.waitForDeployment();
  console.log("RiskController deployed to:", await riskController.getAddress());

  // 3. 部署 RiskAwareDEX
  const RiskAwareDEX = await hre.ethers.getContractFactory("RiskAwareDEX");
  const dex = await RiskAwareDEX.deploy(await riskController.getAddress(), await exposureManager.getAddress());
  await dex.waitForDeployment();
  console.log("RiskAwareDEX deployed to:", await dex.getAddress());

  // 4. 权限移交：将 ExposureManager 的 Owner 设置为 DEX，这样 DEX 才能更新敞口
  await exposureManager.transferOwnership(await dex.getAddress());
  console.log("ExposureManager ownership transferred to DEX");

  console.log("Deployment completed successfully!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});