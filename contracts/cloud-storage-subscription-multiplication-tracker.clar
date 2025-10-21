;; title: cloud-storage-subscription-multiplication-tracker
;; version: 1.0.0
;; summary: Tracks proliferation of cloud storage subscriptions while monitoring USB drive dependencies
;; description: A smart contract that manages the paradox of having multiple cloud storage subscriptions
;;              while keeping important files on a USB drive that's probably lost somewhere.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-SUBSCRIPTION-NOT-FOUND (err u404))
(define-constant ERR-SUBSCRIPTION-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-CAPACITY (err u400))
(define-constant ERR-USB-DRIVE-NOT-FOUND (err u405))
(define-constant ERR-DEPENDENCY-ALREADY-EXISTS (err u406))

;; Storage service tiers
(define-constant FREE-TIER u0)
(define-constant BASIC-TIER u1)
(define-constant PREMIUM-TIER u2)
(define-constant ENTERPRISE-TIER u3)
(define-constant INFINITE-TIER u4)

;; Usage paradox levels
(define-constant NO-PARADOX u0)
(define-constant MILD-PARADOX u1)
(define-constant MODERATE-PARADOX u2)
(define-constant SEVERE-PARADOX u3)
(define-constant COMPLETE-PARADOX u4)
(define-constant EXISTENTIAL-CRISIS u5)

;; USB drive conditions
(define-constant PRISTINE u0)
(define-constant SLIGHTLY-USED u1)
(define-constant WELL-WORN u2)
(define-constant SUSPICIOUS u3)
(define-constant PROBABLY-CORRUPTED u4)
(define-constant DEFINITELY-LOST u5)

;; data vars
;;
(define-data-var subscription-count uint u0)
(define-data-var total-cloud-capacity uint u0)
(define-data-var total-usb-dependencies uint u0)
(define-data-var global-paradox-index uint u0)
(define-data-var last-backup-attempt uint u0)
(define-data-var next-subscription-id uint u1)

;; data maps
;;
;; Cloud storage subscription registry
(define-map cloud-subscriptions
  { subscription-id: uint }
  {
    service-name: (string-ascii 128),
    subscriber: principal,
    capacity: uint,
    tier: uint,
    subscription-date: uint,
    last-used: uint,
    actual-usage: uint,
    monthly-cost: uint,
    auto-renewal: bool,
    forgotten-files-count: uint
  }
)

;; USB drive dependency tracking
(define-map usb-dependencies
  { dependency-id: uint }
  {
    owner: principal,
    filename: (string-ascii 256),
    usb-identifier: (string-ascii 128),
    last-seen: uint,
    importance-level: uint,
    backup-status: bool,
    condition: uint,
    location-uncertainty: uint,
    recovery-attempts: uint
  }
)

;; User cloud storage statistics
(define-map user-cloud-stats
  { user: principal }
  {
    total-subscriptions: uint,
    total-capacity: uint,
    total-monthly-cost: uint,
    usage-efficiency: uint,
    paradox-score: uint,
    subscription-multiplication-rate: uint,
    last-consolidation-attempt: uint
  }
)

;; Storage fragmentation analysis
(define-map fragmentation-analysis
  { user: principal }
  {
    cloud-services-count: uint,
    usb-drives-count: uint,
    file-distribution-chaos: uint,
    consolidation-resistance: uint,
    backup-redundancy-confusion: uint,
    storage-decision-paralysis: uint
  }
)

;; Subscription service tracking
(define-map service-popularity
  { service-name: (string-ascii 128) }
  {
    subscriber-count: uint,
    total-capacity-allocated: uint,
    average-utilization: uint,
    abandonment-rate: uint,
    renewal-confusion-incidents: uint
  }
)

;; USB drive registry
(define-map usb-drive-registry
  { drive-id: (string-ascii 128) }
  {
    owner: principal,
    brand: (string-ascii 64),
    capacity: uint,
    registration-date: uint,
    last-backup: uint,
    condition: uint,
    location-status: (string-ascii 128),
    critical-files-count: uint
  }
)

