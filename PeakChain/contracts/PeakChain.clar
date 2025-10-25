;; PeakChain - Alpine Adventure & Summit Logger
;; A decentralized platform for mountaineers to record ascents,
;; share expedition reports, and earn rewards for their achievements

;; Contract constants
(define-constant admin tx-sender)
(define-constant err-admin-required (err u100))
(define-constant err-record-missing (err u101))
(define-constant err-duplicate-entry (err u102))
(define-constant err-access-denied (err u103))
(define-constant err-validation-failed (err u104))

;; Token configuration
(define-constant asset-name "PeakChain Summit Token")
(define-constant asset-ticker "PCT")
(define-constant asset-precision u6)
(define-constant asset-ceiling u38000000000) ;; 38k tokens with 6 decimals

;; Incentive structure (in micro-tokens)
(define-constant incentive-ascent u1600000) ;; 1.6 PCT
(define-constant incentive-expedition-report u2400000) ;; 2.4 PCT
(define-constant incentive-achievement u7800000) ;; 7.8 PCT

;; State variables
(define-data-var minted-supply uint u0)
(define-data-var peak-counter uint u1)
(define-data-var ascent-counter uint u1)

;; Token ledger
(define-map asset-holdings principal uint)

;; Climber records
(define-map climber-records
  principal
  {
    display-name: (string-ascii 24),
    experience-tier: (string-ascii 12), ;; "beginner", "novice", "skilled", "expert", "pro"
    summits-reached: uint,
    reports-shared: uint,
    vertical-meters: uint,
    skill-rating: uint, ;; 1-5
    registration-height: uint
  }
)

;; Peak database
(define-map peak-database
  uint
  {
    peak-title: (string-ascii 40),
    geographic-area: (string-ascii 32),
    challenge-grade: (string-ascii 8), ;; "basic", "medium", "intense"
    route-length: uint, ;; kilometers
    altitude-change: uint, ;; meters
    contributor: principal,
    ascent-tally: uint,
    consensus-score: uint
  }
)

;; Ascent records
(define-map ascent-records
  uint
  {
    peak-ref: uint,
    climber: principal,
    climb-time: uint, ;; minutes
    atmospheric-state: (string-ascii 12), ;; "clear", "overcast", "precipitation", "storm"
    expedition-memo: (string-ascii 128),
    timestamp: uint,
    summit-achieved: bool
  }
)

;; Expedition reports
(define-map expedition-reports
  { peak-ref: uint, author: principal }
  {
    score-value: uint, ;; 1-10
    narrative: (string-ascii 180),
    route-status: (string-ascii 12), ;; "pristine", "solid", "adequate", "challenging"
    publication-height: uint,
    endorsement-count: uint
  }
)

;; Achievement registry
(define-map achievement-registry
  { climber: principal, badge: (string-ascii 12) }
  {
    unlock-height: uint,
    peaks-at-unlock: uint
  }
)

;; Utility function for profile initialization
(define-private (ensure-climber-record (climber principal))
  (match (map-get? climber-records climber)
    existing existing
    {
      display-name: "",
      experience-tier: "beginner",
      summits-reached: u0,
      reports-shared: u0,
      vertical-meters: u0,
      skill-rating: u1,
      registration-height: stacks-block-height
    }
  )
)

;; Token interface functions
(define-read-only (get-name)
  (ok asset-name)
)

(define-read-only (get-symbol)
  (ok asset-ticker)
)

(define-read-only (get-decimals)
  (ok asset-precision)
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? asset-holdings account)))
)

(define-private (distribute-tokens (recipient principal) (quantity uint))
  (let (
    (existing-balance (default-to u0 (map-get? asset-holdings recipient)))
    (updated-balance (+ existing-balance quantity))
    (updated-supply (+ (var-get minted-supply) quantity))
  )
    (asserts! (<= updated-supply asset-ceiling) err-validation-failed)
    (map-set asset-holdings recipient updated-balance)
    (var-set minted-supply updated-supply)
    (ok quantity)
  )
)

