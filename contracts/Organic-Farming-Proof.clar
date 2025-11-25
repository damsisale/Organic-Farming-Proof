(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_EXPIRED_CERT (err u104))
(define-constant ERR_INSUFFICIENT_STAKE (err u105))
(define-constant ERR_INVALID_STATUS (err u106))

(define-constant CONTRACT_OWNER tx-sender)
(define-constant MIN_CERTIFIER_STAKE u1000000)
(define-constant CERT_DURATION_BLOCKS u52560)

(define-data-var next-farm-id uint u1)
(define-data-var next-cert-id uint u1)
(define-data-var next-inspection-id uint u1)

(define-map farms
    uint
    {
        owner: principal,
        name: (string-ascii 64),
        location: (string-ascii 128),
        size-acres: uint,
        crop-types: (list 10 (string-ascii 32)),
        created-at: uint,
        is-active: bool,
    }
)

(define-map certifiers
    principal
    {
        name: (string-ascii 64),
        license-number: (string-ascii 32),
        stake-amount: uint,
        total-certs-issued: uint,
        reputation-score: uint,
        is-active: bool,
        registered-at: uint,
    }
)

(define-map certificates
    uint
    {
        farm-id: uint,
        certifier: principal,
        cert-type: (string-ascii 32),
        issued-at: uint,
        expires-at: uint,
        status: (string-ascii 16),
        inspection-report: (string-ascii 256),
        grade: (string-ascii 8),
    }
)

(define-map inspections
    uint
    {
        farm-id: uint,
        inspector: principal,
        inspection-date: uint,
        soil-health-score: uint,
        water-quality-score: uint,
        pest-management-score: uint,
        biodiversity-score: uint,
        overall-score: uint,
        notes: (string-ascii 512),
        photos-hash: (string-ascii 64),
    }
)

(define-map farm-certifications
    uint
    (list 20 uint)
)
(define-map certifier-stakes
    principal
    uint
)
(define-map farm-inspections
    uint
    (list 50 uint)
)
(define-map certifier-certificates
    principal
    (list 200 uint)
)

(define-read-only (get-farm (farm-id uint))
    (map-get? farms farm-id)
)

(define-read-only (get-certifier (certifier principal))
    (map-get? certifiers certifier)
)

(define-read-only (get-certificate (cert-id uint))
    (map-get? certificates cert-id)
)

(define-read-only (get-inspection (inspection-id uint))
    (map-get? inspections inspection-id)
)

(define-read-only (get-farm-certifications (farm-id uint))
    (default-to (list) (map-get? farm-certifications farm-id))
)

(define-read-only (get-farm-inspections (farm-id uint))
    (default-to (list) (map-get? farm-inspections farm-id))
)

(define-read-only (get-certifier-certificates (certifier principal))
    (default-to (list) (map-get? certifier-certificates certifier))
)

(define-read-only (is-certificate-valid (cert-id uint))
    (match (get-certificate cert-id)
        cert-data (let (
                (expires-at (get expires-at cert-data))
                (status (get status cert-data))
            )
            (and
                (is-eq status "active")
                (> expires-at stacks-block-height)
            )
        )
        false
    )
)

(define-read-only (get-farm-valid-certs (farm-id uint))
    (let ((cert-ids (get-farm-certifications farm-id)))
        (filter is-certificate-valid cert-ids)
    )
)

(define-public (register-farm
        (name (string-ascii 64))
        (location (string-ascii 128))
        (size-acres uint)
        (crop-types (list 10 (string-ascii 32)))
    )
    (let ((farm-id (var-get next-farm-id)))
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (asserts! (> size-acres u0) ERR_INVALID_PARAMS)
        (map-set farms farm-id {
            owner: tx-sender,
            name: name,
            location: location,
            size-acres: size-acres,
            crop-types: crop-types,
            created-at: stacks-block-height,
            is-active: true,
        })
        (var-set next-farm-id (+ farm-id u1))
        (ok farm-id)
    )
)

(define-public (register-certifier
        (name (string-ascii 64))
        (license-number (string-ascii 32))
    )
    (let ((stake-amount (stx-get-balance tx-sender)))
        (asserts! (>= stake-amount MIN_CERTIFIER_STAKE) ERR_INSUFFICIENT_STAKE)
        (asserts! (is-none (get-certifier tx-sender)) ERR_ALREADY_EXISTS)
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (try! (stx-transfer? MIN_CERTIFIER_STAKE tx-sender (as-contract tx-sender)))
        (map-set certifiers tx-sender {
            name: name,
            license-number: license-number,
            stake-amount: MIN_CERTIFIER_STAKE,
            total-certs-issued: u0,
            reputation-score: u100,
            is-active: true,
            registered-at: stacks-block-height,
        })
        (map-set certifier-stakes tx-sender MIN_CERTIFIER_STAKE)
        (ok true)
    )
)

