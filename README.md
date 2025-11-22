# KompostDAO
## Kompost Token (KOMP)

A Clarity-based smart contract for the Stacks blockchain that enables community composting participation through tokenized rewards. Facility managers (validators) mint KOMP tokens to incentivize and track composting contributions, while users can burn tokens to redeem compost or other ecosystem benefits.

## Overview

Kompost Token is a fungible token (SIP-010 standard) designed to create a circular economy around community composting. Contributors earn tokens for dropping off organic waste at certified facilities, and can later redeem these tokens for finished compost, community services, or ecosystem rewards.

## Features

- **Validator-Based Minting**: Only authorized facility managers can mint new tokens as rewards
- **Token Burning**: Users can burn tokens when redeeming goods or services
- **Token Transfers**: Standard peer-to-peer transfers with optional memo field
- **Admin Controls**: Contract owner can add/remove validators
- **SIP-010 Compliance**: Implements standard fungible token interface
- **Transparent Tracking**: All operations are logged and queryable

## Token Details

| Property | Value |
|----------|-------|
| Name | Kompost Token |
| Symbol | KOMP |
| Decimals | 6 |
| Contract Language | Clarity |
| Blockchain | Stacks |
| Standard | SIP-010 |

## Getting Started

### Prerequisites

- Clarinet 0.31.1 or later
- Stacks blockchain knowledge
- A Stacks wallet (e.g., Hiro Wallet)

### Installation

1. Clone or add this contract to your Clarinet project:
   ```bash
   cd your-clarinet-project/contracts
   ```

2. Add the `kompost-token-v1.clar` file to your contracts directory

3. Run Clarinet checks to ensure compatibility:
   ```bash
   clarinet check
   ```

4. Deploy to testnet or mainnet:
   ```bash
   clarinet deploy
   ```

## Contract Functions

### Admin Functions

#### `add-validator (who: principal) → (response ok bool)`
Adds a new validator (facility manager) authorized to mint tokens.

**Requirements:**
- Caller must be the contract owner
- Principal must not already be a validator

**Example:**
```clarity
(contract-call? .kompost-token-v1 add-validator 'SP2Z1WCMFX2ZBC8S3TKM8B2X4D5RH0J8VR3CGRQSE)
```

#### `remove-validator (who: principal) → (response ok bool)`
Removes a validator from the authorization list.

**Requirements:**
- Caller must be the contract owner
- Principal must be an existing validator

**Example:**
```clarity
(contract-call? .kompost-token-v1 remove-validator 'SP2Z1WCMFX2ZBC8S3TKM8B2X4D5RH0J8VR3CGRQSE)
```

### Core Functions

#### `mint-reward (recipient: principal, amount: uint) → (response ok bool)`
Mints new KOMP tokens as a reward for composting contributions.

**Requirements:**
- Caller must be an authorized validator
- Amount must be greater than 0
- Updates total supply

**Example:**
```clarity
(contract-call? .kompost-token-v1 mint-reward 'SP3QSGJQDVVGCQQST4KBP0EYV4S9VXTVGHMXKQ91 u1000000)
```

#### `burn (amount: uint, owner: principal) → (response ok bool)`
Burns tokens when they are redeemed for goods/services or compost.

**Requirements:**
- Caller must be the token owner
- Amount must be greater than 0
- Reduces total supply

**Example:**
```clarity
(contract-call? .kompost-token-v1 burn u500000 tx-sender)
```

#### `transfer (amount: uint, sender: principal, recipient: principal, memo: optional) → (response ok bool)`
Transfers tokens between users with optional memo.

**Requirements:**
- Caller must be the sender
- Amount must be greater than 0
- Memo can be up to 34 bytes

**Example:**
```clarity
(contract-call? .kompost-token-v1 transfer u100000 tx-sender 'SP3QSGJQDVVGCQQST4KBP0EYV4S9VXTVGHMXKQ91 (some 0x48656c6c6f))
```

### Read-Only Functions

#### `get-name () → (response ok string-ascii)`
Returns the token name: "Kompost Token"

#### `get-symbol () → (response ok string-ascii)`
Returns the token symbol: "KOMP"

#### `get-decimals () → (response ok uint)`
Returns the decimal places: 6

#### `get-balance (who: principal) → (response ok uint)`
Returns the token balance for a given principal.

**Example:**
```clarity
(contract-call? .kompost-token-v1 get-balance 'SP3QSGJQDVVGCQQST4KBP0EYV4S9VXTVGHMXKQ91)
```

#### `get-total-supply () → (response ok uint)`
Returns the current total token supply.

#### `get-token-uri () → (response ok optional)`
Returns the token metadata URI.

#### `is-validator (who: principal) → bool`
Checks if a principal is an authorized validator.

**Example:**
```clarity
(contract-call? .kompost-token-v1 is-validator 'SP2Z1WCMFX2ZBC8S3TKM8B2X4D5RH0J8VR3CGRQSE)
```

## Error Codes

| Code | Name | Description |
|------|------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-VALIDATOR-EXISTS | Validator already exists |
| u102 | ERR-VALIDATOR-NOT-FOUND | Validator does not exist |
| u103 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u104 | ERR-INVALID-AMOUNT | Amount must be greater than 0 |

## Use Cases

### Scenario 1: Rewarding Composters
1. Community member drops off compost at facility
2. Facility manager (validator) verifies contribution
3. Manager calls `mint-reward` to credit tokens to member's wallet
4. Member receives KOMP tokens in their balance

### Scenario 2: Redeeming for Finished Compost
1. Member with 5,000 KOMP requests finished compost
2. Facility verifies product delivery
3. Member calls `burn` to redeem tokens
4. KOMP is removed from circulation

### Scenario 3: Community Trading
1. Member A wants to help Member B
2. Member A calls `transfer` to send KOMP to Member B
3. Transaction is recorded on-chain with optional memo
4. Both parties can verify the transaction

## Testing

Run the contract test suite:

```bash
clarinet test
```

Test key scenarios:
- Adding and removing validators
- Minting rewards for valid contributors
- Preventing unauthorized minting
- Burning and transferring tokens
- Balance and supply tracking

## Deployment

### Testnet Deployment
```bash
clarinet check
clarinet deployment generate
# Review deployment plan
clarinet deploy
```

### Mainnet Deployment
Ensure thorough testing before mainnet deployment. Use a hardware wallet for contract deployment on mainnet.

## Security Considerations

- **Owner Privileges**: The contract owner controls validator permissions. Use a secure multisig or trusted custodian for ownership.
- **Validator Trust**: Validators have unilateral minting power. Implement off-chain verification processes.
- **Amount Validation**: All functions validate that amounts are positive to prevent edge cases.
- **Authorization Checks**: All sensitive operations verify caller identity.

## Future Enhancements

- Multi-signature governance for adding validators
- Token holder voting on ecosystem changes
- Integration with DeFi protocols for yield generation
- Tiered reward structures based on contribution volume
- Staking mechanisms for long-term commitments
- Cross-chain bridges for wider adoption

## License

Specify your license here (e.g., MIT, Apache 2.0, GPL 3.0)

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Contact: [kompostdao.xyz](https://kompostdao.xyz)
- Documentation: https://kompostdao.xyz/token-metadata.json

## Changelog

### Version 1.0.0
- Initial release
- Validator-based minting system
- SIP-010 compliant token
- Admin controls for validator management
- Burn and transfer functionality