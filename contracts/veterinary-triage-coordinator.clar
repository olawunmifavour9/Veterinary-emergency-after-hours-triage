;; title: veterinary-triage-coordinator
;; version: 1.0.0
;; summary: Animal care platform for emergency triage and clinic referral coordination
;; description: Manages veterinary emergency calls, triage assessments, urgency classification, and clinic referrals

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CALL-NOT-FOUND (err u101))
(define-constant ERR-CLINIC-NOT-FOUND (err u102))
(define-constant ERR-INVALID-URGENCY (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-STATUS (err u105))
(define-constant ERR-REFERRAL-NOT-FOUND (err u106))

;; Urgency Levels
(define-constant URGENCY-CRITICAL u1)
(define-constant URGENCY-URGENT u2)
(define-constant URGENCY-MODERATE u3)
(define-constant URGENCY-MINOR u4)

;; Call Status
(define-constant STATUS-OPEN u1)
(define-constant STATUS-IN-TRIAGE u2)
(define-constant STATUS-REFERRED u3)
(define-constant STATUS-CLOSED u4)

;; Data Variables
(define-data-var call-id-nonce uint u0)
(define-data-var clinic-id-nonce uint u0)
(define-data-var referral-id-nonce uint u0)
(define-data-var assessment-id-nonce uint u0)

;; Data Maps

;; Emergency Calls
(define-map emergency-calls
  uint
  {
    owner-name: (string-ascii 100),
    owner-contact: (string-ascii 50),
    animal-name: (string-ascii 50),
    animal-species: (string-ascii 30),
    symptoms: (string-ascii 500),
    call-time: uint,
    status: uint,
    urgency-level: uint,
    coordinator: principal
  }
)

;; Triage Assessments
(define-map triage-assessments
  uint
  {
    call-id: uint,
    assessment-notes: (string-ascii 1000),
    urgency-assigned: uint,
    vital-signs: (string-ascii 200),
    recommended-action: (string-ascii 500),
    assessment-time: uint,
    assessor: principal
  }
)

;; Emergency Clinics
(define-map emergency-clinics
  uint
  {
    clinic-name: (string-ascii 100),
    address: (string-ascii 200),
    contact-number: (string-ascii 50),
    specialties: (string-ascii 300),
    available: bool,
    registered-by: principal
  }
)

;; Clinic Referrals
(define-map clinic-referrals
  uint
  {
    call-id: uint,
    clinic-id: uint,
    referral-time: uint,
    transport-guidance: (string-ascii 500),
    estimated-arrival: uint,
    admission-confirmed: bool,
    created-by: principal
  }
)

;; Case Notes
(define-map case-notes
  { call-id: uint, note-index: uint }
  {
    note-text: (string-ascii 1000),
    note-time: uint,
    author: principal
  }
)

;; Guidance Instructions
(define-map guidance-records
  uint
  {
    call-id: uint,
    instructions: (string-ascii 1000),
    follow-up-required: bool,
    provided-time: uint,
    provided-by: principal
  }
)

;; Authorized Coordinators
(define-map authorized-coordinators principal bool)

;; Call Note Counter
(define-map call-note-counts uint uint)

;; Public Functions

;; Initialize contract owner as coordinator
(map-set authorized-coordinators CONTRACT-OWNER true)

;; Register Emergency Call
(define-public (register-emergency-call
    (owner-name (string-ascii 100))
    (owner-contact (string-ascii 50))
    (animal-name (string-ascii 50))
    (animal-species (string-ascii 30))
    (symptoms (string-ascii 500)))
  (let
    (
      (new-call-id (+ (var-get call-id-nonce) u1))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (map-set emergency-calls new-call-id
      {
        owner-name: owner-name,
        owner-contact: owner-contact,
        animal-name: animal-name,
        animal-species: animal-species,
        symptoms: symptoms,
        call-time: block-height,
        status: STATUS-OPEN,
        urgency-level: u0,
        coordinator: tx-sender
      }
    )
    (var-set call-id-nonce new-call-id)
    (ok new-call-id)
  )
)

;; Perform Triage Assessment
(define-public (perform-triage-assessment
    (call-id uint)
    (assessment-notes (string-ascii 1000))
    (urgency-assigned uint)
    (vital-signs (string-ascii 200))
    (recommended-action (string-ascii 500)))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
      (new-assessment-id (+ (var-get assessment-id-nonce) u1))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-urgency urgency-assigned) ERR-INVALID-URGENCY)
    (map-set triage-assessments new-assessment-id
      {
        call-id: call-id,
        assessment-notes: assessment-notes,
        urgency-assigned: urgency-assigned,
        vital-signs: vital-signs,
        recommended-action: recommended-action,
        assessment-time: block-height,
        assessor: tx-sender
      }
    )
    (map-set emergency-calls call-id
      (merge call-data { urgency-level: urgency-assigned, status: STATUS-IN-TRIAGE })
    )
    (var-set assessment-id-nonce new-assessment-id)
    (ok new-assessment-id)
  )
)

;; Register Emergency Clinic
(define-public (register-emergency-clinic
    (clinic-name (string-ascii 100))
    (address (string-ascii 200))
    (contact-number (string-ascii 50))
    (specialties (string-ascii 300)))
  (let
    (
      (new-clinic-id (+ (var-get clinic-id-nonce) u1))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set emergency-clinics new-clinic-id
      {
        clinic-name: clinic-name,
        address: address,
        contact-number: contact-number,
        specialties: specialties,
        available: true,
        registered-by: tx-sender
      }
    )
    (var-set clinic-id-nonce new-clinic-id)
    (ok new-clinic-id)
  )
)

