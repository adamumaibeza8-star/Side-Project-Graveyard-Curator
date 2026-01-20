;; title: readme-ambition-to-reality-ratio
;; version: 1.0.0
;; summary: Measures gap between 'Revolutionary AI-powered' and 'console.log hello world'
;; description: Analyzes the delta between README promises and actual implementation

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_PROJECT_NOT_FOUND (err u201))
(define-constant ERR_PROJECT_ALREADY_EXISTS (err u202))
(define-constant ERR_INVALID_SCORE (err u203))
(define-constant ERR_INVALID_PROGRESS (err u204))
(define-constant MAX_AMBITION_SCORE u100)
(define-constant MAX_REALITY_SCORE u100)
(define-constant BUZZWORD_MULTIPLIER u150) ;; 1.5x for each buzzword
(define-constant CRITICAL_GAP_THRESHOLD u50) ;; 50% gap is critical

;; Data Variables
(define-data-var project-registry-counter uint u0)
(define-data-var highest-gap-ratio uint u0)
(define-data-var total-registered-projects uint u0)
(define-data-var average-gap uint u0)

;; Data Maps
(define-map project-registry
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 64),
    readme-hash: (buff 32),
    registration-timestamp: uint,
    ambition-score: uint,
    reality-score: uint,
    gap-ratio: uint,
    buzzword-count: uint,
    implementation-lines: uint,
    last-updated: uint,
    status: (string-ascii 20),
    is-featured: bool
  }
)

(define-map ambition-metrics
  { project-id: uint }
  {
    has-ai-keyword: bool,
    has-revolutionary: bool,
    has-blockchain: bool,
    has-quantum: bool,
    has-ml-keyword: bool,
    has-cloud-native: bool,
    promises-count: uint,
    feature-list-length: uint,
    readme-word-count: uint
  }
)

(define-map reality-metrics
  { project-id: uint }
  {
    actual-features: uint,
    code-lines: uint,
    test-coverage: uint,
    documentation-completeness: uint,
    commit-count: uint,
    days-since-last-commit: uint,
    has-tests: bool,
    has-ci: bool
  }
)

(define-map gap-history
  { project-id: uint, timestamp: uint }
  {
    ambition: uint,
    reality: uint,
    gap: uint
  }
)

(define-map leaderboard
  { rank: uint }
  {
    project-id: uint,
    gap-ratio: uint
  }
)

(define-map user-project-registry
  { owner: principal, index: uint }
  { project-id: uint }
)

(define-map user-registry-count
  { owner: principal }
  { count: uint }
)

;; Private Functions

(define-private (calculate-ambition-score 
  (buzzword-count uint) 
  (promises-count uint) 
  (readme-words uint)
)
  (let
    (
      (base-score (/ (* promises-count u10) u1))
      (buzzword-bonus (/ (* buzzword-count BUZZWORD_MULTIPLIER) u100))
      (verbosity-factor (if (> readme-words u500) u20 u0))
      (total (+ (+ base-score buzzword-bonus) verbosity-factor))
    )
    (if (> total MAX_AMBITION_SCORE)
      MAX_AMBITION_SCORE
      total
    )
  )
)

(define-private (calculate-reality-score
  (actual-features uint)
  (code-lines uint)
  (has-tests bool)
  (has-ci bool)
)
  (let
    (
      (feature-score (/ (* actual-features u20) u1))
      (code-score (if (> code-lines u1000) u30 (/ code-lines u33)))
      (test-bonus (if has-tests u15 u0))
      (ci-bonus (if has-ci u10 u0))
      (total (+ (+ (+ feature-score code-score) test-bonus) ci-bonus))
    )
    (if (> total MAX_REALITY_SCORE)
      MAX_REALITY_SCORE
      total
    )
  )
)

(define-private (calculate-gap-ratio (ambition uint) (reality uint))
  (if (is-eq ambition u0)
    u0
    (if (is-eq reality u0)
      u100
      (let
        (
          (difference (if (> ambition reality) (- ambition reality) u0))
          (ratio (/ (* difference u100) ambition))
        )
        ratio
      )
    )
  )
)

