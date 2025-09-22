# 🧙‍♂️ MagicAcademy - Enchanted Lottery Smart Contract

A decentralized magical competition system built on the Stacks blockchain, where wizards compete for mana rewards through mystical rituals.

## 📜 Overview

MagicAcademy is a lottery-style smart contract that allows participants ("wizards") to enter magical competitions ("enchantment cycles") by paying a spell-casting fee. One lucky wizard is chosen as the "Supreme Wizard" and receives most of the collected mana pool as a reward.

## ✨ Features

- **Decentralized Lottery System**: Fair and transparent wizard selection using blockchain randomness
- **Magical Theming**: All functions and variables use enchanting magical terminology
- **Tithe System**: 5% of each mana pool goes to the academy (contract deployer)
- **Historical Records**: All completed rituals are stored in mystical archives
- **Emergency Controls**: Admin functions for contract management
- **Flexible Participation**: Support for 2-100 wizards per enchantment cycle

## 🏛️ Contract Architecture

### Constants

| Constant | Value | Description |
|----------|--------|-------------|
| `SPELL-CASTING-FEE` | 1,000,000 µSTX (1 STX) | Entry fee for each wizard |
| `MIN-WIZARDS` | 2 | Minimum participants to complete a ritual |
| `MAX-WIZARDS` | 100 | Maximum participants per enchantment cycle |
| `ACADEMY-TITHE-PERCENT` | 5% | Percentage taken by the academy |

### Key Data Structures

- **Enchantment Cycles**: Sequential lottery rounds identified by incrementing numbers
- **Academy Students**: List of enrolled wizards for each cycle
- **Wizard Enrollment**: Tracks which wizards have joined specific cycles
- **Mystical Archives**: Historical records of completed rituals

## 🎮 How to Play

### For Wizards (Participants)

1. **Wait for Active Ritual**: Check if a ritual is currently in session
2. **Cast Your Spell**: Call `enroll-in-academy()` with 1 STX
3. **Join the Academy**: You'll be added to the current enchantment cycle
4. **Await the Outcome**: When enough wizards join or admin completes the ritual, one wizard wins

### For the Archmage (Contract Admin)

1. **Start New Cycles**: Call `initiate-new-enchantment()` to begin a new round
2. **Manage Rituals**: Use `force-complete-ritual()` if needed
3. **Emergency Controls**: Access to emergency functions for contract management

## 🔮 Core Functions

### Public Functions

#### `enroll-in-academy()`
- **Purpose**: Enroll as a wizard in the current enchantment cycle
- **Cost**: 1 STX
- **Requirements**: Active ritual, not already enrolled, academy not full
- **Auto-completes**: Ritual completes automatically when max wizards reached

#### `initiate-new-enchantment()` (Admin Only)
- **Purpose**: Start a new enchantment cycle
- **Requirements**: Only archmage can call, no active ritual

#### `complete-ritual()` (Admin Only)
- **Purpose**: Complete the current ritual and select supreme wizard
- **Requirements**: At least 2 wizards enrolled, active ritual
- **Outcome**: Selects winner, distributes rewards, records in archives

#### `force-complete-ritual()` (Admin Only)
- **Purpose**: Force completion of current ritual
- **Use Case**: When wanting to end a cycle early

### Read-Only Functions

#### `get-academy-status()`
Returns current contract state including:
- Current enchantment cycle number
- Whether ritual is active
- Total mana pool
- Number of enrolled wizards
- Fee and limits information

#### `get-current-students()`
- **Returns**: List of all wizards in current cycle

#### `has-wizard-enrolled(mage: principal)`
- **Returns**: Boolean indicating if specified wizard is enrolled in current cycle

#### `get-mystical-record(cycle: uint)`
- **Returns**: Historical data for specified enchantment cycle

### Emergency Functions (Admin Only)

#### `emergency-dispel()`
- **Purpose**: Immediately stop current ritual without completing it
- **Use Case**: Emergency situations requiring immediate halt

#### `emergency-mana-drain()`
- **Purpose**: Withdraw all STX from contract when no ritual is active
- **Requirements**: No active ritual
- **Use Case**: Contract maintenance or migration

## 🎲 Winner Selection Algorithm

