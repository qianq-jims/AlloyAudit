;; title: AlloyAudit
;; version: 1.0.0
;; summary: Tokenizes precious metal purity and origin data with on-chain certification
;; description: Provides transparent derivative of quality for precious metals through NFT-based certifications

;; traits
;;

;; token definitions
;; NFT representing certified precious metal assets
(define-non-fungible-token alloy-certificate uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-purity (err u104))
(define-constant err-invalid-weight (err u105))

;; Metal types
(define-constant METAL-GOLD u1)
(define-constant METAL-SILVER u2)
(define-constant METAL-PLATINUM u3)
(define-constant METAL-PALLADIUM u4)

;; data vars
;;
(define-data-var last-certificate-id uint u0)
(define-data-var authorized-certifiers (list 20 principal) (list))

;; data maps
;;
;; Certificate metadata storage
(define-map certificates
    uint
    {
        metal-type: uint,
        purity: uint,           ;; Purity in basis points (e.g., 9999 = 99.99%)
        weight: uint,            ;; Weight in grams (multiplied by 1000 for decimals)
        origin: (string-ascii 50),
        certifier: principal,
        timestamp: uint,
        batch-id: (string-ascii 50),
        verified: bool
    }
)

;; Track certificate ownership history
(define-map certificate-history
    uint
    (list 50 {owner: principal, timestamp: uint})
)

;; Certifier status tracking
(define-map certifier-status
    principal
    {authorized: bool, certificates-issued: uint}
)

;; public functions
;;

;; Add or remove authorized certifiers (owner only)
(define-public (add-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set certifier-status certifier {authorized: true, certificates-issued: u0})
        (ok true)
    )
)

(define-public (remove-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set certifier-status certifier {authorized: false, certificates-issued: u0})
        (ok true)
    )
)

;; Issue a new certificate for precious metal
(define-public (issue-certificate
    (recipient principal)
    (metal-type uint)
    (purity uint)
    (weight uint)
    (origin (string-ascii 50))
    (batch-id (string-ascii 50))
)
    (let
        (
            (certificate-id (+ (var-get last-certificate-id) u1))
            (certifier-info (default-to {authorized: false, certificates-issued: u0}
                (map-get? certifier-status tx-sender)))
        )
        ;; Validate certifier authorization
        (asserts! (or (is-eq tx-sender contract-owner)
            (get authorized certifier-info)) err-not-authorized)

        ;; Validate purity (0-10000 basis points = 0-100%)
        (asserts! (<= purity u10000) err-invalid-purity)

        ;; Validate weight (must be greater than 0)
        (asserts! (> weight u0) err-invalid-weight)

        ;; Mint NFT certificate
        (try! (nft-mint? alloy-certificate certificate-id recipient))

        ;; Store certificate metadata
        (map-set certificates certificate-id {
            metal-type: metal-type,
            purity: purity,
            weight: weight,
            origin: origin,
            certifier: tx-sender,
            timestamp: stacks-block-height,
            batch-id: batch-id,
            verified: true
        })

        ;; Initialize certificate history
        (map-set certificate-history certificate-id
            (list {owner: recipient, timestamp: stacks-block-height}))

        ;; Update certifier stats
        (map-set certifier-status tx-sender {
            authorized: (get authorized certifier-info),
            certificates-issued: (+ (get certificates-issued certifier-info) u1)
        })

        ;; Increment certificate ID
        (var-set last-certificate-id certificate-id)

        (ok certificate-id)
    )
)

;; Transfer certificate to new owner
(define-public (transfer-certificate (certificate-id uint) (sender principal) (recipient principal))
    (let
        (
            (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
            (history (default-to (list) (map-get? certificate-history certificate-id)))
        )
        ;; Verify ownership
        (asserts! (is-eq (unwrap! (nft-get-owner? alloy-certificate certificate-id) err-not-found) sender)
            err-not-authorized)

        ;; Transfer NFT
        (try! (nft-transfer? alloy-certificate certificate-id sender recipient))

        ;; Update history
        (map-set certificate-history certificate-id
            (unwrap! (as-max-len? (append history {owner: recipient, timestamp: stacks-block-height}) u50)
                err-not-found))

        (ok true)
    )
)

;; Update certificate verification status (certifier or owner only)
(define-public (update-verification (certificate-id uint) (verified bool))
    (let
        (
            (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
        )
        ;; Only original certifier or contract owner can update
        (asserts! (or (is-eq tx-sender contract-owner)
            (is-eq tx-sender (get certifier certificate))) err-not-authorized)

        ;; Update verification status
        (map-set certificates certificate-id
            (merge certificate {verified: verified}))

        (ok true)
    )
)

;; read only functions
;;

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
    (ok (map-get? certificates certificate-id))
)

;; Get certificate owner
(define-read-only (get-certificate-owner (certificate-id uint))
    (ok (nft-get-owner? alloy-certificate certificate-id))
)

;; Get certificate history
(define-read-only (get-certificate-history (certificate-id uint))
    (ok (map-get? certificate-history certificate-id))
)

;; Get certifier status
(define-read-only (get-certifier-status (certifier principal))
    (ok (map-get? certifier-status certifier))
)

;; Check if address is authorized certifier
(define-read-only (is-authorized-certifier (certifier principal))
    (ok (default-to false
        (get authorized (map-get? certifier-status certifier))))
)

;; Get last certificate ID
(define-read-only (get-last-certificate-id)
    (ok (var-get last-certificate-id))
)

;; Calculate quality score based on purity and verification
(define-read-only (get-quality-score (certificate-id uint))
    (let
        (
            (certificate (unwrap! (map-get? certificates certificate-id) err-not-found))
            (base-score (get purity certificate))
            (verified-bonus (if (get verified certificate) u100 u0))
        )
        (ok (+ base-score verified-bonus))
    )
)

;; Get certificate purity percentage (returns basis points)
(define-read-only (get-purity (certificate-id uint))
    (ok (get purity (unwrap! (map-get? certificates certificate-id) err-not-found)))
)

;; Get certificate origin
(define-read-only (get-origin (certificate-id uint))
    (ok (get origin (unwrap! (map-get? certificates certificate-id) err-not-found)))
)

;; private functions
;;
