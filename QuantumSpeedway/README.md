# Quantum Speedway Racing 

A hyperspeed racing championship platform on Stacks blockchain where pilots compete in high-stakes Grand Prix events for glory and quantum fuel credits.

## Overview

Quantum Speedway Racing revolutionizes blockchain gaming with adrenaline-pumping racing competitions. Pilots purchase track licenses, enter the racing grid, and compete for the championship purse in a completely decentralized system.

## Key Features

- **Grand Prix Events**: Thrilling multi-racer competitions
- **Prize Reservoir**: All license fees pool together for the champion
- **Quantum Selection**: Winner chosen via blockchain randomness
- **Speedway Levy**: 5% track maintenance fee
- **Racing History**: Complete record of all championship winners

## Contract Details

### Constants

- **Track License Fee**: 1 STX (1,000,000 micro-STX)
- **Min Racers**: 2 pilots minimum
- **Max Racers**: 100 pilots per Grand Prix
- **Speedway Levy**: 5% of prize reservoir

### Core Functions

#### `initialize-grand-prix`
Starts a new racing championship (Race Director only)

#### `join-racing-grid`
Enter the current Grand Prix with your license fee

#### `declare-race-champion`
Concludes the race and crowns the champion racer

#### `director-end-race`
Allows Race Director to manually finish the event

### Read-Only Functions

- `get-race-status`: Current Grand Prix information
- `get-current-lineup`: All qualified racers
- `is-racer-qualified`: Check pilot enrollment status
- `get-race-history`: Historical championship records

## Racing Flow

1. Race Director initializes a Grand Prix
2. Pilots join the grid by paying license fee
3. Race continues until minimum racers or grid full
4. Champion automatically declared when ready
5. Winner claims full purse minus speedway levy

## Champion Selection

The race winner is calculated using quantum mechanics inspired by:
- Race start timestamp from blockchain
- Boost activation height
- Total quantum velocity (prize reservoir)

This creates unpredictable yet fully verifiable results.

## Safety Systems

- Race Director exclusive controls
- Single entry per pilot enforcement
- Grid capacity protection
- Emergency halt functionality
- Secure purse recovery

## Race States

- **Preparing**: Waiting for Race Director
- **Racing**: Grid open for pilot registration
- **Completed**: Champion crowned, awaiting next event

## Installation

Deploy with Clarinet:

```bash
# Validate contract
clarinet check

# Run test suite
clarinet test

# Deploy to network
clarinet deploy quantum-speedway-racing
```

## Testing Locally

```bash
# Start local devnet
clarinet integrate

# Run unit tests
clarinet test tests/racing-tests.ts
```

## Technical Specs

- **Language**: Clarity Smart Contract
- **Blockchain**: Stacks
- **Token**: STX
- **Version**: 1.0.0

## Roadmap

- [ ] Team racing modes
- [ ] Circuit championships (multiple races)
- [ ] NFT racing credentials
- [ ] Leaderboard seasons
- [ ] Special event tournaments

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create feature branch
3. Submit pull request

