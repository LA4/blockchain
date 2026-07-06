import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.create();

describe("Vulnerable", function () {
  it("permet un retrait normal", async function () {
    const Vulnerable = await ethers.getContractFactory("Vulnerable");
    const vulnerable = await Vulnerable.deploy();
    const [user] = await ethers.getSigners();
    const amount = ethers.parseEther("1");

    await vulnerable.connect(user).deposit({ value: amount });
    await vulnerable.connect(user).withdraw(amount);

    const finalBalance = await vulnerable.balances(user.address);
    expect(finalBalance).to.equal(0n);
  });
});
