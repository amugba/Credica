;; Credica - Scholarly Achievement System
;; A comprehensive academic contribution tracking system for educational DAOs on Stacks blockchain

(define-constant dean tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-scholar-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-invalid-credits (err u103))
(define-constant err-invalid-parameter (err u104))
(define-constant err-invalid-research-id (err u111))
(define-constant err-invalid-study (err u112))
(define-constant max-research-id u1000000)
(define-constant max-credit-points u1000)

;; Enhanced Data Maps
(define-map scholar-records 
    principal 
    {
        academic-credits: uint,
        research-published: uint,
        studies-conducted: uint,
        last-submission: uint,
        thesis-completed: uint,
        peer-reviewed: uint,
        study-participation-rate: uint,
        faculty-recommendations: uint
    }
)

(define-map academic-rewards
    {study-type: (string-ascii 24)}
    {
        base-credits: uint,
        multiplier: uint,
        minimum-threshold: uint
    }
)

(define-map research-database
    uint
    {
        creator: principal,
        status: (string-ascii 12),
        study-count: uint,
        created-at: uint
    }
)

;; Initialize academic rewards with enhanced parameters
(map-set academic-rewards 
    {study-type: "research"} 
    {
        base-credits: u10,
        multiplier: u2,
        minimum-threshold: u5
    }
)
(map-set academic-rewards 
    {study-type: "study"} 
    {
        base-credits: u5,
        multiplier: u1,
        minimum-threshold: u10
    }
)
(map-set academic-rewards 
    {study-type: "thesis"} 
    {
        base-credits: u15,
        multiplier: u3,
        minimum-threshold: u3
    }
)

;; Input Validation Functions
(define-private (is-valid-research-id (research-id uint))
    (and 
        (> research-id u0)
        (<= research-id max-research-id)
    )
)

(define-private (is-valid-credit-points (points uint))
    (<= points max-credit-points)
)

(define-private (is-valid-study-type (study-type (string-ascii 24)))
    (or 
        (is-eq study-type "research")
        (is-eq study-type "study")
        (is-eq study-type "thesis")
    )
)

;; Enhanced Public Functions

(define-public (enroll-scholar)
    (begin
        (asserts! (is-none (get-scholar-records tx-sender)) (err u105))
        (ok (map-set scholar-records tx-sender {
            academic-credits: u0,
            research-published: u0,
            studies-conducted: u0,
            last-submission: stacks-block-height,
            thesis-completed: u0,
            peer-reviewed: u0,
            study-participation-rate: u0,
            faculty-recommendations: u0
        }))
    )
)

(define-public (publish-research (research-id uint))
    (begin
        (asserts! (is-valid-research-id research-id) err-invalid-research-id)
        (let (
            (scholar-data (unwrap! (get-scholar-records tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? academic-rewards {study-type: "research"}) (err u107)))
            (new-credits (calculate-weighted-credits 
                (get base-credits rewards-data) 
                (get multiplier rewards-data) 
                (get research-published scholar-data)
            ))
        )
        (begin
            (asserts! (is-none (map-get? research-database research-id)) err-invalid-parameter)
            (map-set research-database research-id {
                creator: tx-sender,
                status: "active",
                study-count: u0,
                created-at: stacks-block-height
            })
            (ok (map-set scholar-records tx-sender (merge scholar-data {
                academic-credits: (+ (get academic-credits scholar-data) new-credits),
                research-published: (+ (get research-published scholar-data) u1),
                last-submission: stacks-block-height
            })))
        ))
    )
)

(define-public (conduct-study (research-id uint))
    (begin
        (asserts! (is-valid-research-id research-id) err-invalid-research-id)
        (let (
            (scholar-data (unwrap! (get-scholar-records tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? academic-rewards {study-type: "study"}) (err u107)))
            (research-data (unwrap! (map-get? research-database research-id) (err u108)))
            (new-credits (calculate-weighted-credits 
                (get base-credits rewards-data) 
                (get multiplier rewards-data) 
                (get studies-conducted scholar-data)
            ))
            (new-study-count (+ (get study-count research-data) u1))
        )
        (begin
            (asserts! (is-eq (get status research-data) "active") err-invalid-parameter)
            (map-set research-database research-id 
                (merge research-data {study-count: new-study-count}))
            (ok (map-set scholar-records tx-sender (merge scholar-data {
                academic-credits: (+ (get academic-credits scholar-data) new-credits),
                studies-conducted: (+ (get studies-conducted scholar-data) u1),
                study-participation-rate: (calculate-participation-rate 
                    (+ (get studies-conducted scholar-data) u1) 
                    (get research-published scholar-data)
                ),
                last-submission: stacks-block-height
            })))
        ))
    )
)

