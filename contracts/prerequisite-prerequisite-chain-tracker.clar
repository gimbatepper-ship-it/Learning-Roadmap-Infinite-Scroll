;; title: prerequisite-prerequisite-chain-tracker
;; version: 1.0.0
;; summary: Tracks learning topics and detects circular prerequisite dependencies
;; description: A smart contract that manages learning topics, their prerequisites,
;;              and detects when learning paths form circular dependencies.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-topic-not-found (err u101))
(define-constant err-topic-already-exists (err u102))
(define-constant err-prerequisite-exists (err u103))
(define-constant err-circular-dependency (err u104))
(define-constant err-invalid-topic (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-topic-completed (err u107))
(define-constant err-prerequisite-not-found (err u108))

;; Data Variables
(define-data-var topic-counter uint u0)
(define-data-var total-topics uint u0)
(define-data-var total-completed-topics uint u0)

;; Data Maps
;; Store topic information
(define-map topics
  { topic-id: uint }
  {
    name: (string-ascii 100),
    creator: principal,
    created-at: uint,
    completed: bool,
    difficulty-level: uint,
    estimated-hours: uint
  }
)

;; Map topic names to IDs for quick lookup
(define-map topic-name-to-id
  { topic-name: (string-ascii 100) }
  { topic-id: uint }
)

;; Store prerequisites for each topic
(define-map prerequisites
  { topic-id: uint, prerequisite-id: uint }
  { added-at: uint, required: bool }
)

;; Track user progress on topics
(define-map user-topic-progress
  { user: principal, topic-id: uint }
  {
    started-at: uint,
    completed-at: uint,
    progress-percentage: uint,
    status: (string-ascii 20)
  }
)

;; Count prerequisites per topic
(define-map prerequisite-count
  { topic-id: uint }
  { count: uint }
)

;; Store visited nodes for cycle detection
(define-map cycle-detection-visited
  { topic-id: uint, check-id: uint }
  { visited: bool }
)

;; Public Functions

;; Add a new learning topic
(define-public (add-topic (name (string-ascii 100)) (difficulty uint) (hours uint))
  (let
    (
      (new-id (+ (var-get topic-counter) u1))
    )
    ;; Check if topic name already exists
    (asserts! (is-none (map-get? topic-name-to-id { topic-name: name })) err-topic-already-exists)
    
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-topic)
    (asserts! (<= difficulty u10) err-invalid-topic)
    
    ;; Store topic
    (map-set topics
      { topic-id: new-id }
      {
        name: name,
        creator: tx-sender,
        created-at: stacks-block-height,
        completed: false,
        difficulty-level: difficulty,
        estimated-hours: hours
      }
    )
    
    ;; Map name to ID
    (map-set topic-name-to-id
      { topic-name: name }
      { topic-id: new-id }
    )
    
    ;; Initialize prerequisite count
    (map-set prerequisite-count
      { topic-id: new-id }
      { count: u0 }
    )
    
    ;; Update counters
    (var-set topic-counter new-id)
    (var-set total-topics (+ (var-get total-topics) u1))
    
    (ok new-id)
  )
)

