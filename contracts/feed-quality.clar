;; Feed Quality Tracking Contract
;; Monitors feed composition, nutritional values, and feeding schedules

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-FEED (err u201))
(define-constant ERR-INVALID-BATCH (err u202))
(define-constant ERR-INVALID-DATA (err u203))

;; Data Variables
(define-data-var next-feed-id uint u1)
(define-data-var next-feeding-id uint u1)

;; Data Maps
(define-map feed-batches
  { feed-id: uint }
  {
    supplier: principal,
    feed-type: (string-ascii 30),
    protein-content: uint,
    fat-content: uint,
    carb-content: uint,
    fiber-content: uint,
    ash-content: uint,
    moisture-content: uint,
    production-date: uint,
    expiry-date: uint,
    certification: (string-ascii 50),
    active: bool
  }
)

(define-map feeding-records
  { feeding-id: uint }
  {
    farm-id: uint,
    batch-id: uint,
    feed-id: uint,
    feeder: principal,
    timestamp: uint,
    quantity-kg: uint,
    feeding-method: (string-ascii 30),
    water-temp: uint,
    consumption-rate: uint
  }
)

(define-map nutritional-requirements
  { species: (string-ascii 30) }
  {
    min-protein: uint,
    max-protein: uint,
    min-fat: uint,
    max-fat: uint,
    min-carb: uint,
    max-carb: uint,
    optimal-feeding-rate: uint
  }
)

(define-map feed-conversion-ratios
  { farm-id: uint, batch-id: uint }
  {
    total-feed-consumed: uint,
    weight-gained: uint,
    fcr: uint,
    efficiency-score: uint
  }
)

;; Public Functions

;; Register new feed batch
(define-public (register-feed-batch
  (feed-id uint)
  (feed-type (string-ascii 30))
  (protein-content uint)
  (fat-content uint)
  (carb-content uint)
  (fiber-content uint)
  (ash-content uint)
  (moisture-content uint)
  (expiry-date uint)
  (certification (string-ascii 50)))
  (begin
    (asserts! (> expiry-date block-height) ERR-INVALID-DATA)
    (asserts! (<= (+ protein-content fat-content carb-content fiber-content ash-content moisture-content) u100) ERR-INVALID-DATA)
    (var-set next-feed-id (+ (var-get next-feed-id) u1))
    (ok (map-set feed-batches
      { feed-id: feed-id }
      {
        supplier: tx-sender,
        feed-type: feed-type,
        protein-content: protein-content,
        fat-content: fat-content,
        carb-content: carb-content,
        fiber-content: fiber-content,
        ash-content: ash-content,
        moisture-content: moisture-content,
        production-date: block-height,
        expiry-date: expiry-date,
        certification: certification,
        active: true
      }
    ))
  )
)

;; Record feeding event
(define-public (record-feeding
  (farm-id uint)
  (batch-id uint)
  (feed-id uint)
  (quantity-kg uint)
  (feeding-method (string-ascii 30))
  (water-temp uint)
  (consumption-rate uint))
  (let
    (
      (feeding-id (var-get next-feeding-id))
      (feed (map-get? feed-batches { feed-id: feed-id }))
    )
    (asserts! (is-some feed) ERR-INVALID-FEED)
    (asserts! (> quantity-kg u0) ERR-INVALID-DATA)
    (asserts! (<= consumption-rate u100) ERR-INVALID-DATA)
    (var-set next-feeding-id (+ feeding-id u1))
    (ok (map-set feeding-records
      { feeding-id: feeding-id }
      {
        farm-id: farm-id,
        batch-id: batch-id,
        feed-id: feed-id,
        feeder: tx-sender,
        timestamp: block-height,
        quantity-kg: quantity-kg,
        feeding-method: feeding-method,
        water-temp: water-temp,
        consumption-rate: consumption-rate
      }
    ))
  )
)

;; Set nutritional requirements for species
(define-public (set-nutritional-requirements
  (species (string-ascii 30))
  (min-protein uint)
  (max-protein uint)
  (min-fat uint)
  (max-fat uint)
  (min-carb uint)
  (max-carb uint)
  (optimal-feeding-rate uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (< min-protein max-protein) ERR-INVALID-DATA)
    (asserts! (< min-fat max-fat) ERR-INVALID-DATA)
    (asserts! (< min-carb max-carb) ERR-INVALID-DATA)
    (ok (map-set nutritional-requirements
      { species: species }
      {
        min-protein: min-protein,
        max-protein: max-protein,
        min-fat: min-fat,
        max-fat: max-fat,
        min-carb: min-carb,
        max-carb: max-carb,
        optimal-feeding-rate: optimal-feeding-rate
      }
    ))
  )
)

;; Update feed conversion ratio
(define-public (update-fcr (farm-id uint) (batch-id uint) (total-feed-consumed uint) (weight-gained uint))
  (let ((fcr (if (> weight-gained u0) (/ total-feed-consumed weight-gained) u0)))
    (asserts! (> total-feed-consumed u0) ERR-INVALID-DATA)
    (asserts! (> weight-gained u0) ERR-INVALID-DATA)
    (ok (map-set feed-conversion-ratios
      { farm-id: farm-id, batch-id: batch-id }
      {
        total-feed-consumed: total-feed-consumed,
        weight-gained: weight-gained,
        fcr: fcr,
        efficiency-score: (calculate-efficiency-score fcr)
      }
    ))
  )
)

;; Read-only Functions

;; Get feed batch details
(define-read-only (get-feed-batch (feed-id uint))
  (map-get? feed-batches { feed-id: feed-id })
)

;; Get feeding record
(define-read-only (get-feeding-record (feeding-id uint))
  (map-get? feeding-records { feeding-id: feeding-id })
)

;; Get nutritional requirements
(define-read-only (get-nutritional-requirements (species (string-ascii 30)))
  (map-get? nutritional-requirements { species: species })
)

;; Get FCR data
(define-read-only (get-fcr-data (farm-id uint) (batch-id uint))
  (map-get? feed-conversion-ratios { farm-id: farm-id, batch-id: batch-id })
)

;; Validate feed quality for species
(define-read-only (validate-feed-quality (feed-id uint) (species (string-ascii 30)))
  (let
    (
      (feed (map-get? feed-batches { feed-id: feed-id }))
      (requirements (map-get? nutritional-requirements { species: species }))
    )
    (match feed
      feed-data
        (match requirements
          req-data
            (and
              (>= (get protein-content feed-data) (get min-protein req-data))
              (<= (get protein-content feed-data) (get max-protein req-data))
              (>= (get fat-content feed-data) (get min-fat req-data))
              (<= (get fat-content feed-data) (get max-fat req-data))
              (>= (get carb-content feed-data) (get min-carb req-data))
              (<= (get carb-content feed-data) (get max-carb req-data))
            )
          false
        )
      false
    )
  )
)

;; Calculate efficiency score based on FCR
(define-read-only (calculate-efficiency-score (fcr uint))
  (if (<= fcr u150)
    u100
    (if (<= fcr u200)
      u80
      (if (<= fcr u250)
        u60
        (if (<= fcr u300)
          u40
          u20
        )
      )
    )
  )
)
