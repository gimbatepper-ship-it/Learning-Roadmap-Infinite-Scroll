;; title: build-to-learn-motivation-decay
;; version: 1.0.0
;; summary: Tracks learning motivation decay over time
;; description: A smart contract that monitors the decay of learning motivation,
;;              tracking the journey from initial enthusiasm to actual completion.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-commitment-not-found (err u201))
(define-constant err-commitment-already-exists (err u202))
(define-constant err-invalid-motivation (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-already-completed (err u205))
(define-constant err-invalid-input (err u206))
(define-constant err-commitment-abandoned (err u207))

;; Motivation thresholds
(define-constant high-motivation-threshold u80)
(define-constant medium-motivation-threshold u50)
(define-constant low-motivation-threshold u20)

;; Time constants (in blocks)
(define-constant motivation-check-interval u144) ;; Approximately 1 day
(define-constant abandonment-threshold u4320) ;; Approximately 30 days

;; Data Variables
(define-data-var commitment-counter uint u0)
(define-data-var total-commitments uint u0)
(define-data-var completed-commitments uint u0)
(define-data-var abandoned-commitments uint u0)

;; Data Maps

;; Store learning commitments
(define-map commitments
  { commitment-id: uint }
  {
    learner: principal,
    project-name: (string-ascii 100),
    initial-motivation: uint,
    current-motivation: uint,
    created-at: uint,
    last-updated: uint,
    target-completion-blocks: uint,
    status: (string-ascii 20),
    difficulty: uint
  }
)

;; Track motivation history
(define-map motivation-history
  { commitment-id: uint, check-number: uint }
  {
    motivation-level: uint,
    recorded-at: uint,
    notes: (string-ascii 200)
  }
)

;; Count motivation checks per commitment
(define-map motivation-check-count
  { commitment-id: uint }
  { count: uint }
)

;; Track user's active commitments
(define-map user-active-commitments
  { learner: principal }
  { active-count: uint, total-count: uint }
)

;; Store decay rate calculations
(define-map decay-metrics
  { commitment-id: uint }
  {
    total-decay: uint,
    decay-rate: uint,
    predicted-abandonment-block: uint,
    recovery-count: uint
  }
)

;; Track milestones achieved
(define-map commitment-milestones
  { commitment-id: uint, milestone-id: uint }
  {
    description: (string-ascii 100),
    achieved-at: uint,
    motivation-at-achievement: uint
  }
)

;; Public Functions

;; Start a new learning commitment
(define-public (start-commitment (project-name (string-ascii 100)) (initial-motivation uint) (target-blocks uint) (difficulty uint))
  (let
    (
      (new-id (+ (var-get commitment-counter) u1))
      (user-data (default-to { active-count: u0, total-count: u0 } 
                              (map-get? user-active-commitments { learner: tx-sender })))
    )
    ;; Validate inputs
    (asserts! (> (len project-name) u0) err-invalid-input)
    (asserts! (and (<= initial-motivation u100) (> initial-motivation u0)) err-invalid-motivation)
    (asserts! (> target-blocks u0) err-invalid-input)
    (asserts! (<= difficulty u10) err-invalid-input)
    
    ;; Create commitment
    (map-set commitments
      { commitment-id: new-id }
      {
        learner: tx-sender,
        project-name: project-name,
        initial-motivation: initial-motivation,
        current-motivation: initial-motivation,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        target-completion-blocks: target-blocks,
        status: "active",
        difficulty: difficulty
      }
    )
    
    ;; Initialize motivation check count
    (map-set motivation-check-count
      { commitment-id: new-id }
      { count: u0 }
    )
    
    ;; Initialize decay metrics
    (map-set decay-metrics
      { commitment-id: new-id }
      {
        total-decay: u0,
        decay-rate: u0,
        predicted-abandonment-block: (+ stacks-block-height target-blocks),
        recovery-count: u0
      }
    )
    
    ;; Record initial motivation
    (map-set motivation-history
      { commitment-id: new-id, check-number: u0 }
      {
        motivation-level: initial-motivation,
        recorded-at: stacks-block-height,
        notes: "Initial commitment"
      }
    )
    
    ;; Update user stats
    (map-set user-active-commitments
      { learner: tx-sender }
      {
        active-count: (+ (get active-count user-data) u1),
        total-count: (+ (get total-count user-data) u1)
      }
    )
    
    ;; Update counters
    (var-set commitment-counter new-id)
    (var-set total-commitments (+ (var-get total-commitments) u1))
    
    (ok new-id)
  )
)

;; Update motivation level
(define-public (update-motivation (commitment-id uint) (new-motivation uint) (notes (string-ascii 200)))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
      (check-count-data (default-to { count: u0 } (map-get? motivation-check-count { commitment-id: commitment-id })))
      (current-check (+ (get count check-count-data) u1))
      (decay-data (default-to { total-decay: u0, decay-rate: u0, predicted-abandonment-block: u0, recovery-count: u0 }
                              (map-get? decay-metrics { commitment-id: commitment-id })))
    )
    ;; Validate
    (asserts! (is-some commitment) err-commitment-not-found)
    (asserts! (<= new-motivation u100) err-invalid-motivation)
    
    (let
      (
        (commit-data (unwrap-panic commitment))
        (old-motivation (get current-motivation commit-data))
        (motivation-change (if (>= new-motivation old-motivation)
                              u0
                              (- old-motivation new-motivation)))
      )
      ;; Check authorization
      (asserts! (is-eq tx-sender (get learner commit-data)) err-unauthorized)
      (asserts! (is-eq (get status commit-data) "active") err-already-completed)
      
      ;; Update commitment
      (map-set commitments
        { commitment-id: commitment-id }
        (merge commit-data {
          current-motivation: new-motivation,
          last-updated: stacks-block-height
        })
      )
      
      ;; Record in history
      (map-set motivation-history
        { commitment-id: commitment-id, check-number: current-check }
        {
          motivation-level: new-motivation,
          recorded-at: stacks-block-height,
          notes: notes
        }
      )
      
      ;; Update check count
      (map-set motivation-check-count
        { commitment-id: commitment-id }
        { count: current-check }
      )
      
      ;; Update decay metrics
      (map-set decay-metrics
        { commitment-id: commitment-id }
        {
          total-decay: (+ (get total-decay decay-data) motivation-change),
          decay-rate: (if (> current-check u0)
                         (/ (+ (get total-decay decay-data) motivation-change) current-check)
                         u0),
          predicted-abandonment-block: (get predicted-abandonment-block decay-data),
          recovery-count: (if (> new-motivation old-motivation)
                             (+ (get recovery-count decay-data) u1)
                             (get recovery-count decay-data))
        }
      )
      
      (ok true)
    )
  )
)

