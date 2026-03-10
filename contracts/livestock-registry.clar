;; Blockchain-Verified Livestock Identity System
;; A comprehensive system for managing livestock identities, preventing theft and fake vaccinations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-transfer (err u104))
(define-constant err-animal-deceased (err u105))
(define-constant err-not-authorized-vet (err u106))
(define-constant err-invalid-input (err u107))
(define-constant err-already-authorized (err u108))
(define-constant err-not-owner (err u109))

;; Data Variables
(define-data-var animal-id-nonce uint u0)
(define-data-var vaccination-id-nonce uint u0)
(define-data-var health-record-id-nonce uint u0)
(define-data-var location-record-nonce uint u0)

;; Animal Status Types
(define-constant status-active u1)
(define-constant status-deceased u2)
(define-constant status-stolen u3)
(define-constant status-quarantine u4)

;; Data Maps

;; Main animal registry
(define-map animals
  { animal-id: uint }
  {
    owner: principal,
    species: (string-ascii 50),
    breed: (string-ascii 100),
    birth-date: uint,
    registration-date: uint,
    dna-hash: (string-ascii 64),
    physical-markers: (string-ascii 200),
    microchip-id: (string-ascii 50),
    status: uint,
    current-location: (string-ascii 100)
  }
)

;; Ownership history tracking
(define-map ownership-history
  { animal-id: uint, transfer-id: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transfer-date: uint,
    transfer-reason: (string-ascii 100),
    verified: bool
  }
)

;; Track transfer count per animal
(define-map animal-transfer-count
  { animal-id: uint }
  { count: uint }
)

;; Vaccination records
(define-map vaccinations
  { vaccination-id: uint }
  {
    animal-id: uint,
    vaccine-name: (string-ascii 100),
    vaccine-batch: (string-ascii 50),
    administration-date: uint,
    veterinarian: principal,
    next-due-date: uint,
    verified: bool
  }
)

;; Track vaccination count per animal
(define-map animal-vaccination-count
  { animal-id: uint }
  { count: uint }
)

;; Health examination records
(define-map health-records
  { record-id: uint }
  {
    animal-id: uint,
    examination-date: uint,
    veterinarian: principal,
    diagnosis: (string-ascii 200),
    treatment: (string-ascii 200),
    health-status: (string-ascii 50),
    follow-up-required: bool
  }
)

;; Track health record count per animal
(define-map animal-health-count
  { animal-id: uint }
  { count: uint }
)

;; Location tracking
(define-map location-history
  { location-id: uint }
  {
    animal-id: uint,
    location: (string-ascii 100),
    arrival-date: uint,
    departure-date: (optional uint),
    recorded-by: principal
  }
)

;; Track location count per animal
(define-map animal-location-count
  { animal-id: uint }
  { count: uint }
)

;; Breeding records
(define-map breeding-records
  { animal-id: uint, breeding-id: uint }
  {
    parent-one-id: uint,
    parent-two-id: uint,
    breeding-date: uint,
    birth-date: uint,
    offspring-count: uint
  }
)

;; Track breeding count per animal
(define-map animal-breeding-count
  { animal-id: uint }
  { count: uint }
)

;; Death certificates
(define-map death-certificates
  { animal-id: uint }
  {
    death-date: uint,
    cause-of-death: (string-ascii 200),
    veterinarian: principal,
    certificate-issued-by: principal,
    verified: bool
  }
)

;; Authorized veterinarians
(define-map authorized-vets
  { vet-address: principal }
  {
    license-number: (string-ascii 50),
    authorization-date: uint,
    active: bool
  }
)

;; Stolen animal reports
(define-map stolen-reports
  { animal-id: uint }
  {
    report-date: uint,
    reported-by: principal,
    last-known-location: (string-ascii 100),
    description: (string-ascii 200),
    recovered: bool
  }
)

;; Read-only functions

;; Get animal details
(define-read-only (get-animal-info (animal-id uint))
  (map-get? animals { animal-id: animal-id })
)

;; Get ownership history
(define-read-only (get-ownership-record (animal-id uint) (transfer-id uint))
  (map-get? ownership-history { animal-id: animal-id, transfer-id: transfer-id })
)

;; Get vaccination record
(define-read-only (get-vaccination (vaccination-id uint))
  (map-get? vaccinations { vaccination-id: vaccination-id })
)

;; Get health record
(define-read-only (get-health-record (record-id uint))
  (map-get? health-records { record-id: record-id })
)

;; Get location record
(define-read-only (get-location-record (location-id uint))
  (map-get? location-history { location-id: location-id })
)

;; Get breeding record
(define-read-only (get-breeding-record (animal-id uint) (breeding-id uint))
  (map-get? breeding-records { animal-id: animal-id, breeding-id: breeding-id })
)

;; Get death certificate
(define-read-only (get-death-certificate (animal-id uint))
  (map-get? death-certificates { animal-id: animal-id })
)

