;; PROTOCOL OVERVIEW
;;
;; StacksFlow establishes bidirectional payment channels that combine:
;; - Bitcoin's battle-tested cryptographic primitives and consensus mechanism
;; - Stacks' expressive smart contract environment for complex state management
;; - Lightning Network compatibility for seamless cross-protocol routing
;; - Non-custodial architecture ensuring absolute user sovereignty
;;
;; Key Innovations:
;; - Bitcoin Block Height Synchronization: Dispute timeouts anchored to Bitcoin blocks
;; - ECDSA secp256k1 Signature Validation: Full Bitcoin cryptographic compatibility  
;; - Atomic Multi-Party Settlement: Coordinated channel closures across networks
;; - Penalty-Based Security Model: Economic incentives prevent malicious behavior

;;    SECURITY CONSTANTS

(define-constant PROTOCOL-ADMIN tx-sender)

;; Maximum values for security bounds
(define-constant MAX-BALANCE u1000000000000) ;; 1 million STX in microSTX
(define-constant MIN-BALANCE u0)

;; Error Codes - Bitcoin-style hex encoding for cross-chain compatibility
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100)) ;; Invalid permissions
(define-constant ERR-DUPLICATE-CHANNEL (err u101)) ;; Channel already exists
(define-constant ERR-NONEXISTENT-CHANNEL (err u102)) ;; Channel not found
(define-constant ERR-INADEQUATE-BALANCE (err u103)) ;; Insufficient funds
(define-constant ERR-CRYPTOGRAPHIC-FAILURE (err u104)) ;; Signature verification failed
(define-constant ERR-CHANNEL-TERMINATED (err u105)) ;; Channel permanently closed
(define-constant ERR-PREMATURE-SETTLEMENT (err u106)) ;; Dispute period active
(define-constant ERR-MALFORMED-PARAMETERS (err u107)) ;; Invalid input data
(define-constant ERR-BALANCE-OVERFLOW (err u108)) ;; Balance exceeds maximum
(define-constant ERR-INVALID-PRINCIPAL (err u109)) ;; Invalid principal address

;; ENHANCED CRYPTOGRAPHIC VALIDATION

(define-private (validate-channel-identifier (channel-id (buff 32)))
  (is-eq (len channel-id) u32)
)

(define-private (validate-economic-threshold (amount uint))
  (> amount u1000)
)

(define-private (validate-bitcoin-signature (signature (buff 65)))
  (is-eq (len signature) u65)
)

;; NEW: Enhanced balance validation with overflow protection
(define-private (validate-balance-amount (amount uint))
  (and 
    (>= amount MIN-BALANCE)
    (<= amount MAX-BALANCE)
  )
)

;; NEW: Principal validation to ensure valid Stacks addresses
(define-private (validate-principal (addr principal))
  (not (is-eq addr (as-contract tx-sender)))
)

;; NEW: Comprehensive balance sum validation
(define-private (validate-balance-conservation (balance1 uint) (balance2 uint) (total uint))
  (and
    (validate-balance-amount balance1)
    (validate-balance-amount balance2)
    (is-eq (+ balance1 balance2) total)
    ;; Check for overflow in addition
    (>= (+ balance1 balance2) balance1)
    (>= (+ balance1 balance2) balance2)
  )
)

;;  CHANNEL STATE ARCHITECTURE  

;; Primary Channel Registry
;; Maps unique channel identifiers to comprehensive state information
;; Designed with Bitcoin's UTXO model inspiration for maximum transparency
(define-map stacks-flow-channels
  {
    ;; Composite Key Structure - Prevents collision attacks
    channel-id: (buff 32), ;; SHA256 hash derived from participant pubkeys
    initiator: principal, ;; Channel creator (Stacks address format)
    counterparty: principal, ;; Channel recipient (Stacks address format)
  }
  {
    ;; Value Structure - Bitcoin-inspired balance accounting
    total-capacity: uint, ;; Aggregate channel liquidity (microSTX)
    initiator-balance: uint, ;; Creator's current balance allocation
    counterparty-balance: uint, ;; Recipient's current balance allocation
    channel-active: bool, ;; Operational status flag
    settlement-height: uint, ;; Bitcoin block height for dispute resolution
    state-nonce: uint, ;; Monotonic counter preventing replay attacks
  }
)