;; public functions
;;

;; Add a new cloud storage subscription
(define-public (add-subscription
    (service-name (string-ascii 128))
    (capacity uint)
    (tier uint)
    (monthly-cost uint)
  )
  (let (
    (subscription-id (var-get next-subscription-id))
    (current-block stacks-block-height)
  )
    ;; Validate capacity is reasonable
    (asserts! (> capacity u0) ERR-INVALID-CAPACITY)
    
    ;; Check if subscription already exists for this user and service
    (asserts! (is-none (get-user-subscription-by-service tx-sender service-name)) ERR-SUBSCRIPTION-ALREADY-EXISTS)
    
    ;; Store subscription data
    (map-set cloud-subscriptions
      { subscription-id: subscription-id }
      {
        service-name: service-name,
        subscriber: tx-sender,
        capacity: capacity,
        tier: tier,
        subscription-date: current-block,
        last-used: current-block,
        actual-usage: u0,
        monthly-cost: monthly-cost,
        auto-renewal: true,
        forgotten-files-count: u0
      }
    )
    
    ;; Update service popularity
    (update-service-popularity service-name capacity)
    
    ;; Update user statistics
    (update-user-cloud-stats tx-sender subscription-id capacity monthly-cost)
    
    ;; Update global counters
    (var-set subscription-count (+ (var-get subscription-count) u1))
    (var-set total-cloud-capacity (+ (var-get total-cloud-capacity) capacity))
    (var-set next-subscription-id (+ subscription-id u1))
    
    ;; Calculate and update paradox index
    (let (
      (new-paradox-index (calculate-usage-paradox tx-sender))
    )
      (var-set global-paradox-index (+ (var-get global-paradox-index) new-paradox-index))
    )
    
    (ok subscription-id)
  )
)

;; Report a USB drive dependency (important file stored on USB)
(define-public (report-usb-dependency
    (filename (string-ascii 256))
    (usb-identifier (string-ascii 128))
    (importance-level uint)
  )
  (let (
    (dependency-id (+ (var-get total-usb-dependencies) u1))
  )
    ;; Store USB dependency data
    (map-set usb-dependencies
      { dependency-id: dependency-id }
      {
        owner: tx-sender,
        filename: filename,
        usb-identifier: usb-identifier,
        last-seen: stacks-block-height,
        importance-level: importance-level,
        backup-status: false,
        condition: SLIGHTLY-USED,
        location-uncertainty: u1,
        recovery-attempts: u0
      }
    )
    
    ;; Update global USB dependency counter
    (var-set total-usb-dependencies dependency-id)
    
    ;; Update fragmentation analysis for user
    (update-fragmentation-analysis tx-sender)
    
    ;; Register USB drive if not already registered
    (register-usb-drive-if-new usb-identifier)
    
    (ok dependency-id)
  )
)

;; Update subscription usage (rarely called, proving the paradox)
(define-public (update-subscription-usage
    (subscription-id uint)
    (new-usage uint)
  )
  (let (
    (subscription-data (unwrap! (map-get? cloud-subscriptions { subscription-id: subscription-id }) ERR-SUBSCRIPTION-NOT-FOUND))
  )
    ;; Verify ownership
    (asserts! (is-eq (get subscriber subscription-data) tx-sender) ERR-NOT-AUTHORIZED)
    
    ;; Update usage and last-used timestamp
    (map-set cloud-subscriptions
      { subscription-id: subscription-id }
      (merge subscription-data {
        actual-usage: new-usage,
        last-used: stacks-block-height
      })
    )
    
    ;; Recalculate paradox index
    (let (
      (paradox-change (calculate-usage-paradox tx-sender))
    )
      (var-set global-paradox-index (+ (var-get global-paradox-index) paradox-change))
    )
    
    (ok true)
  )
)

