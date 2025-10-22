;; Water Quality Monitoring Smart Contract
;; Monitors water quality parameters with contamination detection and automated safety alerts

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-threshold-violation (err u105))
(define-constant err-invalid-measurement (err u106))

;; Data Variables
(define-data-var station-id-nonce uint u0)
(define-data-var measurement-id-nonce uint u0)
(define-data-var alert-id-nonce uint u0)

;; Station status constants
(define-constant status-operational "operational")
(define-constant status-maintenance "maintenance")
(define-constant status-offline "offline")

;; Alert severity constants
(define-constant severity-low "low")
(define-constant severity-medium "medium")
(define-constant severity-high "high")
(define-constant severity-critical "critical")

;; Data Maps

;; Monitoring stations registry
(define-map stations
  { station-id: uint }
  {
    station-code: (string-ascii 64),
    station-name: (string-utf8 200),
    location: (string-utf8 256),
    operator: principal,
    installation-date: uint,
    last-maintenance: uint,
    status: (string-ascii 20),
    measurement-count: uint
  }
)

;; Station code to ID mapping
(define-map station-code-to-id
  { station-code: (string-ascii 64) }
  { station-id: uint }
)

;; Water quality measurements
(define-map measurements
  { measurement-id: uint }
  {
    station-id: uint,
    measurement-date: uint,
    ph-level: uint,
    turbidity: uint,
    chlorine-level: uint,
    bacteria-count: uint,
    recorded-by: principal,
    notes: (string-utf8 256)
  }
)

;; Safety thresholds for parameters
(define-map safety-thresholds
  { parameter-name: (string-ascii 32) }
  {
    min-value: uint,
    max-value: uint,
    last-updated: uint
  }
)

;; Contamination alerts
(define-map alerts
  { alert-id: uint }
  {
    station-id: uint,
    measurement-id: uint,
    alert-date: uint,
    severity: (string-ascii 20),
    parameter: (string-ascii 32),
    measured-value: uint,
    threshold-value: uint,
    resolved: bool,
    resolution-date: uint
  }
)

;; Station measurement history index
(define-map station-measurements
  { station-id: uint, measurement-id: uint }
  { recorded: bool }
)

;; Active alerts by station
(define-map active-alerts
  { station-id: uint, alert-id: uint }
  { active: bool }
)

;; Read-only functions

;; Get station details by ID
(define-read-only (get-station (station-id uint))
  (map-get? stations { station-id: station-id })
)

;; Get station by code
(define-read-only (get-station-by-code (station-code (string-ascii 64)))
  (match (map-get? station-code-to-id { station-code: station-code })
    entry (map-get? stations { station-id: (get station-id entry) })
    none
  )
)

;; Get measurement details
(define-read-only (get-measurement (measurement-id uint))
  (map-get? measurements { measurement-id: measurement-id })
)

;; Get safety threshold
(define-read-only (get-threshold (parameter-name (string-ascii 32)))
  (map-get? safety-thresholds { parameter-name: parameter-name })
)

;; Get alert details
(define-read-only (get-alert (alert-id uint))
  (map-get? alerts { alert-id: alert-id })
)

;; Check if station is operational
(define-read-only (is-station-operational (station-id uint))
  (match (map-get? stations { station-id: station-id })
    station (is-eq (get status station) status-operational)
    false
  )
)

;; Check if measurement exists for station
(define-read-only (has-measurement (station-id uint) (measurement-id uint))
  (default-to false
    (get recorded (map-get? station-measurements { station-id: station-id, measurement-id: measurement-id }))
  )
)

;; Get current station nonce
(define-read-only (get-station-nonce)
  (var-get station-id-nonce)
)

;; Get current measurement nonce
(define-read-only (get-measurement-nonce)
  (var-get measurement-id-nonce)
)

;; Get current alert nonce
(define-read-only (get-alert-nonce)
  (var-get alert-id-nonce)
)

;; Public functions

;; Set safety threshold (admin only)
(define-public (set-threshold
    (parameter-name (string-ascii 32))
    (min-value uint)
    (max-value uint)
  )
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< min-value max-value) err-invalid-measurement)
    (ok (map-set safety-thresholds
      { parameter-name: parameter-name }
      {
        min-value: min-value,
        max-value: max-value,
        last-updated: stacks-block-height
      }
    ))
  )
)

