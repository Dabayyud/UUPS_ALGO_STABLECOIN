# UUPS Upgradeable Algorithmic Stablecoin

A decentralized stablecoin system built with OpenZeppelin's UUPS (Universal Upgradeable Proxy Standard) pattern, enabling seamless contract upgrades while preserving user funds and data.

## 🚀 Features

- **Upgradeable Architecture**: UUPS proxy pattern for future-proof contract upgrades
- **Collateral-Backed Stablecoin**: Mint DSC tokens using ETH as collateral
- **Chainlink Price Feeds**: Real-time accurate asset pricing
- **Liquidation System**: Automatic liquidation when collateralization falls below 150%
- **Comprehensive Testing**: Full test suite covering proxy functionality and storage persistence

## 📋 System Overview

### Core Components

1. **DecenSCImplementation.sol** - Main implementation contract containing stablecoin logic
2. **ERC1967Proxy** - Standard proxy contract for upgrades
3. **HelperConfig.sol** - Network configuration and deployment helpers
4. **DeployProxyDecenSC.s.sol** - Deployment script

### Key Mechanics

- **Collateralization Ratio**: 150% minimum (over-collateralized)
- **Supported Collateral**: WETH (expandable to other assets)
- **Price Oracle**: Chainlink aggregators for USD pricing
- **Liquidation Bonus**: 10% incentive for liquidators

## 🛠 Technology Stack

- **Solidity**: Smart contract development
- **Foundry**: Testing and deployment framework
- **OpenZeppelin**: Upgradeable contract libraries
- **Chainlink**: Decentralized price feeds

## 📦 Installation & Setup

```bash
# Clone the repository
git clone <repository-url>
cd SCProxy

# Install dependencies
forge install

# Compile contracts
forge build
```

## 🧪 Testing

```bash
# Run all tests
forge test

# Run specific test with verbose output
forge test --match-test testBasicUpgrade -vv

# Run tests with gas reporting
forge test --gas-report
```

## 🚀 Deployment

```bash
# Deploy to local anvil network
forge script script/DeployProxyDecenSC.s.sol

# Deploy to testnet (configure private key)
forge script script/DeployProxyDecenSC.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

## 📝 Contract Interactions

### Mint Stablecoins
1. Deposit collateral: `depositCollateral(tokenAddress, amount)`
2. Mint DSC: `mintDSC(amount)`
3. Or do both: `depositCollateralAndMintDSC(tokenAddress, collateralAmount, dscAmount)`

### Upgrade Contract
```solidity
// Deploy new implementation
DecenSCImplementation newImpl = new DecenSCImplementation();

// Upgrade through proxy (owner only)
DecenSCImplementation(proxyAddress).upgradeToAndCall(address(newImpl), "");
```

## ⚠️ Important Notes

- **Proxy Pattern**: Users always interact with the proxy address, never implementation directly
- **Storage Safety**: All upgrades preserve existing user data and balances
- **Owner Privileges**: Only contract owner can perform upgrades
- **Collateral Risk**: Maintain >150% collateralization to avoid liquidation

## 🔒 Security Features

- **Initialization Protection**: `initializer` modifier prevents re-initialization
- **Upgrade Authorization**: `onlyOwner` modifier on upgrade functions
- **Reentrancy Guards**: Protection on critical functions
- **Input Validation**: Comprehensive checks on all user inputs

## 📊 Test Coverage

The project includes comprehensive tests covering:
- ✅ Basic proxy functionality and initialization
- ✅ Upgrade mechanisms and authorization
- ✅ Storage persistence across upgrades
- ✅ Collateral and balance preservation
- ✅ Error handling and edge cases
- ✅ Integration with price feeds

---

## Foundry Commands

### Build
```shell
forge build
```

### Test
```shell
forge test
```

### Format
```shell
forge fmt
```

### Gas Snapshots
```shell
forge snapshot
```

### Local Node
```shell
anvil
```

**⚡ Built with UUPS for unlimited upgradeability while keeping user funds safe! ⚡**
