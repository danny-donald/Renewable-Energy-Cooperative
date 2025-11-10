# Renewable Energy Cooperative Smart Contract

A Clarity smart contract enabling decentralized renewable energy cooperatives on the Stacks blockchain.

## What It Does

This contract allows communities to create energy cooperatives where members can produce renewable energy, trade it peer-to-peer, and participate in democratic governance—all managed transparently on-chain.

## Core Features

### 🏘️ Membership System
- Join with your energy source type (solar, wind, hydro, etc.)
- Track individual production and consumption
- Earn reputation scores for contributions
- Maintain internal balance for energy credits

### ⚡ Energy Management
- **Production Tracking**: Log energy generated and earn automatic rewards
- **Consumption Tracking**: Record usage with automatic payment deduction
- **P2P Trading**: Trade energy credits directly with other members
- **Dynamic Pricing**: Admin-controlled pricing per kWh

### 🗳️ Democratic Governance
- Create proposals for cooperative decisions
- One-member-one-vote system
- Time-bound voting periods (~24 hours)
- Transparent vote tallying

## Quick Start

### Join the Cooperative
```clarity
(contract-call? .energy-coop join-cooperative "Solar Panels")
```

### Record 50 kWh Production
```clarity
(contract-call? .energy-coop record-energy-production u50)
;; Returns: (ok u5) - earned 5 micro-STX reward
```

### Trade Energy
```clarity
(contract-call? .energy-coop trade-energy 'ST1BUYER... u25)
;; Transfers 25 kWh credits to buyer
```

### Create & Vote on Proposal
```clarity
;; Create proposal
(contract-call? .energy-coop create-proposal 
  "Update Energy Price" 
  "Increase to 15 micro-STX/kWh"
  "pricing")

;; Vote (true = yes, false = no)
(contract-call? .energy-coop vote-proposal u1 true)
```

## Key Functions

| Function | Purpose | Returns |
|----------|---------|---------|
| `join-cooperative` | Register as member | `(ok true)` |
| `record-energy-production` | Log production & earn rewards | `(ok reward)` |
| `record-energy-consumption` | Log usage & pay from balance | `(ok true)` |
| `trade-energy` | Transfer credits to another member | `(ok true)` |
| `create-proposal` | Submit governance proposal | `(ok proposal-id)` |
| `vote-proposal` | Cast vote on proposal | `(ok true)` |
| `get-member-info` | View member details | Member data |
| `get-cooperative-stats` | View coop statistics | Stats object |

## Error Codes

- `u100` - Owner-only action
- `u101` - Not a member
- `u102` - Already a member
- `u103` - Insufficient balance
- `u104` - Invalid amount (must be > 0)
- `u105` - Proposal not found
- `u106` - Already voted
- `u107` - Proposal expired
- `u109` - Invalid input data

## How It Works

1. **Join**: Members register with their energy source type
2. **Produce**: Log energy production → earn credits automatically
3. **Consume**: Log consumption → pay from balance
4. **Trade**: Transfer credits peer-to-peer at current price
5. **Govern**: Propose changes → members vote → decisions executed

## Economics

- **Default Price**: 10 micro-STX per kWh
- **Rewards**: Automatic based on production amount
- **Balance System**: Internal credits for seamless trading
- **No External Tokens**: All accounting on-chain

## Security

✅ Input validation on all functions  
✅ Member-only restricted operations  
✅ Balance verification before trades  
✅ Duplicate vote prevention  
✅ Owner-only admin functions  
✅ Self-trading blocked  

## Use Cases

- **Community Solar**: Track individual panel contributions fairly
- **Microgrids**: Manage local energy distribution transparently
- **Green Credits**: Issue verifiable renewable energy certificates
- **Energy Democracy**: Give communities control over their power

## Technical Details

- **Language**: Clarity (Stacks blockchain)
- **Contract Size**: ~250 lines
- **Proposal Duration**: 144 blocks (~24 hours)
- **Max String Lengths**: Title (100), Description (500), Source (50)

## Deployment

```bash
# Test locally
clarinet test

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Example Workflow

```clarity
;; 1. Alice joins with solar panels
(contract-call? .energy-coop join-cooperative "Solar")

;; 2. Alice produces 100 kWh
(contract-call? .energy-coop record-energy-production u100)
;; Balance: 10 micro-STX

;; 3. Bob needs energy - Alice trades 50 kWh
(contract-call? .energy-coop trade-energy 'ST1BOB... u50)
;; Alice: -50, Bob: +50

;; 4. Alice proposes price increase
(contract-call? .energy-coop create-proposal 
  "Price Adjustment" 
  "Market rate increased" 
  "pricing")

;; 5. Members vote
(contract-call? .energy-coop vote-proposal u1 true)
```

## Future Roadmap

- IoT integration for automated meter reading
- Multi-energy-type support (solar/wind/hydro)
- Cross-cooperative trading networks
- NFT certificates for renewable energy
- Advanced analytics dashboard