;; Register new peak
(define-public (register-peak (peak-title (string-ascii 40)) (geographic-area (string-ascii 32)) (challenge-grade (string-ascii 8)) (route-length uint) (altitude-change uint))
  (let (
    (peak-id (var-get peak-counter))
  )
    (asserts! (> (len peak-title) u0) err-validation-failed)
    (asserts! (> (len geographic-area) u0) err-validation-failed)
    (asserts! (> route-length u0) err-validation-failed)
    (asserts! (>= altitude-change u0) err-validation-failed)
    
    (map-set peak-database peak-id {
      peak-title: peak-title,
      geographic-area: geographic-area,
      challenge-grade: challenge-grade,
      route-length: route-length,
      altitude-change: altitude-change,
      contributor: tx-sender,
      ascent-tally: u0,
      consensus-score: u0
    })
    
    (var-set peak-counter (+ peak-id u1))
    (print {event: "peak-registered", peak-id: peak-id, contributor: tx-sender})
    (ok peak-id)
  )
)

;; Record climbing session
(define-public (record-ascent (peak-ref uint) (climb-time uint) (atmospheric-state (string-ascii 12)) (expedition-memo (string-ascii 128)) (summit-achieved bool))
  (let (
    (ascent-id (var-get ascent-counter))
    (peak-data (unwrap! (map-get? peak-database peak-ref) err-record-missing))
    (climber-data (ensure-climber-record tx-sender))
  )
    (asserts! (> climb-time u0) err-validation-failed)
    
    (map-set ascent-records ascent-id {
      peak-ref: peak-ref,
      climber: tx-sender,
      climb-time: climb-time,
      atmospheric-state: atmospheric-state,
      expedition-memo: expedition-memo,
      timestamp: stacks-block-height,
      summit-achieved: summit-achieved
    })
    
    ;; Increment peak ascent count
    (map-set peak-database peak-ref
      (merge peak-data {ascent-tally: (+ (get ascent-tally peak-data) u1)})
    )
    
    ;; Update climber profile and distribute rewards
    (if summit-achieved
      (begin
        (map-set climber-records tx-sender
          (merge climber-data {
            summits-reached: (+ (get summits-reached climber-data) u1),
            vertical-meters: (+ (get vertical-meters climber-data) (get altitude-change peak-data)),
            skill-rating: (+ (get skill-rating climber-data) (/ (get route-length peak-data) u5))
          })
        )
        (try! (distribute-tokens tx-sender incentive-ascent))
        true
      )
      (begin
        (try! (distribute-tokens tx-sender (/ incentive-ascent u2)))
        true
      )
    )
    
    (var-set ascent-counter (+ ascent-id u1))
    (print {event: "ascent-recorded", ascent-id: ascent-id, peak-ref: peak-ref})
    (ok ascent-id)
  )
)

;; Submit expedition report
(define-public (submit-report (peak-ref uint) (score-value uint) (narrative (string-ascii 180)) (route-status (string-ascii 12)))
  (let (
    (peak-data (unwrap! (map-get? peak-database peak-ref) err-record-missing))
    (climber-data (ensure-climber-record tx-sender))
  )
    (asserts! (and (>= score-value u1) (<= score-value u10)) err-validation-failed)
    (asserts! (> (len narrative) u0) err-validation-failed)
    (asserts! (is-none (map-get? expedition-reports {peak-ref: peak-ref, author: tx-sender})) err-duplicate-entry)
    
    (map-set expedition-reports {peak-ref: peak-ref, author: tx-sender} {
      score-value: score-value,
      narrative: narrative,
      route-status: route-status,
      publication-height: stacks-block-height,
      endorsement-count: u0
    })
    
    ;; Calculate updated consensus score
    (let (
      (current-consensus (get consensus-score peak-data))
      (ascent-tally (get ascent-tally peak-data))
      (updated-consensus (if (> ascent-tally u0)
                 (/ (+ (* current-consensus ascent-tally) score-value) (+ ascent-tally u1))
                 score-value))
    )
      (map-set peak-database peak-ref (merge peak-data {consensus-score: updated-consensus}))
    )
    
    ;; Update climber statistics
    (map-set climber-records tx-sender
      (merge climber-data {reports-shared: (+ (get reports-shared climber-data) u1)})
    )
    
    ;; Distribute report rewards
    (try! (distribute-tokens tx-sender incentive-expedition-report))
    
    (print {event: "report-submitted", peak-ref: peak-ref, author: tx-sender})
    (ok true)
  )
)

