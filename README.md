# NFT Collection – ERC-721 Smart Contract

## Overview

This project implements an **ERC-721–compatible Non-Fungible Token (NFT) smart contract** with a comprehensive automated test suite and a fully Dockerized environment.

The goal of this project is to demonstrate correct ERC-721 behavior, strong access control, predictable error handling, and reliable, reproducible testing in an isolated container environment.

The repository contains:
- A Solidity smart contract implementing core ERC-721 functionality
- Automated tests covering normal and edge cases
- A Docker setup that builds and runs the test suite **without requiring internet access at runtime**

---

## Features

### Smart Contract
- ERC-721 compliant NFT implementation
- Unique token ownership and tracking
- Owner-only minting
- Configurable maximum supply
- Pausable minting (admin-controlled)
- Token burning support
- Metadata support via `tokenURI`
- Clear revert messages for invalid operations
- Correct event emission (`Transfer`, `Approval`, `ApprovalForAll`)

### Security & Reliability
- Strict access control using `Ownable`
- Input validation for all state-changing operations
- Supply invariants enforced at mint and burn
- Atomic state updates
- No external calls during runtime execution

### Testing
- Automated test suite using Hardhat + Mocha/Chai
- Tests cover:
  - Deployment and configuration
  - Minting and max supply enforcement
  - Transfers, approvals, and operator approvals
  - Pausing and unpausing minting
  - Token metadata (`tokenURI`)
  - Burning tokens
  - Failure scenarios and revert behavior
  - Basic gas usage sanity check

### Dockerization
- Fully containerized build and test environment
- No manual setup required
- Reproducible builds on a clean system
- Tests can run **offline** (`--network=none`)

---

## Project Structure

```
nft-collection/
├── contracts/
│   └── NftCollection.sol
├── test/
│   └── NftCollection.test.js
├── Dockerfile
├── .dockerignore
├── hardhat.config.js
├── package.json
├── package-lock.json
└── README.md
```

> Note: `node_modules/` and local cache directories are intentionally excluded and are installed inside the Docker container.

---

## Requirements

- Docker Desktop (Linux containers enabled)
- No local blockchain, RPC, or external services required

Node.js is **not required** on the host machine to run tests, as everything is handled inside Docker.

---

## Running the Tests

### 1. Build the Docker Image

```bash
docker build -t nft-contract .
```

### 2. Run the Test Suite

```bash
docker run --rm nft-contract
```

This command:
- Compiles the smart contracts
- Runs the full automated test suite
- Exits with status code `0` on success

---

## Offline Verification (Important)

To verify that the project runs **without any network access**:

```bash
docker run --network=none --rm nft-contract
```

If all tests pass, the project is fully compliant with the offline execution requirement.

---

## Contract Configuration

The `NftCollection` contract is initialized with:
- `name` – token collection name
- `symbol` – token symbol
- `maxSupply` – maximum number of NFTs that can ever be minted
- `baseURI` – base URL used for token metadata

Example metadata URL format:
```
{baseURI}{tokenId}
```

---

## Design Decisions

- **OpenZeppelin Contracts** are used to ensure correctness and security of ERC-721 behavior
- Minting is restricted to a single admin/owner for simplicity and clarity
- A base URI approach is used for metadata to minimize storage costs
- Docker build-time compilation ensures runtime execution is fully offline

---

## Known Warnings

You may see a warning similar to:

```
WARNING: You are currently using Node.js v18.x, which is not supported by Hardhat
```

This is a non-fatal warning. The project compiles and all tests pass successfully, including offline execution.

---

## How Evaluators Can Verify

```bash
docker build -t nft-contract .
docker run nft-contract

# Optional strict offline check
docker run --network=none nft-contract
```

---

## License

MIT License

---

## Summary

This project delivers a clean, reliable, and fully tested ERC-721 NFT smart contract with strong invariants, comprehensive tests, and a reproducible Docker-based workflow suitable for automated evaluation.