;; Mark commitment as completed
(define-public (complete-commitment (commitment-id uint))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
    )
    ;; Validate
    (asserts! (is-some commitment) err-commitment-not-found)
    
    (let
      (
        (commit-data (unwrap-panic commitment))
        (user-data (default-to { active-count: u0, total-count: u0 }
                               (map-get? user-active-commitments { learner: (get learner commit-data) })))
      )
      ;; Check authorization
      (asserts! (is-eq tx-sender (get learner commit-data)) err-unauthorized)
      (asserts! (is-eq (get status commit-data) "active") err-already-completed)
      
      ;; Update commitment status
      (map-set commitments
        { commitment-id: commitment-id }
        (merge commit-data { status: "completed" })
      )
      
      ;; Update user stats
      (map-set user-active-commitments
        { learner: tx-sender }
        {
          active-count: (if (> (get active-count user-data) u0)
                           (- (get active-count user-data) u1)
                           u0),
          total-count: (get total-count user-data)
        }
      )
      
      ;; Update global counter
      (var-set completed-commitments (+ (var-get completed-commitments) u1))
      
      (ok true)
    )
  )
)

;; Abandon a commitment
(define-public (abandon-commitment (commitment-id uint) (reason (string-ascii 200)))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
    )
    ;; Validate
    (asserts! (is-some commitment) err-commitment-not-found)
    
    (let
      (
        (commit-data (unwrap-panic commitment))
        (user-data (default-to { active-count: u0, total-count: u0 }
                               (map-get? user-active-commitments { learner: (get learner commit-data) })))
      )
      ;; Check authorization
      (asserts! (is-eq tx-sender (get learner commit-data)) err-unauthorized)
      (asserts! (is-eq (get status commit-data) "active") err-already-completed)
      
      ;; Update commitment status
      (map-set commitments
        { commitment-id: commitment-id }
        (merge commit-data { status: "abandoned" })
      )
      
      ;; Update user stats
      (map-set user-active-commitments
        { learner: tx-sender }
        {
          active-count: (if (> (get active-count user-data) u0)
                           (- (get active-count user-data) u1)
                           u0),
          total-count: (get total-count user-data)
        }
      )
      
      ;; Update global counter
      (var-set abandoned-commitments (+ (var-get abandoned-commitments) u1))
      
      (ok true)
    )
  )
)

