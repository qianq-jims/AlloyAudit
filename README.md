# AlloyAudit

A Clarity smart contract for the Stacks blockchain that tokenizes precious metal purity and origin data, providing on-chain certification and a transparent derivative of quality through NFT-based certifications.

## Overview

AlloyAudit enables the digital certification of precious metals (gold, silver, platinum, and palladium) by creating immutable, verifiable records of their purity, weight, origin, and provenance on the blockchain. Each certification is represented as a non-fungible token (NFT) that can be transferred while maintaining a complete ownership history.

## Features

- **NFT-Based Certifications**: Each precious metal certificate is represented as a unique NFT
- **Multi-Metal Support**: Supports gold, silver, platinum, and palladium certification
- **Purity Tracking**: Records purity in basis points (0-10000 = 0-100%) with precision up to 0.01%
- **Weight Documentation**: Tracks weight in grams with decimal precision (multiplied by 1000)
- **Origin Verification**: Stores origin location and batch ID for full traceability
- **Authorized Certifiers**: Role-based access control for authorized certifiers
- **Ownership History**: Complete provenance tracking for each certificate
- **Quality Scoring**: Calculated quality score based on purity and verification status
- **Verification System**: Certifiers can update verification status of certificates

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Token Standard**: Non-Fungible Token (NFT)
- **Contract Version**: 1.0.0

### Supported Metal Types

- `METAL-GOLD` (u1): Gold
- `METAL-SILVER` (u2): Silver
- `METAL-PLATINUM` (u3): Platinum
- `METAL-PALLADIUM` (u4): Palladium

### Data Structures

**Certificate Metadata**:
- `metal-type`: Type of precious metal (uint)
- `purity`: Purity in basis points (0-10000)
- `weight`: Weight in grams * 1000 for decimal precision
- `origin`: Geographic origin (string-ascii 50)
- `certifier`: Principal address of certifying authority
- `timestamp`: Block height when certified
- `batch-id`: Manufacturing batch identifier (string-ascii 50)
- `verified`: Verification status (bool)

**Certificate History**:
- Tracks up to 50 ownership transfers per certificate
- Records owner principal and timestamp for each transfer

**Certifier Status**:
- `authorized`: Authorization status (bool)
- `certificates-issued`: Total certificates issued by certifier (uint)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- Node.js v16+ (for development tools)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AlloyAudit
```

2. Navigate to the contract directory:
```bash
cd AlloyAudit_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Adding an Authorized Certifier

Only the contract owner can authorize certifiers:

```clarity
(contract-call? .AlloyAudit add-certifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Issuing a Certificate

Authorized certifiers can issue certificates for precious metals:

```clarity
(contract-call? .AlloyAudit issue-certificate
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
    u1                                          ;; metal-type (GOLD)
    u9999                                       ;; purity (99.99%)
    u1000000                                    ;; weight (1000 grams)
    "Perth Mint, Australia"                     ;; origin
    "BATCH-2024-001"                            ;; batch-id
)
```

### Transferring a Certificate

Certificate owners can transfer their NFTs to new owners:

```clarity
(contract-call? .AlloyAudit transfer-certificate
    u1                                          ;; certificate-id
    tx-sender                                   ;; current owner
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; new owner
)
```

### Querying Certificate Details

Read certificate information:

```clarity
(contract-call? .AlloyAudit get-certificate u1)
```

### Checking Purity

Get the purity of a specific certificate:

```clarity
(contract-call? .AlloyAudit get-purity u1)
```

### Viewing Certificate History

Retrieve the complete ownership history:

```clarity
(contract-call? .AlloyAudit get-certificate-history u1)
```

### Calculating Quality Score

Get the quality score (purity + verification bonus):

```clarity
(contract-call? .AlloyAudit get-quality-score u1)
```

## Contract Functions

### Public Functions

#### `add-certifier`
Authorizes a new certifier (owner only).
- **Parameters**: `certifier` (principal)
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### `remove-certifier`
Removes certifier authorization (owner only).
- **Parameters**: `certifier` (principal)
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### `issue-certificate`
Issues a new precious metal certificate.
- **Parameters**:
  - `recipient` (principal): Certificate recipient
  - `metal-type` (uint): Type of metal (1-4)
  - `purity` (uint): Purity in basis points (0-10000)
  - `weight` (uint): Weight in grams * 1000
  - `origin` (string-ascii 50): Geographic origin
  - `batch-id` (string-ascii 50): Batch identifier
- **Returns**: `(response uint uint)` - Certificate ID
- **Access**: Contract owner or authorized certifiers

#### `transfer-certificate`
Transfers certificate ownership.
- **Parameters**:
  - `certificate-id` (uint): Certificate to transfer
  - `sender` (principal): Current owner
  - `recipient` (principal): New owner
- **Returns**: `(response bool uint)`
- **Access**: Certificate owner

#### `update-verification`
Updates certificate verification status.
- **Parameters**:
  - `certificate-id` (uint): Certificate to update
  - `verified` (bool): New verification status
- **Returns**: `(response bool uint)`
- **Access**: Original certifier or contract owner

### Read-Only Functions

#### `get-certificate`
Retrieves complete certificate metadata.
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response (optional {...}) uint)`