;; Endorse report quality
(define-public (endorse-report (peak-ref uint) (author principal))
  (let (
    (report-data (unwrap! (map-get? expedition-reports {peak-ref: peak-ref, author: author}) err-record-missing))
  )
    (asserts! (not (is-eq tx-sender author)) err-access-denied)
    
    (map-set expedition-reports {peak-ref: peak-ref, author: author}
      (merge report-data {endorsement-count: (+ (get endorsement-count report-data) u1)})
    )
    
    (print {event: "report-endorsed", peak-ref: peak-ref, author: author})
    (ok true)
  )
)

;; Modify experience tier
(define-public (modify-experience-tier (updated-tier (string-ascii 12)))
  (let (
    (climber-data (ensure-climber-record tx-sender))
  )
    (asserts! (> (len updated-tier) u0) err-validation-failed)
    
    (map-set climber-records tx-sender (merge climber-data {experience-tier: updated-tier}))
    
    (print {event: "experience-tier-modified", climber: tx-sender, tier: updated-tier})
    (ok true)
  )
)

;; Unlock achievement badge
(define-public (unlock-achievement (badge (string-ascii 12)))
  (let (
    (climber-data (ensure-climber-record tx-sender))
  )
    (asserts! (is-none (map-get? achievement-registry {climber: tx-sender, badge: badge})) err-duplicate-entry)
    
    ;; Validate achievement criteria
    (let (
      (criteria-satisfied
        (if (is-eq badge "summit-20") (>= (get summits-reached climber-data) u20)
        (if (is-eq badge "reporter-10") (>= (get reports-shared climber-data) u10)
        false)))
    )
      (asserts! criteria-satisfied err-access-denied)
      
      ;; Record achievement
      (map-set achievement-registry {climber: tx-sender, badge: badge} {
        unlock-height: stacks-block-height,
        peaks-at-unlock: (get summits-reached climber-data)
      })
      
      ;; Grant achievement rewards
      (try! (distribute-tokens tx-sender incentive-achievement))
      
      (print {event: "achievement-unlocked", climber: tx-sender, badge: badge})
      (ok true)
    )
  )
)

;; Update display name
(define-public (update-display-name (updated-name (string-ascii 24)))
  (let (
    (climber-data (ensure-climber-record tx-sender))
  )
    (asserts! (> (len updated-name) u0) err-validation-failed)
    (map-set climber-records tx-sender (merge climber-data {display-name: updated-name}))
    (print {event: "display-name-updated", climber: tx-sender})
    (ok true)
  )
)

;; Query functions
(define-read-only (fetch-climber-record (climber principal))
  (map-get? climber-records climber)
)

(define-read-only (fetch-peak-data (peak-id uint))
  (map-get? peak-database peak-id)
)

(define-read-only (fetch-ascent-record (ascent-id uint))
  (map-get? ascent-records ascent-id)
)

(define-read-only (fetch-expedition-report (peak-ref uint) (author principal))
  (map-get? expedition-reports {peak-ref: peak-ref, author: author})
)

(define-read-only (fetch-achievement (climber principal) (badge (string-ascii 12)))
  (map-get? achievement-registry {climber: climber, badge: badge})
)