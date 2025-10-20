;; Usage Analyzer Contract
;; Compare monthly usage and costs to identify savings opportunities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-insufficient-data (err u204))
(define-constant err-invalid-period (err u205))

;; Data Variables
(define-data-var next-analysis-id uint u1)
(define-data-var total-analyses uint u0)

;; Data Maps
(define-map usage-analyses
    uint
    {
        user: principal,
        utility-type: (string-utf8 20),
        analysis-type: (string-utf8 50),
        period-start: uint,
        period-end: uint,
        average-consumption: uint,
        average-cost: uint,
        min-consumption: uint,
        max-consumption: uint,
        min-cost: uint,
        max-cost: uint,
        trend-direction: (string-utf8 20),
        savings-potential: uint,
        recommendations: (string-utf8 500),
        created-at: uint
    }
)

(define-map cost-comparisons
    { user: principal, utility-type: (string-utf8 20), period1: uint, period2: uint }
    {
        period1-cost: uint,
        period2-cost: uint,
        cost-difference: uint,
        percentage-change: uint,
        consumption-change: uint,
        efficiency-rating: (string-utf8 20)
    }
)

(define-map savings-goals
    { user: principal, utility-type: (string-utf8 20) }
    {
        target-reduction: uint,
        baseline-cost: uint,
        current-cost: uint,
        progress-percentage: uint,
        goal-deadline: uint,
        is-achieved: bool,
        created-at: uint
    }
)

(define-map efficiency-metrics
    { user: principal, utility-type: (string-utf8 20) }
    {
        efficiency-score: uint,
        cost-per-unit-trend: (string-utf8 20),
        seasonal-variation: uint,
        peak-usage-months: (string-utf8 100),
        optimization-potential: uint,
        last-updated: uint
    }
)

(define-map provider-comparisons
    { user: principal, provider1: (string-utf8 100), provider2: (string-utf8 100) }
    {
        provider1-avg-cost: uint,
        provider2-avg-cost: uint,
        cost-difference: uint,
        recommended-provider: (string-utf8 100),
        analysis-date: uint
    }
)

;; Private Functions
(define-private (min-uint (a uint) (b uint))
    (if (< a b) a b)
)

(define-private (max-uint (a uint) (b uint))
    (if (> a b) a b)
)

(define-private (sum-uint (acc uint) (val uint))
    (+ acc val)
)

(define-private (is-valid-analysis-type (analysis-type (string-utf8 50)))
    (or
        (is-eq analysis-type u"monthly-comparison")
        (is-eq analysis-type u"trend-analysis")
        (is-eq analysis-type u"cost-optimization")
        (is-eq analysis-type u"provider-comparison")
        (is-eq analysis-type u"seasonal-analysis")
    )
)

(define-private (is-valid-utility-type (utility-type (string-utf8 20)))
    (or
        (is-eq utility-type u"electricity")
        (is-eq utility-type u"water")
        (is-eq utility-type u"gas")
        (is-eq utility-type u"internet")
    )
)

(define-private (calculate-percentage-change (old-value uint) (new-value uint))
    (if (> old-value u0)
        (if (> new-value old-value)
            (/ (* (- new-value old-value) u100) old-value)
            (/ (* (- old-value new-value) u100) old-value)
        )
        u0
    )
)

(define-private (determine-trend-direction (old-value uint) (new-value uint))
    (if (> new-value old-value)
        u"increasing"
        (if (< new-value old-value)
            u"decreasing"
            u"stable"
        )
    )
)

(define-private (calculate-efficiency-score (consumption uint) (cost uint) (baseline-consumption uint) (baseline-cost uint))
    (if (and (> consumption u0) (> cost u0) (> baseline-consumption u0) (> baseline-cost u0))
        (let
            (
                (current-efficiency (/ consumption cost))
                (baseline-efficiency (/ baseline-consumption baseline-cost))
            )
            (if (> baseline-efficiency u0)
                (min-uint u100 (/ (* current-efficiency u100) baseline-efficiency))
                u50
            )
        )
        u50
    )
)

