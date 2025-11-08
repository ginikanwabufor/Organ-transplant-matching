;; Transplant Matcher Smart Contract
;; Healthcare coordination platform for organ donor-recipient matching

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-blood-type (err u105))
(define-constant err-invalid-urgency (err u106))
(define-constant err-no-match (err u107))
(define-constant err-match-already-processed (err u108))
(define-constant err-donor-unavailable (err u109))

;; Organ types
(define-constant organ-heart u1)
(define-constant organ-kidney u2)
(define-constant organ-liver u3)
(define-constant organ-lung u4)
(define-constant organ-pancreas u5)

;; Blood types (simplified ABO system)
(define-constant blood-type-o u1)
(define-constant blood-type-a u2)
(define-constant blood-type-b u3)
(define-constant blood-type-ab u4)

;; Match status
(define-constant match-pending u1)
(define-constant match-accepted u2)
(define-constant match-rejected u3)
(define-constant match-completed u4)

;; Urgency levels
(define-constant urgency-stable u1)
(define-constant urgency-moderate u2)
(define-constant urgency-high u3)
(define-constant urgency-critical u4)

;; Data Variables
(define-data-var next-donor-id uint u1)
(define-data-var next-recipient-id uint u1)
(define-data-var next-match-id uint u1)
(define-data-var next-transplant-id uint u1)

;; Data Maps
(define-map donors
  { donor-id: uint }
  {
    donor-principal: principal,
    organ-type: uint,
    blood-type: uint,
    age: uint,
    hla-markers: (string-ascii 100),
    hospital-location: (string-ascii 100),
    registration-block: uint,
    available: bool,
    living-donor: bool
  }
)

(define-map donor-principal-to-id
  { donor-principal: principal }
  { donor-id: uint }
)

(define-map recipients
  { recipient-id: uint }
  {
    recipient-principal: principal,
    organ-needed: uint,
    blood-type: uint,
    age: uint,
    hla-requirements: (string-ascii 100),
    hospital-location: (string-ascii 100),
    urgency-score: uint,
    registration-block: uint,
    time-on-waitlist: uint,
    active: bool
  }
)

(define-map recipient-principal-to-id
  { recipient-principal: principal }
  { recipient-id: uint }
)

(define-map matches
  { match-id: uint }
  {
    donor-id: uint,
    recipient-id: uint,
    compatibility-score: uint,
    match-block: uint,
    status: uint,
    coordinator: principal,
    rejection-reason: (optional (string-utf8 500)),
    logistics-notes: (optional (string-utf8 500))
  }
)

(define-map transplant-outcomes
  { transplant-id: uint }
  {
    match-id: uint,
    surgery-block: uint,
    success: bool,
    complications: (optional (string-utf8 500)),
    follow-up-status: (string-utf8 200)
  }
)

(define-map authorized-coordinators
  { coordinator: principal }
  { authorized: bool }
)

(define-map waitlist-counts
  { organ-type: uint }
  { count: uint }
)

(define-map donor-counts
  { organ-type: uint }
  { count: uint }
)

;; Private Functions

(define-private (check-blood-compatibility (donor-blood uint) (recipient-blood uint))
  ;; O can donate to all, AB can receive from all
  ;; A can donate to A and AB, receive from A and O
  ;; B can donate to B and AB, receive from B and O
  (if (is-eq donor-blood blood-type-o)
    true
    (if (is-eq recipient-blood blood-type-ab)
      true
      (if (is-eq donor-blood recipient-blood)
        true
        false
      )
    )
  )
)

(define-private (calculate-compatibility (donor-id uint) (recipient-id uint))
  (let
    (
      (donor-data (unwrap! (map-get? donors { donor-id: donor-id }) u0))
      (recipient-data (unwrap! (map-get? recipients { recipient-id: recipient-id }) u0))
      (blood-compat (if (check-blood-compatibility (get blood-type donor-data) (get blood-type recipient-data)) u50 u0))
      (organ-match (if (is-eq (get organ-type donor-data) (get organ-needed recipient-data)) u30 u0))
      (urgency-bonus (/ (get urgency-score recipient-data) u4))
    )
    (+ blood-compat organ-match urgency-bonus)
  )
)

(define-private (update-waitlist-count (organ-type uint) (increment bool))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? waitlist-counts { organ-type: organ-type })))
      (new-count (if increment
                   (+ (get count current-count) u1)
                   (if (> (get count current-count) u0)
                     (- (get count current-count) u1)
                     u0)))
    )
    (map-set waitlist-counts { organ-type: organ-type } { count: new-count })
    true
  )
)

(define-private (update-donor-count (organ-type uint) (increment bool))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? donor-counts { organ-type: organ-type })))
      (new-count (if increment
                   (+ (get count current-count) u1)
                   (if (> (get count current-count) u0)
                     (- (get count current-count) u1)
                     u0)))
    )
    (map-set donor-counts { organ-type: organ-type } { count: new-count })
    true
  )
)

;; Public Functions

