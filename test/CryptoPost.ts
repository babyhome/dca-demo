import { HardhatEthersSigner } from "@nomicfoundation/hardhat-ethers/signers";
import hre, { ethers, fhevm } from "hardhat";
import { CryptoPost, CryptoPost__factory } from "../types";
import { expect } from "chai";
import { FhevmType } from "@fhevm/hardhat-plugin";
import { blob } from "stream/consumers";

type Signers = {
  deployer: HardhatEthersSigner;
  alice: HardhatEthersSigner;
  bob: HardhatEthersSigner;
}

async function deployFixture() {
  const factory = (await ethers.getContractFactory("CryptoPost")) as CryptoPost__factory;
  const contract = (await factory.deploy()) as CryptoPost;
  const contractAddress = await contract.getAddress();

  return { contract, contractAddress };
}

describe("CryptoPost", () => {
  let signers: Signers;
  let contract: CryptoPost;
  let contractAddress: string;

  before(async () => {
    const ethSigners: HardhatEthersSigner[] = await ethers.getSigners();
    signers = { deployer: ethSigners[0], alice: ethSigners[1], bob: ethSigners[2] };
  });

  beforeEach(async () => {
    const deployment = await deployFixture();
    contract = deployment.contract;
    contractAddress = deployment.contractAddress;
  });

  it("should send and receive message", async () => {
    const subject = "Hello";
    const content = ethers.toUtf8Bytes("Test message");
    const priority = 1; // Normal
    console.log("deployer:", signers.deployer.address);
    console.log("alice:", signers.alice.address);
    console.log("bob:", signers.bob.address);

    const tx = await contract.connect(signers.alice).sendMessage(
      signers.bob.address,
      subject,
      content,
      priority
    );
    const receipt = await tx.wait();
    // console.log(JSON.stringify(receipt));
    // const messageId = receipt.events[0].args.messageId;

    // Check inbox
    const inbox = await contract.getInbox(signers.bob.address, 0, 10);
    const messageId = inbox.length;
    console.log("inbox:", inbox.length);
    expect(inbox.length).to.equal(1);

    const msgBefore = await contract.messages(messageId);
    console.log(msgBefore.status);
    

    // // Read message
    const readTx = await contract.connect(signers.bob).readMessage(messageId);
    await readTx.wait();

    const data = await contract.messages(messageId);
    console.log(data.status);
    expect(data.status).to.equal(3);
  });


});


