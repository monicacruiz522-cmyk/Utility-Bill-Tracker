;; Bill Logger Contract
;; Record monthly electricity, water, gas, and internet bills

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-utility-type (err u105))
(define-constant err-invalid-date (err u106))

;; Data Variables
(define-data-var next-bill-id uint u1)
(define-data-var total-bills uint u0)

;; Data Maps
(define-map bills
    uint
    {
        user: principal,
        utility-type: (string-utf8 20),
        provider: (string-utf8 100),
        billing-period-start: uint,
        billing-period-end: uint,
        consumption-amount: uint,
        consumption-unit: (string-utf8 20),
        total-cost: uint,
        base-charge: uint,
        usage-charge: uint,
        taxes-fees: uint,
        due-date: uint,
        payment-date: uint,
        is-paid: bool,
        created-at: uint,
        updated-at: uint,
        notes: (string-utf8 200)
    }
)

(define-map user-bill-counts principal uint)
(define-map user-total-costs principal uint)
(define-map utility-type-counts (string-utf8 20) uint)
(define-map provider-stats
    (string-utf8 100)
    {
        total-bills: uint,
        total-cost: uint,
        average-cost: uint
    }
)

(define-map monthly-summaries
    { user: principal, year: uint, month: uint }
    {
        total-bills: uint,
        total-cost: uint,
        electricity-cost: uint,
        water-cost: uint,
        gas-cost: uint,
        internet-cost: uint
    }
)

;; Private Functions
(define-private (is-valid-utility-type (utility-type (string-utf8 20)))
    (or
        (is-eq utility-type u"electricity")
        (is-eq utility-type u"water")
        (is-eq utility-type u"gas")
        (is-eq utility-type u"internet")
    )
)

(define-private (is-valid-consumption-unit (unit (string-utf8 20)))
    (or
        (is-eq unit u"kwh")
        (is-eq unit u"gallons")
        (is-eq unit u"therms")
        (is-eq unit u"gb")
        (is-eq unit u"liters")
        (is-eq unit u"cubic-meters")
    )
)

(define-private (get-month-from-timestamp (timestamp uint))
    ;; Simple month extraction - in practice you'd use a more sophisticated method
    (mod (/ timestamp u2592000) u12) ;; ~30 days per month
)

(define-private (get-year-from-timestamp (timestamp uint))
    ;; Simple year extraction - in practice you'd use a more sophisticated method
    (+ u2023 (/ timestamp u31536000)) ;; ~365 days per year
)

(define-private (update-user-statistics (user principal) (cost uint) (increment bool))
    (let
        (
            (current-count (default-to u0 (map-get? user-bill-counts user)))
            (current-total (default-to u0 (map-get? user-total-costs user)))
            (new-count (if increment
                (+ current-count u1)
                (if (> current-count u0) (- current-count u1) u0)
            ))
            (new-total (if increment
                (+ current-total cost)
                (if (>= current-total cost) (- current-total cost) u0)
            ))
        )
        (map-set user-bill-counts user new-count)
        (map-set user-total-costs user new-total)
        (ok true)
    )
)

(define-private (update-provider-statistics (provider (string-utf8 100)) (cost uint) (increment bool))
    (let
        (
            (current-stats (default-to
                { total-bills: u0, total-cost: u0, average-cost: u0 }
                (map-get? provider-stats provider)
            ))
            (new-bills (if increment
                (+ (get total-bills current-stats) u1)
                (if (> (get total-bills current-stats) u0)
                    (- (get total-bills current-stats) u1)
                    u0
                )
            ))
            (new-cost (if increment
                (+ (get total-cost current-stats) cost)
                (if (>= (get total-cost current-stats) cost)
                    (- (get total-cost current-stats) cost)
                    u0
                )
            ))
            (new-average (if (> new-bills u0)
                (/ new-cost new-bills)
                u0
            ))
        )
        (map-set provider-stats provider
            {
                total-bills: new-bills,
                total-cost: new-cost,
                average-cost: new-average
            }
        )
        (ok true)
    )
)