;; Authorize coordinator (owner only)
(define-public (authorize-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-coordinators { coordinator: coordinator } { authorized: true })
    (ok true)
  )
)

;; Register organ donor
(define-public (register-donor (organ-type uint) (blood-type uint) (age uint) 
                               (hla-markers (string-ascii 100)) (hospital (string-ascii 100))
                               (living bool))
  (let
    (
      (donor-id (var-get next-donor-id))
    )
    (asserts! (is-none (map-get? donor-principal-to-id { donor-principal: tx-sender })) err-already-exists)
    (asserts! (and (>= organ-type u1) (<= organ-type u5)) err-invalid-blood-type)
    (asserts! (and (>= blood-type u1) (<= blood-type u4)) err-invalid-blood-type)
    (asserts! (> age u0) err-invalid-urgency)
    
    (map-set donors
      { donor-id: donor-id }
      {
        donor-principal: tx-sender,
        organ-type: organ-type,
        blood-type: blood-type,
        age: age,
        hla-markers: hla-markers,
        hospital-location: hospital,
        registration-block: stacks-block-height,
        available: true,
        living-donor: living
      }
    )
    
    (map-set donor-principal-to-id
      { donor-principal: tx-sender }
      { donor-id: donor-id }
    )
    
    (update-donor-count organ-type true)
    (var-set next-donor-id (+ donor-id u1))
    (ok donor-id)
  )
)

;; Register transplant recipient
(define-public (register-recipient (organ-needed uint) (blood-type uint) (age uint)
                                   (hla-requirements (string-ascii 100)) (hospital (string-ascii 100))
                                   (urgency uint))
  (let
    (
      (recipient-id (var-get next-recipient-id))
    )
    (asserts! (is-none (map-get? recipient-principal-to-id { recipient-principal: tx-sender })) err-already-exists)
    (asserts! (and (>= organ-needed u1) (<= organ-needed u5)) err-invalid-blood-type)
    (asserts! (and (>= blood-type u1) (<= blood-type u4)) err-invalid-blood-type)
    (asserts! (> age u0) err-invalid-urgency)
    (asserts! (and (>= urgency u1) (<= urgency u100)) err-invalid-urgency)
    
    (map-set recipients
      { recipient-id: recipient-id }
      {
        recipient-principal: tx-sender,
        organ-needed: organ-needed,
        blood-type: blood-type,
        age: age,
        hla-requirements: hla-requirements,
        hospital-location: hospital,
        urgency-score: urgency,
        registration-block: stacks-block-height,
        time-on-waitlist: u0,
        active: true
      }
    )
    
    (map-set recipient-principal-to-id
      { recipient-principal: tx-sender }
      { recipient-id: recipient-id }
    )
    
    (update-waitlist-count organ-needed true)
    (var-set next-recipient-id (+ recipient-id u1))
    (ok recipient-id)
  )
)

