# PeakChain - Alpine Adventure & Summit Logger

A decentralized blockchain platform built on Stacks that enables mountaineers and alpine enthusiasts to record their climbing achievements, share expedition reports, and earn rewards through community engagement.

## Overview

PeakChain transforms the mountaineering experience by creating an immutable record of ascents, fostering knowledge sharing through expedition reports, and incentivizing community participation with native PCT (PeakChain Summit Token) rewards.

## Features

### 🏔️ Peak Registry
- Register new climbing routes and mountain peaks
- Document essential details: location, difficulty grade, route length, and elevation gain
- Build a comprehensive database of climbing destinations

### 📊 Ascent Tracking
- Log climbing sessions with detailed metadata
- Record climb duration, weather conditions, and personal notes
- Track both completed summits and partial ascents
- Automatically update climber statistics and skill ratings

### 📝 Expedition Reports
- Share detailed reviews and insights about climbing routes
- Rate peaks on a 10-point scale
- Document current route conditions and accessibility
- Help fellow climbers make informed decisions

### 🎖️ Achievement System
- Unlock badges for reaching milestones
- Available achievements:
  - **summit-20**: Complete 20 summit ascents
  - **reporter-10**: Submit 10 expedition reports
- Earn substantial token rewards for achievements

### 💰 Token Rewards (PCT)
Climbers earn PeakChain Summit Tokens for various activities:
- **1.6 PCT** - Completing a summit ascent
- **0.8 PCT** - Partial ascent (not reached summit)
- **2.4 PCT** - Submitting an expedition report
- **7.8 PCT** - Unlocking achievement badges

## Smart Contract Architecture

### Core Data Structures

**Climber Records**
```clarity
{
  display-name: string,
  experience-tier: string,
  summits-reached: uint,
  reports-shared: uint,
  vertical-meters: uint,
  skill-rating: uint,
  registration-height: uint
}
```

**Peak Database**
```clarity
{
  peak-title: string,
  geographic-area: string,
  challenge-grade: string,
  route-length: uint,
  altitude-change: uint,
  contributor: principal,
  ascent-tally: uint,
  consensus-score: uint
}
```

**Ascent Records**
```clarity
{
  peak-ref: uint,
  climber: principal,
  climb-time: uint,
  atmospheric-state: string,
  expedition-memo: string,
  timestamp: uint,
  summit-achieved: bool
}
```

## Public Functions

### Peak Management
- `register-peak` - Add a new peak to the database
- `fetch-peak-data` - Retrieve peak information

### Climbing Activities
- `record-ascent` - Log a climbing session
- `submit-report` - Write an expedition report
- `endorse-report` - Vote for helpful reports
- `fetch-ascent-record` - View ascent details
- `fetch-expedition-report` - Read reports

### Profile Management
- `update-display-name` - Set your username
- `modify-experience-tier` - Update skill level
- `unlock-achievement` - Claim achievement badges
- `fetch-climber-record` - View climber profile

### Token Operations
- `get-name` - Returns "PeakChain Summit Token"
- `get-symbol` - Returns "PCT"
- `get-decimals` - Returns 6
- `get-balance` - Check account balance

## Token Economics

**Token Details:**
- **Name**: PeakChain Summit Token
- **Symbol**: PCT
- **Decimals**: 6
- **Max Supply**: 38,000 PCT (38,000,000,000 micro-tokens)

**Distribution Model:**
- Tokens are minted upon user actions (ascents, reports, achievements)
- No pre-mine or initial allocation
- Community-driven supply expansion through participation

## Experience Tiers

Climbers can identify their skill level:
- **beginner** - New to mountaineering
- **novice** - Building foundational skills
- **skilled** - Experienced climber
- **expert** - Advanced technical abilities
- **pro** - Professional mountaineer

## Difficulty Grades

Peaks are categorized by challenge level:
- **basic** - Suitable for beginners, minimal technical skills required
- **medium** - Moderate difficulty, some experience recommended
- **intense** - Challenging routes requiring advanced skills

## Getting Started

### Prerequisites
- Stacks wallet with STX for transaction fees
- Clarinet CLI for local development and testing

### Deployment

1. Clone the repository
```bash
git clone <repository-url>
cd peakchain
```

2. Install dependencies
```bash
clarinet install
```

3. Run tests
```bash
clarinet test
```

4. Deploy to testnet
```bash
clarinet deploy --testnet
```

### Usage Example

Register your first peak:
```clarity
(contract-call? .peakchain register-peak 
  "Mount Thunder Peak" 
  "Rocky Mountains, Colorado" 
  "medium" 
  u12 
  u1850)
```

Log an ascent:
```clarity
(contract-call? .peakchain record-ascent 
  u1 
  u240 
  "clear" 
  "Amazing views from the summit, trail well-maintained" 
  true)
```

Submit an expedition report:
```clarity
(contract-call? .peakchain submit-report 
  u1 
  u9 
  "Exceptional route with stunning alpine scenery. Technical sections near summit require good scrambling skills." 
  "pristine")
```

## Security Considerations

- All climber data is publicly readable on the blockchain
- Ascents and reports cannot be deleted once recorded
- Achievement criteria are hardcoded to prevent gaming
- Token supply is capped to maintain scarcity
- Only report authors cannot endorse their own reports

## Development Roadmap

- [ ] Multi-signature peak verification system
- [ ] Advanced achievement tiers
- [ ] Route condition alerts
- [ ] Integration with GPS tracking devices
- [ ] NFT badges for major achievements
- [ ] DAO governance for peak validation

## Contributing

We welcome contributions from the climbing and blockchain communities! Please review our contribution guidelines and submit pull requests for:
- New achievement types
- Enhanced validation logic
- Additional metadata fields
- Performance optimizations
- Documentation improvements

## License

MIT License - see LICENSE file for details

## Support

For questions, bug reports, or feature requests:
- Open an issue on GitHub
- Join our Discord community
- Follow @PeakChain on Twitter

## Acknowledgments

Built with ❤️ for the global mountaineering community. Special thanks to all climbers who contribute their knowledge and experiences to help others explore the peaks safely.

---

**Disclaimer**: PeakChain is a digital logging platform. Always prioritize safety, check current conditions, and climb within your skill level. The platform does not replace professional guides, safety equipment, or proper training.