The supreme wizard selection uses a deterministic but unpredictable algorithm:

```
destiny-seed = block_timestamp + block_height + total_mana_pool
chosen-position = destiny-seed % number_of_wizards
supreme-wizard = wizard_at_position[chosen-position]
```

This ensures:
- **Fairness**: All wizards have equal probability
- **Unpredictability**: Cannot be gamed in advance
- **Transparency**: Algorithm is visible on-chain
- **Deterministic**: Same inputs always produce same output

## 💰 Economics

### Fee Structure
- **Entry Fee**: 1 STX per wizard
- **Academy Tithe**: 5% of total pool goes to contract deployer
- **Winner Reward**: 95% of total pool goes to supreme wizard

### Example Scenarios

**Small Ritual (5 wizards)**:
- Total Pool: 5 STX
- Academy Tithe: 0.25 STX
- Winner Reward: 4.75 STX

**Large Ritual (50 wizards)**:
- Total Pool: 50 STX  
- Academy Tithe: 2.5 STX
- Winner Reward: 47.5 STX

**Maximum Ritual (100 wizards)**:
- Total Pool: 100 STX
- Academy Tithe: 5 STX
- Winner Reward: 95 STX

## 🛡️ Security Features

### Access Control
- **Archmage Role**: Only contract deployer can perform admin functions
- **Enrollment Limits**: Prevents spam and ensures manageable cycles
- **Double Enrollment Protection**: Wizards can't enter same cycle twice

### Economic Security
- **Upfront Payment**: Wizards must pay before enrollment
- **Automatic Completion**: Prevents indefinite waiting when max reached
- **Tithe System**: Provides sustainable revenue model

### Emergency Safeguards
- **Emergency Stop**: Can halt problematic rituals
- **Fund Recovery**: Admin can recover funds when no active ritual
- **Force Completion**: Can end cycles that might be stuck

## 📋 Error Codes

| Code | Name | Description |
|------|------|-------------|
| 100 | ERR-NOT-ARCHMAGE | Only contract deployer can perform this action |
| 101 | ERR-ALREADY-ENROLLED | Wizard already enrolled in current cycle |
| 102 | ERR-ACADEMY-FULL | Maximum number of wizards reached |
| 103 | ERR-INSUFFICIENT-MANA | Not enough STX to pay entry fee |
| 104 | ERR-NOT-ENOUGH-WIZARDS | Need at least 2 wizards to complete ritual |
| 105 | ERR-RITUAL-NOT-ACTIVE | No active enchantment cycle |
| 106 | ERR-MANA-TRANSFER-FAILED | STX transfer failed |

## 🚀 Deployment Instructions

### Prerequisites
- Stacks wallet with STX for deployment
- Clarinet CLI for testing and deployment
- Basic understanding of Stacks blockchain

### Deployment Steps

1. **Clone and Setup**
   ```bash
   git clone <repository>
   cd magic-academy
   clarinet check
   ```

2. **Local Testing**
   ```bash
   clarinet test
   clarinet console
   ```

3. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

4. **Deploy to Mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

### Post-Deployment

1. **Initialize First Cycle**
   ```bash
   # Call initiate-new-enchantment() to start first ritual
   ```

2. **Monitor Contract**
   - Set up monitoring for enchantment cycles
   - Track wizard enrollment and completion events

## 🧪 Testing

### Unit Tests
Test coverage should include:
- Wizard enrollment process
- Winner selection algorithm
- Fee collection and distribution
- Access control mechanisms
- Emergency functions
- Edge cases and error conditions

### Integration Tests
- Full enchantment cycle workflows
- Multiple concurrent wizard enrollments
- Contract state transitions
- STX transfer validations

## 🔄 Upgrade Path

The contract is immutable once deployed. For upgrades:

1. **Deploy New Version**: Deploy updated contract
2. **Migration Process**: Use emergency functions to drain old contract
3. **User Communication**: Notify users of new contract address
4. **Archive Data**: Preserve historical mystical archives

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## ⚖️ Legal Considerations

- **Compliance**: Ensure lottery mechanics comply with local regulations
- **Terms of Service**: Consider adding terms for participants
- **Liability**: Review legal implications of automated fund distribution
