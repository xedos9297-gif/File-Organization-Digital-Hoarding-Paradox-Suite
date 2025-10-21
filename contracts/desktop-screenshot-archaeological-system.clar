;; title: desktop-screenshot-archaeological-system
;; version: 1.0.0
;; summary: Archives desktop screenshots taken for temporary organization purposes
;; description: A smart contract that manages the archaeological preservation of desktop screenshots
;;              taken with good intentions of organization but never actually organized.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-SCREENSHOT-NOT-FOUND (err u404))
(define-constant ERR-SCREENSHOT-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-TIMESTAMP (err u400))
(define-constant ERR-INVALID-CHAOS-LEVEL (err u402))

;; Screenshot aging categories
(define-constant FRESH u0)    ;; 0-30 days
(define-constant STALE u1)    ;; 31-90 days  
(define-constant ANCIENT u2)  ;; 91-365 days
(define-constant PREHISTORIC u3) ;; 366+ days

;; Chaos levels for organizational confusion
(define-constant MILD-CHAOS u1)
(define-constant MODERATE-CHAOS u2)
(define-constant SEVERE-CHAOS u3)
(define-constant COMPLETE-CHAOS u4)
(define-constant DIGITAL-APOCALYPSE u5)

;; data vars
;;
(define-data-var screenshot-count uint u0)
(define-data-var total-chaos-coefficient uint u0)
(define-data-var archaeological-fund uint u0)
(define-data-var next-excavation-date uint u0)

;; data maps
;;
;; Main screenshot registry
(define-map screenshots
  { screenshot-id: uint }
  {
    filename: (string-ascii 128),
    description: (string-ascii 256),
    timestamp: uint,
    owner: principal,
    folder-path: (string-ascii 256),
    organization-intention: (string-ascii 256),
    chaos-level: uint,
    archaeological-status: uint,
    excavation-attempts: uint,
    last-moved-date: uint
  }
)

;; Screenshot metadata for archaeological purposes
(define-map screenshot-archaeology
  { screenshot-id: uint }
  {
    discovery-date: uint,
    estimated-age: uint,
    digital-sediment-layers: uint,
    folder-depth: uint,
    confusion-index: uint,
    procrastination-score: uint
  }
)

;; User statistics tracking
(define-map user-stats
  { user: principal }
  {
    total-screenshots: uint,
    oldest-screenshot: uint,
    highest-chaos-contribution: uint,
    procrastination-points: uint,
    organization-failure-count: uint,
    last-cleanup-attempt: uint
  }
)

;; Organizational intention tracking
(define-map organization-intentions
  { intention-id: uint }
  {
    creator: principal,
    intention: (string-ascii 256),
    creation-date: uint,
    fulfillment-date: (optional uint),
    associated-screenshots: (list 20 uint),
    success-probability: uint
  }
)

;; public functions
;;

;; Register a new screenshot for archaeological preservation
(define-public (register-screenshot 
    (filename (string-ascii 128))
    (description (string-ascii 256))
    (timestamp uint)
    (folder-path (string-ascii 256))
    (organization-intention (string-ascii 256))
  )
  (let (
    (screenshot-id (+ (var-get screenshot-count) u1))
    (current-block-height stacks-block-height)
  )
    ;; Validate timestamp is not in the future
    (asserts! (>= current-block-height timestamp) ERR-INVALID-TIMESTAMP)
    
    ;; Calculate chaos level based on folder depth and time since creation
    (let (
      (folder-depth (calculate-folder-depth folder-path))
      (age-in-blocks (- current-block-height timestamp))
      (chaos-level (calculate-chaos-level folder-depth age-in-blocks))
    )
      ;; Store screenshot data
      (map-set screenshots
        { screenshot-id: screenshot-id }
        {
          filename: filename,
          description: description,
          timestamp: timestamp,
          owner: tx-sender,
          folder-path: folder-path,
          organization-intention: organization-intention,
          chaos-level: chaos-level,
          archaeological-status: FRESH,
          excavation-attempts: u0,
          last-moved-date: timestamp
        }
      )
      
      ;; Store archaeological metadata
      (map-set screenshot-archaeology
        { screenshot-id: screenshot-id }
        {
          discovery-date: stacks-block-height,
          estimated-age: age-in-blocks,
          digital-sediment-layers: folder-depth,
          folder-depth: folder-depth,
          confusion-index: (calculate-confusion-index folder-path organization-intention),
          procrastination-score: age-in-blocks
        }
      )
      
      ;; Update user statistics
      (update-user-stats tx-sender screenshot-id chaos-level)
      
      ;; Update global counters
      (var-set screenshot-count screenshot-id)
      (var-set total-chaos-coefficient (+ (var-get total-chaos-coefficient) chaos-level))
      
      (ok screenshot-id)
    )
  )
)

