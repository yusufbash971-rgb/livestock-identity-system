
## Overview

This system provides immutable on-chain records for livestock animals, tracking their ownership, medical history, and verification status. Each animal receives a unique blockchain-based identity that cannot be forged or tampered with.

## Core Features

- **Animal Registration**: Register livestock with unique identifiers, breed, birth date, and DNA markers
- **Ownership Tracking**: Transparent ownership transfers with complete historical records
- **Vaccination Records**: Immutable vaccination history with veterinarian verification
- **Health Status Monitoring**: Track medical examinations and health certifications
- **Theft Prevention**: Verify legitimate ownership before transactions
- **Veterinarian Authorization**: Only authorized vets can update medical records
- **Location Tracking**: Record livestock location changes for audit trails
- **Breeding Records**: Track lineage and breeding history
- **Death Certificates**: Issue on-chain death certificates for livestock

## Smart Contract Architecture

The system uses a single comprehensive contract managing all livestock identity operations:

- Animal registry with unique ID generation
- Ownership transfer mechanisms with verification
- Medical record management system
- Veterinarian authorization framework
- Query functions for verification and auditing

## Usage

### Register an Animal
Owners can register new livestock with complete identification details including physical markers and DNA data.

### Transfer Ownership
Secure ownership transfers require current owner authorization and create permanent audit trails.

### Record Vaccinations
Authorized veterinarians log vaccination events with vaccine type, batch number, and administration date.

### Verify Identity
Anyone can verify animal ownership and vaccination status using the animal's unique identifier.

## Security Model

- Only registered owners can initiate ownership transfers
- Only authorized veterinarians can add medical records
- All changes are immutable and timestamped
- Multi-factor verification prevents fraudulent registrations

## Development

Built with Clarity smart contract language on Stacks blockchain.

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity syntax

### Commands
```bash
clarinet check        # Validate contract syntax
clarinet test        # Run test suite
clarinet console     # Interactive REPL environment
```

## License

MIT License
