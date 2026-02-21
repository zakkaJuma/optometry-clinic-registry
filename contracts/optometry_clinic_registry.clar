;; title: optometry_clinic_registry
;; version: 1.0.0
;; summary: Smart contract for Optometry Clinic Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var total-clinics uint u0)
(define-data-var contract-owner principal tx-sender)

(define-map clinics
  { clinic-id: uint }
  {
    name: (string-ascii 100),
    address: (string-ascii 200),
    phone: (string-ascii 20),
    owner: principal,
    registered-at: uint,
    is-active: bool,
    patient-count: uint
  }
)

(define-map clinic-certifications
  { clinic-id: uint, cert-index: uint }
  {
    cert-name: (string-ascii 100),
    issued-year: uint
  }
)

(define-map optometrist-roster
  { clinic-id: uint, optometrist-id: uint }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    specialization: (string-ascii 100),
    added-at: uint
  }
)

(define-public (register-clinic (name (string-ascii 100)) (address (string-ascii 200)) (phone (string-ascii 20)))
  (let
    (
      (clinic-id (+ (var-get total-clinics) u1))
    )
    (if (is-eq name "")
      (err ERR-INVALID-INPUT)
      (begin
        (map-set clinics
          { clinic-id: clinic-id }
          {
            name: name,
            address: address,
            phone: phone,
            owner: tx-sender,
            registered-at: burn-block-height,
            is-active: true,
            patient-count: u0
          }
        )
        (var-set total-clinics clinic-id)
        (ok clinic-id)
      )
    )
  )
)

(define-public (add-optometrist (clinic-id uint) (opt-name (string-ascii 100)) (license (string-ascii 50)) (specialization (string-ascii 100)))
  (let
    (
      (clinic (map-get? clinics { clinic-id: clinic-id }))
    )
    (match clinic
      clinic-data
      (if (is-eq (get owner clinic-data) tx-sender)
        (let
          (
            (opt-id u1)
          )
          (map-set optometrist-roster
            { clinic-id: clinic-id, optometrist-id: opt-id }
            {
              name: opt-name,
              license-number: license,
              specialization: specialization,
              added-at: burn-block-height
            }
          )
          (ok opt-id)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (add-certification (clinic-id uint) (cert-name (string-ascii 100)) (issued-year uint))
  (let
    (
      (clinic (map-get? clinics { clinic-id: clinic-id }))
    )
    (match clinic
      clinic-data
      (if (is-eq (get owner clinic-data) tx-sender)
        (begin
          (map-set clinic-certifications
            { clinic-id: clinic-id, cert-index: u1 }
            { cert-name: cert-name, issued-year: issued-year }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-patient-count (clinic-id uint) (new-count uint))
  (let
    (
      (clinic (map-get? clinics { clinic-id: clinic-id }))
    )
    (match clinic
      clinic-data
      (if (is-eq (get owner clinic-data) tx-sender)
        (begin
          (map-set clinics
            { clinic-id: clinic-id }
            (merge clinic-data { patient-count: new-count })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-clinic-info (clinic-id uint))
  (map-get? clinics { clinic-id: clinic-id })
)

(define-read-only (get-total-clinics)
  (ok (var-get total-clinics))
)

(define-read-only (get-optometrist (clinic-id uint) (optometrist-id uint))
  (map-get? optometrist-roster { clinic-id: clinic-id, optometrist-id: optometrist-id })
)
