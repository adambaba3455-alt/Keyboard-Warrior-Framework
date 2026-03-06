# Keyboard-Warrior-Framework

## Overview

The Keyboard-Warrior-Framework is a satirical yet functional smart contract system built on Stacks blockchain using Clarity. This framework gamifies the developer experience by tracking "productivity theatre" - the art of looking busy while accomplishing nothing measurable.

## Project Description

Types furiously while accomplishing nothing measurable.

This system implements two core contracts that humorously track developer anti-patterns:

1. **Refactor Procrastination Suite** - Renames variables instead of implementing features
2. **Comment Combat Resolver** - Spends 3 hours debating tabs vs spaces in PR reviews

## System Architecture

The Keyboard-Warrior-Framework consists of two independent smart contracts that track and reward keyboard warriors for their "contributions":

### Core Contracts

#### 1. Refactor Procrastination Suite (`refactor-procrastination-suite.clar`)
Tracks and rewards developers who excel at renaming variables, refactoring code structure, and performing non-functional changes instead of implementing actual features.

**Features:**
- Track refactoring activities (variable renames, function reorganization, code style changes)
- Calculate "productivity" scores based on lines changed vs features delivered
- Reward points for maximum refactoring with minimum impact
- Leaderboard system for top procrastinators

#### 2. Comment Combat Resolver (`comment-combat-resolver.clar`)
Monitors and gamifies code review debates, particularly focusing on bikeshedding and style wars.

**Features:**
- Track PR review comment battles
- Score debate intensity (comment length, thread depth, time spent)
- Special bonuses for classic debates (tabs vs spaces, naming conventions)
- Hall of fame for most passionate code reviewers

## Smart Contract Features

### Data Management
- Store warrior profiles with activity metrics
- Track engagement levels and point accumulation
- Maintain historical records of "achievements"
- Leaderboard rankings and statistics

### Token Economics
- Earn points for documented procrastination activities
- Bonus multipliers for particularly unproductive behaviors
- Achievement unlocks at various thresholds
- No actual monetary value (it's all for fun!)

### Governance
- Community-driven addition of new anti-patterns
- Voting on what constitutes "peak keyboard warrior" behavior
- Adjustable scoring algorithms

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test framework with Vitest

## Project Structure

```
Keyboard-Warrior-Framework/
├── contracts/
│   ├── refactor-procrastination-suite.clar
│   └── comment-combat-resolver.clar
├── tests/
│   ├── refactor-procrastination-suite.test.ts
│   └── comment-combat-resolver.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Keyboard-Warrior-Framework
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

### Development

Create new contracts:
```bash
clarinet contract new <contract-name>
```

Run tests:
```bash
clarinet test
```

Check contract syntax:
```bash
clarinet check
```

### Deployment

The contracts can be deployed to Stacks blockchain environments:

- **Devnet**: Local development network
- **Testnet**: Public test network
- **Mainnet**: Production network

Configuration for each environment is in the `settings/` directory.

## Usage Examples

### Registering as a Keyboard Warrior

```clarity
(contract-call? .refactor-procrastination-suite register-warrior "username")
```

### Logging a Refactor Activity

```clarity
(contract-call? .refactor-procrastination-suite log-refactor 
  u100  ;; lines changed
  u0    ;; features delivered
  "Renamed all variables to be more semantic")
```

### Starting a Comment Battle

```clarity
(contract-call? .comment-combat-resolver start-debate 
  u12345  ;; PR number
  "tabs"  ;; debate topic
  "We should use tabs because...")
```

## Contract Interactions

Both contracts operate independently without cross-contract calls or trait dependencies. Each maintains its own state and scoring system.

## Security Considerations

- All contract functions include appropriate access controls
- Input validation on all public functions
- Read-only functions for data queries
- No privileged admin functions that could compromise user data

## Contributing

This is a satirical project, but contributions are welcome! If you have ideas for new anti-patterns to track or improvements to the scoring system, feel free to submit a PR.

## Testing

Comprehensive test suites are included for both contracts:

```bash
npm test
```

Tests cover:
- Contract deployment
- Function calls and state changes
- Access control and permissions
- Edge cases and error handling

## Roadmap

- [ ] Additional anti-pattern contracts
- [ ] Integration with GitHub API for real PR tracking
- [ ] NFT badges for achievement unlocks
- [ ] Leaderboard frontend UI
- [ ] Mobile app for on-the-go keyboard warrior tracking

## License

MIT License - Feel free to use this for learning, entertainment, or actual deployment (if you dare).

## Disclaimer

This project is intended as satire and for educational purposes. Any resemblance to real development practices is purely coincidental (or is it?).

## Contact

For questions, suggestions, or to share your keyboard warrior stories, open an issue on GitHub.

---

**Remember**: The best code is the code you spend hours debating but never actually write! 🎮⌨️
