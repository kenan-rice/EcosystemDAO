# EcosystemDAO

A decentralized governance platform for ecosystem preservation built on the Stacks blockchain. EcosystemDAO enables stakeholders to democratically propose, vote on, and establish protected conservation zones through transparent governance and expert validation.

## Overview

EcosystemDAO combines democratic stakeholder participation with expert oracle validation to create a robust framework for ecosystem conservation decisions. The platform allows communities to designate and protect biodiversity zones while ensuring scientific rigor through expert review.

## Features

### Stakeholder Governance
- Weighted voting system based on stakeholder participation
- Self-registration with customizable voting power
- Active status management for participant accountability
- Transparent vote tracking and audit trail

### Expert Oracle Network
- Specialized expert validation system
- Domain-specific oracle assignments (ecology, biodiversity, conservation)
- Track record of oracle validations and performance
- Contract owner-managed oracle registry for quality control

### Democratic Proposal System
- Community-driven zone designation proposals
- Comprehensive zone documentation (name, location, area, biodiversity metrics)
- Configurable voting periods and validation requirements
- Four-state proposal lifecycle: Active, Approved, Rejected, Executed

### Protected Zone Registry
- Immutable record of approved conservation zones
- Detailed zone metadata including area (hectares) and biodiversity scores
- Linkage to originating proposals for full transparency
- Protection status tracking

### Robust Voting Mechanism
- Quorum requirement: 50% of total voting power
- Approval threshold: 60% of votes cast
- Time-bound voting periods with automatic expiration
- Prevention of double-voting
- Weighted vote aggregation

### Validation Requirements
- Mandatory expert oracle review before execution
- Biodiversity scoring system
- Oracle commentary and feedback mechanism
- Configurable minimum validation thresholds

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity 3.0
- **Epoch**: Latest

### Contract Details
- **Contract Name**: EcosystemDAO
- **Version**: 1.0.0
- **License**: Open Source

### Key Parameters
- Quorum Threshold: 5000 basis points (50%)
- Approval Threshold: 6000 basis points (60%)
- Proposal States: Active (1), Approved (2), Rejected (3), Executed (4)

### Error Codes
| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required authorization |
| u101 | ERR-ALREADY-VOTED | Stakeholder has already voted on proposal |
| u102 | ERR-PROPOSAL-NOT-FOUND | Proposal ID does not exist |
| u103 | ERR-PROPOSAL-EXPIRED | Voting period has ended |
| u104 | ERR-PROPOSAL-NOT-ACTIVE | Proposal is not in active state |
| u105 | ERR-INVALID-ORACLE | Oracle is not registered or inactive |
| u106 | ERR-ALREADY-ORACLE | Principal is already registered as oracle |
| u107 | ERR-NOT-ORACLE | Principal is not a registered oracle |
| u108 | ERR-ORACLE-ALREADY-VALIDATED | Oracle has already validated this proposal |
| u109 | ERR-INSUFFICIENT-VOTES | Insufficient validations or votes |
| u110 | ERR-ZONE-ALREADY-EXISTS | Protected zone already exists |
| u111 | ERR-ZONE-NOT-FOUND | Protected zone ID not found |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- Node.js v18 or higher (for testing)
- npm or yarn package manager

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd EcosystemDAO
```

2. Install dependencies:
```bash
cd EcosystemDAO_contract
npm install
```

3. Verify contract compilation:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Register as a Stakeholder

```clarity
(contract-call? .EcosystemDAO register-stakeholder u1000)
```

Register with 1000 voting power units. Only new addresses can register.

### Create a Conservation Proposal

```clarity
(contract-call? .EcosystemDAO create-proposal
  u"Amazon Rainforest Reserve"
  u"Northern Brazil, coordinates: -3.4653, -62.2159"
  u50000
  u"Critical biodiversity hotspot with endangered species habitat"
  u1440
  u3
)
```

Creates a proposal for a 50,000 hectare zone with a 1440 block voting period requiring 3 oracle validations.

### Vote on a Proposal

```clarity
(contract-call? .EcosystemDAO vote-on-proposal u1 true)
```

Cast a vote in favor of proposal #1. Vote weight is determined by stakeholder's voting power.

### Oracle Validation

```clarity
(contract-call? .EcosystemDAO validate-proposal
  u1
  true
  u85
  u"High biodiversity value. Habitat for 3 endangered species. Recommend protection."
)
```

Oracle validates proposal #1 with approval, biodiversity score of 85, and expert commentary.

### Execute Proposal

```clarity
(contract-call? .EcosystemDAO execute-proposal u1)
```

Finalizes voting after the voting period ends. Creates a protected zone if approved.

### Update Voting Power

```clarity
(contract-call? .EcosystemDAO update-voting-power u1500)
```

Update your voting power to 1500 units (stakeholder only).

## Contract Functions Documentation

### Public Functions

#### register-stakeholder
```clarity
(define-public (register-stakeholder (voting-power uint)))
```
Registers the caller as a stakeholder with specified voting power.
- **Parameters**: `voting-power` - Initial voting weight
- **Returns**: `(ok true)` on success
- **Errors**: ERR-NOT-AUTHORIZED if already registered

#### add-expert-oracle
```clarity
(define-public (add-expert-oracle (oracle principal) (specialty (string-ascii 100))))
```
Adds a new expert oracle to the system (contract owner only).
- **Parameters**:
  - `oracle` - Principal address of the expert
  - `specialty` - Area of expertise (e.g., "Marine Biology", "Forest Ecology")
- **Returns**: `(ok true)` on success
- **Errors**: ERR-NOT-AUTHORIZED, ERR-ALREADY-ORACLE

#### remove-expert-oracle
```clarity
(define-public (remove-expert-oracle (oracle principal)))
```
Deactivates an oracle (contract owner only).
- **Parameters**: `oracle` - Principal address to deactivate
- **Returns**: `(ok true)` on success
- **Errors**: ERR-NOT-AUTHORIZED, ERR-NOT-ORACLE

#### create-proposal
```clarity
(define-public (create-proposal
  (zone-name (string-utf8 100))
  (zone-location (string-utf8 200))
  (area-hectares uint)
  (description (string-utf8 500))
  (voting-duration uint)
  (required-validations uint)))