;; Register a new monitoring station
(define-public (register-station
    (station-code (string-ascii 64))
    (station-name (string-utf8 200))
    (location (string-utf8 256))
    (operator principal)
  )
  (let
    (
      (new-id (+ (var-get station-id-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? station-code-to-id { station-code: station-code })) err-already-exists)
    
    ;; Create station record
    (map-set stations
      { station-id: new-id }
      {
        station-code: station-code,
        station-name: station-name,
        location: location,
        operator: operator,
        installation-date: stacks-block-height,
        last-maintenance: stacks-block-height,
        status: status-operational,
        measurement-count: u0
      }
    )
    
    ;; Map station code to ID
    (map-set station-code-to-id
      { station-code: station-code }
      { station-id: new-id }
    )
    
    ;; Increment nonce
    (var-set station-id-nonce new-id)
    
    (ok new-id)
  )
)

;; Record water quality measurement
(define-public (record-measurement
    (station-id uint)
    (ph-level uint)
    (turbidity uint)
    (chlorine-level uint)
    (bacteria-count uint)
  )
  (let
    (
      (station (unwrap! (map-get? stations { station-id: station-id }) err-not-found))
      (new-measurement-id (+ (var-get measurement-id-nonce) u1))
      (current-count (get measurement-count station))
    )
    ;; Verify station is operational
    (asserts! (is-eq (get status station) status-operational) err-invalid-status)
    
    ;; Verify caller is operator or contract owner
    (asserts! (or (is-eq tx-sender (get operator station)) (is-eq tx-sender contract-owner)) err-unauthorized)
    
    ;; Record measurement
    (map-set measurements
      { measurement-id: new-measurement-id }
      {
        station-id: station-id,
        measurement-date: stacks-block-height,
        ph-level: ph-level,
        turbidity: turbidity,
        chlorine-level: chlorine-level,
        bacteria-count: bacteria-count,
        recorded-by: tx-sender,
        notes: u""
      }
    )
    
    ;; Link measurement to station
    (map-set station-measurements
      { station-id: station-id, measurement-id: new-measurement-id }
      { recorded: true }
    )
    
    ;; Update station measurement count
    (map-set stations
      { station-id: station-id }
      (merge station { measurement-count: (+ current-count u1) })
    )
    
    ;; Increment measurement nonce
    (var-set measurement-id-nonce new-measurement-id)
    
    ;; Check thresholds and create alerts if needed
    (unwrap-panic (check-ph-threshold station-id new-measurement-id ph-level))
    (unwrap-panic (check-chlorine-threshold station-id new-measurement-id chlorine-level))
    (unwrap-panic (check-bacteria-threshold station-id new-measurement-id bacteria-count))
    
    (ok new-measurement-id)
  )
)

;; Check pH threshold
(define-private (check-ph-threshold (station-id uint) (measurement-id uint) (value uint))
  (match (map-get? safety-thresholds { parameter-name: "pH" })
    threshold
      (if (or (< value (get min-value threshold)) (> value (get max-value threshold)))
        (begin
          (unwrap-panic (create-alert station-id measurement-id "pH" value 
            (if (< value (get min-value threshold)) (get min-value threshold) (get max-value threshold))
            (if (or (< value u60) (> value u90)) severity-critical severity-high)
          ))
          (ok true)
        )
        (ok true)
      )
    (ok true)
  )
)

;; Check chlorine threshold
(define-private (check-chlorine-threshold (station-id uint) (measurement-id uint) (value uint))
  (match (map-get? safety-thresholds { parameter-name: "chlorine" })
    threshold
      (if (or (< value (get min-value threshold)) (> value (get max-value threshold)))
        (begin
          (unwrap-panic (create-alert station-id measurement-id "chlorine" value
            (if (< value (get min-value threshold)) (get min-value threshold) (get max-value threshold))
            (if (< value u5) severity-critical severity-medium)
          ))
          (ok true)
        )
        (ok true)
      )
    (ok true)
  )
)

;; Check bacteria threshold
(define-private (check-bacteria-threshold (station-id uint) (measurement-id uint) (value uint))
  (match (map-get? safety-thresholds { parameter-name: "bacteria" })
    threshold
      (if (> value (get max-value threshold))
        (begin
          (unwrap-panic (create-alert station-id measurement-id "bacteria" value (get max-value threshold)
            (if (> value u100) severity-critical severity-high)
          ))
          (ok true)
        )
        (ok true)
      )
    (ok true)
  )
)

;; Create contamination alert
(define-private (create-alert
    (station-id uint)
    (measurement-id uint)
    (parameter (string-ascii 32))
    (measured-value uint)
    (threshold-value uint)
    (severity (string-ascii 20))
  )
  (let
    (
      (new-alert-id (+ (var-get alert-id-nonce) u1))
    )
    ;; Record alert
    (map-set alerts
      { alert-id: new-alert-id }
      {
        station-id: station-id,
        measurement-id: measurement-id,
        alert-date: stacks-block-height,
        severity: severity,
        parameter: parameter,
        measured-value: measured-value,
        threshold-value: threshold-value,
        resolved: false,
        resolution-date: u0
      }
    )
    
    ;; Mark as active alert
    (map-set active-alerts
      { station-id: station-id, alert-id: new-alert-id }
      { active: true }
    )
    
    ;; Increment alert nonce
    (var-set alert-id-nonce new-alert-id)
    
    (ok new-alert-id)
  )
)

;; Resolve alert (admin only)
(define-public (resolve-alert (alert-id uint))
  (let
    (
      (alert (unwrap! (map-get? alerts { alert-id: alert-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get resolved alert)) err-invalid-status)
    
    ;; Update alert as resolved
    (map-set alerts
      { alert-id: alert-id }
      (merge alert {
        resolved: true,
        resolution-date: stacks-block-height
      })
    )
    
    ;; Remove from active alerts
    (map-delete active-alerts { station-id: (get station-id alert), alert-id: alert-id })
    
    (ok true)
  )
)

;; Update station status (admin only)
(define-public (update-station-status (station-id uint) (new-status (string-ascii 20)))
  (let
    (
      (station (unwrap! (map-get? stations { station-id: station-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (ok (map-set stations
      { station-id: station-id }
      (merge station { status: new-status })
    ))
  )
)

;; Record maintenance (admin only)
(define-public (record-maintenance (station-id uint))
  (let
    (
      (station (unwrap! (map-get? stations { station-id: station-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (ok (map-set stations
      { station-id: station-id }
      (merge station { 
        last-maintenance: stacks-block-height,
        status: status-operational
      })
    ))
  )
)

;; title: quality-monitor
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

