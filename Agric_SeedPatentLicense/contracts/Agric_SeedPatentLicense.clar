;; Agricultural Technology & Seed Patent Licensing Smart Contract
;; A decentralized marketplace for agricultural patents, seed genetics, and farming technology

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-invalid-percentage (err u105))
(define-constant err-license-inactive (err u106))
(define-constant err-insufficient-funds (err u107))
(define-constant err-invalid-parameters (err u108))
(define-constant err-patent-expired (err u109))
(define-constant err-already-licensed (err u110))
(define-constant err-invalid-quantity (err u111))
(define-constant err-breeding-rights-required (err u112))
(define-constant err-territory-restricted (err u113))
(define-constant err-harvest-not-reported (err u114))

;; Data Variables
(define-data-var patent-nonce uint u0)
(define-data-var license-nonce uint u0)
(define-data-var royalty-payment-nonce uint u0)
(define-data-var platform-fee-percentage uint u200) ;; 2% default
(define-data-var timestamp-counter uint u0)

;; Patent Types
(define-constant PATENT-TYPE-SEED u1)
(define-constant PATENT-TYPE-GENETICS u2)
(define-constant PATENT-TYPE-EQUIPMENT u3)
(define-constant PATENT-TYPE-PROCESS u4)
(define-constant PATENT-TYPE-BIOTECH u5)
(define-constant PATENT-TYPE-PESTICIDE u6)

;; License Types
(define-constant LICENSE-COMMERCIAL u1)
(define-constant LICENSE-RESEARCH u2)
(define-constant LICENSE-BREEDING u3)
(define-constant LICENSE-REGIONAL u4)
(define-constant LICENSE-EXCLUSIVE u5)

;; Crop Categories
(define-constant CROP-CEREALS u1)
(define-constant CROP-VEGETABLES u2)
(define-constant CROP-FRUITS u3)
(define-constant CROP-LEGUMES u4)
(define-constant CROP-OILSEEDS u5)

;; Data Maps

;; Agricultural Patents/Technology
(define-map agricultural-patents
    uint
    {
        patent-holder: principal,
        patent-name: (string-ascii 100),
        description: (string-utf8 500),
        patent-type: uint,
        crop-category: uint,
        genetic-markers: (string-ascii 256),
        documentation-uri: (string-ascii 256),
        base-license-fee: uint,
        royalty-per-unit: uint,
        breeding-rights-fee: uint,
        registered-timestamp: uint,
        expiry-timestamp: uint,
        is-active: bool,
        total-licenses-issued: uint,
        total-royalties-collected: uint
    }
)

;; License agreements
(define-map licenses
    uint
    {
        patent-id: uint,
        licensee: principal,
        licensor: principal,
        license-type: uint,
        territory: (string-ascii 50),
        licensed-area-hectares: uint,
        start-timestamp: uint,
        end-timestamp: uint,
        upfront-fee: uint,
        royalty-percentage: uint,
        has-breeding-rights: bool,
        is-active: bool,
        total-royalties-paid: uint
    }
)

;; Harvest reporting for royalty calculation
(define-map harvest-reports
    { license-id: uint, season: uint }
    {
        hectares-planted: uint,
        yield-per-hectare: uint,
        total-harvest: uint,
        market-value: uint,
        reported-timestamp: uint,
        royalty-due: uint,
        royalty-paid: bool
    }
)

;; Royalty payments tracking
(define-map royalty-payments
    uint
    {
        license-id: uint,
        payer: principal,
        recipient: principal,
        amount: uint,
        season: uint,
        payment-timestamp: uint,
        harvest-report-verified: bool
    }
)

;; Sub-licensing for breeding programs
(define-map sub-licenses
    { parent-license-id: uint, sub-licensee: principal }
    {
        sub-license-id: uint,
        breeding-purpose: (string-ascii 200),
        permitted-crosses: uint,
        royalty-share-percentage: uint,
        is-active: bool
    }
)

;; Patent co-inventors
(define-map patent-co-inventors
    { patent-id: uint, inventor: principal }
    {
        share-percentage: uint,
        role: (string-ascii 50)
    }
)

;; Territory restrictions
(define-map territory-licenses
    { patent-id: uint, territory: (string-ascii 50) }
    {
        is-exclusive: bool,
        current-licensee: (optional principal),
        max-hectares: uint
    }
)