;; Check if veterinarian is authorized
(define-read-only (is-authorized-vet (vet-address principal))
  (match (map-get? authorized-vets { vet-address: vet-address })
    vet-info (get active vet-info)
    false
  )
)

;; Get stolen report
(define-read-only (get-stolen-report (animal-id uint))
  (map-get? stolen-reports { animal-id: animal-id })
)

;; Get current animal ID nonce
(define-read-only (get-current-animal-id)
  (var-get animal-id-nonce)
)

;; Get transfer count for animal
(define-read-only (get-transfer-count (animal-id uint))
  (default-to { count: u0 } (map-get? animal-transfer-count { animal-id: animal-id }))
)

;; Get vaccination count for animal
(define-read-only (get-vaccination-count (animal-id uint))
  (default-to { count: u0 } (map-get? animal-vaccination-count { animal-id: animal-id }))
)

;; Verify ownership
(define-read-only (verify-ownership (animal-id uint) (claimed-owner principal))
  (match (map-get? animals { animal-id: animal-id })
    animal (ok (is-eq (get owner animal) claimed-owner))
    err-not-found
  )
)

;; Public functions

;; Authorize a veterinarian (only contract owner)
(define-public (authorize-veterinarian (vet-address principal) (license-number (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? authorized-vets { vet-address: vet-address })) err-already-authorized)
    (ok (map-set authorized-vets
      { vet-address: vet-address }
      {
        license-number: license-number,
        authorization-date: stacks-block-height,
        active: true
      }
    ))
  )
)

;; Revoke veterinarian authorization (only contract owner)
(define-public (revoke-veterinarian (vet-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? authorized-vets { vet-address: vet-address })
      vet-info
        (ok (map-set authorized-vets
          { vet-address: vet-address }
          (merge vet-info { active: false })
        ))
      err-not-found
    )
  )
)

;; Register a new animal
(define-public (register-animal
  (species (string-ascii 50))
  (breed (string-ascii 100))
  (birth-date uint)
  (dna-hash (string-ascii 64))
  (physical-markers (string-ascii 200))
  (microchip-id (string-ascii 50))
  (initial-location (string-ascii 100)))
  (let
    (
      (new-animal-id (+ (var-get animal-id-nonce) u1))
    )
    (asserts! (> (len species) u0) err-invalid-input)
    (asserts! (> (len breed) u0) err-invalid-input)
    (var-set animal-id-nonce new-animal-id)
    (map-set animals
      { animal-id: new-animal-id }
      {
        owner: tx-sender,
        species: species,
        breed: breed,
        birth-date: birth-date,
        registration-date: stacks-block-height,
        dna-hash: dna-hash,
        physical-markers: physical-markers,
        microchip-id: microchip-id,
        status: status-active,
        current-location: initial-location
      }
    )
    (ok new-animal-id)
  )
)

;; Transfer ownership
(define-public (transfer-ownership
  (animal-id uint)
  (new-owner principal)
  (transfer-reason (string-ascii 100)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (current-count (default-to { count: u0 } (map-get? animal-transfer-count { animal-id: animal-id })))
      (new-transfer-id (+ (get count current-count) u1))
    )
    (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    (asserts! (not (is-eq tx-sender new-owner)) err-invalid-transfer)
    
    (map-set ownership-history
      { animal-id: animal-id, transfer-id: new-transfer-id }
      {
        previous-owner: tx-sender,
        new-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-reason: transfer-reason,
        verified: true
      }
    )
    
    (map-set animal-transfer-count
      { animal-id: animal-id }
      { count: new-transfer-id }
    )
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { owner: new-owner })
    )
    
    (ok true)
  )
)

;; Record vaccination (only authorized vets)
(define-public (record-vaccination
  (animal-id uint)
  (vaccine-name (string-ascii 100))
  (vaccine-batch (string-ascii 50))
  (next-due-date uint))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (new-vaccination-id (+ (var-get vaccination-id-nonce) u1))
      (current-count (default-to { count: u0 } (map-get? animal-vaccination-count { animal-id: animal-id })))
    )
    (asserts! (is-authorized-vet tx-sender) err-not-authorized-vet)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    
    (var-set vaccination-id-nonce new-vaccination-id)
    
    (map-set vaccinations
      { vaccination-id: new-vaccination-id }
      {
        animal-id: animal-id,
        vaccine-name: vaccine-name,
        vaccine-batch: vaccine-batch,
        administration-date: stacks-block-height,
        veterinarian: tx-sender,
        next-due-date: next-due-date,
        verified: true
      }
    )
    
    (map-set animal-vaccination-count
      { animal-id: animal-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (ok new-vaccination-id)
  )
)

