;; Quantum Speedway Racing - Hyperspeed Racing Championship
;; A decentralized racing competition on Stacks blockchain

;; Contract constants
(define-constant RACE-DIRECTOR tx-sender)
(define-constant TRACK-LICENSE-FEE u1000000) ;; 1 STX in micro-STX
(define-constant MIN-RACERS u2)
(define-constant MAX-RACERS u100)
(define-constant SPEEDWAY-LEVY-RATE u5) ;; 5% speedway levy

;; Error constants
(define-constant ERR-NOT-RACE-DIRECTOR (err u100))
(define-constant ERR-ALREADY-RACING (err u101))
(define-constant ERR-TRACK-CAPACITY-REACHED (err u102))
(define-constant ERR-INSUFFICIENT-FUEL-CREDITS (err u103))
(define-constant ERR-NOT-ENOUGH-RACERS (err u104))
(define-constant ERR-RACE-NOT-STARTED (err u105))
(define-constant ERR-FUEL-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var grand-prix-number uint u0)
(define-data-var race-in-progress bool false)
(define-data-var prize-reservoir uint u0)
(define-data-var racer-roster uint u0)
(define-data-var champion-racer principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map track-lineup uint (list 100 principal))
(define-map racer-credentials {grand-prix: uint, pilot: principal} bool)
(define-map racing-history uint {champion-racer: principal, winnings: uint, field-size: uint, finish-time: uint})

;; Read-only functions
(define-read-only (get-race-status)
  {
    grand-prix-number: (var-get grand-prix-number),
    race-in-progress: (var-get race-in-progress),
    prize-reservoir: (var-get prize-reservoir),
    racer-roster: (var-get racer-roster),
    license-fee: TRACK-LICENSE-FEE,
    max-racers: MAX-RACERS
  }
)

(define-read-only (get-current-lineup)
  (default-to (list) (map-get? track-lineup (var-get grand-prix-number)))
)

(define-read-only (is-racer-qualified (pilot principal))
  (default-to false (map-get? racer-credentials {grand-prix: (var-get grand-prix-number), pilot: pilot}))
)

(define-read-only (get-race-history (grand-prix uint))
  (map-get? racing-history grand-prix)
)

(define-read-only (get-license-cost)
  TRACK-LICENSE-FEE
)

;; Private functions
(define-private (add-racer-to-grid (pilot principal))
  (let ((current-lineup (default-to (list) (map-get? track-lineup (var-get grand-prix-number)))))
    (begin
      (map-set track-lineup (var-get grand-prix-number) (unwrap! (as-max-len? (append current-lineup pilot) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (calculate-race-winner)
  (let (
    (lineup (default-to (list) (map-get? track-lineup (var-get grand-prix-number))))
    (total-racers (var-get racer-roster))
    (race-start-time (default-to u0 (get-block-info? time (- block-height u1))))
    (boost-activation block-height)
    (quantum-velocity (+ race-start-time boost-activation (var-get prize-reservoir)))
    (podium-position (mod quantum-velocity total-racers))
  )
    (unwrap-panic (element-at lineup podium-position))
  )
)

;; Public functions
(define-public (initialize-grand-prix)
  (begin
    (asserts! (is-eq tx-sender RACE-DIRECTOR) ERR-NOT-RACE-DIRECTOR)
    (asserts! (not (var-get race-in-progress)) ERR-RACE-NOT-STARTED)
    (var-set grand-prix-number (+ (var-get grand-prix-number) u1))
    (var-set race-in-progress true)
    (var-set prize-reservoir u0)
    (var-set racer-roster u0)
    (map-set track-lineup (var-get grand-prix-number) (list))
    (ok true)
  )
)

(define-public (join-racing-grid)
  (let (
    (current-grand-prix (var-get grand-prix-number))
    (current-racers (var-get racer-roster))
  )
    (asserts! (var-get race-in-progress) ERR-RACE-NOT-STARTED)
    (asserts! (< current-racers MAX-RACERS) ERR-TRACK-CAPACITY-REACHED)
    (asserts! (not (is-racer-qualified tx-sender)) ERR-ALREADY-RACING)
    
    ;; Transfer license fee from racer
    (try! (stx-transfer? TRACK-LICENSE-FEE tx-sender (as-contract tx-sender)))
    
    ;; Add racer to grid
    (try! (add-racer-to-grid tx-sender))
    (map-set racer-credentials {grand-prix: current-grand-prix, pilot: tx-sender} true)
    (var-set racer-roster (+ current-racers u1))
    (var-set prize-reservoir (+ (var-get prize-reservoir) TRACK-LICENSE-FEE))
    
    ;; Check if race should finish
    (if (is-eq (+ current-racers u1) MAX-RACERS)
      (begin
        (try! (declare-race-champion))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (declare-race-champion)
  (let (
    (current-racers (var-get racer-roster))
    (total-purse (var-get prize-reservoir))
    (speedway-levy (/ (* total-purse SPEEDWAY-LEVY-RATE) u100))
    (winner-purse (- total-purse speedway-levy))
    (victorious-racer (calculate-race-winner))
  )
    (asserts! (var-get race-in-progress) ERR-RACE-NOT-STARTED)
    (asserts! (>= current-racers MIN-RACERS) ERR-NOT-ENOUGH-RACERS)
    
    ;; Proclaim the champion
    (var-set champion-racer victorious-racer)
    
    ;; Transfer purse to champion
    (try! (as-contract (stx-transfer? winner-purse tx-sender victorious-racer)))
    
    ;; Transfer speedway levy to race director
    (try! (as-contract (stx-transfer? speedway-levy tx-sender RACE-DIRECTOR)))
    
    ;; Record in racing history
    (map-set racing-history (var-get grand-prix-number) {
      champion-racer: victorious-racer,
      winnings: winner-purse,
      field-size: current-racers,
      finish-time: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset race state
    (var-set race-in-progress false)
    (var-set prize-reservoir u0)
    (var-set racer-roster u0)
    
    (ok victorious-racer)
  )
)

(define-public (director-end-race)
  (begin
    (asserts! (is-eq tx-sender RACE-DIRECTOR) ERR-NOT-RACE-DIRECTOR)
    (declare-race-champion)
  )
)

;; Emergency functions
(define-public (halt-race)
  (begin
    (asserts! (is-eq tx-sender RACE-DIRECTOR) ERR-NOT-RACE-DIRECTOR)
    (var-set race-in-progress false)
    (ok true)
  )
)

(define-public (emergency-purse-recovery)
  (let ((track-treasury (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender RACE-DIRECTOR) ERR-NOT-RACE-DIRECTOR)
    (asserts! (not (var-get race-in-progress)) ERR-RACE-NOT-STARTED)
    (try! (as-contract (stx-transfer? track-treasury tx-sender RACE-DIRECTOR)))
    (ok track-treasury)
  )
)

;; Initialize contract
(var-set race-in-progress false)