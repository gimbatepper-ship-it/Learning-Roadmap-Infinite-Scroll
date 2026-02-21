# Learning Roadmap Infinite Scroll

## Overview

Learning Roadmap Infinite Scroll is a blockchain-based learning tracking system built on the Stacks blockchain using Clarity smart contracts. This project addresses the common challenge of navigating complex learning paths where prerequisites form circular dependencies and motivation tends to decay over time.

## Problem Statement

Modern learning platforms often present developers with overwhelming roadmaps where:
- Learning topic X requires understanding Y, which requires Z, which circles back to X
- Initial enthusiasm for project-based learning quickly diminishes
- Progress tracking becomes fragmented across multiple platforms
- No accountability mechanism exists for maintaining learning momentum

## Solution

This system provides two core smart contracts that work together to create a transparent, immutable learning journey tracker:

### 1. Prerequisite Chain Tracker
Detects and manages circular dependencies in learning paths, helping learners identify when they're caught in prerequisite loops.

### 2. Build-to-Learn Motivation Tracker
Measures and records the decay of learning motivation over time, tracking the journey from "I should build this to learn!" to "maybe I'll just read the docs".

## Features

- **Immutable Learning Records**: All learning progress is recorded on-chain
- **Circular Dependency Detection**: Automatically identifies prerequisite loops
- **Motivation Decay Tracking**: Monitors enthusiasm levels over time
- **Community Accountability**: Public commitment to learning goals
- **Progress Verification**: Cryptographically secured learning milestones

## Architecture

The system consists of two main smart contracts:

1. **prerequisite-prerequisite-chain-tracker.clar**
   - Manages learning topics and their prerequisites
   - Detects circular dependencies in learning paths
   - Tracks completion status for each topic

2. **build-to-learn-motivation-decay.clar**
   - Records initial learning commitments
   - Tracks motivation levels over time
   - Calculates motivation decay metrics
   - Monitors project completion rates

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Basic understanding of Clarity and Stacks blockchain

### Installation

```bash
# Clone the repository
git clone https://github.com/gimbatepper-ship-it/Learning-Roadmap-Infinite-Scroll.git

# Navigate to project directory
cd Learning-Roadmap-Infinite-Scroll

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/prerequisite-prerequisite-chain-tracker_test.ts
```

## Contract Interaction

### Prerequisite Chain Tracker

```clarity
;; Add a new learning topic
(contract-call? .prerequisite-prerequisite-chain-tracker add-topic "Rust Programming")

;; Add prerequisite relationship
(contract-call? .prerequisite-prerequisite-chain-tracker add-prerequisite "Advanced Rust" "Rust Programming")

;; Check for circular dependencies
(contract-call? .prerequisite-prerequisite-chain-tracker detect-cycle "Topic Name")
```

### Motivation Decay Tracker

```clarity
;; Start a new learning commitment
(contract-call? .build-to-learn-motivation-decay start-commitment "Build a DEX" u100)

;; Update motivation level
(contract-call? .build-to-learn-motivation-decay update-motivation u1 u75)

;; Calculate decay rate
(contract-call? .build-to-learn-motivation-decay get-decay-rate u1)
```

## Use Cases

1. **Self-Learners**: Track your learning journey and identify circular prerequisite traps
2. **Bootcamps**: Monitor student motivation and engagement over time
3. **Technical Mentors**: Provide data-driven insights into learner progress
4. **Learning Platforms**: Integrate blockchain-based progress verification

## Project Structure

```
Learning-Roadmap-Infinite-Scroll/
├── contracts/
│   ├── prerequisite-prerequisite-chain-tracker.clar
│   └── build-to-learn-motivation-decay.clar
├── tests/
│   ├── prerequisite-prerequisite-chain-tracker_test.ts
│   └── build-to-learn-motivation-decay_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Roadmap

- [ ] Deploy contracts to testnet
- [ ] Build web interface for user interaction
- [ ] Implement motivation decay prediction algorithm
- [ ] Add social features for peer accountability
- [ ] Create visualization tools for learning paths
- [ ] Integrate with popular learning platforms

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Contact

Project Link: [https://github.com/gimbatepper-ship-it/Learning-Roadmap-Infinite-Scroll](https://github.com/gimbatepper-ship-it/Learning-Roadmap-Infinite-Scroll)

## Acknowledgments

- Inspired by the endless scroll of roadmap.sh
- Built with ❤️ for lifelong learners
- Powered by Stacks blockchain and Clarity