;; Research data sharing
(define-map research-data
    { patent-id: uint, researcher: principal }
    {
        data-uri: (string-ascii 256),
        access-level: uint,
        shared-timestamp: uint
    }
)

;; Counters
(define-map user-patent-count principal uint)
(define-map user-license-count principal uint)
(define-map patent-active-licenses uint uint)

;; ============================================================================
;; Read-Only Functions
;; ============================================================================

(define-read-only (get-patent (patent-id uint))
    (map-get? agricultural-patents patent-id)
)

(define-read-only (get-license (license-id uint))
    (map-get? licenses license-id)
)

(define-read-only (get-harvest-report (license-id uint) (season uint))
    (map-get? harvest-reports { license-id: license-id, season: season })
)

(define-read-only (get-royalty-payment (payment-id uint))
    (map-get? royalty-payments payment-id)
)

(define-read-only (get-platform-fee)
    (var-get platform-fee-percentage)
)

(define-read-only (get-timestamp)
    (var-get timestamp-counter)
)

(define-read-only (get-user-patent-count (user principal))
    (default-to u0 (map-get? user-patent-count user))
)

(define-read-only (get-patent-co-inventor (patent-id uint) (inventor principal))
    (map-get? patent-co-inventors { patent-id: patent-id, inventor: inventor })
)

(define-read-only (get-territory-license (patent-id uint) (territory (string-ascii 50)))
    (map-get? territory-licenses { patent-id: patent-id, territory: territory })
)

(define-read-only (calculate-platform-fee (amount uint))
    (/ (* amount (var-get platform-fee-percentage)) u10000)
)

(define-read-only (calculate-royalty (harvest-value uint) (royalty-percentage uint))
    (/ (* harvest-value royalty-percentage) u10000)
)

(define-read-only (calculate-area-based-fee (hectares uint) (fee-per-hectare uint))
    (* hectares fee-per-hectare)
)

(define-read-only (is-license-valid (license-id uint) (current-timestamp uint))
    (match (map-get? licenses license-id)
        license-data
            (and
                (get is-active license-data)
                (>= current-timestamp (get start-timestamp license-data))
                (<= current-timestamp (get end-timestamp license-data))
            )
        false
    )
)

(define-read-only (is-patent-active (patent-id uint) (current-timestamp uint))
    (match (map-get? agricultural-patents patent-id)
        patent-data
            (and
                (get is-active patent-data)
                (<= current-timestamp (get expiry-timestamp patent-data))
            )
        false
    )
)

(define-read-only (get-sub-license (parent-license-id uint) (sub-licensee principal))
    (map-get? sub-licenses { parent-license-id: parent-license-id, sub-licensee: sub-licensee })
)

;; ============================================================================
;; Public Functions - Patent Management
;; ============================================================================

(define-public (register-patent
    (patent-name (string-ascii 100))
    (description (string-utf8 500))
    (patent-type uint)
    (crop-category uint)
    (genetic-markers (string-ascii 256))
    (documentation-uri (string-ascii 256))
    (base-license-fee uint)
    (royalty-per-unit uint)
    (breeding-rights-fee uint)
    (validity-duration uint))
    (let
        (
            (patent-id (+ (var-get patent-nonce) u1))
            (current-time (get-timestamp))
            (expiry-time (+ current-time validity-duration))
        )
        (asserts! (> base-license-fee u0) err-invalid-price)
        (asserts! (> validity-duration u0) err-invalid-parameters)
        
        (map-set agricultural-patents patent-id
            {
                patent-holder: tx-sender,
                patent-name: patent-name,
                description: description,
                patent-type: patent-type,
                crop-category: crop-category,
                genetic-markers: genetic-markers,
                documentation-uri: documentation-uri,
                base-license-fee: base-license-fee,
                royalty-per-unit: royalty-per-unit,
                breeding-rights-fee: breeding-rights-fee,
                registered-timestamp: current-time,
                expiry-timestamp: expiry-time,
                is-active: true,
                total-licenses-issued: u0,
                total-royalties-collected: u0
            }
        )
        
        (map-set user-patent-count tx-sender
            (+ (get-user-patent-count tx-sender) u1))
        
        (var-set patent-nonce patent-id)
        (var-set timestamp-counter (+ current-time u1))
        
        (ok patent-id)
    )
)

