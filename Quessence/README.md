# BattleForge - Gaming Guild Honor System

A comprehensive honor tracking system for gaming guilds built on the Stacks blockchain. BattleForge enables guild members to earn, track, and manage honor points through various combat activities including quests, battles, and raids.

## 🎮 Overview

BattleForge is a smart contract that gamifies guild participation by implementing a sophisticated honor point system. Guild members can engage in different types of combat activities, earn honor points, and build their reputation within the guild community.

## 🚀 Features

- **Multi-tiered Combat System**: Support for quests, battles, and raids with different reward structures
- **Dynamic Honor Calculation**: Weighted rewards based on activity level and participation
- **Quest Management**: Create, track, and complete guild quests
- **Reputation System**: Guild respect and social recognition features
- **Honor Decay Mechanism**: Encourages active participation to maintain honor levels
- **Administrative Controls**: Guild master privileges for system management

## 📊 Core Mechanics

### Honor Point System

Honor points are earned through various activities:
- **Quests**: Base 10 points, 2x multiplier, minimum threshold of 5
- **Battles**: Base 5 points, 1x multiplier, minimum threshold of 10
- **Raids**: Base 15 points, 3x multiplier, minimum threshold of 3
- **Victory Bonuses**: 50 additional points for successful quest completion
- **Respect**: 5 points when receiving guild respect from other members

### Warrior Statistics Tracked

Each guild member's profile includes:
- Honor points (current and calculated)
- Quests initiated
- Battles fought
- Raids completed
- Victorious quests
- Battle participation rate
- Guild respect received
- Last combat activity

## 🛠 Installation & Deployment

### Prerequisites

- Stacks blockchain node access
- Clarity smart contract deployment tools
- STX tokens for deployment fees

### Deployment Steps

1. **Clone or download** the contract file (`battleforge.clar`)

2. **Deploy to Stacks blockchain** using Clarinet or similar tooling:
   ```bash
   clarinet deploy --testnet
   ```

3. **Initialize the contract** by calling the deployment transaction

## 📖 Usage Guide

### For Guild Members

#### 1. Join the Guild
```clarity
(contract-call? .battleforge join-guild)
```
Creates your warrior profile with initial stats set to zero.

#### 2. Initiate a Quest
```clarity
(contract-call? .battleforge initiate-quest u12345)
```
- Requires a unique quest ID (1-1,000,000)
- Earns honor points based on weighted calculation
- Creates quest entry in guild chronicles

#### 3. Engage in Battle
```clarity
(contract-call? .battleforge engage-battle u12345)
```
- Join an existing active quest
- Earns battle honor points
- Updates participation statistics

#### 4. Show Respect to Fellow Warriors
```clarity
(contract-call? .battleforge show-respect 'SP1234...WARRIOR)
```
- Give recognition to other guild members
- Recipient earns 5 honor points and 1 respect point
- Cannot give respect to yourself

### For Guild Masters

#### 1. Update Quest Status
```clarity
(contract-call? .battleforge update-quest-status u12345 "victorious")
```
- Mark quests as "victorious" or "defeated"
- Victorious quests award 50 bonus honor points to creator

#### 2. Adjust Combat Rewards
```clarity
(contract-call? .battleforge adjust-reward-parameters 
  "quest" u15 u3 u5)
```
- Modify base honor, multiplier, and threshold for combat types
- Only accessible by guild master

## 🔍 Query Functions

### Get Warrior Statistics
```clarity
(contract-call? .battleforge get-warrior-stats 'SP1234...WARRIOR)
```
Returns complete warrior profile including all statistics.

### Get Current Honor (with bonuses)
```clarity
(contract-call? .battleforge get-current-honor 'SP1234...WARRIOR)
```
Calculates current honor including:
- Base honor points (with decay over time)
- Participation bonus (50 points if >75% participation rate)
- Victory bonus (25 points per victorious quest)

### Get Quest Information
```clarity
(contract-call? .battleforge get-quest-data u12345)
```
Returns quest details including creator, status, battle count, and creation time.

### Get Combat Reward Settings
```clarity
(contract-call? .battleforge get-combat-rewards "quest")
```
Returns current reward parameters for specified combat type.

## ⚖️ Game Balance Features

### Honor Decay System
- Honor points decay over time based on inactivity
- Minimum honor floor prevents complete loss
- Encourages regular participation

### Weighted Rewards
- Activity bonuses for veterans (>10 activities)
- Participation rate calculations
- Victory bonuses for successful quest completion

### Validation & Security
- Input validation for all parameters
- Access controls for administrative functions
- Protection against invalid operations

## 🎯 Advanced Features

### Dynamic Honor Calculation
The system uses sophisticated algorithms to calculate honor:

1. **Base Calculation**: `base-honor × multiplier × activity-bonus`
2. **Participation Bonus**: 50 points for >75% battle participation
3. **Victory Bonus**: 25 points per victorious quest
4. **Decay Factor**: Time-based reduction for inactive members

### Quest Lifecycle Management
- **Creation**: Initialize with unique ID and active status
- **Battle Phase**: Multiple members can engage in battles
- **Completion**: Guild master determines victory or defeat outcome
- **Rewards**: Automatic honor distribution based on outcome

## 🔧 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | err-admin-only | Admin-only function called by non-admin |
| 101 | err-warrior-not-found | Warrior profile doesn't exist |
| 102 | err-access-denied | Access denied for operation |
| 103 | err-invalid-honor | Invalid honor point value |
| 104 | err-invalid-parameter | Invalid parameter provided |
| 105 | err-already-joined | Warrior already joined guild |
| 106 | err-warrior-not-found | Warrior stats not found |
| 107 | err-combat-rewards-not-found | Combat reward config missing |
| 108 | err-quest-not-found | Quest data not found |
| 109 | err-creator-not-found | Quest creator stats not found |
| 110 | err-recipient-not-found | Respect recipient not found |
| 111 | err-invalid-quest-id | Quest ID out of valid range |
| 112 | err-invalid-combat | Invalid combat type specified |

## 📋 Constants & Limits

- **Maximum Quest ID**: 1,000,000
- **Maximum Honor Points**: 1,000 per operation
- **Supported Combat Types**: "quest", "battle", "raid"
- **Quest Status Options**: "active", "victorious", "defeated"

## 🤝 Contributing

This smart contract is designed to be extensible. Potential enhancements include:

- Additional combat types
- Guild vs. guild competitions
- NFT integration for achievements
- Seasonal honor competitions
- Alliance systems between guilds