(define-private (update-average-gap (new-gap uint))
  (let
    (
      (total (var-get total-registered-projects))
      (current-avg (var-get average-gap))
    )
    (if (is-eq total u0)
      (var-set average-gap new-gap)
      (var-set average-gap
        (/ (+ (* current-avg total) new-gap) (+ total u1))
      )
    )
  )
)

(define-private (update-highest-gap (gap uint))
  (if (> gap (var-get highest-gap-ratio))
    (var-set highest-gap-ratio gap)
    true
  )
)

(define-private (count-buzzwords
  (has-ai bool)
  (has-revolutionary bool)
  (has-blockchain bool)
  (has-quantum bool)
  (has-ml bool)
  (has-cloud bool)
)
  (+ 
    (if has-ai u1 u0)
    (+ (if has-revolutionary u1 u0)
    (+ (if has-blockchain u1 u0)
    (+ (if has-quantum u1 u0)
    (+ (if has-ml u1 u0)
       (if has-cloud u1 u0)))))
  )
)

;; Public Functions

(define-public (register-project
  (project-name (string-ascii 64))
  (readme-hash (buff 32))
  (readme-word-count uint)
  (promises-count uint)
)
  (let
    (
      (project-id (+ (var-get project-registry-counter) u1))
      (sender tx-sender)
      (current-time stacks-block-height)
      (user-count (default-to u0 (get count (map-get? user-registry-count { owner: sender }))))
      (initial-ambition (calculate-ambition-score u0 promises-count readme-word-count))
    )
    (map-set project-registry
      { project-id: project-id }
      {
        owner: sender,
        project-name: project-name,
        readme-hash: readme-hash,
        registration-timestamp: current-time,
        ambition-score: initial-ambition,
        reality-score: u0,
        gap-ratio: u100,
        buzzword-count: u0,
        implementation-lines: u0,
        last-updated: current-time,
        status: "registered",
        is-featured: false
      }
    )
    
    (map-set ambition-metrics
      { project-id: project-id }
      {
        has-ai-keyword: false,
        has-revolutionary: false,
        has-blockchain: false,
        has-quantum: false,
        has-ml-keyword: false,
        has-cloud-native: false,
        promises-count: promises-count,
        feature-list-length: u0,
        readme-word-count: readme-word-count
      }
    )
    
    (map-set reality-metrics
      { project-id: project-id }
      {
        actual-features: u0,
        code-lines: u0,
        test-coverage: u0,
        documentation-completeness: u0,
        commit-count: u0,
        days-since-last-commit: u0,
        has-tests: false,
        has-ci: false
      }
    )
    
    (map-set user-project-registry
      { owner: sender, index: user-count }
      { project-id: project-id }
    )
    
    (map-set user-registry-count
      { owner: sender }
      { count: (+ user-count u1) }
    )
    
    (var-set project-registry-counter project-id)
    (var-set total-registered-projects (+ (var-get total-registered-projects) u1))
    
    (ok project-id)
  )
)

