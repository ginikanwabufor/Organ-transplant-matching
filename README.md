# Organ Transplant Matching System

A decentralized healthcare coordination platform built on Stacks blockchain for matching organ donors with recipients based on medical compatibility, urgency levels, and geographic proximity.

## Overview

The Organ Transplant Matching System revolutionizes organ allocation by providing a transparent, immutable, and efficient solution for matching donors with recipients. By leveraging blockchain technology, this system ensures fairness in allocation, reduces corruption risks, maintains comprehensive audit trails, and coordinates complex logistics while respecting medical urgency and compatibility requirements.

## Key Features

### 1. **Donor Registration & Management**
- Register organ donors with medical profiles
- Track available organs with detailed specifications
- Maintain donor medical history and compatibility markers
- Support living and deceased donor registrations
- Track organ viability and preservation timelines

### 2. **Recipient Registration & Prioritization**
- Register transplant candidates with medical profiles
- Assign and update urgency scores based on medical condition
- Track waiting list position and duration
- Maintain recipient compatibility requirements
- Support priority adjustments based on medical updates

### 3. **Compatibility Matching**
- Blood type compatibility verification (ABO system)
- HLA (Human Leukocyte Antigen) matching
- Cross-match compatibility scoring
- Age and size compatibility factors
- Medical contraindication screening

### 4. **Urgency-Based Allocation**
- Priority scoring system (1-100 scale)
- Medical urgency levels (critical, high, moderate, stable)
- Time-on-waitlist consideration
- Geographic proximity factors
- Expedited matching for critical cases

### 5. **Logistics Coordination**
- Organ transport coordination
- Hospital and transplant center matching
- Geographic radius calculations
- Preservation time tracking
- Real-time status updates

### 6. **Outcome Tracking**
- Transplant success/failure recording
- Post-transplant monitoring
- Rejection tracking and management
- Long-term outcome analytics
- Quality assurance metrics

## Technical Architecture

### Smart Contract: `transplant-matcher`

The core contract manages all matching and coordination operations including:
- Donor and recipient registration with medical profiles
- Compatibility scoring and match generation
- Urgency-based prioritization algorithms
- Match acceptance and rejection workflow
- Logistics coordination and status tracking
- Outcome recording and analytics

### Data Structures

**Donor Records**
- Donor ID (principal)
- Organ type
- Blood type
- HLA markers
- Age and health metrics
- Location/hospital
- Availability status

**Recipient Records**
- Recipient ID (principal)
- Organ needed
- Blood type
- HLA requirements
- Urgency score
- Time on waitlist
- Medical status
- Location/hospital

**Match Records**
- Match ID
- Donor-Recipient pair
- Compatibility score
- Match timestamp
- Status (pending/accepted/rejected/completed)
- Logistics details

**Transplant Outcomes**
- Transplant ID
- Match reference
- Surgery date
- Success status
- Complications
- Follow-up data

## Use Cases

### For Healthcare Coordinators
- Automate matching process based on objective criteria
- Reduce administrative burden and human error
- Ensure compliance with allocation policies
- Provide real-time visibility into waitlist status
- Generate audit trails for regulatory compliance

### For Transplant Centers
- Access centralized donor pool
- Coordinate logistics efficiently
- Track outcomes and quality metrics
- Streamline communication between centers
- Reduce organ wastage through better coordination

### For Patients & Families
- Transparent waitlist position
- Fair allocation based on medical need
- Reduced waiting times through efficiency
- Trust in the allocation process
- Access to outcome statistics

### For Regulators & Auditors
- Verify fair allocation practices
- Audit matching decisions
- Track system-wide outcomes
- Ensure policy compliance
- Monitor quality metrics

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Node.js and npm (for testing tools)

### Installation

```bash
# Clone the repository
git clone https://github.com/ginikanwabufor/Organ-transplant-matching.git

# Navigate to project directory
cd Organ-transplant-matching

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test suite
clarinet test tests/transplant-matcher_test.ts
```

### Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet
clarinet deploy --testnet

# Deploy to Mainnet
clarinet deploy --mainnet
```

## Contract Functions

### Public Functions

- `register-donor`: Register a new organ donor with medical profile
- `register-recipient`: Register a transplant candidate
- `update-recipient-urgency`: Modify urgency score based on medical updates
- `generate-matches`: Find compatible donor-recipient pairs
- `accept-match`: Accept a proposed match (coordinator only)
- `reject-match`: Reject a match with reason
- `complete-transplant`: Mark transplant as completed
- `record-outcome`: Record transplant outcome and complications
- `update-logistics`: Update transport and coordination details
- `deactivate-donor`: Remove donor from active pool

### Read-Only Functions

- `get-donor-info`: Retrieve donor profile
- `get-recipient-info`: Retrieve recipient profile
- `get-match-details`: View match information
- `get-compatibility-score`: Calculate compatibility between donor-recipient
- `get-waitlist-position`: Check recipient's position on waitlist
- `get-active-donors`: List available donors for organ type
- `get-critical-recipients`: List recipients with highest urgency
- `get-transplant-outcome`: View outcome data

## Security & Privacy Considerations

- Protected health information (PHI) handled with privacy-preserving techniques
- Role-based access control (coordinators, hospitals, auditors)
- Medical data encrypted and minimized on-chain
- Donor-recipient anonymity preserved until match acceptance
- Audit logging for all sensitive operations
- Compliance with HIPAA and medical data regulations

## Matching Algorithm

The system uses a multi-factor scoring algorithm:

1. **Compatibility Score (50%)**: Blood type, HLA matching, cross-match results
2. **Urgency Score (30%)**: Medical urgency level, time-sensitive conditions
3. **Waitlist Time (10%)**: Time since registration
4. **Geographic Proximity (10%)**: Distance between donor and recipient hospitals

Matches are generated and ranked by combined score, with critical cases receiving priority.

## Regulatory Compliance

- Adheres to UNOS (United Network for Organ Sharing) guidelines
- Compliant with organ allocation policies
- Maintains required documentation and audit trails
- Supports regulatory reporting requirements
- Ensures equitable access and non-discrimination

## Roadmap

- [ ] Integration with national organ registries
- [ ] AI-powered outcome prediction models
- [ ] Real-time organ viability monitoring (IoT integration)
- [ ] Mobile app for coordinators and hospitals
- [ ] International cross-border matching capability
- [ ] Advanced HLA matching algorithms

## Contributing

Contributions are welcome! This project has the potential to save lives through improved organ allocation. Please read our contributing guidelines and submit pull requests for any enhancements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Ethical Considerations

This system is designed to enhance fairness and transparency in organ allocation. It should always be used in conjunction with medical expertise and ethical oversight. No automated system should replace human judgment in life-or-death medical decisions.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review documentation at [docs link]

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, enabling Bitcoin-secured decentralized applications for life-saving healthcare coordination.

**Note**: This is a prototype system for demonstration purposes. Any production deployment must undergo rigorous medical, legal, and ethical review.