(define-public (update-research-status (research-id uint) (new-status (string-ascii 12)))
    (begin
        (asserts! (is-valid-research-id research-id) err-invalid-research-id)
        (let (
            (research-data (unwrap! (map-get? research-database research-id) (err u108)))
            (creator-data (unwrap! (get-scholar-records (get creator research-data)) (err u109)))
        )
        (begin
            (asserts! (is-eq tx-sender dean) err-admin-only)
            (asserts! (or (is-eq new-status "published") (is-eq new-status "rejected")) err-invalid-parameter)
            (if (is-eq new-status "published")
                (map-set scholar-records (get creator research-data) 
                    (merge creator-data {
                        peer-reviewed: (+ (get peer-reviewed creator-data) u1),
                        academic-credits: (+ (get academic-credits creator-data) u50)
                    })
                )
                true
            )
            (ok (map-set research-database research-id 
                (merge research-data {status: new-status})))
        ))
    )
)

(define-public (recommend-scholar (scholar principal))
    (let (
        (recipient-data (unwrap! (get-scholar-records scholar) (err u110)))
    )
    (begin
        (asserts! (not (is-eq tx-sender scholar)) err-access-denied)
        (ok (map-set scholar-records scholar (merge recipient-data {
            faculty-recommendations: (+ (get faculty-recommendations recipient-data) u1),
            academic-credits: (+ (get academic-credits recipient-data) u5)
        })))
    ))
)

;; Enhanced Private Functions

(define-private (calculate-weighted-credits (base uint) (multiplier uint) (count uint))
    (let (
        (activity-bonus (if (> count u10) u2 u1))
    )
    (* base (* multiplier activity-bonus))
    )
)

(define-private (calculate-participation-rate (studies uint) (total-research uint))
    (if (> total-research u0)
        (* (/ studies total-research) u100)
        u0
    )
)

(define-private (calculate-decay (initial-credits uint) (blocks-elapsed uint))
    (let (
        (decay-rate (/ blocks-elapsed u1000))
        (minimum-credits (/ initial-credits u10))
        (decayed-credits (if (> decay-rate u0)
            (/ initial-credits decay-rate)
            initial-credits))
    )
    (if (< decayed-credits minimum-credits)
        minimum-credits
        decayed-credits)
    )
)

;; Enhanced Read-only Functions

(define-read-only (get-scholar-records (scholar principal))
    (map-get? scholar-records scholar)
)

(define-read-only (get-research-data (research-id uint))
    (map-get? research-database research-id)
)

(define-read-only (get-academic-rewards (study-type (string-ascii 24)))
    (map-get? academic-rewards {study-type: study-type})
)

(define-read-only (get-current-credits (scholar principal))
    (let (
        (scholar-data (unwrap! (get-scholar-records scholar) err-scholar-not-found))
        (blocks-inactive (- stacks-block-height (get last-submission scholar-data)))
        (base-credits (get academic-credits scholar-data))
        (participation-bonus (if (> (get study-participation-rate scholar-data) u75) u50 u0))
        (review-bonus (* (get peer-reviewed scholar-data) u25))
    )
    (ok (+ 
        (+ (calculate-decay base-credits blocks-inactive) participation-bonus)
        review-bonus
    )))
)

;; Administrative Functions

(define-public (adjust-reward-parameters 
    (study-type (string-ascii 24)) 
    (base-credits uint) 
    (multiplier uint) 
    (minimum-threshold uint)
)
    (begin
        (asserts! (is-eq tx-sender dean) err-admin-only)
        (asserts! (is-valid-study-type study-type) err-invalid-study)
        (asserts! (is-valid-credit-points base-credits) err-invalid-parameter)
        (asserts! (is-valid-credit-points multiplier) err-invalid-parameter)
        (asserts! (is-valid-credit-points minimum-threshold) err-invalid-parameter)
        (ok (map-set academic-rewards 
            {study-type: study-type} 
            {
                base-credits: base-credits,
                multiplier: multiplier,
                minimum-threshold: minimum-threshold
            }
        ))
    )
)