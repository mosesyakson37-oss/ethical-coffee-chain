;; Ethical Coffee Supply Chain Smart Contract
;; Tracks coffee beans from farm to cup, rewarding fair-trade compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-stage (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-quantity (err u106))
(define-constant err-invalid-payment (err u107))
(define-constant err-not-verified (err u108))
(define-constant err-batch-completed (err u109))

;; Reward amounts
(define-constant reward-certification u5)
(define-constant reward-fair-trade-batch u10)
(define-constant reward-premium-payment u15)
(define-constant minimum-fair-trade-price u1000)

;; Supply chain stages
(define-constant stage-farm u1)
(define-constant stage-processing u2)
(define-constant stage-shipping u3)
(define-constant stage-roasting u4)
(define-constant stage-retail u5)
(define-constant stage-completed u6)

;; Data Variables
(define-data-var next-farm-id uint u1)
(define-data-var next-batch-id uint u1)
(define-data-var next-participant-id uint u1)
(define-data-var total-rewards-distributed uint u0)
(define-data-var total-batches-created uint u0)
(define-data-var total-fair-trade-transactions uint u0)

;; Data Maps

;; Farm registry
(define-map farms
  uint
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 100),
    latitude: int,
    longitude: int,
    certified-organic: bool,
    certified-fair-trade: bool,
    certification-date: uint,
    production-capacity: uint,
    active: bool,
    reputation-score: uint
  }
)

;; Coffee batch tracking
(define-map batches
  uint
  {
    farm-id: uint,
    bean-variety: (string-ascii 50),
    quantity-kg: uint,
    harvest-date: uint,
    current-stage: uint,
    current-holder: principal,
    quality-score: uint,
    fair-trade-verified: bool,
    organic-verified: bool,
    price-paid-to-farmer: uint,
    premium-paid: uint,
    completed: bool
  }
)

;; Supply chain participants
(define-map participants
  principal
  {
    participant-id: uint,
    role: (string-ascii 20),
    registered-date: uint,
    active: bool,
    reputation-score: uint,
    total-batches-handled: uint,
    fair-trade-compliance: uint
  }
)

;; Batch history tracking
(define-map batch-history
  { batch-id: uint, stage: uint }
  {
    holder: principal,
    timestamp: uint,
    location: (string-ascii 100),
    notes: (string-ascii 200)
  }
)

;; Reward balances
(define-map reward-balances
  principal
  uint
)

;; Payment records
(define-map payment-records
  { batch-id: uint, recipient: principal }
  {
    amount: uint,
    premium: uint,
    timestamp: uint,
    verified: bool
  }
)

;; Certification records
(define-map certifications
  { entity-id: uint, cert-type: (string-ascii 50) }
  {
    issued-by: principal,
    issue-date: uint,
    expiry-date: uint,
    verified: bool
  }
)

;; Private Functions

(define-private (increment-reputation (participant principal) (amount uint))
  (let
    (
      (current-data (unwrap! (map-get? participants participant) false))
      (current-score (get reputation-score current-data))
    )
    (map-set participants
      participant
      (merge current-data { reputation-score: (+ current-score amount) })
    )
    true
  )
)

(define-private (add-rewards (participant principal) (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? reward-balances participant)))
    )
    (map-set reward-balances participant (+ current-balance amount))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) amount))
    true
  )
)

(define-private (calculate-fair-trade-premium (base-price uint))
  (/ (* base-price u20) u100)
)

(define-private (validate-stage-transition (current uint) (next uint))
  (and
    (> next u0)
    (<= next stage-completed)
    (is-eq next (+ current u1))
  )
)

;; Public Functions

;; Register a new farm
(define-public (register-farm
  (name (string-ascii 100))
  (location (string-ascii 100))
  (latitude int)
  (longitude int)
  (certified-organic bool)
  (certified-fair-trade bool)
  (production-capacity uint))
  (let
    (
      (farm-id (var-get next-farm-id))
    )
    (asserts! (> production-capacity u0) err-invalid-quantity)
    (map-set farms
      farm-id
      {
        owner: tx-sender,
        name: name,
        location: location,
        latitude: latitude,
        longitude: longitude,
        certified-organic: certified-organic,
        certified-fair-trade: certified-fair-trade,
        certification-date: burn-block-height,
        production-capacity: production-capacity,
        active: true,
        reputation-score: u0
      }
    )
    (var-set next-farm-id (+ farm-id u1))
    (ok farm-id)
  )
)

