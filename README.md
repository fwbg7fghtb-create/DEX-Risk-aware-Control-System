# Risk-Aware DEX Protocol

A decentralized exchange protocol with **pre-trade risk assessment** and **modular risk management system**. Built for institutional-grade DeFi trading with enterprise-level security and gas optimization.

## 🚀 Key Features

- **Pre-Trade Risk Assessment**: Mandatory risk evaluation before every swap
- **Dynamic Fee Adjustment**: Fees automatically adjust based on market impact  
- **Modular Architecture**: Risk/Exposure/Fee modules can be independently upgraded
- **CEI Pattern Compliance**: Strict adherence to Checks-Effects-Interactions pattern
- **Gas Optimized**: Immutable variables, unchecked math, custom errors
- **High Test Coverage**: 97.44% statement coverage, 95.24% function coverage

## 📋 Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   RiskAwareDEX  │───▶│  RiskController  │───▶│ ExposureManager │
│   (Core Swap)   │    │ (Risk Assessment)│    │ (Position Track)│
└─────────────────┘    └──────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   RiskLibrary   │    │    RiskMath      │    │   Interfaces    │
│ (Math Utilities)│    │ (Impact Calc)    │    │   (Contracts)   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 🛡️ Security Features

### Pre-Trade Risk Controls
- **Liquidity Validation**: Ensures sufficient balance before execution
- **Amount Limits**: Configurable maximum single operation limits
- **Emergency Circuit Breaker**: Can halt all trading during market stress
- **Impact Assessment**: Dynamic fee calculation based on trade impact

### Security Best Practices
- **Reentrancy Protection**: OpenZeppelin ReentrancyGuard
- **Safe Token Transfers**: SafeERC20 for all token operations
- **Access Control**: Ownable pattern with limited privileges
- **Input Validation**: Comprehensive parameter checking

## 📊 Performance Metrics

| Metric | Value |
|--------|-------|
| **Test Coverage** | 97.44% statements |
| **Gas Overhead** | ~50,000 additional gas per swap |
| **Security Score** | No critical issues (Slither verified) |
| **Deployment Cost** | ~2.5M gas total |

## 🔧 Quick Start

```bash
# Install dependencies
npm install

# Compile contracts
npx hardhat compile

# Run tests
npx hardhat test

# Generate coverage report
npx hardhat coverage
```

## 💡 Usage Example

```solidity
// Execute swap with risk assessment
dex.swap(
    tokenA,           // Input token
    tokenB,           // Output token  
    1000 * 1e18,      // Amount in
    950 * 1e18        // Minimum amount out
);
```

## 🔒 Security Audits

- ✅ **Slither Static Analysis**: No critical issues
- ✅ **Manual Code Review**: Comprehensive security review
- ✅ **Test Coverage**: 97.44% statement coverage

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details.

---

**⚠️ Disclaimer**: This protocol is experimental software. Use at your own risk.