(define-private (update-monthly-summary (user principal) (utility-type (string-utf8 20)) (cost uint) (timestamp uint))
    (let
        (
            (year (get-year-from-timestamp timestamp))
            (month (get-month-from-timestamp timestamp))
            (current-summary (default-to
                {
                    total-bills: u0,
                    total-cost: u0,
                    electricity-cost: u0,
                    water-cost: u0,
                    gas-cost: u0,
                    internet-cost: u0
                }
                (map-get? monthly-summaries { user: user, year: year, month: month })
            ))
        )
        (map-set monthly-summaries { user: user, year: year, month: month }
            {
                total-bills: (+ (get total-bills current-summary) u1),
                total-cost: (+ (get total-cost current-summary) cost),
                electricity-cost: (+ (get electricity-cost current-summary)
                    (if (is-eq utility-type u"electricity") cost u0)
                ),
                water-cost: (+ (get water-cost current-summary)
                    (if (is-eq utility-type u"water") cost u0)
                ),
                gas-cost: (+ (get gas-cost current-summary)
                    (if (is-eq utility-type u"gas") cost u0)
                ),
                internet-cost: (+ (get internet-cost current-summary)
                    (if (is-eq utility-type u"internet") cost u0)
                )
            }
        )
        (ok true)
    )
)

;; Public Functions

;; Log a new utility bill
(define-public (log-bill
    (utility-type (string-utf8 20))
    (provider (string-utf8 100))
    (billing-period-start uint)
    (billing-period-end uint)
    (consumption-amount uint)
    (consumption-unit (string-utf8 20))
    (total-cost uint)
    (base-charge uint)
    (usage-charge uint)
    (taxes-fees uint)
    (due-date uint)
    (notes (string-utf8 200))
)
    (let
        (
            (bill-id (var-get next-bill-id))
            (current-time stacks-block-height)
        )
        (asserts! (is-valid-utility-type utility-type) err-invalid-utility-type)
        (asserts! (is-valid-consumption-unit consumption-unit) err-invalid-input)
        (asserts! (> billing-period-end billing-period-start) err-invalid-date)
        (asserts! (> total-cost u0) err-invalid-input)
        (asserts! (> consumption-amount u0) err-invalid-input)
        
        ;; Validate cost breakdown
        (asserts! (is-eq total-cost (+ base-charge usage-charge taxes-fees)) err-invalid-input)
        
        (map-set bills bill-id
            {
                user: tx-sender,
                utility-type: utility-type,
                provider: provider,
                billing-period-start: billing-period-start,
                billing-period-end: billing-period-end,
                consumption-amount: consumption-amount,
                consumption-unit: consumption-unit,
                total-cost: total-cost,
                base-charge: base-charge,
                usage-charge: usage-charge,
                taxes-fees: taxes-fees,
                due-date: due-date,
                payment-date: u0,
                is-paid: false,
                created-at: current-time,
                updated-at: current-time,
                notes: notes
            }
        )
        
        ;; Update counters and statistics
        (var-set next-bill-id (+ bill-id u1))
        (var-set total-bills (+ (var-get total-bills) u1))
        
        ;; Update utility type count
        (map-set utility-type-counts utility-type
            (+ (default-to u0 (map-get? utility-type-counts utility-type)) u1)
        )
        
        ;; Update user statistics
        (unwrap! (update-user-statistics tx-sender total-cost true) err-invalid-input)
        
        ;; Update provider statistics
        (unwrap! (update-provider-statistics provider total-cost true) err-invalid-input)
        
        ;; Update monthly summary
        (unwrap! (update-monthly-summary tx-sender utility-type total-cost current-time) err-invalid-input)
        
        (ok bill-id)
    )
)