;; Record health examination (only authorized vets)
(define-public (record-health-examination
  (animal-id uint)
  (diagnosis (string-ascii 200))
  (treatment (string-ascii 200))
  (health-status (string-ascii 50))
  (follow-up-required bool))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (new-record-id (+ (var-get health-record-id-nonce) u1))
      (current-count (default-to { count: u0 } (map-get? animal-health-count { animal-id: animal-id })))
    )
    (asserts! (is-authorized-vet tx-sender) err-not-authorized-vet)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    
    (var-set health-record-id-nonce new-record-id)
    
    (map-set health-records
      { record-id: new-record-id }
      {
        animal-id: animal-id,
        examination-date: stacks-block-height,
        veterinarian: tx-sender,
        diagnosis: diagnosis,
        treatment: treatment,
        health-status: health-status,
        follow-up-required: follow-up-required
      }
    )
    
    (map-set animal-health-count
      { animal-id: animal-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (ok new-record-id)
  )
)

;; Update animal location
(define-public (update-location
  (animal-id uint)
  (new-location (string-ascii 100)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (new-location-id (+ (var-get location-record-nonce) u1))
      (current-count (default-to { count: u0 } (map-get? animal-location-count { animal-id: animal-id })))
    )
    (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    
    (var-set location-record-nonce new-location-id)
    
    (map-set location-history
      { location-id: new-location-id }
      {
        animal-id: animal-id,
        location: new-location,
        arrival-date: stacks-block-height,
        departure-date: none,
        recorded-by: tx-sender
      }
    )
    
    (map-set animal-location-count
      { animal-id: animal-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { current-location: new-location })
    )
    
    (ok new-location-id)
  )
)

;; Record breeding event
(define-public (record-breeding
  (offspring-id uint)
  (parent-one-id uint)
  (parent-two-id uint)
  (breeding-date uint)
  (offspring-count uint))
  (let
    (
      (offspring (unwrap! (map-get? animals { animal-id: offspring-id }) err-not-found))
      (parent-one (unwrap! (map-get? animals { animal-id: parent-one-id }) err-not-found))
      (parent-two (unwrap! (map-get? animals { animal-id: parent-two-id }) err-not-found))
      (current-count (default-to { count: u0 } (map-get? animal-breeding-count { animal-id: offspring-id })))
      (new-breeding-id (+ (get count current-count) u1))
    )
    (asserts! (is-eq (get owner offspring) tx-sender) err-not-owner)
    
    (map-set breeding-records
      { animal-id: offspring-id, breeding-id: new-breeding-id }
      {
        parent-one-id: parent-one-id,
        parent-two-id: parent-two-id,
        breeding-date: breeding-date,
        birth-date: (get birth-date offspring),
        offspring-count: offspring-count
      }
    )
    
    (map-set animal-breeding-count
      { animal-id: offspring-id }
      { count: new-breeding-id }
    )
    
    (ok new-breeding-id)
  )
)

;; Issue death certificate (only authorized vets)
(define-public (issue-death-certificate
  (animal-id uint)
  (death-date uint)
  (cause-of-death (string-ascii 200)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
    )
    (asserts! (is-authorized-vet tx-sender) err-not-authorized-vet)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    
    (map-set death-certificates
      { animal-id: animal-id }
      {
        death-date: death-date,
        cause-of-death: cause-of-death,
        veterinarian: tx-sender,
        certificate-issued-by: tx-sender,
        verified: true
      }
    )
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { status: status-deceased })
    )
    
    (ok true)
  )
)

;; Report stolen animal
(define-public (report-stolen
  (animal-id uint)
  (last-known-location (string-ascii 100))
  (description (string-ascii 200)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
    )
    (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
    (asserts! (not (is-eq (get status animal) status-deceased)) err-animal-deceased)
    
    (map-set stolen-reports
      { animal-id: animal-id }
      {
        report-date: stacks-block-height,
        reported-by: tx-sender,
        last-known-location: last-known-location,
        description: description,
        recovered: false
      }
    )
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { status: status-stolen })
    )
    
    (ok true)
  )
)

;; Mark stolen animal as recovered
(define-public (mark-recovered (animal-id uint))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (stolen-report (unwrap! (map-get? stolen-reports { animal-id: animal-id }) err-not-found))
    )
    (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
    (asserts! (is-eq (get status animal) status-stolen) err-invalid-input)
    
    (map-set stolen-reports
      { animal-id: animal-id }
      (merge stolen-report { recovered: true })
    )
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { status: status-active })
    )
    
    (ok true)
  )
)

;; Update animal status (owner only)
(define-public (update-animal-status (animal-id uint) (new-status uint))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
    )
    (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
    (asserts! (or (is-eq new-status status-active)
                  (is-eq new-status status-quarantine)) err-invalid-input)
    
    (map-set animals
      { animal-id: animal-id }
      (merge animal { status: new-status })
    )
    
    (ok true)
  )
)

;; title: livestock-registry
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