;; Report USB drive as lost (inevitable)
(define-public (report-usb-lost
    (dependency-id uint)
    (last-known-location (string-ascii 128))
  )
  (let (
    (dependency-data (unwrap! (map-get? usb-dependencies { dependency-id: dependency-id }) ERR-USB-DRIVE-NOT-FOUND))
  )
    ;; Verify ownership
    (asserts! (is-eq (get owner dependency-data) tx-sender) ERR-NOT-AUTHORIZED)
    
    ;; Update dependency status to lost
    (map-set usb-dependencies
      { dependency-id: dependency-id }
      (merge dependency-data {
        condition: DEFINITELY-LOST,
        location-uncertainty: u5,
        recovery-attempts: (+ (get recovery-attempts dependency-data) u1)
      })
    )
    
    ;; Update USB drive registry condition
    (update-usb-drive-condition (get usb-identifier dependency-data) DEFINITELY-LOST)
    
    (ok true)
  )
)

;; Attempt to consolidate storage (usually fails)
(define-public (attempt-storage-consolidation)
  (let (
    (user-stats (get-user-cloud-stats-or-default tx-sender))
  )
    ;; Update consolidation attempt timestamp
    (map-set user-cloud-stats
      { user: tx-sender }
      (merge user-stats {
        last-consolidation-attempt: stacks-block-height
      })
    )
    
    ;; Consolidation always fails, so increase paradox
    (var-set global-paradox-index (+ (var-get global-paradox-index) u2))
    
    (ok false) ;; Always returns false because consolidation never works
  )
)

;; read only functions
;;

;; Get subscription details
(define-read-only (get-subscription (subscription-id uint))
  (map-get? cloud-subscriptions { subscription-id: subscription-id })
)

;; Get USB dependency details
(define-read-only (get-usb-dependency (dependency-id uint))
  (map-get? usb-dependencies { dependency-id: dependency-id })
)

;; Get user cloud storage statistics
(define-read-only (get-user-cloud-stats (user principal))
  (map-get? user-cloud-stats { user: user })
)

;; Get fragmentation analysis for user
(define-read-only (get-fragmentation-analysis (user principal))
  (map-get? fragmentation-analysis { user: user })
)

;; Get global paradox index
(define-read-only (get-global-paradox-index)
  (var-get global-paradox-index)
)

;; Get total subscription count
(define-read-only (get-total-subscription-count)
  (var-get subscription-count)
)

;; Get total USB dependencies
(define-read-only (get-total-usb-dependencies)
  (var-get total-usb-dependencies)
)

;; Calculate storage efficiency (usually terrible)
(define-read-only (calculate-storage-efficiency (user principal))
  (match (map-get? user-cloud-stats { user: user })
    stats
      (if (> (get total-capacity stats) u0)
        (/ (* (get usage-efficiency stats) u100) (get total-capacity stats))
        u0)
    u0
  )
)

;; Check if user has storage paradox
(define-read-only (has-storage-paradox (user principal))
  (match (map-get? user-cloud-stats { user: user })
    stats
      (and 
        (> (get total-subscriptions stats) u2)  ;; Multiple subscriptions
        (< (get usage-efficiency stats) u20)    ;; Low usage
        (> (get paradox-score stats) u5)        ;; High paradox score
      )
    false
  )
)

;; private functions
;;

;; Calculate usage paradox for a user
(define-private (calculate-usage-paradox (user principal))
  (let (
    (cloud-stats (get-user-cloud-stats-or-default user))
    (fragmentation (get-fragmentation-analysis-or-default user))
  )
    (let (
      (subscription-factor (* (get total-subscriptions cloud-stats) u2))
      (usage-inverse (if (> (get usage-efficiency cloud-stats) u0)
                      (/ u100 (get usage-efficiency cloud-stats))
                      u10))
      (usb-dependency-factor (* (get usb-drives-count fragmentation) u3))
    )
      (+ subscription-factor usage-inverse usb-dependency-factor)
    )
  )
)