;; Archive screenshot with organizational failure documentation
(define-public (archive-with-failure-reason
    (screenshot-id uint)
    (failure-reason (string-ascii 256))
  )
  (let (
    (screenshot-data (unwrap! (map-get? screenshots { screenshot-id: screenshot-id }) ERR-SCREENSHOT-NOT-FOUND))
  )
    ;; Verify ownership
    (asserts! (is-eq (get owner screenshot-data) tx-sender) ERR-NOT-AUTHORIZED)
    
    ;; Update archaeological status to ancient
    (map-set screenshots
      { screenshot-id: screenshot-id }
      (merge screenshot-data {
        archaeological-status: ANCIENT,
        excavation-attempts: (+ (get excavation-attempts screenshot-data) u1),
        last-moved-date: stacks-block-height
      })
    )
    
    ;; Increase chaos coefficient for failed organization
    (var-set total-chaos-coefficient 
      (+ (var-get total-chaos-coefficient) (get chaos-level screenshot-data))
    )
    
    (ok true)
  )
)

;; Attempt digital excavation (reorganization)
(define-public (attempt-excavation
    (screenshot-id uint)
    (new-folder-path (string-ascii 256))
  )
  (let (
    (screenshot-data (unwrap! (map-get? screenshots { screenshot-id: screenshot-id }) ERR-SCREENSHOT-NOT-FOUND))
  )
    ;; Verify ownership
    (asserts! (is-eq (get owner screenshot-data) tx-sender) ERR-NOT-AUTHORIZED)
    
    ;; Calculate new chaos level
    (let (
      (new-folder-depth (calculate-folder-depth new-folder-path))
      (new-chaos-level (+ (get chaos-level screenshot-data) u1)) ;; Excavation always increases chaos
    )
      ;; Update screenshot with excavation attempt
      (map-set screenshots
        { screenshot-id: screenshot-id }
        (merge screenshot-data {
          folder-path: new-folder-path,
          chaos-level: new-chaos-level,
          excavation-attempts: (+ (get excavation-attempts screenshot-data) u1),
          last-moved-date: stacks-block-height
        })
      )
      
      ;; Update archaeological data
      (let (
        (arch-data (unwrap! (map-get? screenshot-archaeology { screenshot-id: screenshot-id }) ERR-SCREENSHOT-NOT-FOUND))
      )
        (map-set screenshot-archaeology
          { screenshot-id: screenshot-id }
          (merge arch-data {
            digital-sediment-layers: (+ (get digital-sediment-layers arch-data) u1),
            folder-depth: new-folder-depth
          })
        )
      )
      
      (ok new-chaos-level)
    )
  )
)

;; read only functions
;;

;; Get screenshot details
(define-read-only (get-screenshot (screenshot-id uint))
  (map-get? screenshots { screenshot-id: screenshot-id })
)

;; Get archaeological data
(define-read-only (get-archaeological-data (screenshot-id uint))
  (map-get? screenshot-archaeology { screenshot-id: screenshot-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Calculate total chaos coefficient for the system
(define-read-only (get-global-chaos-coefficient)
  (var-get total-chaos-coefficient)
)

;; Get screenshot count
(define-read-only (get-total-screenshot-count)
  (var-get screenshot-count)
)

;; Check if screenshot is considered archaeological (ancient)
(define-read-only (is-archaeological (screenshot-id uint))
  (match (map-get? screenshots { screenshot-id: screenshot-id })
    screenshot-data 
      (>= (- stacks-block-height (get timestamp screenshot-data)) u365)
    false
  )
)

;; private functions
;;

;; Calculate folder depth based on path separators
(define-private (calculate-folder-depth (path (string-ascii 256)))
  ;; Simplified calculation - count path separators
  ;; In real implementation would count '/' or '\\' characters
  (if (> (len path) u50)
    (if (> (len path) u100)
      u4  ;; Very deep nesting
      u3  ;; Deep nesting
    )
    (if (> (len path) u20)
      u2  ;; Moderate nesting
      u1  ;; Shallow nesting
    )
  )
)

;; Calculate chaos level based on folder depth and age
(define-private (calculate-chaos-level (folder-depth uint) (age uint))
  (let (
    (depth-chaos (if (>= folder-depth u4) u3 folder-depth))
    (age-chaos (if (>= age u365) u3 (if (>= age u90) u2 u1)))
  )
    (+ depth-chaos age-chaos)
  )
)

;; Calculate confusion index based on path and intention mismatch
(define-private (calculate-confusion-index 
    (path (string-ascii 256)) 
    (intention (string-ascii 256))
  )
  ;; Simplified confusion calculation
  (+ (len path) (len intention))
)

;; Update user statistics
(define-private (update-user-stats (user principal) (screenshot-id uint) (chaos-level uint))
  (let (
    (current-stats (default-to 
      {
        total-screenshots: u0,
        oldest-screenshot: u0,
        highest-chaos-contribution: u0,
        procrastination-points: u0,
        organization-failure-count: u0,
        last-cleanup-attempt: u0
      }
      (map-get? user-stats { user: user })
    ))
  )
    (map-set user-stats
      { user: user }
      {
        total-screenshots: (+ (get total-screenshots current-stats) u1),
        oldest-screenshot: (if (is-eq (get oldest-screenshot current-stats) u0) 
                            screenshot-id 
                            (get oldest-screenshot current-stats)),
        highest-chaos-contribution: (if (> chaos-level (get highest-chaos-contribution current-stats))
                                     chaos-level
                                     (get highest-chaos-contribution current-stats)),
        procrastination-points: (+ (get procrastination-points current-stats) chaos-level),
        organization-failure-count: (+ (get organization-failure-count current-stats) u1),
        last-cleanup-attempt: stacks-block-height
      }
    )
  )
)