(define-public (add-co-inventor
    (patent-id uint)
    (inventor principal)
    (share-percentage uint)
    (role (string-ascii 50)))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        (asserts! (<= share-percentage u10000) err-invalid-percentage)
        
        (map-set patent-co-inventors
            { patent-id: patent-id, inventor: inventor }
            {
                share-percentage: share-percentage,
                role: role
            }
        )
        
        (ok true)
    )
)

(define-public (update-patent-pricing
    (patent-id uint)
    (new-license-fee uint)
    (new-royalty-per-unit uint))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        (asserts! (> new-license-fee u0) err-invalid-price)
        
        (map-set agricultural-patents patent-id
            (merge patent-data {
                base-license-fee: new-license-fee,
                royalty-per-unit: new-royalty-per-unit
            })
        )
        
        (ok true)
    )
)

(define-public (deactivate-patent (patent-id uint))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        
        (map-set agricultural-patents patent-id
            (merge patent-data { is-active: false })
        )
        
        (ok true)
    )
)

;; ============================================================================
;; Public Functions - Licensing
;; ============================================================================

(define-public (acquire-license
    (patent-id uint)
    (license-type uint)
    (territory (string-ascii 50))
    (licensed-area-hectares uint)
    (duration uint)
    (include-breeding-rights bool))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
            (license-id (+ (var-get license-nonce) u1))
            (current-time (get-timestamp))
            (base-fee (get base-license-fee patent-data))
            (breeding-fee (if include-breeding-rights (get breeding-rights-fee patent-data) u0))
            (area-fee (calculate-area-based-fee licensed-area-hectares u100000))
            (total-fee (+ (+ base-fee breeding-fee) area-fee))
            (platform-fee (calculate-platform-fee total-fee))
            (licensor-amount (- total-fee platform-fee))
        )
        (asserts! (is-patent-active patent-id current-time) err-patent-expired)
        (asserts! (> licensed-area-hectares u0) err-invalid-quantity)
        (asserts! (> duration u0) err-invalid-parameters)
        
        ;; Check territory availability
        (match (map-get? territory-licenses { patent-id: patent-id, territory: territory })
            territory-data
                (asserts! (not (get is-exclusive territory-data)) err-territory-restricted)
            true
        )
        
        ;; Transfer license fee
        (try! (stx-transfer? total-fee tx-sender (as-contract tx-sender)))
        (try! (as-contract (stx-transfer? licensor-amount tx-sender (get patent-holder patent-data))))
        (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
        
        ;; Create license
        (map-set licenses license-id
            {
                patent-id: patent-id,
                licensee: tx-sender,
                licensor: (get patent-holder patent-data),
                license-type: license-type,
                territory: territory,
                licensed-area-hectares: licensed-area-hectares,
                start-timestamp: current-time,
                end-timestamp: (+ current-time duration),
                upfront-fee: total-fee,
                royalty-percentage: u1000, ;; 10% default
                has-breeding-rights: include-breeding-rights,
                is-active: true,
                total-royalties-paid: u0
            }
        )
        
        ;; Update counters
        (map-set user-license-count tx-sender
            (+ (default-to u0 (map-get? user-license-count tx-sender)) u1))
        
        (map-set patent-active-licenses patent-id
            (+ (default-to u0 (map-get? patent-active-licenses patent-id)) u1))
        
        (map-set agricultural-patents patent-id
            (merge patent-data {
                total-licenses-issued: (+ (get total-licenses-issued patent-data) u1)
            })
        )
        
        (var-set license-nonce license-id)
        (var-set timestamp-counter (+ current-time u1))
        
        (ok license-id)
    )
)

