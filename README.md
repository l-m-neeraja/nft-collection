# NFT Collection – ERC-721 Smart Contract

## Overview

This project implements an **ERC-721–compatible Non-Fungible Token (NFT) smart contract** with a fixed maximum supply, admin-controlled minting, metadata support, and a comprehensive automated test suite.

The entire project is **fully Dockerized**, allowing all tests to run in a clean, reproducible environment using a single command.

---

## Features

- ERC-721–compatible ownership, transfer, and approval logic
- Unique token IDs with strict ownership guarantees
- Admin-only minting with pause/unpause control
- Enforced maximum supply
- Metadata support via base token URI
- Clear revert reasons for invalid operations
- Comprehensive automated test coverage
- Docker-based reproducible test execution

---

## Contract Details

- **Contract Name:** NftCollection
- **Solidity Version:** ^0.8.20
- **Access Control:** Single admin account (contract deployer)
- **Minting:** Admin-only and pausable
- **Supply Limit:** Enforced at mint time
- **Metadata Strategy:** Base URI + tokenId

---

## Project Structure

```
.
├── contracts/
│   └── NftCollection.sol
├── test/
│   └── NftCollection.test.js
├── Dockerfile
├── hardhat.config.js
├── package.json
├── .dockerignore
└── README.md
```

---

## Requirements

- Docker (recommended for evaluation)
- OR Node.js 18+ and npm (for local development)

---

## Running with Docker (Recommended)

### Build the Docker Image

```bash
docker build -t nft-contract .
```

### Run the Test Suite

```bash
docker run nft-contract
```

The container automatically:
1. Installs all dependencies
2. Compiles the smart contracts
3. Runs the complete automated test suite

No manual steps or external services are required.

---

## Running Locally (Optional)

```bash
npm install
npx hardhat compile
npx hardhat test
```

---

## Testing Coverage

The automated test suite validates:

- Contract deployment and initial configuration
- Admin-only minting enforcement
- Maximum supply enforcement
- Token transfers and ownership updates
- Approval and operator approval mechanics
- Event emissions (Transfer, Approval, ApprovalForAll)
- Failure scenarios and edge cases
- Balance and supply consistency
- Basic gas usage sanity checks

---

## Security Considerations

- All privileged operations are restricted to the admin account
- Zero-address operations are rejected
- Token existence is validated before access
- State updates are atomic and revert on failure
- No external calls or value transfers (reentrancy-safe)

---

## Notes

- This project focuses on core ERC-721 functionality.
- Optional extensions such as enumerability or royalties are intentionally omitted.
- The Docker container is fully self-contained and does not require network access.

---

## License

MIT