;; Add a milestone
(define-public (add-milestone (commitment-id uint) (milestone-id uint) (description (string-ascii 100)))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
    )
    ;; Validate
    (asserts! (is-some commitment) err-commitment-not-found)
    
    (let
      (
        (commit-data (unwrap-panic commitment))
      )
      ;; Check authorization
      (asserts! (is-eq tx-sender (get learner commit-data)) err-unauthorized)
      
      ;; Add milestone
      (map-set commitment-milestones
        { commitment-id: commitment-id, milestone-id: milestone-id }
        {
          description: description,
          achieved-at: stacks-block-height,
          motivation-at-achievement: (get current-motivation commit-data)
        }
      )
      
      (ok true)
    )
  )
)

;; Read-only Functions

;; Get commitment details
(define-read-only (get-commitment (commitment-id uint))
  (ok (map-get? commitments { commitment-id: commitment-id }))
)

;; Get motivation history entry
(define-read-only (get-motivation-history (commitment-id uint) (check-number uint))
  (ok (map-get? motivation-history { commitment-id: commitment-id, check-number: check-number }))
)

;; Get decay metrics
(define-read-only (get-decay-metrics (commitment-id uint))
  (ok (map-get? decay-metrics { commitment-id: commitment-id }))
)

;; Get user's active commitments count
(define-read-only (get-user-commitments (learner principal))
  (ok (map-get? user-active-commitments { learner: learner }))
)

;; Calculate current decay rate
(define-read-only (calculate-decay-rate (commitment-id uint))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
      (decay-data (map-get? decay-metrics { commitment-id: commitment-id }))
    )
    (if (and (is-some commitment) (is-some decay-data))
      (let
        (
          (commit-data (unwrap-panic commitment))
          (initial (get initial-motivation commit-data))
          (current (get current-motivation commit-data))
          (blocks-elapsed (- stacks-block-height (get created-at commit-data)))
        )
        (ok {
          total-decay: (if (>= initial current) (- initial current) u0),
          blocks-elapsed: blocks-elapsed,
          decay-per-block: (if (and (> blocks-elapsed u0) (>= initial current))
                              (/ (- initial current) blocks-elapsed)
                              u0)
        })
      )
      err-commitment-not-found
    )
  )
)

;; Get motivation status
(define-read-only (get-motivation-status (commitment-id uint))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
    )
    (if (is-some commitment)
      (let
        (
          (current-motivation (get current-motivation (unwrap-panic commitment)))
        )
        (ok (if (>= current-motivation high-motivation-threshold)
               "high"
               (if (>= current-motivation medium-motivation-threshold)
                  "medium"
                  (if (>= current-motivation low-motivation-threshold)
                     "low"
                     "critical"))))
      )
      err-commitment-not-found
    )
  )
)

;; Get milestone
(define-read-only (get-milestone (commitment-id uint) (milestone-id uint))
  (ok (map-get? commitment-milestones { commitment-id: commitment-id, milestone-id: milestone-id }))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-commitments: (var-get total-commitments),
    completed-commitments: (var-get completed-commitments),
    abandoned-commitments: (var-get abandoned-commitments),
    active-commitments: (- (var-get total-commitments) 
                          (+ (var-get completed-commitments) (var-get abandoned-commitments))),
    completion-rate: (if (> (var-get total-commitments) u0)
                        (/ (* (var-get completed-commitments) u100) (var-get total-commitments))
                        u0)
  })
)

;; Check if commitment needs attention
(define-read-only (needs-attention (commitment-id uint))
  (let
    (
      (commitment (map-get? commitments { commitment-id: commitment-id }))
    )
    (if (is-some commitment)
      (let
        (
          (commit-data (unwrap-panic commitment))
          (blocks-since-update (- stacks-block-height (get last-updated commit-data)))
        )
        (ok (or
              (< (get current-motivation commit-data) medium-motivation-threshold)
              (> blocks-since-update motivation-check-interval)
            ))
      )
      err-commitment-not-found
    )
  )
)