(define-private (generate-savings-recommendations (utility-type (string-utf8 20)) (trend (string-utf8 20)) (efficiency uint))
    (if (is-eq utility-type u"electricity")
        (if (is-eq trend u"increasing")
            u"Consider LED bulbs, programmable thermostat, and energy-efficient appliances"
            (if (< efficiency u70)
                u"Monitor peak usage hours and optimize heating/cooling schedules"
                u"Maintain current efficiency levels with regular equipment maintenance"
            )
        )
        (if (is-eq utility-type u"water")
            (if (is-eq trend u"increasing")
                u"Check for leaks, install low-flow fixtures, and monitor irrigation"
                u"Consider water-efficient appliances and rainwater collection"
            )
            (if (is-eq utility-type u"gas")
                u"Optimize heating schedules and consider insulation improvements"
                u"Review data plans and optimize internet usage patterns"
            )
        )
    )
)

;; Public Functions

;; Perform usage analysis
(define-public (analyze-usage
    (utility-type (string-utf8 20))
    (analysis-type (string-utf8 50))
    (period-start uint)
    (period-end uint)
    (consumption-data (list 12 uint))
    (cost-data (list 12 uint))
)
    (let
        (
            (analysis-id (var-get next-analysis-id))
            (data-length (len consumption-data))
            (total-consumption (fold sum-uint consumption-data u0))
            (total-cost (fold sum-uint cost-data u0))
            (avg-consumption (/ total-consumption data-length))
            (avg-cost (/ total-cost data-length))
            (min-consumption (unwrap-panic (element-at? consumption-data u0)))
            (max-consumption (unwrap-panic (element-at? consumption-data u0)))
            (min-cost (unwrap-panic (element-at? cost-data u0)))
            (max-cost (unwrap-panic (element-at? cost-data u0)))
        )
        (asserts! (is-valid-utility-type utility-type) err-invalid-input)
        (asserts! (is-valid-analysis-type analysis-type) err-invalid-input)
        (asserts! (> period-end period-start) err-invalid-period)
        (asserts! (> data-length u1) err-insufficient-data)
        
        (let
            (
                (trend-dir (determine-trend-direction min-consumption max-consumption))
                (savings-potential (if (> max-cost avg-cost) (- max-cost avg-cost) u0))
                (recommendations (generate-savings-recommendations utility-type trend-dir
                    (calculate-efficiency-score avg-consumption avg-cost avg-consumption avg-cost)
                ))
            )
            
            (map-set usage-analyses analysis-id
                {
                    user: tx-sender,
                    utility-type: utility-type,
                    analysis-type: analysis-type,
                    period-start: period-start,
                    period-end: period-end,
                    average-consumption: avg-consumption,
                    average-cost: avg-cost,
                    min-consumption: min-consumption,
                    max-consumption: max-consumption,
                    min-cost: min-cost,
                    max-cost: max-cost,
                    trend-direction: trend-dir,
                    savings-potential: savings-potential,
                    recommendations: recommendations,
                    created-at: stacks-block-height
                }
            )
            
            (var-set next-analysis-id (+ analysis-id u1))
            (var-set total-analyses (+ (var-get total-analyses) u1))
            
            (ok analysis-id)
        )
    )
)

