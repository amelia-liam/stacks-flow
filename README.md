# StacksFlow Protocol

[![Clarity Version](https://img.shields.io/badge/Clarity-v3-blue.svg)](https://clarity-lang.org/)
[![License](https://img.shields.io/badge/License-ISC-green.svg)](./LICENSE)
[![Test Status](https://img.shields.io/badge/Tests-Passing-brightgreen.svg)](./tests/)

## Overview

StacksFlow is a next-generation payment channel protocol that bridges Bitcoin's battle-tested security with Stacks' expressive smart contract capabilities. The protocol enables bidirectional, off-chain payment channels with Lightning Network compatibility, providing a foundation for scalable, non-custodial financial applications.

### Key Innovations

- **Bitcoin Block Height Synchronization**: Dispute timeouts anchored to Bitcoin blocks for enhanced security
- **ECDSA secp256k1 Signature Validation**: Full Bitcoin cryptographic compatibility for seamless interoperability
- **Atomic Multi-Party Settlement**: Coordinated channel closures across networks
- **Penalty-Based Security Model**: Economic incentives to prevent malicious behavior
- **Lightning Network Compatibility**: Seamless cross-protocol routing capabilities
- **Non-custodial Architecture**: Complete user sovereignty over funds

## Architecture

### Core Components

#### 1. Channel State Management

The protocol maintains a comprehensive channel registry using Bitcoin's UTXO model inspiration:

```clarity
(define-map stacks-flow-channels
  {
    channel-id: (buff 32),      ;; SHA256 hash from participant pubkeys
    initiator: principal,       ;; Channel creator
    counterparty: principal,    ;; Channel recipient
  }
  {
    total-capacity: uint,       ;; Total channel liquidity (microSTX)
    initiator-balance: uint,    ;; Creator's balance allocation
    counterparty-balance: uint, ;; Recipient's balance allocation
    channel-active: bool,       ;; Operational status
    settlement-height: uint,    ;; Bitcoin block height for disputes
    state-nonce: uint,         ;; Replay attack prevention
  }
)
```

#### 2. Security Constants

```clarity
(define-constant MAX-BALANCE u1000000000000)  ;; 1 million STX in microSTX
(define-constant MIN-BALANCE u0)
(define-constant PROTOCOL-ADMIN tx-sender)
```

#### 3. Error Handling

Bitcoin-style hex encoding for cross-chain compatibility:

- `ERR-UNAUTHORIZED-ACCESS (u100)`: Invalid permissions
- `ERR-DUPLICATE-CHANNEL (u101)`: Channel already exists
- `ERR-NONEXISTENT-CHANNEL (u102)`: Channel not found
- `ERR-INADEQUATE-BALANCE (u103)`: Insufficient funds
- `ERR-CRYPTOGRAPHIC-FAILURE (u104)`: Signature verification failed
- `ERR-CHANNEL-TERMINATED (u105)`: Channel permanently closed
- `ERR-PREMATURE-SETTLEMENT (u106)`: Dispute period active
- `ERR-MALFORMED-PARAMETERS (u107)`: Invalid input data
- `ERR-BALANCE-OVERFLOW (u108)`: Balance exceeds maximum
- `ERR-INVALID-PRINCIPAL (u109)`: Invalid principal address

## Core Functions

### Channel Lifecycle

#### `establish-payment-channel`

Creates a new bidirectional payment channel between two parties.

```clarity
(establish-payment-channel 
  (channel-id (buff 32))
  (counterparty principal)
  (initial-capacity uint)
) -> (response bool uint)
```

**Parameters:**

- `channel-id`: Unique 32-byte channel identifier
- `counterparty`: Recipient's Stacks address
- `initial-capacity`: Initial channel capacity in microSTX

**Validation:**

- Channel identifier must be exactly 32 bytes
- Initial capacity must exceed economic threshold (1000 microSTX)
- Balance must not exceed maximum limit
- Counterparty must be a valid, distinct principal

#### `augment-channel-liquidity`

Increases the total capacity of an existing active channel.

```clarity
(augment-channel-liquidity
  (channel-id (buff 32))
  (counterparty principal)
  (additional-capacity uint)
) -> (response bool uint)
```

### Settlement Mechanisms

#### `execute-mutual-settlement`

Performs cooperative channel closure with dual-signature verification.

```clarity
(execute-mutual-settlement
  (channel-id (buff 32))
  (counterparty principal)
  (final-initiator-balance uint)
  (final-counterparty-balance uint)
  (initiator-signature (buff 65))
  (counterparty-signature (buff 65))
) -> (response bool uint)
```

**Security Features:**

- Dual-signature cryptographic authentication
- Balance conservation validation
- Atomic fund distribution
- Permanent channel termination

#### `initiate-forced-settlement`

Begins adversarial dispute resolution with time-locked settlement.

```clarity
(initiate-forced-settlement
  (channel-id (buff 32))
  (counterparty principal)
  (claimed-initiator-balance uint)
  (claimed-counterparty-balance uint)
  (state-signature (buff 65))
) -> (response bool uint)
```

**Dispute Period:**

- 144 block dispute window (approximately 24 hours)
- Bitcoin-synchronized timelock mechanism
- Counterparty challenge opportunity

#### `finalize-disputed-settlement`

Completes time-locked settlement after dispute period expiration.

```clarity
(finalize-disputed-settlement
  (channel-id (buff 32))
  (counterparty principal)
) -> (response bool uint)
```

### Query Functions

#### `query-channel-state`

Read-only function to retrieve current channel information.

```clarity
(query-channel-state
  (channel-id (buff 32))
  (initiator principal)
  (counterparty principal)
) -> (optional channel-state)
```

### Emergency Protocols

#### `execute-emergency-recovery`

Administrative circuit breaker for unforeseen vulnerabilities.

```clarity
(execute-emergency-recovery) -> (response bool uint)
```

**Authorization:** Protocol admin only

## Security Model

### Cryptographic Validation

- **ECDSA secp256k1**: Full Bitcoin signature compatibility
- **65-byte signatures**: Standard Bitcoin signature format
- **Message authentication**: Cryptographic commitment verification
- **Replay protection**: Monotonic state nonce implementation

### Economic Security

- **Economic thresholds**: Minimum viable channel amounts
- **Balance conservation**: Mathematical proof of fund preservation
- **Overflow protection**: Safe arithmetic operations
- **Capacity limits**: Maximum balance constraints

### Dispute Resolution

- **Time-locked settlements**: Bitcoin block height synchronization
- **Penalty mechanisms**: Economic disincentives for fraud
- **Challenge periods**: 144-block dispute windows
- **Atomic settlements**: All-or-nothing fund distribution

## Development Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

### Installation

```bash
# Clone the repository
git clone https://github.com/amelia-liam/stacks-flow.git
cd stacks-flow

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Project Structure

```
stacks-flow/
├── contracts/
│   └── stacks-flow.clar          # Main protocol contract
├── tests/
│   └── stacks-flow.test.ts       # Test suite
├── settings/
│   ├── Devnet.toml              # Development network config
│   ├── Testnet.toml             # Testnet configuration
│   └── Mainnet.toml             # Mainnet configuration
├── Clarinet.toml                # Clarinet project configuration
├── package.json                 # Node.js dependencies
├── tsconfig.json               # TypeScript configuration
├── vitest.config.js            # Test configuration
└── README.md                   # This file
```

## Testing

The protocol includes comprehensive test coverage using Vitest and the Clarinet SDK:

```typescript
// Example test structure
describe("StacksFlow Protocol", () => {
  it("establishes payment channels correctly", () => {
    // Test channel establishment
  });
  
  it("validates cryptographic signatures", () => {
    // Test signature verification
  });
  
  it("handles dispute resolution", () => {
    // Test adversarial scenarios
  });
});
```

Run tests with detailed reporting:

```bash
# Basic test run
npm test

# With coverage and cost analysis
npm run test:report

# Continuous testing during development
npm run test:watch
```

## Deployment

### Testnet Deployment

```bash
# Configure testnet
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Configure mainnet
clarinet deployments generate --mainnet

# Deploy to mainnet (requires verification)
clarinet deployments apply --mainnet
```

## Usage Examples

### Basic Channel Operations

```typescript
// Establish a payment channel
const channelId = generateChannelId();
const counterparty = "SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7";
const initialCapacity = 1000000; // 1 STX

const result = simnet.callPublicFn(
  "stacks-flow",
  "establish-payment-channel",
  [
    bufferCV(channelId),
    principalCV(counterparty),
    uintCV(initialCapacity)
  ],
  deployer
);

// Query channel state
const channelState = simnet.callReadOnlyFn(
  "stacks-flow",
  "query-channel-state",
  [
    bufferCV(channelId),
    principalCV(deployer),
    principalCV(counterparty)
  ],
  deployer
);
```

### Cooperative Settlement

```typescript
// Execute mutual settlement
const finalBalances = {
  initiator: 600000,  // 0.6 STX
  counterparty: 400000 // 0.4 STX
};

const signatures = generateSettlementSignatures(
  channelId,
  finalBalances
);

const settlement = simnet.callPublicFn(
  "stacks-flow",
  "execute-mutual-settlement",
  [
    bufferCV(channelId),
    principalCV(counterparty),
    uintCV(finalBalances.initiator),
    uintCV(finalBalances.counterparty),
    bufferCV(signatures.initiator),
    bufferCV(signatures.counterparty)
  ],
  deployer
);
```

## Integration Guide

### Lightning Network Compatibility

StacksFlow channels can be integrated with Lightning Network routing through:

1. **Cross-chain atomic swaps**: HTLCs between Bitcoin and Stacks
2. **Submarine swaps**: On-chain to off-chain conversions
3. **Multi-hop routing**: Stacks channels as routing nodes

### API Integration

```typescript
// Channel monitoring
interface ChannelMonitor {
  watchChannel(channelId: string): Observable<ChannelState>;
  detectDisputes(channelId: string): Observable<DisputeEvent>;
  estimateSettlementTime(channelId: string): Promise<number>;
}

// Payment routing
interface PaymentRouter {
  findRoute(source: string, destination: string, amount: number): Promise<Route[]>;
  executePayment(route: Route, amount: number): Promise<PaymentResult>;
}
```

## Security Considerations

### Best Practices

1. **Channel Capacity Management**
   - Start with small amounts for testing
   - Monitor channel utilization ratios
   - Implement automatic rebalancing

2. **Signature Handling**
   - Use hardware wallets for production
   - Implement proper key rotation
   - Validate all cryptographic inputs

3. **Dispute Prevention**
   - Maintain channel state synchronization
   - Implement cooperative close preferences
   - Monitor counterparty behavior

### Risk Mitigation

- **Balance Validation**: All operations include comprehensive balance checks
- **Overflow Protection**: Safe arithmetic prevents integer overflow attacks
- **Timelock Security**: Bitcoin-anchored dispute periods prevent premature settlements
- **Access Control**: Administrative functions restricted to protocol admin

## Contributing

We welcome contributions to the StacksFlow protocol! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Run the full test suite
5. Submit a pull request

### Code Standards

- Follow Clarity best practices
- Maintain comprehensive test coverage
- Document all public functions
- Use descriptive variable names
- Include inline comments for complex logic

## License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

## Roadmap

### Phase 1: Core Protocol (Current)

- [x] Basic channel establishment
- [x] Cooperative settlement
- [x] Dispute resolution
- [x] Cryptographic validation

### Phase 2: Lightning Integration

- [ ] HTLC implementation
- [ ] Cross-chain atomic swaps
- [ ] Submarine swap compatibility
- [ ] Multi-hop routing support

### Phase 3: Advanced Features

- [ ] Multi-party channels
- [ ] Watchtower integration
- [ ] Mobile wallet support
- [ ] DeFi protocol integration

### Phase 4: Optimization

- [ ] Gas optimization
- [ ] Batch operations
- [ ] State compression
- [ ] Performance monitoring

## Acknowledgments

- Bitcoin Lightning Network developers for inspiration
- Stacks Foundation for the robust smart contract platform
- Clarity language team for the security-focused development environment
- Open source community for continuous feedback and improvements