(define-public (update-ambition-analysis
  (project-id uint)
  (has-ai bool)
  (has-revolutionary bool)
  (has-blockchain bool)
  (has-quantum bool)
  (has-ml bool)
  (has-cloud bool)
  (feature-list-length uint)
)
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (metrics (unwrap! (map-get? ambition-metrics { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (buzzwords (count-buzzwords has-ai has-revolutionary has-blockchain has-quantum has-ml has-cloud))
      (new-ambition (calculate-ambition-score 
        buzzwords 
        (get promises-count metrics) 
        (get readme-word-count metrics)
      ))
      (current-reality (get reality-score project))
      (new-gap (calculate-gap-ratio new-ambition current-reality))
    )
    (asserts! (is-eq tx-sender (get owner project)) ERR_NOT_AUTHORIZED)
    
    (map-set ambition-metrics
      { project-id: project-id }
      (merge metrics {
        has-ai-keyword: has-ai,
        has-revolutionary: has-revolutionary,
        has-blockchain: has-blockchain,
        has-quantum: has-quantum,
        has-ml-keyword: has-ml,
        has-cloud-native: has-cloud,
        feature-list-length: feature-list-length
      })
    )
    
    (map-set project-registry
      { project-id: project-id }
      (merge project {
        ambition-score: new-ambition,
        buzzword-count: buzzwords,
        gap-ratio: new-gap,
        last-updated: stacks-block-height
      })
    )
    
    (update-average-gap new-gap)
    (update-highest-gap new-gap)
    
    (ok new-ambition)
  )
)

(define-public (update-reality-metrics
  (project-id uint)
  (actual-features uint)
  (code-lines uint)
  (has-tests bool)
  (has-ci bool)
  (commit-count uint)
  (days-since-last-commit uint)
)
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (new-reality (calculate-reality-score actual-features code-lines has-tests has-ci))
      (current-ambition (get ambition-score project))
      (new-gap (calculate-gap-ratio current-ambition new-reality))
      (current-time stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get owner project)) ERR_NOT_AUTHORIZED)
    (asserts! (<= actual-features u100) ERR_INVALID_PROGRESS)
    
    (map-set reality-metrics
      { project-id: project-id }
      {
        actual-features: actual-features,
        code-lines: code-lines,
        test-coverage: u0,
        documentation-completeness: u0,
        commit-count: commit-count,
        days-since-last-commit: days-since-last-commit,
        has-tests: has-tests,
        has-ci: has-ci
      }
    )
    
    (map-set project-registry
      { project-id: project-id }
      (merge project {
        reality-score: new-reality,
        gap-ratio: new-gap,
        implementation-lines: code-lines,
        last-updated: current-time,
        status: "active"
      })
    )
    
    (map-set gap-history
      { project-id: project-id, timestamp: current-time }
      {
        ambition: current-ambition,
        reality: new-reality,
        gap: new-gap
      }
    )
    
    (update-average-gap new-gap)
    (update-highest-gap new-gap)
    
    (ok new-reality)
  )
)

(define-public (mark-as-featured (project-id uint))
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (>= (get gap-ratio project) CRITICAL_GAP_THRESHOLD) ERR_INVALID_SCORE)
    
    (map-set project-registry
      { project-id: project-id }
      (merge project { is-featured: true })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-project-details (project-id uint))
  (ok (map-get? project-registry { project-id: project-id }))
)

(define-read-only (get-ambition-metrics (project-id uint))
  (ok (map-get? ambition-metrics { project-id: project-id }))
)

(define-read-only (get-reality-metrics (project-id uint))
  (ok (map-get? reality-metrics { project-id: project-id }))
)

(define-read-only (get-gap-at-time (project-id uint) (timestamp uint))
  (ok (map-get? gap-history { project-id: project-id, timestamp: timestamp }))
)

(define-read-only (get-user-project-by-index (owner principal) (index uint))
  (ok (map-get? user-project-registry { owner: owner, index: index }))
)

(define-read-only (get-user-project-count (owner principal))
  (ok (default-to u0 (get count (map-get? user-registry-count { owner: owner }))))
)

(define-read-only (get-global-statistics)
  (ok {
    total-projects: (var-get total-registered-projects),
    highest-gap: (var-get highest-gap-ratio),
    average-gap: (var-get average-gap)
  })
)

(define-read-only (get-gap-ratio (project-id uint))
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (ok (get gap-ratio project))
  )
)

(define-read-only (is-critical-gap (project-id uint))
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (ok (>= (get gap-ratio project) CRITICAL_GAP_THRESHOLD))
  )
)

(define-read-only (get-buzzword-count (project-id uint))
  (let
    (
      (project (unwrap! (map-get? project-registry { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
    )
    (ok (get buzzword-count project))
  )
)

