;; Renewable Energy Cooperative Smart Contract
;; A decentralized platform for managing renewable energy production, trading, and cooperative governance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-already-member (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-proposal-not-found (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-proposal-expired (err u107))
(define-constant err-unauthorized (err u108))
(define-constant err-invalid-input (err u109))

;; Data Variables
(define-data-var member-count uint u0)
(define-data-var total-energy-produced uint u0)
(define-data-var total-energy-consumed uint u0)
(define-data-var energy-price uint u10) ;; price per kWh in micro-STX
(define-data-var proposal-count uint u0)

;; Data Maps
(define-map members principal {
    joined-at: uint,
    energy-produced: uint,
    energy-consumed: uint,
    balance: uint,
    is-active: bool,
    reputation-score: uint
})

(define-map energy-transactions uint {
    seller: principal,
    buyer: principal,
    amount: uint,
    price: uint,
    timestamp: uint
})

(define-map proposals uint {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    votes-for: uint,
    votes-against: uint,
    end-block: uint,
    executed: bool,
    proposal-type: (string-ascii 20)
})

(define-map votes {proposal-id: uint, voter: principal} bool)

(define-map energy-sources principal (string-ascii 50))

;; Private Functions
(define-private (is-member (account principal))
    (match (map-get? members account)
        member (get is-active member)
        false))

(define-private (calculate-reward (energy uint))
    (/ (* energy (var-get energy-price)) u100))

(define-private (is-valid-string (input (string-ascii 500)))
    (> (len input) u0))

(define-private (is-valid-energy-source (source (string-ascii 50)))
    (and (> (len source) u0) (<= (len source) u50)))

;; Public Functions

;; Member Management
(define-public (join-cooperative (energy-source (string-ascii 50)))
    (let ((caller tx-sender))
        (asserts! (not (is-member caller)) err-already-member)
        (asserts! (is-valid-energy-source energy-source) err-invalid-input)
        (map-set members caller {
            joined-at: block-height,
            energy-produced: u0,
            energy-consumed: u0,
            balance: u0,
            is-active: true,
            reputation-score: u100
        })
        (map-set energy-sources caller energy-source)
        (var-set member-count (+ (var-get member-count) u1))
        (ok true)))

(define-public (leave-cooperative)
    (let ((caller tx-sender))
        (asserts! (is-member caller) err-not-member)
        (match (map-get? members caller)
            member (begin
                (map-set members caller (merge member {is-active: false}))
                (var-set member-count (- (var-get member-count) u1))
                (ok true))
            err-not-member)))

;; Energy Production & Consumption
(define-public (record-energy-production (amount uint))
    (let ((caller tx-sender))
        (asserts! (is-member caller) err-not-member)
        (asserts! (> amount u0) err-invalid-amount)
        (match (map-get? members caller)
            member (let ((reward (calculate-reward amount)))
                (map-set members caller (merge member {
                    energy-produced: (+ (get energy-produced member) amount),
                    balance: (+ (get balance member) reward),
                    reputation-score: (+ (get reputation-score member) u1)
                }))
                (var-set total-energy-produced (+ (var-get total-energy-produced) amount))
                (ok reward))
            err-not-member)))

(define-public (record-energy-consumption (amount uint))
    (let ((caller tx-sender))
        (asserts! (is-member caller) err-not-member)
        (asserts! (> amount u0) err-invalid-amount)
        (match (map-get? members caller)
            member (let ((cost (* amount (var-get energy-price))))
                (asserts! (>= (get balance member) cost) err-insufficient-balance)
                (map-set members caller (merge member {
                    energy-consumed: (+ (get energy-consumed member) amount),
                    balance: (- (get balance member) cost)
                }))
                (var-set total-energy-consumed (+ (var-get total-energy-consumed) amount))
                (ok true))
            err-not-member)))

;; Energy Trading
(define-public (trade-energy (buyer principal) (amount uint))
    (let ((seller tx-sender)
          (trade-price (* amount (var-get energy-price))))
        (asserts! (is-member seller) err-not-member)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (is-member buyer) err-not-member)
        (asserts! (not (is-eq seller buyer)) err-invalid-input)
        (match (map-get? members seller)
            seller-data (match (map-get? members buyer)
                buyer-data (begin
                    (asserts! (>= (get balance seller-data) amount) err-insufficient-balance)
                    (map-set members seller (merge seller-data {
                        balance: (- (get balance seller-data) amount)
                    }))
                    (map-set members buyer (merge buyer-data {
                        balance: (+ (get balance buyer-data) amount)
                    }))
                    (ok true))
                err-not-member)
            err-not-member)))

;; Governance
(define-public (create-proposal (title (string-ascii 100)) 
                                (description (string-ascii 500))
                                (proposal-type (string-ascii 20)))
    (let ((caller tx-sender)
          (proposal-id (+ (var-get proposal-count) u1)))
        (asserts! (is-member caller) err-not-member)
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (<= (len title) u100) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)
        (asserts! (<= (len description) u500) err-invalid-input)
        (asserts! (> (len proposal-type) u0) err-invalid-input)
        (asserts! (<= (len proposal-type) u20) err-invalid-input)
        (map-set proposals proposal-id {
            proposer: caller,
            title: title,
            description: description,
            votes-for: u0,
            votes-against: u0,
            end-block: (+ block-height u144),
            executed: false,
            proposal-type: proposal-type
        })
        (var-set proposal-count proposal-id)
        (ok proposal-id)))

(define-public (vote-proposal (proposal-id uint) (vote-for bool))
    (let ((caller tx-sender))
        (asserts! (is-member caller) err-not-member)
        (asserts! (> proposal-id u0) err-invalid-input)
        (asserts! (<= proposal-id (var-get proposal-count)) err-proposal-not-found)
        (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: caller})) err-already-voted)
        (match (map-get? proposals proposal-id)
            proposal (begin
                (asserts! (< block-height (get end-block proposal)) err-proposal-expired)
                (map-set proposals proposal-id (merge proposal {
                    votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
                    votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1))
                }))
                (map-set votes {proposal-id: proposal-id, voter: caller} true)
                (ok true))
            err-proposal-not-found)))

;; Admin Functions
(define-public (set-energy-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-price u0) err-invalid-amount)
        (var-set energy-price new-price)
        (ok true)))

;; Read-Only Functions
(define-read-only (get-member-info (account principal))
    (map-get? members account))

(define-read-only (get-cooperative-stats)
    (ok {
        member-count: (var-get member-count),
        total-energy-produced: (var-get total-energy-produced),
        total-energy-consumed: (var-get total-energy-consumed),
        energy-price: (var-get energy-price)
    }))

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id))

(define-read-only (get-energy-source (account principal))
    (map-get? energy-sources account))

(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? votes {proposal-id: proposal-id, voter: voter})))

(define-read-only (get-proposal-count)
    (var-get proposal-count))