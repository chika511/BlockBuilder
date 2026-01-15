# BlockBuilder 

A no-code smart contract builder for the Stacks blockchain that empowers developers and non-developers alike to create, customize, and deploy Clarity smart contracts without writing a single line of code.

## Overview

BlockBuilder simplifies blockchain development by providing pre-built templates for common smart contract patterns. Users can select a template, customize parameters through an intuitive interface, and deploy production-ready contracts to the Stacks blockchain.

## Features

- **Template Library**: Pre-built templates for tokens, NFTs, DAOs, DeFi protocols, and games
- **No-Code Interface**: Visual configuration without Clarity knowledge required
- **Deployment Tracking**: Monitor all your created and deployed contracts
- **Template Management**: Admin controls for adding and managing templates
- **User Dashboard**: View all contracts associated with your wallet

## Smart Contract Architecture

### Core Data Structures

**Contracts Map**: Stores all user-created contracts with metadata
- Contract ID, creator, name, template reference, deployment status, creation timestamp, configuration

**Templates Map**: Maintains available contract templates
- Template ID, creator, name, description, category, active status, usage count

**User Contracts Map**: Links users to their created contracts

### Main Functions

#### For Users
- `create-contract`: Generate a new contract from a template
- `mark-deployed`: Update contract status after deployment
- `get-user-contracts`: Retrieve all contracts for a user
- `get-contract`: Fetch details of a specific contract

#### For Admins
- `create-template`: Add new contract templates
- `toggle-template`: Enable/disable templates
- `initialize-templates`: Bootstrap with default templates

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet (Hiro Wallet or Leather)
- Node.js 16+ (for frontend integration)

### Installation

```bash
# Clone the repository
git clone https://github.com/chika511/BlockBuilder.git
cd blockbuilder

# Initialize Clarinet project
clarinet integrate

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy contract locally
(contract-call? .blockbuilder initialize-templates)

# Create a contract from template
(contract-call? .blockbuilder create-contract "MyToken" u1 "{\"supply\":\"1000000\",\"decimals\":\"6\"}")
```

## Usage Examples

### Creating a Token Contract

```clarity
;; User creates a fungible token
(contract-call? .blockbuilder create-contract 
    "MyAwesomeToken" 
    u1 
    "{\"name\":\"MyToken\",\"symbol\":\"MTK\",\"supply\":\"1000000\"}"
)
;; Returns: (ok u1) - Contract ID
```

### Fetching User Contracts

```clarity
;; Get all contracts for current user
(contract-call? .blockbuilder get-user-contracts tx-sender)
;; Returns: (list u1 u2 u3) - List of contract IDs
```

### Admin: Adding New Template

```clarity
;; Owner creates new template
(contract-call? .blockbuilder create-template 
    "Liquidity Pool" 
    "Automated market maker for token swaps" 
    "defi"
)
```

## Template Categories

- **token**: Fungible tokens (SIP-010)
- **nft**: Non-fungible tokens (SIP-009)
- **dao**: Governance and voting systems
- **defi**: DeFi protocols (staking, lending, DEX)
- **game**: Gaming and collectibles

### Mainnet Deployment

```bash
# Generate mainnet deployment plan
clarinet deployment generate --mainnet

# Review and apply
clarinet deployment apply -p deployments/mainnet.yaml
```

## Project Structure

```
blockbuilder/
├── contracts/
│   └── blockbuilder.clar         # Main smart contract
├── tests/
│   └── blockbuilder_test.ts      # Unit tests
├── settings/
│   └── Devnet.toml               # Local development config
├── deployments/
│   ├── testnet.yaml              # Testnet deployment
│   └── mainnet.yaml              # Mainnet deployment
└── README.md
```

## Roadmap

- [ ] Add template versioning
- [ ] Implement template marketplace
- [ ] Support for custom template creation by users
- [ ] Integration with Stacks development tools
- [ ] Multi-signature contract deployment
- [ ] Contract upgrade mechanisms
- [ ] Analytics dashboard for template usage