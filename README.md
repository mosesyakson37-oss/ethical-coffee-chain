
A blockchain-based transparency system for tracking coffee beans from farm to consumer, rewarding fair-trade compliance with tokens.

## Overview

This smart contract provides a comprehensive solution for documenting and verifying ethical coffee sourcing. The system tracks coffee batches through every stage of the supply chain—from harvest at origin farms through processing, shipping, roasting, and final retail distribution. Participants who maintain fair-trade standards earn reward tokens that can be redeemed or traded.

## Core Features

### Supply Chain Tracking
- Register farms with location and certification details
- Create coffee batches with origin information
- Track batch movement through supply chain stages
- Record processing, shipping, and roasting activities
- Verify authenticity and provenance

### Fair-Trade Compliance
- Monitor compliance with fair-trade standards
- Issue reward tokens for verified ethical practices
- Track farmer payments and premiums
- Audit trail for all transactions

### Participant Management
- Register farmers, processors, shippers, roasters, and retailers
- Role-based access control
- Reputation scoring based on compliance
- Transparent participant history

## Contract Functions

### Registration
- `register-farm`: Add farm with location and certifications
- `register-participant`: Enroll supply chain participants
- `register-processor`: Add processing facilities

### Batch Management
- `create-batch`: Initiate new coffee batch tracking
- `transfer-batch`: Move batch between supply chain stages
- `update-batch-status`: Record stage completions
- `add-batch-certification`: Attach compliance documentation

### Compliance & Rewards
- `verify-fair-trade`: Validate ethical sourcing practices
- `distribute-rewards`: Issue tokens for compliance
- `record-payment`: Document farmer compensation
- `calculate-premium`: Determine fair-trade bonus amounts

### Queries
- `get-batch-details`: Retrieve complete batch history
- `get-farm-info`: Access farm registration data
- `get-participant-reputation`: Check compliance score
- `get-total-rewards`: View earned tokens

## Data Structures

### Farm Registry
- Farm ID and ownership
- Geographic coordinates
- Organic/Rainforest Alliance certifications
- Production capacity
- Verification status

### Coffee Batch
- Unique batch identifier
- Origin farm reference
- Bean variety and quantity
- Current supply chain stage
- Processing history
- Quality metrics
- Certification documents

### Participant Record
- Participant ID and role
- Registration timestamp
- Compliance history
- Reward balance
- Reputation score

## Reward System

Participants earn tokens by:
- Maintaining valid certifications (5 tokens per verification)
- Completing fair-trade transactions (10 tokens per batch)
- Exceeding minimum farmer payment thresholds (bonus tokens)
- Consistent compliance over time (reputation multiplier)

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Setup
```bash
clarinet check
clarinet test
```

### Deployment
Configure network settings in `Clarinet.toml` and deploy using Clarinet deployment plans.

## Testing

Run comprehensive tests:
```bash
clarinet test
```

## License

MIT License - Open source for promoting ethical supply chains globally.