```
Creates a new protected zone designation proposal.
- **Parameters**:
  - `zone-name` - Name of the proposed zone
  - `zone-location` - Geographic coordinates or description
  - `area-hectares` - Size in hectares
  - `description` - Detailed proposal description
  - `voting-duration` - Duration in blocks
  - `required-validations` - Minimum oracle validations needed
- **Returns**: `(ok proposal-id)` on success
- **Errors**: ERR-NOT-AUTHORIZED

#### vote-on-proposal
```clarity
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool)))
```
Casts a weighted vote on an active proposal.
- **Parameters**:
  - `proposal-id` - ID of proposal to vote on
  - `vote-for` - true for yes, false for no
- **Returns**: `(ok true)` on success
- **Errors**: ERR-PROPOSAL-NOT-FOUND, ERR-ALREADY-VOTED, ERR-PROPOSAL-EXPIRED, ERR-PROPOSAL-NOT-ACTIVE, ERR-NOT-AUTHORIZED

#### validate-proposal
```clarity
(define-public (validate-proposal
  (proposal-id uint)
  (approved bool)
  (biodiversity-score uint)
  (comments (string-utf8 500))))
```
Oracle validation with biodiversity assessment.
- **Parameters**:
  - `proposal-id` - Proposal to validate
  - `approved` - Oracle's approval decision
  - `biodiversity-score` - Numeric biodiversity rating
  - `comments` - Expert commentary
- **Returns**: `(ok true)` on success
- **Errors**: ERR-PROPOSAL-NOT-FOUND, ERR-INVALID-ORACLE, ERR-ORACLE-ALREADY-VALIDATED, ERR-PROPOSAL-NOT-ACTIVE

#### execute-proposal
```clarity
(define-public (execute-proposal (proposal-id uint)))
```
Finalizes proposal voting and creates protected zone if approved.
- **Parameters**: `proposal-id` - Proposal to execute
- **Returns**: `(ok zone-id)` if approved, `(ok u0)` if rejected
- **Errors**: ERR-PROPOSAL-NOT-FOUND, ERR-PROPOSAL-NOT-ACTIVE, ERR-INSUFFICIENT-VOTES

#### update-voting-power
```clarity
(define-public (update-voting-power (new-power uint)))
```
Updates caller's voting power.
- **Parameters**: `new-power` - New voting weight
- **Returns**: `(ok true)` on success
- **Errors**: ERR-NOT-AUTHORIZED

### Read-Only Functions

#### get-proposal
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Retrieves complete proposal data.

#### get-protected-zone
```clarity
(define-read-only (get-protected-zone (zone-id uint)))
```
Retrieves protected zone information.

#### get-stakeholder
```clarity
(define-read-only (get-stakeholder (stakeholder principal)))
```
Retrieves stakeholder registration data.

#### get-oracle
```clarity
(define-read-only (get-oracle (oracle principal)))
```
Retrieves oracle registration and statistics.

#### get-vote
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Retrieves individual vote details.

#### get-oracle-validation
```clarity
(define-read-only (get-oracle-validation (proposal-id uint) (oracle principal)))
```
Retrieves oracle's validation for a proposal.

#### get-proposal-count
```clarity
(define-read-only (get-proposal-count))
```
Returns total number of proposals created.

#### get-protected-zone-count
```clarity
(define-read-only (get-protected-zone-count))
```
Returns total number of protected zones established.

#### get-oracle-count
```clarity
(define-read-only (get-oracle-count))
```
Returns total number of registered oracles.

## Deployment Guide

### Local Development Network

1. Start Clarinet console:
```bash
cd EcosystemDAO_contract
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .EcosystemDAO register-stakeholder u1000)
```

### Testnet Deployment

1. Configure deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contracts check
```

### Mainnet Deployment