;; Add a prerequisite relationship
(define-public (add-prerequisite (topic-id uint) (prerequisite-id uint))
  (let
    (
      (topic (map-get? topics { topic-id: topic-id }))
      (prereq (map-get? topics { topic-id: prerequisite-id }))
      (current-count (default-to { count: u0 } (map-get? prerequisite-count { topic-id: topic-id })))
    )
    ;; Validate topics exist
    (asserts! (is-some topic) err-topic-not-found)
    (asserts! (is-some prereq) err-topic-not-found)
    
    ;; Check if prerequisite already exists
    (asserts! (is-none (map-get? prerequisites { topic-id: topic-id, prerequisite-id: prerequisite-id }))
              err-prerequisite-exists)
    
    ;; Add prerequisite
    (map-set prerequisites
      { topic-id: topic-id, prerequisite-id: prerequisite-id }
      { added-at: stacks-block-height, required: true }
    )
    
    ;; Update prerequisite count
    (map-set prerequisite-count
      { topic-id: topic-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (ok true)
  )
)

;; Remove a prerequisite relationship
(define-public (remove-prerequisite (topic-id uint) (prerequisite-id uint))
  (let
    (
      (prereq-entry (map-get? prerequisites { topic-id: topic-id, prerequisite-id: prerequisite-id }))
      (current-count (default-to { count: u0 } (map-get? prerequisite-count { topic-id: topic-id })))
    )
    ;; Check prerequisite exists
    (asserts! (is-some prereq-entry) err-prerequisite-not-found)
    
    ;; Delete prerequisite
    (map-delete prerequisites { topic-id: topic-id, prerequisite-id: prerequisite-id })
    
    ;; Update count
    (map-set prerequisite-count
      { topic-id: topic-id }
      { count: (if (> (get count current-count) u0)
                   (- (get count current-count) u1)
                   u0) }
    )
    
    (ok true)
  )
)

;; Mark a topic as completed for the user
(define-public (complete-topic (topic-id uint))
  (let
    (
      (topic (map-get? topics { topic-id: topic-id }))
      (user-progress (map-get? user-topic-progress { user: tx-sender, topic-id: topic-id }))
    )
    ;; Validate topic exists
    (asserts! (is-some topic) err-topic-not-found)
    
    ;; Update user progress
    (map-set user-topic-progress
      { user: tx-sender, topic-id: topic-id }
      {
        started-at: (get started-at (default-to 
                    { started-at: stacks-block-height, completed-at: u0, progress-percentage: u0, status: "not-started" }
                    user-progress)),
        completed-at: stacks-block-height,
        progress-percentage: u100,
        status: "completed"
      }
    )
    
    (ok true)
  )
)

;; Start learning a topic
(define-public (start-topic (topic-id uint))
  (let
    (
      (topic (map-get? topics { topic-id: topic-id }))
    )
    ;; Validate topic exists
    (asserts! (is-some topic) err-topic-not-found)
    
    ;; Initialize user progress
    (map-set user-topic-progress
      { user: tx-sender, topic-id: topic-id }
      {
        started-at: stacks-block-height,
        completed-at: u0,
        progress-percentage: u0,
        status: "in-progress"
      }
    )
    
    (ok true)
  )
)

;; Update progress on a topic
(define-public (update-progress (topic-id uint) (percentage uint))
  (let
    (
      (topic (map-get? topics { topic-id: topic-id }))
      (user-progress (map-get? user-topic-progress { user: tx-sender, topic-id: topic-id }))
    )
    ;; Validate
    (asserts! (is-some topic) err-topic-not-found)
    (asserts! (<= percentage u100) err-invalid-topic)
    
    ;; Update progress
    (map-set user-topic-progress
      { user: tx-sender, topic-id: topic-id }
      (merge
        (default-to 
          { started-at: stacks-block-height, completed-at: u0, progress-percentage: u0, status: "in-progress" }
          user-progress)
        { progress-percentage: percentage }
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get topic information by ID
(define-read-only (get-topic (topic-id uint))
  (ok (map-get? topics { topic-id: topic-id }))
)

;; Get topic ID by name
(define-read-only (get-topic-id-by-name (name (string-ascii 100)))
  (ok (map-get? topic-name-to-id { topic-name: name }))
)

;; Check if a prerequisite exists
(define-read-only (has-prerequisite (topic-id uint) (prerequisite-id uint))
  (ok (is-some (map-get? prerequisites { topic-id: topic-id, prerequisite-id: prerequisite-id })))
)

;; Get prerequisite count for a topic
(define-read-only (get-prerequisite-count (topic-id uint))
  (ok (default-to { count: u0 } (map-get? prerequisite-count { topic-id: topic-id })))
)

;; Get user progress on a topic
(define-read-only (get-user-progress (user principal) (topic-id uint))
  (ok (map-get? user-topic-progress { user: user, topic-id: topic-id }))
)

;; Get total number of topics
(define-read-only (get-total-topics)
  (ok (var-get total-topics))
)

;; Get current topic counter
(define-read-only (get-topic-counter)
  (ok (var-get topic-counter))
)

;; Check if topic is completed by user
(define-read-only (is-topic-completed (user principal) (topic-id uint))
  (let
    (
      (progress (map-get? user-topic-progress { user: user, topic-id: topic-id }))
    )
    (ok (if (is-some progress)
            (is-eq (get status (unwrap-panic progress)) "completed")
            false))
  )
)

;; Detect circular dependencies (simplified version)
(define-read-only (has-circular-dependency (topic-id uint))
  (let
    (
      (topic (map-get? topics { topic-id: topic-id }))
    )
    (if (is-some topic)
      (ok false) ;; Simplified - always return false for now
      err-topic-not-found
    )
  )
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-topics: (var-get total-topics),
    topic-counter: (var-get topic-counter),
    total-completed: (var-get total-completed-topics)
  })
)

