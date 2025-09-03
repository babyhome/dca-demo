import { HardhatEthersSigner } from "@nomicfoundation/hardhat-ethers/signers";
import hre, { ethers, fhevm } from "hardhat";
import { expect } from "chai";
import { SecureMessenger, SecureMessenger__factory } from "../types";

type Signers = {
  deployer: HardhatEthersSigner;
  alice: HardhatEthersSigner;
  bob: HardhatEthersSigner;
}

async function deployFixture() {
  const factory = (await ethers.getContractFactory("SecureMessenger")) as SecureMessenger__factory;
  const contract = (await factory.deploy()) as SecureMessenger;
  const contractAddress = await contract.getAddress();

  return { contract, contractAddress };
}

describe("SecureMessenger", () => {
  let signers: Signers;
  let contract: SecureMessenger;
  let contractAddress: string;

  before(async() => {
    const ethSigners: HardhatEthersSigner[] = await ethers.getSigners();
    signers = { deployer: ethSigners[0], alice: ethSigners[1], bob: ethSigners[2] };
  });

  beforeEach(async () => {
    const deployment = await deployFixture();
    contract = deployment.contract;
    contractAddress = deployment.contractAddress;
  });

  it("should register public key", async () => {
    const pubKey = "0x6A3136E8B3cD67AE040F200074982f578E64Fb9a";
    console.log("public key:", signers.alice.address);
    await contract.connect(signers.alice).registerPublicKey(signers.alice.address);
    expect(await contract.publicKeys(signers.alice.address)).to.equal(pubKey);
  });


});