(define-public (conduct-inspection
        (farm-id uint)
        (soil-health uint)
        (water-quality uint)
        (pest-management uint)
        (biodiversity uint)
        (notes (string-ascii 512))
        (photos-hash (string-ascii 64))
    )
    (let (
            (inspection-id (var-get next-inspection-id))
            (overall-score (/ (+ soil-health water-quality pest-management biodiversity) u4))
        )
        (asserts! (is-some (get-farm farm-id)) ERR_NOT_FOUND)
        (asserts! (is-some (get-certifier tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (<= soil-health u100) ERR_INVALID_PARAMS)
        (asserts! (<= water-quality u100) ERR_INVALID_PARAMS)
        (asserts! (<= pest-management u100) ERR_INVALID_PARAMS)
        (asserts! (<= biodiversity u100) ERR_INVALID_PARAMS)

        (map-set inspections inspection-id {
            farm-id: farm-id,
            inspector: tx-sender,
            inspection-date: stacks-block-height,
            soil-health-score: soil-health,
            water-quality-score: water-quality,
            pest-management-score: pest-management,
            biodiversity-score: biodiversity,
            overall-score: overall-score,
            notes: notes,
            photos-hash: photos-hash,
        })

        (let ((current-inspections (get-farm-inspections farm-id)))
            (map-set farm-inspections farm-id
                (unwrap!
                    (as-max-len? (append current-inspections inspection-id) u50)
                    ERR_INVALID_PARAMS
                ))
        )

        (var-set next-inspection-id (+ inspection-id u1))
        (ok inspection-id)
    )
)

(define-public (issue-certificate
        (farm-id uint)
        (cert-type (string-ascii 32))
        (inspection-report (string-ascii 256))
        (grade (string-ascii 8))
    )
    (let (
            (cert-id (var-get next-cert-id))
            (expires-at (+ stacks-block-height CERT_DURATION_BLOCKS))
        )
        (asserts! (is-some (get-farm farm-id)) ERR_NOT_FOUND)
        (asserts! (is-some (get-certifier tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (> (len cert-type) u0) ERR_INVALID_PARAMS)

        (map-set certificates cert-id {
            farm-id: farm-id,
            certifier: tx-sender,
            cert-type: cert-type,
            issued-at: stacks-block-height,
            expires-at: expires-at,
            status: "active",
            inspection-report: inspection-report,
            grade: grade,
        })

        (let (
                (current-certs (get-farm-certifications farm-id))
                (certifier-data (unwrap! (get-certifier tx-sender) ERR_NOT_FOUND))
                (portfolio (get-certifier-certificates tx-sender))
            )
            (map-set farm-certifications farm-id
                (unwrap! (as-max-len? (append current-certs cert-id) u20)
                    ERR_INVALID_PARAMS
                ))

            (map-set certifiers tx-sender
                (merge certifier-data { total-certs-issued: (+ (get total-certs-issued certifier-data) u1) })
            )

            (map-set certifier-certificates tx-sender
                (unwrap! (as-max-len? (append portfolio cert-id) u200)
                    ERR_INVALID_PARAMS
                ))
        )

        (var-set next-cert-id (+ cert-id u1))
        (ok cert-id)
    )
)

(define-public (revoke-certificate (cert-id uint))
    (let ((cert-data (unwrap! (get-certificate cert-id) ERR_NOT_FOUND)))
        (asserts! (is-eq (get certifier cert-data) tx-sender) ERR_UNAUTHORIZED)
        (map-set certificates cert-id (merge cert-data { status: "revoked" }))
        (ok true)
    )
)

(define-public (update-farm-status
        (farm-id uint)
        (is-active bool)
    )
    (let ((farm-data (unwrap! (get-farm farm-id) ERR_NOT_FOUND)))
        (asserts! (is-eq (get owner farm-data) tx-sender) ERR_UNAUTHORIZED)
        (map-set farms farm-id (merge farm-data { is-active: is-active }))
        (ok true)
    )
)

(define-public (withdraw-certifier-stake)
    (let (
            (stake-amount (default-to u0 (map-get? certifier-stakes tx-sender)))
            (certifier-data (unwrap! (get-certifier tx-sender) ERR_NOT_FOUND))
        )
        (asserts! (not (get is-active certifier-data)) ERR_INVALID_STATUS)
        (asserts! (> stake-amount u0) ERR_NOT_FOUND)

        (try! (as-contract (stx-transfer? stake-amount tx-sender tx-sender)))
        (map-delete certifier-stakes tx-sender)
        (ok stake-amount)
    )
)

(define-public (deactivate-certifier)
    (let ((certifier-data (unwrap! (get-certifier tx-sender) ERR_NOT_FOUND)))
        (map-set certifiers tx-sender (merge certifier-data { is-active: false }))
        (ok true)
    )
)

(define-data-var ofp-meta-owner principal tx-sender)
(define-data-var ofp-meta-uri (optional (string-utf8 256)) none)
(define-data-var ofp-meta-hash (optional (buff 32)) none)

(define-read-only (ofp-get-metadata)
    {
        uri: (var-get ofp-meta-uri),
        hash: (var-get ofp-meta-hash),
    }
)

(define-read-only (ofp-get-metadata-owner)
    (var-get ofp-meta-owner)
)

(define-public (ofp-set-metadata
        (uri (string-utf8 256))
        (hash (buff 32))
    )
    (begin
        (asserts! (is-eq tx-sender (var-get ofp-meta-owner)) ERR_UNAUTHORIZED)
        (var-set ofp-meta-uri (some uri))
        (var-set ofp-meta-hash (some hash))
        (ok true)
    )
)

(define-public (ofp-clear-metadata)
    (begin
        (asserts! (is-eq tx-sender (var-get ofp-meta-owner)) ERR_UNAUTHORIZED)
        (var-set ofp-meta-uri none)
        (var-set ofp-meta-hash none)
        (ok true)
    )
)

(define-public (ofp-transfer-meta-ownership (new-owner principal))
    (begin
        (asserts! (is-eq tx-sender (var-get ofp-meta-owner)) ERR_UNAUTHORIZED)
        (var-set ofp-meta-owner new-owner)
        (ok true)
    )
)
