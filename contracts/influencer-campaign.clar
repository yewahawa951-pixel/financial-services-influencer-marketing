
(define-map influencers
  { id: uint }
  { principal: principal, follower-count: uint, engagement-rate: uint, category: (string-ascii 32) }
)

(define-map campaigns
  { campaign-id: uint }
  { brand: (string-ascii 64), budget: uint, duration-days: uint, status: (string-ascii 16) }
)

(define-map campaign-assignments
  { campaign-id: uint, influencer-id: uint }
  { compensation: uint, compliance-reviewed: bool, performance-score: uint }
)

(define-map performance-metrics
  { campaign-id: uint, metric-id: uint }
  { impressions: uint, clicks: uint, conversions: uint, roi: uint }
)

(define-data-var influencer-count uint u0)
(define-data-var campaign-count uint u0)
(define-data-var metric-count uint u0)
(define-data-var contract-owner principal tx-sender)

(define-public (register-influencer (principal-addr principal) (followers uint) (category (string-ascii 32)))
  (let
    (
      (influencer-id (+ (var-get influencer-count) u1))
    )
    (map-set influencers
      { id: influencer-id }
      {
        principal: principal-addr,
        follower-count: followers,
        engagement-rate: u0,
        category: category
      }
    )
    (var-set influencer-count influencer-id)
    (ok influencer-id)
  )
)

(define-public (create-campaign (brand (string-ascii 64)) (budget uint) (duration-days uint))
  (let
    (
      (campaign-id (+ (var-get campaign-count) u1))
    )
    (map-set campaigns
      { campaign-id: campaign-id }
      {
        brand: brand,
        budget: budget,
        duration-days: duration-days,
        status: "active"
      }
    )
    (var-set campaign-count campaign-id)
    (ok campaign-id)
  )
)

(define-public (assign-influencer-to-campaign (campaign-id uint) (influencer-id uint) (compensation uint))
  (let
    (
      (influencer (map-get? influencers { id: influencer-id }))
      (campaign (map-get? campaigns { campaign-id: campaign-id }))
    )
    (if (and (is-some influencer) (is-some campaign))
      (begin
        (map-set campaign-assignments
          { campaign-id: campaign-id, influencer-id: influencer-id }
          {
            compensation: compensation,
            compliance-reviewed: false,
            performance-score: u0
          }
        )
        (ok true)
      )
      (err u1)
    )
  )
)

(define-public (record-performance-metrics (campaign-id uint) (impressions uint) (clicks uint) (conversions uint))
  (let
    (
      (metric-id (+ (var-get metric-count) u1))
      (roi-calc (if (> conversions u0) (/ (* clicks u100) conversions) u0))
    )
    (map-set performance-metrics
      { campaign-id: campaign-id, metric-id: metric-id }
      {
        impressions: impressions,
        clicks: clicks,
        conversions: conversions,
        roi: roi-calc
      }
    )
    (var-set metric-count metric-id)
    (ok metric-id)
  )
)

(define-read-only (get-influencer (id uint))
  (map-get? influencers { id: id })
)

(define-read-only (get-campaign (campaign-id uint))
  (map-get? campaigns { campaign-id: campaign-id })
)

(define-read-only (get-campaign-assignment (campaign-id uint) (influencer-id uint))
  (map-get? campaign-assignments { campaign-id: campaign-id, influencer-id: influencer-id })
)

(define-read-only (get-performance-metrics (campaign-id uint) (metric-id uint))
  (map-get? performance-metrics { campaign-id: campaign-id, metric-id: metric-id })
)

