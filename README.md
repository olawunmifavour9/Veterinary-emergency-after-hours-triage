# Veterinary Emergency After-Hours Triage

A blockchain-based animal care platform providing phone triage services, assessing emergency urgency, coordinating clinic referrals, and guiding pet owners through after-hours emergencies.

## Overview

This smart contract system manages veterinary emergency triage operations for after-hours animal care. It enables veterinary professionals to assess incoming emergency calls, determine urgency levels, coordinate referrals to appropriate emergency clinics, document case details, and ensure animals receive the appropriate level of care based on their condition.

## Features

### Core Functionality

- **Emergency Call Registration**: Record incoming emergency calls with owner and animal details
- **Triage Assessment**: Systematically evaluate symptoms and assign urgency levels
- **Urgency Classification**: Categorize cases (Critical, Urgent, Moderate, Minor)
- **Clinic Referral Coordination**: Match cases with appropriate emergency veterinary clinics
- **Case Documentation**: Maintain comprehensive records of all triage interactions
- **Guidance Provision**: Provide immediate care instructions to pet owners
- **Follow-up Tracking**: Monitor case outcomes and clinic admission status

### Triage Levels

1. **Critical** - Life-threatening emergencies requiring immediate veterinary intervention
2. **Urgent** - Serious conditions requiring prompt care within hours
3. **Moderate** - Concerning symptoms that should be evaluated soon
4. **Minor** - Non-emergency issues that can wait for regular clinic hours

## Smart Contract: `veterinary-triage-coordinator`

### Data Structures

- **Emergency Calls**: Owner information, animal details, presenting symptoms
- **Triage Assessments**: Symptom evaluation, urgency level, recommended action
- **Clinic Referrals**: Emergency clinic details, contact information, specialties
- **Case Records**: Complete documentation of triage process and outcomes
- **Guidance Instructions**: Home care instructions provided to owners

### Key Functions

#### Call Management
- `register-emergency-call` - Record new emergency call
- `update-call-status` - Track call progress
- `get-call-details` - Retrieve call information

#### Triage Assessment
- `perform-triage-assessment` - Evaluate symptoms and assign urgency
- `update-urgency-level` - Adjust urgency based on new information
- `document-symptoms` - Record presenting symptoms

#### Clinic Coordination
- `register-emergency-clinic` - Add emergency clinic to network
- `create-clinic-referral` - Match case to appropriate facility
- `confirm-clinic-admission` - Track successful referrals

#### Documentation
- `record-guidance-provided` - Document instructions given to owner
- `add-case-notes` - Add detailed case notes
- `generate-case-summary` - Create comprehensive case summary

### Access Control

- **Triage Coordinator**: Authorized to perform assessments and create referrals
- **System Administrator**: Manages clinic network and coordinator permissions
- **Read-only Access**: Emergency clinic partners can view referral information

## Use Cases

### After-Hours Emergency Call

1. Pet owner calls with emergency concern
2. Triage coordinator registers call with animal/owner details
3. Coordinator performs systematic symptom assessment
4. System assigns urgency level based on criteria
5. Coordinator provides immediate guidance
6. If needed, coordinator creates referral to emergency clinic
7. Case is documented and tracked through resolution

### Clinic Referral Process

1. Triage assessment indicates need for emergency care
2. System matches case with appropriate emergency clinic
3. Clinic receives referral details
4. Owner is given clinic contact information and directions
5. Coordinator provides transport guidance if critical
6. Clinic confirms admission
7. Outcome is recorded in case record

## Benefits

- **Standardized Triage**: Consistent assessment criteria across all calls
- **Appropriate Care Level**: Ensures animals receive right level of care
- **Reduced Unnecessary ER Visits**: Home care guidance for minor issues
- **Efficient Resource Use**: Optimizes emergency clinic capacity
- **Complete Documentation**: Detailed records for quality assurance
- **Owner Peace of Mind**: Professional guidance during stressful situations
- **Data Analytics**: Track call patterns, outcomes, and system performance

## Technical Requirements

- Stacks blockchain
- Clarity smart contracts
- Clarinet development environment

## Getting Started

### Prerequisites

```bash
# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.0.0/clarinet-1.0.0-x86_64-unknown-linux-gnu.tar.gz | tar xz
```

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/Veterinary-emergency-after-hours-triage.git

# Navigate to project directory
cd Veterinary-emergency-after-hours-triage

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Testing

The project includes comprehensive unit tests covering:

- Emergency call registration and tracking
- Triage assessment accuracy
- Urgency level assignment
- Clinic referral matching
- Case documentation completeness
- Access control enforcement

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/veterinary-triage-coordinator_test.ts
```

## Security Considerations

- Only authorized triage coordinators can perform assessments
- Call data includes privacy protections for owner information
- Clinic credentials are verified before network addition
- All case modifications are logged with timestamps
- Access controls prevent unauthorized data access

## Future Enhancements

- Integration with clinic availability systems
- Automated symptom-based urgency suggestions
- Telemedicine video consultation support
- Multi-language support for owner communication
- Analytics dashboard for call volume and outcomes
- Mobile app for coordinators
- SMS notifications for clinic referrals

## License

MIT License

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarity and Clarinet for the Stacks blockchain ecosystem.