;; Create Clinic Referral
(define-public (create-clinic-referral
    (call-id uint)
    (clinic-id uint)
    (transport-guidance (string-ascii 500))
    (estimated-arrival uint))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
      (clinic-data (unwrap! (map-get? emergency-clinics clinic-id) ERR-CLINIC-NOT-FOUND))
      (new-referral-id (+ (var-get referral-id-nonce) u1))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get available clinic-data) ERR-CLINIC-NOT-FOUND)
    (map-set clinic-referrals new-referral-id
      {
        call-id: call-id,
        clinic-id: clinic-id,
        referral-time: block-height,
        transport-guidance: transport-guidance,
        estimated-arrival: estimated-arrival,
        admission-confirmed: false,
        created-by: tx-sender
      }
    )
    (map-set emergency-calls call-id
      (merge call-data { status: STATUS-REFERRED })
    )
    (var-set referral-id-nonce new-referral-id)
    (ok new-referral-id)
  )
)

;; Confirm Clinic Admission
(define-public (confirm-clinic-admission (referral-id uint))
  (let
    (
      (referral-data (unwrap! (map-get? clinic-referrals referral-id) ERR-REFERRAL-NOT-FOUND))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (map-set clinic-referrals referral-id
      (merge referral-data { admission-confirmed: true })
    )
    (ok true)
  )
)

;; Update Call Status
(define-public (update-call-status (call-id uint) (new-status uint))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)
    (map-set emergency-calls call-id
      (merge call-data { status: new-status })
    )
    (ok true)
  )
)

;; Record Guidance Provided
(define-public (record-guidance-provided
    (call-id uint)
    (instructions (string-ascii 1000))
    (follow-up-required bool))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (map-set guidance-records call-id
      {
        call-id: call-id,
        instructions: instructions,
        follow-up-required: follow-up-required,
        provided-time: block-height,
        provided-by: tx-sender
      }
    )
    (ok true)
  )
)

;; Add Case Notes
(define-public (add-case-note (call-id uint) (note-text (string-ascii 1000)))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
      (current-count (default-to u0 (map-get? call-note-counts call-id)))
      (new-count (+ current-count u1))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (map-set case-notes { call-id: call-id, note-index: new-count }
      {
        note-text: note-text,
        note-time: block-height,
        author: tx-sender
      }
    )
    (map-set call-note-counts call-id new-count)
    (ok new-count)
  )
)

;; Update Urgency Level
(define-public (update-urgency-level (call-id uint) (new-urgency uint))
  (let
    (
      (call-data (unwrap! (map-get? emergency-calls call-id) ERR-CALL-NOT-FOUND))
    )
    (asserts! (is-authorized-coordinator tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-urgency new-urgency) ERR-INVALID-URGENCY)
    (map-set emergency-calls call-id
      (merge call-data { urgency-level: new-urgency })
    )
    (ok true)
  )
)

;; Toggle Clinic Availability
(define-public (toggle-clinic-availability (clinic-id uint))
  (let
    (
      (clinic-data (unwrap! (map-get? emergency-clinics clinic-id) ERR-CLINIC-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set emergency-clinics clinic-id
      (merge clinic-data { available: (not (get available clinic-data)) })
    )
    (ok true)
  )
)

;; Add Authorized Coordinator
(define-public (add-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-coordinators coordinator true))
  )
)

;; Remove Authorized Coordinator
(define-public (remove-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-coordinators coordinator))
  )
)

;; Read-Only Functions

;; Get Emergency Call Details
(define-read-only (get-call-details (call-id uint))
  (ok (map-get? emergency-calls call-id))
)

;; Get Triage Assessment
(define-read-only (get-assessment (assessment-id uint))
  (ok (map-get? triage-assessments assessment-id))
)

;; Get Clinic Details
(define-read-only (get-clinic-details (clinic-id uint))
  (ok (map-get? emergency-clinics clinic-id))
)

;; Get Referral Details
(define-read-only (get-referral-details (referral-id uint))
  (ok (map-get? clinic-referrals referral-id))
)

;; Get Guidance Record
(define-read-only (get-guidance (call-id uint))
  (ok (map-get? guidance-records call-id))
)

;; Get Case Note
(define-read-only (get-case-note (call-id uint) (note-index uint))
  (ok (map-get? case-notes { call-id: call-id, note-index: note-index }))
)

;; Get Call Note Count
(define-read-only (get-note-count (call-id uint))
  (ok (default-to u0 (map-get? call-note-counts call-id)))
)

;; Check if Coordinator is Authorized
(define-read-only (is-authorized-coordinator (coordinator principal))
  (default-to false (map-get? authorized-coordinators coordinator))
)

;; Get Current Call ID
(define-read-only (get-current-call-id)
  (ok (var-get call-id-nonce))
)

;; Get Current Clinic ID
(define-read-only (get-current-clinic-id)
  (ok (var-get clinic-id-nonce))
)

;; Get Current Referral ID
(define-read-only (get-current-referral-id)
  (ok (var-get referral-id-nonce))
)

;; Private Functions

;; Validate Urgency Level
(define-private (is-valid-urgency (urgency uint))
  (or
    (is-eq urgency URGENCY-CRITICAL)
    (or
      (is-eq urgency URGENCY-URGENT)
      (or
        (is-eq urgency URGENCY-MODERATE)
        (is-eq urgency URGENCY-MINOR)
      )
    )
  )
)

;; Validate Status
(define-private (is-valid-status (status uint))
  (or
    (is-eq status STATUS-OPEN)
    (or
      (is-eq status STATUS-IN-TRIAGE)
      (or
        (is-eq status STATUS-REFERRED)
        (is-eq status STATUS-CLOSED)
      )
    )
  )
)

