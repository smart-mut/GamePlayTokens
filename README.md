# GamePlayTokens 🎮

GamePlayTokens is a comprehensive token reward distribution smart contract built on the Stacks blockchain for in-game achievements and time-based rewards. The contract implements the SIP-010 fungible token standard and provides a robust framework for gaming platforms to incentivize player engagement through tokenized rewards.

## Features

### 🏆 Achievement System
- **Create Custom Achievements**: Administrators can create named achievements with descriptions and custom reward amounts
- **Achievement Tracking**: Players can earn and claim achievements, with prevention of duplicate claims
- **Achievement Management**: Administrators can deactivate achievements as needed

### ⏰ Time-Based Rewards
- **Daily Login Rewards**: Players receive 1 GPT token for daily logins (24-hour cooldown)
- **Cooldown Management**: Smart cooldown system prevents reward farming
- **Activity Tracking**: Comprehensive tracking of player login patterns and activity

### 👤 Player Management
- **Player Registration**: Simple registration system for new players
- **Progress Tracking**: Track total rewards earned and achievements unlocked
- **Player Profiles**: Comprehensive player data including registration status and statistics

### 💰 Token Economics
- **SIP-010 Compliance**: Full compatibility with Stacks ecosystem wallets and exchanges
- **Flexible Minting**: Administrative minting capabilities for rewards and airdrops
- **Reward Pool Management**: Built-in reward pool tracking and management

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: GPT
- **Decimals**: 6
- **Daily Reward**: 1,000,000 micro-GPT (1 GPT)
- **Base Achievement Reward**: 5,000,000 micro-GPT (5 GPT)
- **Daily Cooldown**: 144 blocks (~24 hours)

## Installation

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Node.js 16+ for running tests
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GamePlayTokens
```

2. Navigate to the contract directory:
```bash
cd GamePlayTokens_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Player Registration and Daily Rewards

```clarity
;; Register as a new player
(contract-call? .GamePlayTokens register-player)

;; Claim daily login reward (once per 24 hours)
(contract-call? .GamePlayTokens claim-daily-reward)

;; Check remaining cooldown time
(contract-call? .GamePlayTokens get-daily-cooldown-remaining tx-sender)
```

### Achievement Management (Admin Only)

```clarity
;; Create a new achievement
(contract-call? .GamePlayTokens create-achievement 
    u10 
    "Master Player" 
    "Reach level 100 in any game mode" 
    u50000000) ;; 50 GPT reward

;; Grant achievement to a player
(contract-call? .GamePlayTokens grant-achievement 
    'SP1PLAYER... 
    u10)

;; Deactivate an achievement
(contract-call? .GamePlayTokens deactivate-achievement u10)
```

### Token Operations

```clarity
;; Check token balance
(contract-call? .GamePlayTokens get-balance 'SP1PLAYER...)

;; Transfer tokens
(contract-call? .GamePlayTokens transfer 
    u1000000 
    tx-sender 
    'SP1RECIPIENT... 
    none)

;; Admin mint tokens
(contract-call? .GamePlayTokens mint-tokens 
    u10000000 
    'SP1RECIPIENT...)
```

## Contract Functions Documentation

### Public Functions

#### SIP-010 Standard Functions
- `transfer(amount, from, to, memo)` - Transfer tokens between accounts
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol  
- `get-decimals()` - Returns decimal places
- `get-balance(who)` - Get account balance
- `get-total-supply()` - Get total token supply
- `get-token-uri()` - Get token metadata URI

#### Player Functions
- `register-player()` - Register as a new player
- `claim-daily-reward()` - Claim daily login reward

#### Admin Functions
- `create-achievement(id, name, description, reward)` - Create new achievement
- `grant-achievement(player, achievement-id)` - Award achievement to player
- `set-admin(new-admin)` - Transfer admin privileges
- `mint-tokens(amount, recipient)` - Mint tokens to recipient
- `deactivate-achievement(achievement-id)` - Deactivate an achievement

### Read-Only Functions
- `get-player-info(player)` - Get player registration and stats
- `get-achievement(id)` - Get achievement details
- `has-claimed-achievement(player, achievement-id)` - Check if player claimed achievement
- `get-daily-cooldown-remaining(player)` - Get remaining cooldown time
- `get-contract-admin()` - Get current contract administrator
- `get-total-achievements()` - Get total number of achievements created

## Pre-configured Achievements

The contract comes with 5 default achievements:

1. **First Steps** (ID: 1) - Complete your first game session - 10 GPT
2. **Speed Runner** (ID: 2) - Complete a level in under 60 seconds - 15 GPT  
3. **Collector** (ID: 3) - Collect 100 items in a single game - 25 GPT
4. **Marathon Player** (ID: 4) - Play for 5 consecutive hours - 50 GPT
5. **Social Butterfly** (ID: 5) - Invite 10 friends to play - 75 GPT

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure you have sufficient STX for deployment fees
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co)
2. Test basic functions with a testnet wallet
3. Configure your game client to interact with the deployed contract
4. Set up monitoring for contract events and player activity

## Security Notes

### Access Control
- **Admin Functions**: Only the contract administrator can create achievements, mint tokens, and manage the contract
- **Player Functions**: Players can only claim their own rewards and register themselves
- **Transfer Security**: Token transfers require proper authorization from the sender

### Anti-Abuse Measures
- **Cooldown System**: 24-hour cooldown prevents daily reward farming
- **Achievement Claims**: Each achievement can only be claimed once per player
- **Registration Checks**: Players must be registered before claiming rewards
- **Input Validation**: All functions validate inputs and check for edge cases

### Recommended Practices
- **Admin Key Security**: Store admin private keys securely and consider multi-sig solutions
- **Regular Audits**: Monitor contract activity and player behavior for unusual patterns  
- **Upgrade Planning**: Plan for contract upgrades and migration strategies
- **Rate Limiting**: Implement additional rate limiting in your game client

### Error Codes
- `u100` - Owner only function
- `u101` - Not token owner
- `u102` - Insufficient balance
- `u103` - Invalid amount
- `u104` - Achievement not found
- `u105` - Achievement already claimed
- `u106` - Cooldown active
- `u107` - Player not registered
- `u108` - Player already registered
- `u109` - Achievement already exists

## Integration Guide

To integrate GamePlayTokens with your game:

1. **Game Client Setup**: Configure your game to interact with the deployed contract
2. **Player Onboarding**: Implement player registration flow in your game
3. **Achievement Triggers**: Set up game events to trigger achievement grants
4. **Reward Display**: Show token balances and achievement progress in your game UI
5. **Wallet Integration**: Enable players to view and transfer tokens using Stacks wallets

## Development

### Testing
```bash
# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Run specific test file
npx vitest GamePlayTokens.test.ts
```

### Local Development
```bash
# Start local Clarinet console
clarinet console

# Check contract
clarinet check

# Generate deployment plan
clarinet deployments generate --devnet
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in this repository
- Join the Stacks community Discord
- Check the [Stacks documentation](https://docs.stacks.co)

---

*GamePlayTokens - Rewarding Players, Building Communities* 🚀