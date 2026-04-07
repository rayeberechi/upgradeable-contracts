# Upgradeable Staking Pool (EIP-2535 Diamond Standard)

This project implements a fully functional, mathematically sound DeFi Staking Pool mapped to an **Upgradeable Diamond Proxy Architecture (EIP-2535)**.

By utilizing the Diamond Standard, this protocol breaks free from the standard 24.576 KB contract size limit, allowing for modular business logic, infinite scalability, and granular logic upgrades without ever migrating user funds or breaking contract storage.

## Architecture Overview

Rather than deploying a traditional monolithic staking factory, the entire Staking Pool *is* the Diamond. The contract logic is divided into modular "Facets" that share a centralized storage structure.

### 1. Data Layer: The AppStorage Pattern

Found in `contracts/libraries/LibAppStorage.sol`, the AppStorage pattern centralizes the protocol's state variables. All user staking balances, reward rates, lock periods, and pool parameters are stored in a single `AppStorage` struct assigned to slot `0`. This ensures that no matter how many Facets are added, they will never overwrite each other's storage variables.

### 2. Logic Layer: The Facets

The logic is cleanly separated by functionality:

* **`StakingFacet.sol`**: Contains all public/user-facing functions. Users interact with this to `stake()`, `withdraw()`, and `claimRewards()`.
* **`AdminFacet.sol`**: Contains all owner-restricted functions, leveraging `LibDiamond.enforceIsContractOwner()`. Allows the admin to update reward rates, lock times, and early withdrawal penalties dynamically.
* **`DiamondCutFacet.sol` & `DiamondLoupeFacet.sol`**: The core EIP-2535 mechanisms. The "Cut" handles the addition, replacement, or removal of logic. The "Loupe" allows block explorers to peek inside the proxy to see which functions are mapped to which implementation addresses.

### 3. State Initialization

Found in `contracts/upgradeInitializers/StakingInit.sol`. Because Proxies cannot use standard constructors for data state, `StakingInit` is executed exactly once during the initial Diamond Cut. It wires up the `stakingToken`, `rewardToken`, and baseline configuration values (APY/Penalties).

## Key Features

* **Modular Upgrades**: Find a bug in the reward calculation? Simply deploy a new `StakingFacet` and run a `DiamondCut` to swap out the `claimRewards()` selector. The user's staked balances never move.
* **Penalty & Locking Dynamics**: Incorporates a lock period that applies a percentage penalty (in basis points) if a user emergency-withdraws their stake early.
* **Gas Optimized**: Custom revert errors and strict storage layouts heavily optimize the gas footprint compared to standard OpenZeppelin proxies.

## Setup and Testing

This repository uses **Foundry** for compilation and testing. 

### Installation

Ensure you have [Foundry](https://book.getfoundry.sh/) installed.

```bash
git clone <your-repo-link>
cd Diamond-Contract-Blockheader-BuidL
forge install
```