;; Compare costs between periods
(define-public (compare-periods
    (utility-type (string-utf8 20))
    (period1 uint)
    (period2 uint)
    (period1-cost uint)
    (period2-cost uint)
    (period1-consumption uint)
    (period2-consumption uint)
)
    (let
        (
            (cost-diff (if (> period2-cost period1-cost)
                (- period2-cost period1-cost)
                (- period1-cost period2-cost)
            ))
            (percentage-change (calculate-percentage-change period1-cost period2-cost))
            (consumption-change (if (> period2-consumption period1-consumption)
                (- period2-consumption period1-consumption)
                (- period1-consumption period2-consumption)
            ))
            (efficiency-rating (if (< percentage-change u10)
                u"excellent"
                (if (< percentage-change u25)
                    u"good"
                    u"needs-improvement"
                )
            ))
        )
        (asserts! (is-valid-utility-type utility-type) err-invalid-input)
        (asserts! (not (is-eq period1 period2)) err-invalid-period)
        (asserts! (and (> period1-cost u0) (> period2-cost u0)) err-invalid-input)
        
        (map-set cost-comparisons { user: tx-sender, utility-type: utility-type, period1: period1, period2: period2 }
            {
                period1-cost: period1-cost,
                period2-cost: period2-cost,
                cost-difference: cost-diff,
                percentage-change: percentage-change,
                consumption-change: consumption-change,
                efficiency-rating: efficiency-rating
            }
        )
        
        (ok true)
    )
)

;; Set savings goal
(define-public (set-savings-goal
    (utility-type (string-utf8 20))
    (target-reduction uint)
    (baseline-cost uint)
    (goal-deadline uint)
)
    (begin
        (asserts! (is-valid-utility-type utility-type) err-invalid-input)
        (asserts! (and (> target-reduction u0) (<= target-reduction u100)) err-invalid-input)
        (asserts! (> baseline-cost u0) err-invalid-input)
        (asserts! (> goal-deadline stacks-block-height) err-invalid-input)
        
        (map-set savings-goals { user: tx-sender, utility-type: utility-type }
            {
                target-reduction: target-reduction,
                baseline-cost: baseline-cost,
                current-cost: baseline-cost,
                progress-percentage: u0,
                goal-deadline: goal-deadline,
                is-achieved: false,
                created-at: stacks-block-height
            }
        )
        
        (ok true)
    )
)

;; Update savings goal progress
(define-public (update-savings-progress
    (utility-type (string-utf8 20))
    (current-cost uint)
)
    (let
        (
            (goal (unwrap! (map-get? savings-goals { user: tx-sender, utility-type: utility-type }) err-not-found))
            (baseline (get baseline-cost goal))
            (target-reduction (get target-reduction goal))
            (target-cost (- baseline (/ (* baseline target-reduction) u100)))
            (actual-reduction (if (< current-cost baseline) (- baseline current-cost) u0))
            (progress (if (> baseline u0)
                (min-uint u100 (/ (* actual-reduction u100) (- baseline target-cost)))
                u0
            ))
            (is-achieved (>= current-cost target-cost))
        )
        (asserts! (is-valid-utility-type utility-type) err-invalid-input)
        (asserts! (> current-cost u0) err-invalid-input)
        
        (map-set savings-goals { user: tx-sender, utility-type: utility-type }
            (merge goal
                {
                    current-cost: current-cost,
                    progress-percentage: progress,
                    is-achieved: is-achieved
                }
            )
        )
        
        (ok progress)
    )
)

;; Calculate efficiency metrics
(define-public (calculate-efficiency
    (utility-type (string-utf8 20))
    (recent-consumption uint)
    (recent-cost uint)
    (baseline-consumption uint)
    (baseline-cost uint)
    (seasonal-variation uint)
    (peak-months (string-utf8 100))
)
    (let
        (
            (efficiency-score (calculate-efficiency-score recent-consumption recent-cost baseline-consumption baseline-cost))
            (cost-per-unit-current (if (> recent-consumption u0) (/ recent-cost recent-consumption) u0))
            (cost-per-unit-baseline (if (> baseline-consumption u0) (/ baseline-cost baseline-consumption) u0))
            (trend (determine-trend-direction cost-per-unit-baseline cost-per-unit-current))
            (optimization-potential (if (< efficiency-score u80) (- u100 efficiency-score) u0))
        )
        (asserts! (is-valid-utility-type utility-type) err-invalid-input)
        (asserts! (and (> recent-consumption u0) (> recent-cost u0)) err-invalid-input)
        
        (map-set efficiency-metrics { user: tx-sender, utility-type: utility-type }
            {
                efficiency-score: efficiency-score,
                cost-per-unit-trend: trend,
                seasonal-variation: seasonal-variation,
                peak-usage-months: peak-months,
                optimization-potential: optimization-potential,
                last-updated: stacks-block-height
            }
        )
        
        (ok efficiency-score)
    )
)

