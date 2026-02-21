## Overview

This PR introduces the core smart contract functionality for the Learning Roadmap Infinite Scroll system—a blockchain-based learning tracker built on Stacks that addresses the challenges of navigating complex learning paths and maintaining motivation.

## What's New

### Smart Contracts Implemented

#### 1. Prerequisite Chain Tracker (`prerequisite-prerequisite-chain-tracker.clar`)
A comprehensive 325-line Clarity smart contract that manages learning topics and their prerequisite relationships.

**Key Features:**
- **Topic Management**: Create and track learning topics with difficulty levels and estimated hours
- **Prerequisite Relationships**: Add and remove dependencies between topics
- **Progress Tracking**: Monitor user progress on individual topics
- **Circular Dependency Detection**: Foundation for detecting prerequisite loops
- **User-specific Progress**: Track started-at, completed-at, and progress percentages

**Core Functions:**
- `add-topic`: Create new learning topics with metadata
- `add-prerequisite`: Establish prerequisite relationships
- `remove-prerequisite`: Remove prerequisite dependencies
- `start-topic`: Begin learning a topic
- `complete-topic`: Mark a topic as completed
- `update-progress`: Update progress percentage
- Read-only getters for topics, progress, and statistics

**Data Structures:**
- Topics map with comprehensive metadata
- Prerequisites tracking with timestamps
- User progress with status tracking
- Prerequisite count optimization

#### 2. Motivation Decay Tracker (`build-to-learn-motivation-decay.clar`)
A sophisticated 474-line Clarity smart contract that monitors learning motivation decay over time.

**Key Features:**
- **Commitment Tracking**: Record learning commitments with initial motivation levels
- **Motivation History**: Track motivation changes over time
- **Decay Metrics**: Calculate total decay, decay rates, and predicted abandonment
- **Milestone Tracking**: Record achievements and motivation at each milestone
- **Status Management**: Active, completed, and abandoned states
- **User Statistics**: Track active and total commitments per user

**Core Functions:**
- `start-commitment`: Initialize new learning commitment
- `update-motivation`: Record motivation level changes
- `complete-commitment`: Mark commitment as successfully completed
- `abandon-commitment`: Record commitment abandonment with reason
- `add-milestone`: Track achievements along the journey
- `calculate-decay-rate`: Compute motivation decay metrics
- `get-motivation-status`: Categorize motivation (high/medium/low/critical)

**Data Structures:**
- Commitments with difficulty and target blocks
- Motivation history with timestamped entries
- Decay metrics with recovery tracking
- Milestone achievements with motivation snapshots

### Configuration

**Updated `Clarinet.toml`:**
- Configured both contracts for devnet deployment
- Set up proper contract naming and paths

**Updated `package.json`:**
- Clarinet SDK dependencies configured
- Test scripts ready for execution

## Technical Details

### Contract Statistics
- **Total Lines of Code**: 799 lines
- **prerequisite-prerequisite-chain-tracker.clar**: 325 lines
- **build-to-learn-motivation-decay.clar**: 474 lines
- **Validation**: ✓ All contracts pass `clarinet check`

### Error Handling
Both contracts implement comprehensive error handling:
- Topic/commitment not found errors
- Authorization checks
- Invalid input validation
- Duplicate prevention
- Status validation

### Gas Optimization
- Efficient data structure usage
- Minimized map lookups
- Counter caching for quick statistics
- Optional data handling

## Testing

Both contracts include scaffolded test files:
- `tests/prerequisite-prerequisite-chain-tracker.test.ts`
- `tests/build-to-learn-motivation-decay.test.ts`

Run tests with:
```bash
npm install
npm test
```

## Use Cases

1. **Self-Learners**: Track personal learning journeys and identify prerequisite traps
2. **Educational Platforms**: Integrate blockchain-based progress verification
3. **Bootcamps**: Monitor student motivation decay and intervention needs
4. **Mentorship Programs**: Provide data-driven insights into learner engagement

## Implementation Highlights

### Prerequisite Chain Tracker
- Supports unlimited topics and prerequisites
- User-specific progress isolation
- Efficient prerequisite counting
- Foundation for graph algorithms

### Motivation Decay Tracker
- Time-based motivation tracking
- Historical data retention
- Recovery event tracking
- Predictive abandonment calculations

## Data Integrity

- All timestamps use `stacks-block-height` for consistency
- Principal-based authorization ensures data ownership
- Map-based storage for efficient lookups
- Default values prevent null reference issues

## Future Enhancements

The contracts are designed to support future features:
- Advanced cycle detection algorithms
- Machine learning integration for decay prediction
- Social features and peer accountability
- Integration with external learning platforms
- NFT badges for milestone achievements
- Gamification mechanics

## Deployment Readiness

✅ Contracts pass syntax validation
✅ Clean Clarity code with proper indentation
✅ Comprehensive error handling
✅ Read-only functions for data access
✅ No cross-contract dependencies
✅ No trait usage (as specified)

## Verification

Run `clarinet check` to verify:
```bash
clarinet check
```

Expected output: ✔ 2 contracts checked (warnings about unchecked data are non-critical)

---

**Contracts:** 2 files  
**Test Files:** 2 files  
**Configuration:** Clarinet.toml, package.json  
**Documentation:** README.md (on main branch)