#### `get-certificate-owner`
Gets the current owner of a certificate.
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response (optional principal) uint)`

#### `get-certificate-history`
Retrieves ownership history.
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response (optional (list 50 {...})) uint)`

#### `get-certifier-status`
Gets certifier authorization status and statistics.
- **Parameters**: `certifier` (principal)
- **Returns**: `(response (optional {...}) uint)`

#### `is-authorized-certifier`
Checks if an address is an authorized certifier.
- **Parameters**: `certifier` (principal)
- **Returns**: `(response bool uint)`

#### `get-last-certificate-id`
Returns the ID of the most recently issued certificate.
- **Returns**: `(response uint uint)`

#### `get-quality-score`
Calculates quality score (purity + verification bonus).
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response uint uint)`

#### `get-purity`
Gets certificate purity in basis points.
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response uint uint)`

#### `get-origin`
Gets certificate origin location.
- **Parameters**: `certificate-id` (uint)
- **Returns**: `(response (string-ascii 50) uint)`

## Error Codes

- `u100` - `err-owner-only`: Function restricted to contract owner
- `u101` - `err-not-found`: Certificate not found
- `u102` - `err-not-authorized`: Caller not authorized for action
- `u103` - `err-already-exists`: Resource already exists
- `u104` - `err-invalid-purity`: Purity value exceeds maximum (10000)
- `u105` - `err-invalid-weight`: Weight must be greater than zero

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `AlloyAudit_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `AlloyAudit_contract/settings/Mainnet.toml`

2. Ensure adequate STX balance for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer

### Post-Deployment Steps

1. **Authorize Initial Certifiers**: Call `add-certifier` for each trusted certifying authority
2. **Test Certificate Issuance**: Issue a test certificate to verify functionality
3. **Monitor Contract Activity**: Set up event monitoring for certificate issuance and transfers
4. **Document Contract Address**: Record deployed contract address for frontend integration

## Security Considerations

### Access Control

- Only the contract owner can add or remove authorized certifiers
- Only authorized certifiers can issue new certificates
- Only certificate owners can transfer their certificates
- Only the original certifier or contract owner can update verification status

### Data Validation

- Purity values are validated to be between 0 and 10000 basis points
- Weight must be greater than zero
- Certificate ownership is verified before transfers
- Certifier authorization is checked before certificate issuance

### Best Practices

1. **Certifier Management**: Regularly audit authorized certifiers and remove inactive or compromised accounts
2. **Verification Status**: Implement off-chain verification processes before updating on-chain status
3. **Data Accuracy**: Ensure all metadata is accurate before certificate issuance (immutable once created)
4. **Private Key Security**: Protect certifier private keys with hardware wallets or multi-signature schemes
5. **History Limits**: Monitor certificate history length (max 50 transfers); plan for edge cases
6. **Batch ID Uniqueness**: Implement off-chain processes to ensure batch IDs are unique and traceable

### Known Limitations

- Certificate metadata cannot be modified after issuance (except verification status)
- Maximum 50 ownership transfers per certificate
- String fields limited to 50 ASCII characters
- No built-in mechanism for certificate revocation (use verification status as workaround)

## Development

### Project Structure

```
AlloyAudit/
├── AlloyAudit_contract/
│   ├── contracts/
│   │   └── AlloyAudit.clar        # Main contract
│   ├── settings/
│   │   ├── Devnet.toml            # Devnet configuration
│   │   ├── Testnet.toml           # Testnet configuration
│   │   └── Mainnet.toml           # Mainnet configuration
│   ├── Clarinet.toml              # Project configuration
│   ├── package.json               # Node dependencies
│   └── tsconfig.json              # TypeScript config
└── README.md                      # This file
```

### Testing

Create test files in `AlloyAudit_contract/tests/`:

```bash
clarinet test
```

### Local Development

Start a local Clarinet console:

```bash
cd AlloyAudit_contract
clarinet console
```

## Use Cases

1. **Bullion Dealers**: Certify gold, silver, platinum bars and coins
2. **Jewelry Manufacturers**: Document precious metal purity in finished goods
3. **Mining Companies**: Provide origin certification for mined metals
4. **Refineries**: Issue purity certificates for refined precious metals
5. **Investment Platforms**: Enable fractional ownership with verified metal backing
6. **Supply Chain**: Track precious metals from mine to market
7. **Insurance**: Provide immutable proof of metal quality and value
8. **Regulatory Compliance**: Meet transparency requirements for precious metal trading

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

[Specify your license here]

## Contact

[Add contact information or links to project resources]

## Acknowledgments

Built with Clarity on the Stacks blockchain for transparent, immutable precious metal certification.
