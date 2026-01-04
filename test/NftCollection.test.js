const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("NftCollection", function () {
  let NftCollection;
  let nft;
  let admin, user1, user2, operator;

  const NAME = "Test NFT";
  const SYMBOL = "TNFT";
  const MAX_SUPPLY = 3;
  const BASE_URI = "https://example.com/metadata/";

  beforeEach(async function () {
    [admin, user1, user2, operator] = await ethers.getSigners();

    NftCollection = await ethers.getContractFactory("NftCollection");
    nft = await NftCollection.deploy(NAME, SYMBOL, MAX_SUPPLY, BASE_URI);
    await nft.waitForDeployment();
  });

  /*//////////////////////////////////////////////////////////////
                        DEPLOYMENT TESTS
  //////////////////////////////////////////////////////////////*/
  it("should set initial configuration correctly", async function () {
    expect(await nft.name()).to.equal(NAME);
    expect(await nft.symbol()).to.equal(SYMBOL);
    expect(await nft.maxSupply()).to.equal(MAX_SUPPLY);
    expect(await nft.totalSupply()).to.equal(0);
    expect(await nft.admin()).to.equal(admin.address);
  });

  /*//////////////////////////////////////////////////////////////
                        MINTING TESTS
  //////////////////////////////////////////////////////////////*/
  it("should allow admin to mint a token", async function () {
    await expect(nft.safeMint(user1.address, 1))
      .to.emit(nft, "Transfer")
      .withArgs(ethers.ZeroAddress, user1.address, 1);

    expect(await nft.ownerOf(1)).to.equal(user1.address);
    expect(await nft.balanceOf(user1.address)).to.equal(1);
    expect(await nft.totalSupply()).to.equal(1);
  });

  it("should NOT allow non-admin to mint", async function () {
    await expect(
      nft.connect(user1).safeMint(user1.address, 1)
    ).to.be.revertedWith("Not admin");
  });

  it("should NOT allow minting the same token twice", async function () {
    await nft.safeMint(user1.address, 1);
    await expect(
      nft.safeMint(user2.address, 1)
    ).to.be.revertedWith("Token already minted");
  });

  it("should enforce max supply", async function () {
    await nft.safeMint(user1.address, 1);
    await nft.safeMint(user1.address, 2);
    await nft.safeMint(user1.address, 3);

    await expect(
      nft.safeMint(user1.address, 4)
    ).to.be.revertedWith("Max supply reached");
  });

  it("should pause and unpause minting", async function () {
    await nft.pauseMinting();

    await expect(
      nft.safeMint(user1.address, 1)
    ).to.be.revertedWith("Mint paused");

    await nft.unpauseMinting();
    await nft.safeMint(user1.address, 1);
    expect(await nft.totalSupply()).to.equal(1);
  });

  /*//////////////////////////////////////////////////////////////
                        TRANSFER TESTS
  //////////////////////////////////////////////////////////////*/
  it("should transfer token between users", async function () {
    await nft.safeMint(user1.address, 1);

    await expect(
      nft.connect(user1).transferFrom(user1.address, user2.address, 1)
    )
      .to.emit(nft, "Transfer")
      .withArgs(user1.address, user2.address, 1);

    expect(await nft.ownerOf(1)).to.equal(user2.address);
    expect(await nft.balanceOf(user1.address)).to.equal(0);
    expect(await nft.balanceOf(user2.address)).to.equal(1);
  });

  it("should NOT allow unauthorized transfer", async function () {
    await nft.safeMint(user1.address, 1);

    await expect(
      nft.connect(user2).transferFrom(user1.address, user2.address, 1)
    ).to.be.revertedWith("Not authorized");
  });

  /*//////////////////////////////////////////////////////////////
                        APPROVAL TESTS
  //////////////////////////////////////////////////////////////*/
  it("should allow approved address to transfer token", async function () {
    await nft.safeMint(user1.address, 1);

    await nft.connect(user1).approve(user2.address, 1);
    await nft.connect(user2).transferFrom(user1.address, operator.address, 1);

    expect(await nft.ownerOf(1)).to.equal(operator.address);
  });

  it("should allow operator to transfer any token", async function () {
    await nft.safeMint(user1.address, 1);
    await nft.safeMint(user1.address, 2);

    await nft.connect(user1).setApprovalForAll(operator.address, true);

    await nft.connect(operator).transferFrom(user1.address, user2.address, 1);
    await nft.connect(operator).transferFrom(user1.address, user2.address, 2);

    expect(await nft.balanceOf(user2.address)).to.equal(2);
  });

  it("should revoke approval after transfer", async function () {
    await nft.safeMint(user1.address, 1);

    await nft.connect(user1).approve(user2.address, 1);
    await nft.connect(user2).transferFrom(user1.address, user2.address, 1);

    expect(await nft.getApproved(1)).to.equal(ethers.ZeroAddress);
  });

  /*//////////////////////////////////////////////////////////////
                        METADATA TESTS
  //////////////////////////////////////////////////////////////*/
  it("should return correct tokenURI", async function () {
    await nft.safeMint(user1.address, 1);
    expect(await nft.tokenURI(1)).to.equal(BASE_URI + "1");
  });

  /*//////////////////////////////////////////////////////////////
                        GAS SANITY TEST
  //////////////////////////////////////////////////////////////*/
  it("mint and transfer should stay within reasonable gas", async function () {
    const txMint = await nft.safeMint(user1.address, 1);
    const mintReceipt = await txMint.wait();

    const txTransfer = await nft
      .connect(user1)
      .transferFrom(user1.address, user2.address, 1);
    const transferReceipt = await txTransfer.wait();

    expect(mintReceipt.gasUsed).to.be.lessThan(200000);
    expect(transferReceipt.gasUsed).to.be.lessThan(150000);
  });
});