;; Compare providers
(define-public (compare-providers
    (provider1 (string-utf8 100))
    (provider2 (string-utf8 100))
    (provider1-avg-cost uint)
    (provider2-avg-cost uint)
)
    (let
        (
            (cost-difference (if (> provider1-avg-cost provider2-avg-cost)
                (- provider1-avg-cost provider2-avg-cost)
                (- provider2-avg-cost provider1-avg-cost)
            ))
            (recommended-provider (if (< provider1-avg-cost provider2-avg-cost)
                provider1
                provider2
            ))
        )
        (asserts! (not (is-eq provider1 provider2)) err-invalid-input)
        (asserts! (and (> provider1-avg-cost u0) (> provider2-avg-cost u0)) err-invalid-input)
        
        (map-set provider-comparisons { user: tx-sender, provider1: provider1, provider2: provider2 }
            {
                provider1-avg-cost: provider1-avg-cost,
                provider2-avg-cost: provider2-avg-cost,
                cost-difference: cost-difference,
                recommended-provider: recommended-provider,
                analysis-date: stacks-block-height
            }
        )
        
        (ok recommended-provider)
    )
)

;; Read-only functions

;; Get usage analysis by ID
(define-read-only (get-usage-analysis (analysis-id uint))
    (map-get? usage-analyses analysis-id)
)

;; Get cost comparison
(define-read-only (get-cost-comparison (user principal) (utility-type (string-utf8 20)) (period1 uint) (period2 uint))
    (map-get? cost-comparisons { user: user, utility-type: utility-type, period1: period1, period2: period2 })
)

;; Get savings goal
(define-read-only (get-savings-goal (user principal) (utility-type (string-utf8 20)))
    (map-get? savings-goals { user: user, utility-type: utility-type })
)

;; Get efficiency metrics
(define-read-only (get-efficiency-metrics (user principal) (utility-type (string-utf8 20)))
    (map-get? efficiency-metrics { user: user, utility-type: utility-type })
)

;; Get provider comparison
(define-read-only (get-provider-comparison (user principal) (provider1 (string-utf8 100)) (provider2 (string-utf8 100)))
    (map-get? provider-comparisons { user: user, provider1: provider1, provider2: provider2 })
)

;; Get total analyses count
(define-read-only (get-total-analyses)
    (var-get total-analyses)
)

;; Calculate potential savings
(define-read-only (calculate-potential-savings (current-cost uint) (efficiency-score uint))
    (if (and (> current-cost u0) (< efficiency-score u100))
        (/ (* current-cost (- u100 efficiency-score)) u100)
        u0
    )
)

;; Get usage trend
(define-read-only (get-usage-trend (analysis-id uint))
    (match (map-get? usage-analyses analysis-id)
        analysis (get trend-direction analysis)
        u"unknown"
    )
)

;; Check if savings goal is achieved
(define-read-only (is-savings-goal-achieved (user principal) (utility-type (string-utf8 20)))
    (match (map-get? savings-goals { user: user, utility-type: utility-type })
        goal (get is-achieved goal)
        false
    )
)

;; Get optimization recommendation
(define-read-only (get-optimization-recommendation (user principal) (utility-type (string-utf8 20)))
    (match (map-get? efficiency-metrics { user: user, utility-type: utility-type })
        metrics
        (if (< (get efficiency-score metrics) u70)
            u"High optimization potential - consider energy audit"
            (if (< (get efficiency-score metrics) u85)
                u"Moderate optimization potential - review usage patterns"
                u"Good efficiency - maintain current practices"
            )
        )
        u"Insufficient data for recommendation"
    )
)

;; title: usage-analyzer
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