;; Register a supply chain participant
(define-public (register-participant (role (string-ascii 20)))
  (let
    (
      (participant-id (var-get next-participant-id))
    )
    (asserts! (is-none (map-get? participants tx-sender)) err-already-exists)
    (map-set participants
      tx-sender
      {
        participant-id: participant-id,
        role: role,
        registered-date: burn-block-height,
        active: true,
        reputation-score: u100,
        total-batches-handled: u0,
        fair-trade-compliance: u100
      }
    )
    (var-set next-participant-id (+ participant-id u1))
    (ok participant-id)
  )
)

;; Create a new coffee batch
(define-public (create-batch
  (farm-id uint)
  (bean-variety (string-ascii 50))
  (quantity-kg uint)
  (quality-score uint))
  (let
    (
      (batch-id (var-get next-batch-id))
      (farm-data (unwrap! (map-get? farms farm-id) err-not-found))
    )
    (asserts! (is-eq (get owner farm-data) tx-sender) err-unauthorized)
    (asserts! (get active farm-data) err-unauthorized)
    (asserts! (> quantity-kg u0) err-invalid-quantity)
    (asserts! (<= quality-score u100) err-invalid-quantity)
    
    (map-set batches
      batch-id
      {
        farm-id: farm-id,
        bean-variety: bean-variety,
        quantity-kg: quantity-kg,
        harvest-date: burn-block-height,
        current-stage: stage-farm,
        current-holder: tx-sender,
        quality-score: quality-score,
        fair-trade-verified: false,
        organic-verified: (get certified-organic farm-data),
        price-paid-to-farmer: u0,
        premium-paid: u0,
        completed: false
      }
    )
    
    (map-set batch-history
      { batch-id: batch-id, stage: stage-farm }
      {
        holder: tx-sender,
        timestamp: burn-block-height,
        location: (get location farm-data),
        notes: "Batch created at farm"
      }
    )
    
    (var-set next-batch-id (+ batch-id u1))
    (var-set total-batches-created (+ (var-get total-batches-created) u1))
    (ok batch-id)
  )
)

;; Transfer batch to next stage
(define-public (transfer-batch
  (batch-id uint)
  (next-holder principal)
  (location (string-ascii 100))
  (notes (string-ascii 200)))
  (let
    (
      (batch-data (unwrap! (map-get? batches batch-id) err-not-found))
      (current-stage (get current-stage batch-data))
      (next-stage (+ current-stage u1))
    )
    (asserts! (is-eq (get current-holder batch-data) tx-sender) err-unauthorized)
    (asserts! (not (get completed batch-data)) err-batch-completed)
    (asserts! (validate-stage-transition current-stage next-stage) err-invalid-stage)
    (asserts! (is-some (map-get? participants next-holder)) err-not-found)
    
    (map-set batches
      batch-id
      (merge batch-data
        {
          current-stage: next-stage,
          current-holder: next-holder,
          completed: (is-eq next-stage stage-completed)
        }
      )
    )
    
    (map-set batch-history
      { batch-id: batch-id, stage: next-stage }
      {
        holder: next-holder,
        timestamp: burn-block-height,
        location: location,
        notes: notes
      }
    )
    
    (let
      (
        (participant-data (unwrap! (map-get? participants next-holder) err-not-found))
        (current-batches (get total-batches-handled participant-data))
      )
      (map-set participants
        next-holder
        (merge participant-data { total-batches-handled: (+ current-batches u1) })
      )
    )
    
    (ok next-stage)
  )
)

;; Record payment to farmer
(define-public (record-payment
  (batch-id uint)
  (farmer principal)
  (amount uint)
  (include-premium bool))
  (let
    (
      (batch-data (unwrap! (map-get? batches batch-id) err-not-found))
      (premium (if include-premium (calculate-fair-trade-premium amount) u0))
      (total-payment (+ amount premium))
    )
    (asserts! (is-eq (get current-holder batch-data) tx-sender) err-unauthorized)
    (asserts! (>= amount minimum-fair-trade-price) err-invalid-payment)
    
    (map-set batches
      batch-id
      (merge batch-data
        {
          price-paid-to-farmer: amount,
          premium-paid: premium
        }
      )
    )
    
    (map-set payment-records
      { batch-id: batch-id, recipient: farmer }
      {
        amount: amount,
        premium: premium,
        timestamp: burn-block-height,
        verified: false
      }
    )
    
    (ok total-payment)
  )
)