;; Update service popularity metrics
(define-private (update-service-popularity (service-name (string-ascii 128)) (capacity uint))
  (let (
    (current-stats (default-to
      {
        subscriber-count: u0,
        total-capacity-allocated: u0,
        average-utilization: u0,
        abandonment-rate: u0,
        renewal-confusion-incidents: u0
      }
      (map-get? service-popularity { service-name: service-name })
    ))
  )
    (map-set service-popularity
      { service-name: service-name }
      (merge current-stats {
        subscriber-count: (+ (get subscriber-count current-stats) u1),
        total-capacity-allocated: (+ (get total-capacity-allocated current-stats) capacity)
      })
    )
  )
)

;; Update user cloud storage statistics
(define-private (update-user-cloud-stats 
    (user principal) 
    (subscription-id uint) 
    (capacity uint) 
    (monthly-cost uint)
  )
  (let (
    (current-stats (get-user-cloud-stats-or-default user))
  )
    (map-set user-cloud-stats
      { user: user }
      (merge current-stats {
        total-subscriptions: (+ (get total-subscriptions current-stats) u1),
        total-capacity: (+ (get total-capacity current-stats) capacity),
        total-monthly-cost: (+ (get total-monthly-cost current-stats) monthly-cost),
        subscription-multiplication-rate: (+ (get subscription-multiplication-rate current-stats) u1)
      })
    )
  )
)

;; Get user cloud stats with default values
(define-private (get-user-cloud-stats-or-default (user principal))
  (default-to
    {
      total-subscriptions: u0,
      total-capacity: u0,
      total-monthly-cost: u0,
      usage-efficiency: u0,
      paradox-score: u0,
      subscription-multiplication-rate: u0,
      last-consolidation-attempt: u0
    }
    (map-get? user-cloud-stats { user: user })
  )
)

;; Get fragmentation analysis with default values
(define-private (get-fragmentation-analysis-or-default (user principal))
  (default-to
    {
      cloud-services-count: u0,
      usb-drives-count: u0,
      file-distribution-chaos: u0,
      consolidation-resistance: u0,
      backup-redundancy-confusion: u0,
      storage-decision-paralysis: u0
    }
    (map-get? fragmentation-analysis { user: user })
  )
)

;; Update fragmentation analysis for user
(define-private (update-fragmentation-analysis (user principal))
  (let (
    (current-analysis (get-fragmentation-analysis-or-default user))
    (cloud-stats (get-user-cloud-stats-or-default user))
  )
    (map-set fragmentation-analysis
      { user: user }
      (merge current-analysis {
        cloud-services-count: (get total-subscriptions cloud-stats),
        usb-drives-count: (+ (get usb-drives-count current-analysis) u1),
        file-distribution-chaos: (+ (get file-distribution-chaos current-analysis) u2),
        storage-decision-paralysis: (+ (get storage-decision-paralysis current-analysis) u1)
      })
    )
  )
)

;; Register USB drive if new
(define-private (register-usb-drive-if-new (drive-id (string-ascii 128)))
  (if (is-none (map-get? usb-drive-registry { drive-id: drive-id }))
    (map-set usb-drive-registry
      { drive-id: drive-id }
      {
        owner: tx-sender,
        brand: "Unknown",
        capacity: u0,
        registration-date: stacks-block-height,
        last-backup: stacks-block-height,
        condition: SLIGHTLY-USED,
        location-status: "Somewhere",
        critical-files-count: u1
      }
    )
    true
  )
)

;; Update USB drive condition
(define-private (update-usb-drive-condition (drive-id (string-ascii 128)) (new-condition uint))
  (match (map-get? usb-drive-registry { drive-id: drive-id })
    drive-data
      (map-set usb-drive-registry
        { drive-id: drive-id }
        (merge drive-data { condition: new-condition })
      )
    false
  )
)

;; Get user subscription by service name (helper function)
(define-private (get-user-subscription-by-service (user principal) (service-name (string-ascii 128)))
  ;; Simplified check - in real implementation would iterate through user's subscriptions
  none ;; Always returns none for simplicity, allowing multiple subscriptions to same service
)