;; Update recipient urgency (coordinators only)
(define-public (update-recipient-urgency (recipient-id uint) (new-urgency uint))
  (let
    (
      (recipient-data (unwrap! (map-get? recipients { recipient-id: recipient-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (and (>= new-urgency u1) (<= new-urgency u100)) err-invalid-urgency)
    
    (map-set recipients
      { recipient-id: recipient-id }
      (merge recipient-data { urgency-score: new-urgency })
    )
    (ok true)
  )
)

;; Generate match (coordinators only)
(define-public (generate-match (donor-id uint) (recipient-id uint))
  (let
    (
      (match-id (var-get next-match-id))
      (donor-data (unwrap! (map-get? donors { donor-id: donor-id }) err-not-found))
      (recipient-data (unwrap! (map-get? recipients { recipient-id: recipient-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
      (compat-score (calculate-compatibility donor-id recipient-id))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (get available donor-data) err-donor-unavailable)
    (asserts! (get active recipient-data) err-invalid-status)
    (asserts! (> compat-score u0) err-no-match)
    (asserts! (is-eq (get organ-type donor-data) (get organ-needed recipient-data)) err-no-match)
    
    (map-set matches
      { match-id: match-id }
      {
        donor-id: donor-id,
        recipient-id: recipient-id,
        compatibility-score: compat-score,
        match-block: stacks-block-height,
        status: match-pending,
        coordinator: tx-sender,
        rejection-reason: none,
        logistics-notes: none
      }
    )
    
    (var-set next-match-id (+ match-id u1))
    (ok match-id)
  )
)

;; Accept match (coordinators only)
(define-public (accept-match (match-id uint) (logistics (string-utf8 500)))
  (let
    (
      (match-data (unwrap! (map-get? matches { match-id: match-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
      (donor-data (unwrap! (map-get? donors { donor-id: (get donor-id match-data) }) err-not-found))
      (recipient-data (unwrap! (map-get? recipients { recipient-id: (get recipient-id match-data) }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (is-eq (get status match-data) match-pending) err-match-already-processed)
    
    ;; Update match status
    (map-set matches
      { match-id: match-id }
      (merge match-data 
        { 
          status: match-accepted,
          logistics-notes: (some logistics)
        }
      )
    )
    
    ;; Mark donor as unavailable
    (map-set donors
      { donor-id: (get donor-id match-data) }
      (merge donor-data { available: false })
    )
    
    ;; Mark recipient as inactive (matched)
    (map-set recipients
      { recipient-id: (get recipient-id match-data) }
      (merge recipient-data { active: false })
    )
    
    ;; Update counts
    (update-donor-count (get organ-type donor-data) false)
    (update-waitlist-count (get organ-needed recipient-data) false)
    
    (ok true)
  )
)

;; Reject match (coordinators only)
(define-public (reject-match (match-id uint) (reason (string-utf8 500)))
  (let
    (
      (match-data (unwrap! (map-get? matches { match-id: match-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (is-eq (get status match-data) match-pending) err-match-already-processed)
    
    (map-set matches
      { match-id: match-id }
      (merge match-data 
        { 
          status: match-rejected,
          rejection-reason: (some reason)
        }
      )
    )
    (ok true)
  )
)

;; Complete transplant (coordinators only)
(define-public (complete-transplant (match-id uint))
  (let
    (
      (match-data (unwrap! (map-get? matches { match-id: match-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (is-eq (get status match-data) match-accepted) err-invalid-status)
    
    (map-set matches
      { match-id: match-id }
      (merge match-data { status: match-completed })
    )
    (ok true)
  )
)

;; Record transplant outcome (coordinators only)
(define-public (record-outcome (match-id uint) (success bool) 
                                (complications (optional (string-utf8 500)))
                                (follow-up (string-utf8 200)))
  (let
    (
      (transplant-id (var-get next-transplant-id))
      (match-data (unwrap! (map-get? matches { match-id: match-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    (asserts! (is-eq (get status match-data) match-completed) err-invalid-status)
    
    (map-set transplant-outcomes
      { transplant-id: transplant-id }
      {
        match-id: match-id,
        surgery-block: stacks-block-height,
        success: success,
        complications: complications,
        follow-up-status: follow-up
      }
    )
    
    (var-set next-transplant-id (+ transplant-id u1))
    (ok transplant-id)
  )
)

;; Deactivate donor
(define-public (deactivate-donor (donor-id uint))
  (let
    (
      (donor-data (unwrap! (map-get? donors { donor-id: donor-id }) err-not-found))
    )
    (asserts! (is-eq (get donor-principal donor-data) tx-sender) err-unauthorized)
    
    (map-set donors
      { donor-id: donor-id }
      (merge donor-data { available: false })
    )
    
    (if (get available donor-data)
      (update-donor-count (get organ-type donor-data) false)
      true
    )
    (ok true)
  )
)

;; Update recipient time on waitlist (coordinators only)
(define-public (update-waitlist-time (recipient-id uint) (days uint))
  (let
    (
      (recipient-data (unwrap! (map-get? recipients { recipient-id: recipient-id }) err-not-found))
      (coordinator-auth (default-to { authorized: false } 
                                     (map-get? authorized-coordinators { coordinator: tx-sender })))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (get authorized coordinator-auth)) err-unauthorized)
    
    (map-set recipients
      { recipient-id: recipient-id }
      (merge recipient-data { time-on-waitlist: days })
    )
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-donor-info (donor-id uint))
  (ok (map-get? donors { donor-id: donor-id }))
)

(define-read-only (get-recipient-info (recipient-id uint))
  (ok (map-get? recipients { recipient-id: recipient-id }))
)

(define-read-only (get-match-details (match-id uint))
  (ok (map-get? matches { match-id: match-id }))
)

(define-read-only (get-transplant-outcome (transplant-id uint))
  (ok (map-get? transplant-outcomes { transplant-id: transplant-id }))
)

(define-read-only (get-compatibility-score (donor-id uint) (recipient-id uint))
  (ok (calculate-compatibility donor-id recipient-id))
)

(define-read-only (get-waitlist-count (organ-type uint))
  (ok (default-to { count: u0 } (map-get? waitlist-counts { organ-type: organ-type })))
)

(define-read-only (get-donor-count (organ-type uint))
  (ok (default-to { count: u0 } (map-get? donor-counts { organ-type: organ-type })))
)

(define-read-only (is-coordinator-authorized (coordinator principal))
  (ok (default-to { authorized: false } (map-get? authorized-coordinators { coordinator: coordinator })))
)

(define-read-only (get-donor-by-principal (donor-principal principal))
  (match (map-get? donor-principal-to-id { donor-principal: donor-principal })
    data (ok (map-get? donors { donor-id: (get donor-id data) }))
    (ok none)
  )
)

(define-read-only (get-recipient-by-principal (recipient-principal principal))
  (match (map-get? recipient-principal-to-id { recipient-principal: recipient-principal })
    data (ok (map-get? recipients { recipient-id: (get recipient-id data) }))
    (ok none)
  )
)

;; title: transplant-matcher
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