;; Verify fair-trade compliance
(define-public (verify-fair-trade (batch-id uint))
  (let
    (
      (batch-data (unwrap! (map-get? batches batch-id) err-not-found))
      (farm-data (unwrap! (map-get? farms (get farm-id batch-data)) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (>= (get price-paid-to-farmer batch-data) minimum-fair-trade-price) err-invalid-payment)
    (asserts! (get certified-fair-trade farm-data) err-not-verified)
    
    (map-set batches
      batch-id
      (merge batch-data { fair-trade-verified: true })
    )
    
    (let
      (
        (farm-owner (get owner farm-data))
      )
      (add-rewards farm-owner reward-fair-trade-batch)
      (increment-reputation farm-owner u10)
    )
    
    (var-set total-fair-trade-transactions (+ (var-get total-fair-trade-transactions) u1))
    (ok true)
  )
)

;; Add certification to farm
(define-public (add-certification
  (farm-id uint)
  (cert-type (string-ascii 50))
  (expiry-date uint))
  (let
    (
      (farm-data (unwrap! (map-get? farms farm-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set certifications
      { entity-id: farm-id, cert-type: cert-type }
      {
        issued-by: tx-sender,
        issue-date: burn-block-height,
        expiry-date: expiry-date,
        verified: true
      }
    )
    
    (add-rewards (get owner farm-data) reward-certification)
    (increment-reputation (get owner farm-data) u5)
    (ok true)
  )
)

;; Distribute bonus rewards
(define-public (distribute-bonus-rewards (participant principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? participants participant)) err-not-found)
    (add-rewards participant amount)
    (ok amount)
  )
)

;; Update farm status
(define-public (update-farm-status (farm-id uint) (active bool))
  (let
    (
      (farm-data (unwrap! (map-get? farms farm-id) err-not-found))
    )
    (asserts! (is-eq (get owner farm-data) tx-sender) err-unauthorized)
    (map-set farms
      farm-id
      (merge farm-data { active: active })
    )
    (ok active)
  )
)

;; Redeem rewards
(define-public (redeem-rewards (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? reward-balances tx-sender)))
    )
    (asserts! (>= current-balance amount) err-insufficient-balance)
    (map-set reward-balances tx-sender (- current-balance amount))
    (ok amount)
  )
)

;; Read-only functions

(define-read-only (get-farm (farm-id uint))
  (map-get? farms farm-id)
)

(define-read-only (get-batch (batch-id uint))
  (map-get? batches batch-id)
)

(define-read-only (get-participant (participant principal))
  (map-get? participants participant)
)

(define-read-only (get-batch-history (batch-id uint) (stage uint))
  (map-get? batch-history { batch-id: batch-id, stage: stage })
)

(define-read-only (get-reward-balance (participant principal))
  (ok (default-to u0 (map-get? reward-balances participant)))
)

(define-read-only (get-payment-record (batch-id uint) (recipient principal))
  (map-get? payment-records { batch-id: batch-id, recipient: recipient })
)

(define-read-only (get-certification (entity-id uint) (cert-type (string-ascii 50)))
  (map-get? certifications { entity-id: entity-id, cert-type: cert-type })
)

(define-read-only (get-total-rewards-distributed)
  (ok (var-get total-rewards-distributed))
)

(define-read-only (get-total-batches)
  (ok (var-get total-batches-created))
)

(define-read-only (get-total-fair-trade-transactions)
  (ok (var-get total-fair-trade-transactions))
)

(define-read-only (get-contract-stats)
  (ok {
    total-rewards: (var-get total-rewards-distributed),
    total-batches: (var-get total-batches-created),
    fair-trade-txs: (var-get total-fair-trade-transactions),
    next-farm-id: (var-get next-farm-id),
    next-batch-id: (var-get next-batch-id)
  })
)

(define-read-only (is-fair-trade-verified (batch-id uint))
  (match (map-get? batches batch-id)
    batch-data (ok (get fair-trade-verified batch-data))
    err-not-found
  )
)

(define-read-only (calculate-batch-value (batch-id uint))
  (match (map-get? batches batch-id)
    batch-data
      (ok (+ (get price-paid-to-farmer batch-data) (get premium-paid batch-data)))
    err-not-found
  )
)

(define-read-only (get-farm-reputation (farm-id uint))
  (match (map-get? farms farm-id)
    farm-data (ok (get reputation-score farm-data))
    err-not-found
  )
)

;; title: coffee-supply-chain
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

