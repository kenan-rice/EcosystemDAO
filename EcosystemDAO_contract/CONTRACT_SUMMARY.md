# EcosystemDAO Smart Contract

## Overview
A comprehensive Clarity smart contract for ecosystem preservation governance on the Stacks blockchain. This contract enables stakeholder participation in protected zone designation through democratic voting and expert oracle validation.

## Key Features

### 1. Stakeholder Management
- **Registration System**: Users can register as stakeholders with voting power
- **Voting Power**: Each stakeholder has a weighted vote based on their voting power
- **Active Status**: Stakeholders can be active or inactive

### 2. Expert Oracle System
- **Oracle Registry**: Contract owner can add/remove expert oracles
- **Specialties**: Each oracle has a defined area of expertise
- **Validation Tracking**: System tracks number of validations per oracle
- **Active Management**: Oracles can be deactivated

### 3. Proposal System
- **Zone Designation Proposals**: Create proposals for new protected zones
- **Detailed Information**: Each proposal includes:
  - Zone name and location
  - Area in hectares
  - Description
  - Voting duration
  - Required expert validations
- **State Management**: Proposals track their lifecycle (active, approved, rejected, executed)

### 4. Voting Mechanism
- **Stakeholder Voting**: Active stakeholders can vote for or against proposals
- **Weighted Voting**: Votes are weighted by stakeholder's voting power
- **One Vote Per Stakeholder**: Prevents double voting
- **Time-Limited**: Voting periods are enforced
- **Quorum & Approval Thresholds**:
  - Quorum: 50% of total voting power must participate
  - Approval: 60% of votes cast must be in favor

### 5. Oracle Validation
- **Expert Review**: Oracles validate proposals with biodiversity scores
- **Comments System**: Oracles can add detailed comments
- **Approval Tracking**: Records whether oracle approves/rejects
- **Minimum Validations**: Proposals require minimum number of oracle validations

### 6. Protected Zones Registry
- **Zone Creation**: Approved proposals create protected zones
- **Comprehensive Data**: Tracks name, location, area, biodiversity score
- **Status Tracking**: Monitors protection status
- **Proposal Linkage**: Links zones back to their originating proposal

## Main Functions

### Public Functions
1. `register-stakeholder` - Register as a voting stakeholder
2. `add-expert-oracle` - Add new expert oracle (owner only)
3. `remove-expert-oracle` - Deactivate oracle (owner only)
4. `create-proposal` - Create new zone designation proposal
5. `vote-on-proposal` - Cast vote on active proposal
6. `validate-proposal` - Oracle validation of proposal
7. `execute-proposal` - Finalize voting and create zone if approved
8. `update-voting-power` - Update stakeholder's voting power

### Read-Only Functions
1. `get-proposal` - Retrieve proposal details
2. `get-protected-zone` - Get zone information
3. `get-stakeholder` - Check stakeholder status
4. `get-oracle` - View oracle information
5. `get-vote` - Check individual vote
6. `get-oracle-validation` - View oracle's validation
7. `get-proposal-count` - Total proposals created
8. `get-protected-zone-count` - Total zones protected
9. `get-oracle-count` - Total oracles registered

## Error Codes
- `u100` - Not authorized
- `u101` - Already voted
- `u102` - Proposal not found
- `u103` - Proposal expired
- `u104` - Proposal not active
- `u105` - Invalid oracle
- `u106` - Already oracle
- `u107` - Not oracle
- `u108` - Oracle already validated
- `u109` - Insufficient votes
- `u110` - Zone already exists
- `u111` - Zone not found

## Governance Flow

1. **Stakeholder Registration**: Users register with voting power
2. **Oracle Setup**: Contract owner adds expert oracles
3. **Proposal Creation**: Stakeholder creates zone designation proposal
4. **Community Voting**: Stakeholders cast weighted votes
5. **Expert Validation**: Oracles review and validate with biodiversity assessment
6. **Execution**: After voting period, proposal is executed
7. **Zone Creation**: If approved, protected zone is registered

## Security Features
- Owner-only oracle management
- Active status checks for participants
- Double-voting prevention
- Voting period enforcement
- Minimum validation requirements
- Quorum and approval thresholds

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Contains informational warnings about unchecked data (expected for governance parameters)

## Version
1.0.0 - Initial implementation
