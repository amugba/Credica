# Credica - Scholarly Achievement System

A comprehensive academic contribution tracking system for educational DAOs built on the Stacks blockchain. AcademyHub gamifies scholarly activities by tracking research publications, study participation, and peer reviews while rewarding contributors with academic credits.

## 🎓 Overview

Credica creates a decentralized academic ecosystem where scholars can:
- Publish research and earn credits
- Conduct studies on existing research
- Receive peer reviews and faculty recommendations
- Track their academic achievements on-chain
- Participate in a merit-based reward system

## 📋 Features

### Core Functionality
- **Scholar Enrollment**: Join the academic network
- **Research Publishing**: Submit and track research publications
- **Study Participation**: Conduct studies on published research
- **Peer Review System**: Administrative review and validation
- **Recommendation System**: Faculty and peer endorsements
- **Credit Decay System**: Time-based credit adjustments to encourage activity

### Academic Metrics Tracked
- Academic credits (with decay mechanism)
- Research publications count
- Studies conducted
- Thesis completions
- Peer review scores
- Study participation rates
- Faculty recommendations

## 🏗️ Smart Contract Architecture

### Data Structures

#### Scholar Records
```clarity
{
    academic-credits: uint,
    research-published: uint,
    studies-conducted: uint,
    last-submission: uint,
    thesis-completed: uint,
    peer-reviewed: uint,
    study-participation-rate: uint,
    faculty-recommendations: uint
}
```

#### Research Database
```clarity
{
    creator: principal,
    status: string-ascii,
    study-count: uint,
    created-at: uint
}
```

#### Academic Rewards System
- **Research**: 10 base credits, 2x multiplier, 5 minimum threshold
- **Study**: 5 base credits, 1x multiplier, 10 minimum threshold  
- **Thesis**: 15 base credits, 3x multiplier, 3 minimum threshold

## 🚀 Getting Started

### Prerequisites
- Stacks blockchain wallet
- Access to a Stacks node or testnet
- Clarity development environment (optional for deployment)

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deploying address automatically becomes the `dean` (administrator)
3. Initialize with default reward parameters (already set in contract)

### Basic Usage

#### 1. Enroll as a Scholar
```clarity
(contract-call? .academyhub enroll-scholar)
```

#### 2. Publish Research
```clarity
(contract-call? .academyhub publish-research u12345)
```

#### 3. Conduct a Study
```clarity
(contract-call? .academyhub conduct-study u12345)
```

#### 4. Check Your Credits
```clarity
(contract-call? .academyhub get-current-credits 'SP1ABC...)
```

## 📊 Credit System

### Credit Calculation
Credits are calculated using a weighted system:
- **Base Credits**: Defined per activity type
- **Multiplier**: Applied based on activity type
- **Activity Bonus**: 2x bonus if you have >10 completed activities
- **Participation Bonus**: 50 credits if participation rate >75%
- **Review Bonus**: 25 credits per peer review received

### Credit Decay
To encourage ongoing participation, credits decay over time:
- Decay starts after 1000 blocks of inactivity
- Minimum of 10% of original credits retained
- Participation and review bonuses help offset decay

## 👨‍🎓 User Roles

### Scholars
- Enroll in the system
- Publish research
- Conduct studies
- Recommend other scholars
- Build academic reputation

### Dean (Administrator)
- Update research status (published/rejected)
- Adjust reward parameters
- Manage system settings
- Award bonus credits for peer reviews

## 🔧 Administrative Functions

### Update Research Status
```clarity
(contract-call? .academyhub update-research-status u12345 "published")
```

### Adjust Reward Parameters
```clarity
(contract-call? .academyhub adjust-reward-parameters "research" u15 u3 u3)
```

## 📖 API Reference

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `enroll-scholar` | Register as a new scholar | None |
| `publish-research` | Submit new research | `research-id` |
| `conduct-study` | Participate in existing research | `research-id` |
| `update-research-status` | Admin: Update research status | `research-id`, `new-status` |
| `recommend-scholar` | Endorse another scholar | `scholar` principal |
| `adjust-reward-parameters` | Admin: Modify reward settings | `study-type`, `base-credits`, `multiplier`, `minimum-threshold` |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-scholar-records` | Get scholar's complete record | Scholar data map |
| `get-research-data` | Get research information | Research data map |
| `get-academic-rewards` | Get reward parameters | Reward configuration |
| `get-current-credits` | Get scholar's current credits (with decay) | Credit amount |

## ⚠️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Admin only operation |
| u101 | Scholar not found |
| u102 | Access denied |
| u103 | Invalid credits |
| u104 | Invalid parameter |
| u105 | Scholar already enrolled |
| u106 | Scholar not enrolled |
| u107 | Reward data not found |
| u108 | Research not found |
| u109 | Creator data not found |
| u110 | Recipient not found |
| u111 | Invalid research ID |
| u112 | Invalid study type |

## 🛡️ Security Features

- **Input Validation**: All inputs are validated against defined limits
- **Access Control**: Admin functions restricted to dean
- **Duplicate Prevention**: Prevents duplicate research IDs and scholar enrollment
- **Parameter Limits**: Maximum values for research IDs (1M) and credit points (1K)

## 🎯 Use Cases

### Educational DAOs
- Track member contributions
- Reward active researchers
- Build reputation systems
- Facilitate peer review processes

### Academic Institutions
- Gamify research participation
- Track student/faculty achievements
- Create merit-based incentives
- Build transparent evaluation systems

### Research Communities
- Decentralized research validation
- Collaborative study tracking
- Peer recommendation networks
- Achievement-based governance

## 🔮 Future Enhancements

- NFT-based achievement badges
- Cross-institution compatibility
- Advanced analytics dashboard
- Integration with academic journals
- Governance token distribution
- Multi-disciplinary subject tracking