1. Audit the contract thoroughly
2. Update configuration for mainnet
3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. Initialize contract owner and first oracles:
```clarity
(contract-call? .EcosystemDAO add-expert-oracle 'SP... "Conservation Biology")
```

## Governance Workflow

1. **Initialization**
   - Contract owner deploys EcosystemDAO
   - Owner registers initial expert oracles
   - Community members register as stakeholders

2. **Proposal Creation**
   - Stakeholder identifies zone for protection
   - Creates detailed proposal with location and metrics
   - Sets voting duration and validation requirements

3. **Community Voting**
   - Active stakeholders review proposal
   - Cast weighted votes during voting period
   - Votes are immutably recorded on-chain

4. **Expert Validation**
   - Oracles review proposal independently
   - Provide biodiversity assessments and scores
   - Submit validation with expert commentary

5. **Proposal Execution**
   - After voting period ends, anyone can execute
   - System checks quorum and approval thresholds
   - Verifies minimum oracle validations received

6. **Zone Creation**
   - If approved, protected zone is created
   - Zone data is permanently recorded
   - Status is set to "protected"
   - Proposal state updated to approved

## Testing

### Run All Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode for Development
```bash
npm run test:watch
```

### Manual Testing in Console

Start the Clarinet console:
```bash
clarinet console
```

Test stakeholder registration:
```clarity
(contract-call? .EcosystemDAO register-stakeholder u500)
(contract-call? .EcosystemDAO get-stakeholder tx-sender)
```

Test proposal creation:
```clarity
(contract-call? .EcosystemDAO create-proposal
  u"Test Zone"
  u"Test Location"
  u1000
  u"Test description"
  u100
  u2)
```

## Security Considerations

### Access Control
- Oracle management restricted to contract owner
- Stakeholder registration is permissionless but one-time
- Voting and validation require active status
- Proposal execution available to anyone after voting period

### Vote Integrity
- Double-voting prevention through map-based tracking
- Immutable vote records
- Weighted voting based on pre-registered power
- Time-locked voting periods

### Oracle Validation
- One validation per oracle per proposal
- Active oracle status required
- Validation count tracking for accountability
- Minimum validation threshold enforcement

### Economic Security
- Quorum requirements prevent minority rule
- Approval thresholds ensure strong consensus
- Voting power model allows for stakeholder weighting
- No token transfers or financial risks in core contract

### Known Limitations
- `calculate-total-voting-power` uses placeholder value
  - Production deployment should implement dynamic calculation
  - Current implementation returns fixed u100000
  - Affects quorum calculation accuracy

### Best Practices
- Thoroughly test all proposal parameters before creation
- Ensure adequate oracle coverage for validation requirements
- Set appropriate voting durations for community participation
- Regular oracle performance review and management
- Consider implementing time-locks for critical operations

### Audit Status
- Contract compiles successfully with Clarity 3.0
- Contains expected informational warnings for unchecked governance parameters
- Recommended: Third-party security audit before mainnet deployment

## Development

### Project Structure
```
EcosystemDAO/
├── README.md
└── EcosystemDAO_contract/
    ├── contracts/
    │   └── EcosystemDAO.clar
    ├── tests/
    ├── settings/
    ├── Clarinet.toml
    ├── package.json
    └── vitest.config.js
```

### Adding Features

To extend the contract:

1. Modify the contract in `contracts/EcosystemDAO.clar`
2. Add corresponding tests
3. Run `clarinet check` to verify syntax
4. Execute tests with `npm test`
5. Update documentation

### Contributing

Contributions are welcome! Please:
- Follow Clarity best practices
- Add tests for new features
- Update documentation
- Ensure all tests pass before submitting

## Use Cases

### Conservation Organizations
- Democratic zone designation decisions
- Transparent governance for stakeholders
- Expert validation of conservation priorities
- Permanent record of protected areas

### Indigenous Communities
- Community-led conservation initiatives
- Traditional knowledge integration via oracle system
- Participatory decision-making
- Land protection documentation

### Environmental NGOs
- Multi-stakeholder collaboration platform
- Scientific rigor through expert validation
- Blockchain-based transparency
- Immutable conservation records

### Research Institutions
- Biodiversity hotspot prioritization
- Data collection on protected zones
- Collaborative conservation planning
- Long-term monitoring framework

## Roadmap

### Version 1.0.0 (Current)
- Core governance functionality
- Stakeholder and oracle systems
- Proposal and voting mechanisms
- Protected zone registry

### Future Enhancements
- Dynamic voting power calculation
- Token-based governance integration
- Multi-signature oracle requirements
- Zone status updates and monitoring
- Integration with GIS mapping systems
- Carbon credit linkage
- Biodiversity metric standardization
- DAO treasury management

## License

Open Source - See LICENSE file for details

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation
- Consult Clarity language documentation
- Join the Stacks developer community

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed for ecosystem preservation and democratic environmental governance.

---

**Version**: 1.0.0
**Last Updated**: 2026-02-15
**Clarity Version**: 3.0
**Blockchain**: Stacks
