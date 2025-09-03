import { ethers } from "hardhat";
import { DeployFunction } from "hardhat-deploy/types";
import { HardhatRuntimeEnvironment } from "hardhat/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployer } = await hre.getNamedAccounts();
  const { deploy } = hre.deployments;

  const deployMessengers = await deploy("SimpleMessenger", {
    from: deployer,
    log: true,
  });

  console.log(`SimpleMessenger contract: `, deployMessengers.address);
};
export default func;
func.id = "deploy_onmessengers"; // id required to prevent reexecution
func.tags = ["SimpleMessenger"];