;; Update bill information
(define-public (update-bill
    (bill-id uint)
    (provider (string-utf8 100))
    (total-cost uint)
    (base-charge uint)
    (usage-charge uint)
    (taxes-fees uint)
    (due-date uint)
    (notes (string-utf8 200))
)
    (let
        (
            (bill (unwrap! (map-get? bills bill-id) err-not-found))
        )
        (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
        (asserts! (> total-cost u0) err-invalid-input)
        (asserts! (is-eq total-cost (+ base-charge usage-charge taxes-fees)) err-invalid-input)
        
        (map-set bills bill-id
            (merge bill
                {
                    provider: provider,
                    total-cost: total-cost,
                    base-charge: base-charge,
                    usage-charge: usage-charge,
                    taxes-fees: taxes-fees,
                    due-date: due-date,
                    updated-at: stacks-block-height,
                    notes: notes
                }
            )
        )
        
        (ok true)
    )
)

;; Mark bill as paid
(define-public (mark-bill-paid (bill-id uint) (payment-date uint))
    (let
        (
            (bill (unwrap! (map-get? bills bill-id) err-not-found))
        )
        (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
        (asserts! (not (get is-paid bill)) err-already-exists)
        
        (map-set bills bill-id
            (merge bill
                {
                    payment-date: payment-date,
                    is-paid: true,
                    updated-at: stacks-block-height
                }
            )
        )
        
        (ok true)
    )
)

;; Delete bill (only if unpaid and within 24 blocks of creation)
(define-public (delete-bill (bill-id uint))
    (let
        (
            (bill (unwrap! (map-get? bills bill-id) err-not-found))
        )
        (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
        (asserts! (not (get is-paid bill)) err-invalid-input)
        (asserts! (< (- stacks-block-height (get created-at bill)) u144) err-invalid-input) ;; ~1 day
        
        ;; Update statistics (decrement)
        (unwrap! (update-user-statistics tx-sender (get total-cost bill) false) err-invalid-input)
        (unwrap! (update-provider-statistics (get provider bill) (get total-cost bill) false) err-invalid-input)
        
        (map-delete bills bill-id)
        (var-set total-bills (- (var-get total-bills) u1))
        
        (ok true)
    )
)

;; Read-only functions

;; Get bill by ID
(define-read-only (get-bill (bill-id uint))
    (map-get? bills bill-id)
)

;; Get user's bill count
(define-read-only (get-user-bill-count (user principal))
    (default-to u0 (map-get? user-bill-counts user))
)

;; Get user's total costs
(define-read-only (get-user-total-costs (user principal))
    (default-to u0 (map-get? user-total-costs user))
)

;; Get provider statistics
(define-read-only (get-provider-stats (provider (string-utf8 100)))
    (map-get? provider-stats provider)
)

;; Get monthly summary
(define-read-only (get-monthly-summary (user principal) (year uint) (month uint))
    (map-get? monthly-summaries { user: user, year: year, month: month })
)

;; Get utility type count
(define-read-only (get-utility-type-count (utility-type (string-utf8 20)))
    (default-to u0 (map-get? utility-type-counts utility-type))
)

;; Get total bills
(define-read-only (get-total-bills)
    (var-get total-bills)
)

;; Check if user owns bill
(define-read-only (is-bill-owner (bill-id uint) (user principal))
    (match (map-get? bills bill-id)
        bill (is-eq (get user bill) user)
        false
    )
)

;; Get bill cost per unit
(define-read-only (get-cost-per-unit (bill-id uint))
    (match (map-get? bills bill-id)
        bill
        (let
            (
                (consumption (get consumption-amount bill))
                (cost (get usage-charge bill))
            )
            (if (> consumption u0)
                (/ (* cost u100) consumption) ;; Cost per unit * 100 for precision
                u0
            )
        )
        u0
    )
)

;; Check if bill is overdue
(define-read-only (is-bill-overdue (bill-id uint))
    (match (map-get? bills bill-id)
        bill
        (and
            (not (get is-paid bill))
            (< (get due-date bill) stacks-block-height)
        )
        false
    )
)

;; title: bill-logger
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

