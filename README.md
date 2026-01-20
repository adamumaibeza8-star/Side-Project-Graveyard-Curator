# Side-Project-Graveyard-Curator

Memorial site for abandoned repos with 3 commits and grand ambitions.

## Overview

Side-Project-Graveyard-Curator is a blockchain-based memorial system built on Stacks that immortalizes abandoned side projects. This platform provides a permanent, decentralized record of projects that started with enthusiasm but never quite made it to completion—a digital graveyard where ambitious README files meet reality.

## Purpose

Every developer has experienced the initial rush of a brilliant idea: the excited first commit, the ambitious README declaring the project will "revolutionize" something, and then... silence. This project celebrates these abandoned efforts by tracking them on-chain, creating both a humorous monument and a data-driven analysis tool for understanding project abandonment patterns.

## Smart Contracts

### 1. initial-enthusiasm-half-life-calculator

This contract predicts the exact moment when initial project excitement transforms into "maybe later." It uses on-chain data to:

- Track project creation timestamps
- Monitor commit frequency patterns
- Calculate the enthusiasm decay rate
- Predict abandonment probability
- Store half-life metrics for each project

**Key Features:**
- Records project launch dates with initial enthusiasm scores
- Tracks activity decay over time
- Calculates the half-life (time until enthusiasm drops to 50%)
- Provides predictive analytics for project abandonment
- Maintains historical data for pattern analysis

### 2. readme-ambition-to-reality-ratio

This contract measures the gap between ambitious README descriptions and actual implementation. It analyzes:

- README complexity and ambition level
- Actual code implementation metrics
- Gap calculation between promise and delivery
- Project status tracking
- Ambition scoring system

**Key Features:**
- Parses and scores README ambition levels
- Tracks actual implementation progress
- Calculates the ambition-to-reality ratio
- Identifies common overambitious patterns (AI-powered, revolutionary, etc.)
- Maintains a leaderboard of highest ambition gaps

## Use Cases

1. **Project Mortality Tracking**: Understand when and why side projects get abandoned
2. **Developer Self-Awareness**: Get honest feedback about project sustainability
3. **Pattern Recognition**: Identify red flags in new project planning
4. **Community Humor**: Share and celebrate the universal developer experience
5. **Historical Archive**: Create a permanent record of "what could have been"

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, ensuring:

- **Immutability**: Project records can't be deleted or hidden
- **Transparency**: All metrics are publicly verifiable
- **Decentralization**: No central authority controls the graveyard
- **Permanence**: Your abandoned projects live forever on-chain

## Data Storage

The contracts store:
- Project identifiers and metadata
- Timestamp records for activity tracking
- Enthusiasm metrics and decay rates
- README content hashes and ambition scores
- Implementation progress indicators
- Calculated ratios and predictions

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet for contract deployment
- Node.js for testing infrastructure

### Installation

```bash
# Clone the repository
git clone https://github.com/adamumaibeza8-star/Side-Project-Graveyard-Curator.git

# Navigate to project directory
cd Side-Project-Graveyard-Curator

# Install dependencies
npm install

# Run Clarinet checks
clarinet check
```

### Testing

```bash
# Run contract tests
clarinet test

# Check contract syntax
clarinet check
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interactions

### Recording a Project

Register your abandoned project by calling the contract with:
- Project name
- Initial commit date
- README ambition level
- Current implementation status

### Querying Metrics

Retrieve analytics about:
- Your project's enthusiasm half-life
- Ambition-to-reality ratios
- Predicted abandonment dates
- Historical patterns

## Development

### Project Structure

```
Side-Project-Graveyard-Curator/
├── contracts/
│   ├── initial-enthusiasm-half-life-calculator.clar
│   └── readme-ambition-to-reality-ratio.clar
├── tests/
│   ├── initial-enthusiasm-half-life-calculator.test.ts
│   └── readme-ambition-to-reality-ratio.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Contributing

Contributions welcome! Whether you're adding features or just memorializing your own abandoned projects, we'd love to have you.

## Humor & Philosophy

This project exists at the intersection of developer humor and genuine insight. While it's built with a smile, it addresses real questions:

- Why do we consistently overestimate project scope?
- What patterns lead to abandonment?
- Can we learn from our digital graveyards?
- Is "console.log hello world" really that bad for an "AI-powered revolutionary" project?

## License

MIT License - Because even abandoned projects deserve freedom.

## Acknowledgments

Dedicated to every developer who has:
- Written "TODO: Implement everything" in their code
- Created a README longer than their codebase
- Named a variable `tempFix` that became permanent
- Said "I'll come back to this" and never did

Your projects may be abandoned, but they are not forgotten.

## Contact

For questions, memorial submissions, or therapy sessions about your abandoned projects:
- GitHub: [@adamumaibeza8-star](https://github.com/adamumaibeza8-star)
- Project: Side-Project-Graveyard-Curator

---

*"Here lies another grand vision, cut down in its prime by production bugs, life events, and Netflix."*