(define-public (create-sub-license
    (parent-license-id uint)
    (sub-licensee principal)
    (breeding-purpose (string-ascii 200))
    (permitted-crosses uint)
    (royalty-share-percentage uint))
    (let
        (
            (license-data (unwrap! (map-get? licenses parent-license-id) err-not-found))
            (sub-license-id (+ (var-get license-nonce) u1))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        (asserts! (get has-breeding-rights license-data) err-breeding-rights-required)
        (asserts! (<= royalty-share-percentage u5000) err-invalid-percentage)
        
        (map-set sub-licenses
            { parent-license-id: parent-license-id, sub-licensee: sub-licensee }
            {
                sub-license-id: sub-license-id,
                breeding-purpose: breeding-purpose,
                permitted-crosses: permitted-crosses,
                royalty-share-percentage: royalty-share-percentage,
                is-active: true
            }
        )
        
        (var-set license-nonce sub-license-id)
        (ok sub-license-id)
    )
)

(define-public (renew-license
    (license-id uint)
    (additional-duration uint))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
            (patent-data (unwrap! (map-get? agricultural-patents (get patent-id license-data)) err-not-found))
            (renewal-fee (/ (get base-license-fee patent-data) u2)) ;; 50% renewal fee
            (platform-fee (calculate-platform-fee renewal-fee))
            (licensor-amount (- renewal-fee platform-fee))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        (asserts! (get is-active license-data) err-license-inactive)
        (asserts! (> additional-duration u0) err-invalid-parameters)
        
        ;; Transfer renewal fee
        (try! (stx-transfer? renewal-fee tx-sender (as-contract tx-sender)))
        (try! (as-contract (stx-transfer? licensor-amount tx-sender (get licensor license-data))))
        (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
        
        ;; Update license end time
        (map-set licenses license-id
            (merge license-data {
                end-timestamp: (+ (get end-timestamp license-data) additional-duration)
            })
        )
        
        (ok true)
    )
)

;; ============================================================================
;; Public Functions - Harvest Reporting & Royalties
;; ============================================================================

(define-public (report-harvest
    (license-id uint)
    (season uint)
    (hectares-planted uint)
    (yield-per-hectare uint)
    (market-value uint))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
            (total-harvest (* hectares-planted yield-per-hectare))
            (royalty-due (calculate-royalty market-value (get royalty-percentage license-data)))
            (current-time (get-timestamp))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        (asserts! (get is-active license-data) err-license-inactive)
        (asserts! (<= hectares-planted (get licensed-area-hectares license-data)) err-invalid-quantity)
        
        (map-set harvest-reports
            { license-id: license-id, season: season }
            {
                hectares-planted: hectares-planted,
                yield-per-hectare: yield-per-hectare,
                total-harvest: total-harvest,
                market-value: market-value,
                reported-timestamp: current-time,
                royalty-due: royalty-due,
                royalty-paid: false
            }
        )
        
        (var-set timestamp-counter (+ current-time u1))
        (ok royalty-due)
    )
)

(define-public (pay-royalty
    (license-id uint)
    (season uint))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
            (harvest-data (unwrap! (map-get? harvest-reports { license-id: license-id, season: season }) err-not-found))
            (payment-id (+ (var-get royalty-payment-nonce) u1))
            (royalty-amount (get royalty-due harvest-data))
            (platform-fee (calculate-platform-fee royalty-amount))
            (licensor-amount (- royalty-amount platform-fee))
            (current-time (get-timestamp))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        (asserts! (not (get royalty-paid harvest-data)) err-already-exists)
        
        ;; Transfer royalty payment
        (try! (stx-transfer? royalty-amount tx-sender (as-contract tx-sender)))
        (try! (as-contract (stx-transfer? licensor-amount tx-sender (get licensor license-data))))
        (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
        
        ;; Record payment
        (map-set royalty-payments payment-id
            {
                license-id: license-id,
                payer: tx-sender,
                recipient: (get licensor license-data),
                amount: royalty-amount,
                season: season,
                payment-timestamp: current-time,
                harvest-report-verified: true
            }
        )
        
        ;; Mark harvest report as paid
        (map-set harvest-reports
            { license-id: license-id, season: season }
            (merge harvest-data { royalty-paid: true })
        )
        
        ;; Update totals
        (map-set licenses license-id
            (merge license-data {
                total-royalties-paid: (+ (get total-royalties-paid license-data) royalty-amount)
            })
        )
        
        (let
            (
                (patent-data (unwrap! (map-get? agricultural-patents (get patent-id license-data)) err-not-found))
            )
            (map-set agricultural-patents (get patent-id license-data)
                (merge patent-data {
                    total-royalties-collected: (+ (get total-royalties-collected patent-data) royalty-amount)
                })
            )
        )
        
        (var-set royalty-payment-nonce payment-id)
        (var-set timestamp-counter (+ current-time u1))
        
        (ok payment-id)
    )
)

