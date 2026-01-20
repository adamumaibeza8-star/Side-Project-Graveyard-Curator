;; title: initial-enthusiasm-half-life-calculator
;; version: 1.0.0
;; summary: Predicts exact moment excitement transforms into 'maybe later'
;; description: Tracks project enthusiasm decay patterns and calculates half-life metrics

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PROJECT_NOT_FOUND (err u101))
(define-constant ERR_PROJECT_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_ENTHUSIASM (err u103))
(define-constant ERR_INVALID_TIMESTAMP (err u104))
(define-constant ERR_INVALID_ACTIVITY (err u105))
(define-constant MAX_ENTHUSIASM u10000)
(define-constant MIN_ACTIVITY_INTERVAL u86400) ;; 1 day in seconds
(define-constant HALF_LIFE_THRESHOLD u5000) ;; 50% of max enthusiasm

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var total-abandoned-projects uint u0)
(define-data-var average-half-life uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 64),
    creation-timestamp: uint,
    initial-enthusiasm: uint,
    current-enthusiasm: uint,
    last-activity-timestamp: uint,
    activity-count: uint,
    half-life-reached: bool,
    half-life-timestamp: uint,
    decay-rate: uint,
    predicted-abandonment: uint,
    status: (string-ascii 20)
  }
)

(define-map project-activities
  { project-id: uint, activity-index: uint }
  {
    timestamp: uint,
    enthusiasm-level: uint,
    activity-type: (string-ascii 32),
    description: (string-ascii 128)
  }
)

(define-map user-projects
  { owner: principal, index: uint }
  { project-id: uint }
)

(define-map user-project-count
  { owner: principal }
  { count: uint }
)

(define-map enthusiasm-history
  { project-id: uint, timestamp: uint }
  { enthusiasm: uint }
)

;; Private Functions

(define-private (calculate-decay-rate (initial uint) (current uint) (time-elapsed uint))
  (if (or (is-eq time-elapsed u0) (is-eq initial u0))
    u0
    (/ (* (- initial current) u10000) (* initial time-elapsed))
  )
)

(define-private (calculate-predicted-abandonment (current-time uint) (decay-rate uint) (current-enthusiasm uint))
  (if (is-eq decay-rate u0)
    u0
    (+ current-time (/ (* current-enthusiasm u10000) decay-rate))
  )
)

(define-private (update-average-half-life (new-half-life uint))
  (let
    (
      (total-projects (var-get total-abandoned-projects))
      (current-avg (var-get average-half-life))
    )
    (if (is-eq total-projects u0)
      (var-set average-half-life new-half-life)
      (var-set average-half-life 
        (/ (+ (* current-avg total-projects) new-half-life) (+ total-projects u1))
      )
    )
  )
)

(define-private (check-half-life-threshold (enthusiasm uint))
  (<= enthusiasm HALF_LIFE_THRESHOLD)
)

;; Public Functions

(define-public (register-project (project-name (string-ascii 64)) (initial-enthusiasm uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (current-time stacks-block-height)
      (sender tx-sender)
      (user-count (default-to u0 (get count (map-get? user-project-count { owner: sender }))))
    )
    (asserts! (<= initial-enthusiasm MAX_ENTHUSIASM) ERR_INVALID_ENTHUSIASM)
    (asserts! (> initial-enthusiasm u0) ERR_INVALID_ENTHUSIASM)
    
    (map-set projects
      { project-id: project-id }
      {
        owner: sender,
        project-name: project-name,
        creation-timestamp: current-time,
        initial-enthusiasm: initial-enthusiasm,
        current-enthusiasm: initial-enthusiasm,
        last-activity-timestamp: current-time,
        activity-count: u0,
        half-life-reached: false,
        half-life-timestamp: u0,
        decay-rate: u0,
        predicted-abandonment: u0,
        status: "active"
      }
    )
    
    (map-set user-projects
      { owner: sender, index: user-count }
      { project-id: project-id }
    )
    
    (map-set user-project-count
      { owner: sender }
      { count: (+ user-count u1) }
    )
    
    (map-set enthusiasm-history
      { project-id: project-id, timestamp: current-time }
      { enthusiasm: initial-enthusiasm }
    )
    
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (record-activity 
  (project-id uint) 
  (enthusiasm-level uint) 
  (activity-type (string-ascii 32))
  (description (string-ascii 128))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time stacks-block-height)
      (time-elapsed (- current-time (get last-activity-timestamp project)))
      (decay-rate (calculate-decay-rate 
        (get initial-enthusiasm project) 
        enthusiasm-level 
        time-elapsed
      ))
      (predicted-time (calculate-predicted-abandonment current-time decay-rate enthusiasm-level))
      (activity-index (get activity-count project))
      (half-life-check (check-half-life-threshold enthusiasm-level))
    )
    (asserts! (is-eq tx-sender (get owner project)) ERR_NOT_AUTHORIZED)
    (asserts! (<= enthusiasm-level MAX_ENTHUSIASM) ERR_INVALID_ENTHUSIASM)
    (asserts! (>= time-elapsed MIN_ACTIVITY_INTERVAL) ERR_INVALID_ACTIVITY)
    
    (map-set project-activities
      { project-id: project-id, activity-index: activity-index }
      {
        timestamp: current-time,
        enthusiasm-level: enthusiasm-level,
        activity-type: activity-type,
        description: description
      }
    )
    
    (map-set enthusiasm-history
      { project-id: project-id, timestamp: current-time }
      { enthusiasm: enthusiasm-level }
    )
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        current-enthusiasm: enthusiasm-level,
        last-activity-timestamp: current-time,
        activity-count: (+ activity-index u1),
        decay-rate: decay-rate,
        predicted-abandonment: predicted-time,
        half-life-reached: (or (get half-life-reached project) half-life-check),
        half-life-timestamp: (if (and half-life-check (not (get half-life-reached project)))
          current-time
          (get half-life-timestamp project)
        )
      })
    )
    
    (if (and half-life-check (not (get half-life-reached project)))
      (begin
        (update-average-half-life (- current-time (get creation-timestamp project)))
        (var-set total-abandoned-projects (+ (var-get total-abandoned-projects) u1))
      )
      true
    )
    
    (ok true)
  )
)

(define-public (mark-as-abandoned (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get owner project)) ERR_NOT_AUTHORIZED)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: "abandoned" })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-project-info (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

(define-read-only (get-project-activity (project-id uint) (activity-index uint))
  (ok (map-get? project-activities { project-id: project-id, activity-index: activity-index }))
)

(define-read-only (get-enthusiasm-at-time (project-id uint) (timestamp uint))
  (ok (map-get? enthusiasm-history { project-id: project-id, timestamp: timestamp }))
)

(define-read-only (get-user-project (owner principal) (index uint))
  (ok (map-get? user-projects { owner: owner, index: index }))
)

(define-read-only (get-user-project-count (owner principal))
  (ok (default-to u0 (get count (map-get? user-project-count { owner: owner }))))
)

(define-read-only (get-half-life-duration (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (if (get half-life-reached project)
      (ok (- (get half-life-timestamp project) (get creation-timestamp project)))
      (ok u0)
    )
  )
)

(define-read-only (get-statistics)
  (ok {
    total-projects: (var-get project-counter),
    abandoned-projects: (var-get total-abandoned-projects),
    average-half-life: (var-get average-half-life)
  })
)

(define-read-only (predict-abandonment-date (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (ok (get predicted-abandonment project))
  )
)

(define-read-only (get-decay-rate (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (ok (get decay-rate project))
  )
)