;; ============================================================================
;; Public Functions - Territory Management
;; ============================================================================

(define-public (set-territory-restriction
    (patent-id uint)
    (territory (string-ascii 50))
    (is-exclusive bool)
    (max-hectares uint))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        
        (map-set territory-licenses
            { patent-id: patent-id, territory: territory }
            {
                is-exclusive: is-exclusive,
                current-licensee: none,
                max-hectares: max-hectares
            }
        )
        
        (ok true)
    )
)

(define-public (grant-exclusive-territory
    (patent-id uint)
    (territory (string-ascii 50))
    (licensee principal))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
            (territory-data (unwrap! (map-get? territory-licenses { patent-id: patent-id, territory: territory }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        (asserts! (get is-exclusive territory-data) err-invalid-parameters)
        
        (map-set territory-licenses
            { patent-id: patent-id, territory: territory }
            (merge territory-data { current-licensee: (some licensee) })
        )
        
        (ok true)
    )
)

;; ============================================================================
;; Public Functions - Research & Data Sharing
;; ============================================================================

(define-public (share-research-data
    (patent-id uint)
    (researcher principal)
    (data-uri (string-ascii 256))
    (access-level uint))
    (let
        (
            (patent-data (unwrap! (map-get? agricultural-patents patent-id) err-not-found))
            (current-time (get-timestamp))
        )
        (asserts! (is-eq tx-sender (get patent-holder patent-data)) err-unauthorized)
        
        (map-set research-data
            { patent-id: patent-id, researcher: researcher }
            {
                data-uri: data-uri,
                access-level: access-level,
                shared-timestamp: current-time
            }
        )
        
        (var-set timestamp-counter (+ current-time u1))
        (ok true)
    )
)

;; ============================================================================
;; Public Functions - License Management
;; ============================================================================

(define-public (revoke-license (license-id uint))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get licensor license-data)) err-unauthorized)
        
        (map-set licenses license-id
            (merge license-data { is-active: false })
        )
        
        (ok true)
    )
)

(define-public (transfer-license
    (license-id uint)
    (new-licensee principal))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        (asserts! (get is-active license-data) err-license-inactive)
        
        (map-set licenses license-id
            (merge license-data { licensee: new-licensee })
        )
        
        ;; Update user counts
        (map-set user-license-count tx-sender
            (- (default-to u0 (map-get? user-license-count tx-sender)) u1))
        (map-set user-license-count new-licensee
            (+ (default-to u0 (map-get? user-license-count new-licensee)) u1))
        
        (ok true)
    )
)

;; ============================================================================
;; Admin Functions
;; ============================================================================

(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-percentage) ;; Max 10%
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

(define-public (advance-timestamp (increment uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set timestamp-counter (+ (var-get timestamp-counter) increment))
        (ok (var-get timestamp-counter))
    )
)

;; ============================================================================
;; Utility Functions
;; ============================================================================

(define-public (batch-report-harvest
    (license-id uint)
    (seasons (list 4 uint))
    (hectares-list (list 4 uint))
    (yields-list (list 4 uint))
    (values-list (list 4 uint)))
    (let
        (
            (license-data (unwrap! (map-get? licenses license-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get licensee license-data)) err-unauthorized)
        ;; Simplified batch operation - in production would iterate properly
        (ok true)
    )
)

(define-read-only (calculate-total-license-cost
    (patent-id uint)
    (hectares uint)
    (include-breeding bool))
    (match (map-get? agricultural-patents patent-id)
        patent-data
            (let
                (
                    (base-fee (get base-license-fee patent-data))
                    (breeding-fee (if include-breeding (get breeding-rights-fee patent-data) u0))
                    (area-fee (calculate-area-based-fee hectares u100000))
                    (total (+ (+ base-fee breeding-fee) area-fee))
                )
                (ok {
                    base-fee: base-fee,
                    breeding-fee: breeding-fee,
                    area-fee: area-fee,
                    total-cost: total,
                    platform-fee: (calculate-platform-fee total)
                })
            )
        err-not-found
    )
)
