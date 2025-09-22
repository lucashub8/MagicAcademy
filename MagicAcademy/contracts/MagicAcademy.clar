;; MagicAcademy - Enchanted Lottery Smart Contract
;; A decentralized magical competition system on Stacks blockchain

;; Contract constants
(define-constant ARCHMAGE tx-sender)
(define-constant SPELL-CASTING-FEE u1000000) ;; 1 STX in micro-STX
(define-constant MIN-WIZARDS u2)
(define-constant MAX-WIZARDS u100)
(define-constant ACADEMY-TITHE-PERCENT u5) ;; 5% academy tithe

;; Error constants
(define-constant ERR-NOT-ARCHMAGE (err u100))
(define-constant ERR-ALREADY-ENROLLED (err u101))
(define-constant ERR-ACADEMY-FULL (err u102))
(define-constant ERR-INSUFFICIENT-MANA (err u103))
(define-constant ERR-NOT-ENOUGH-WIZARDS (err u104))
(define-constant ERR-RITUAL-NOT-ACTIVE (err u105))
(define-constant ERR-MANA-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var enchantment-cycle uint u0)
(define-data-var ritual-in-session bool false)
(define-data-var total-mana-pool uint u0)
(define-data-var wizard-count uint u0)
(define-data-var supreme-wizard principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map academy-students uint (list 100 principal))
(define-map wizard-enrollment {enchantment: uint, mage: principal} bool)
(define-map mystical-archives uint {supreme-wizard: principal, mana-reward: uint, apprentices: uint, ritual-completion: uint})

;; Read-only functions
(define-read-only (get-academy-status)
  {
    enchantment-cycle: (var-get enchantment-cycle),
    ritual-active: (var-get ritual-in-session),
    mana-pool: (var-get total-mana-pool),
    wizard-count: (var-get wizard-count),
    casting-fee: SPELL-CASTING-FEE,
    max-wizards: MAX-WIZARDS
  }
)

(define-read-only (get-current-students)
  (default-to (list) (map-get? academy-students (var-get enchantment-cycle)))
)

(define-read-only (has-wizard-enrolled (mage principal))
  (default-to false (map-get? wizard-enrollment {enchantment: (var-get enchantment-cycle), mage: mage}))
)

(define-read-only (get-mystical-record (cycle uint))
  (map-get? mystical-archives cycle)
)

(define-read-only (get-spell-casting-fee)
  SPELL-CASTING-FEE
)

;; Private functions
(define-private (add-wizard-to-academy (mage principal))
  (let ((current-students (default-to (list) (map-get? academy-students (var-get enchantment-cycle)))))
    (begin
      (map-set academy-students (var-get enchantment-cycle) (unwrap! (as-max-len? (append current-students mage) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (divine-supreme-wizard)
  (let (
    (students (default-to (list) (map-get? academy-students (var-get enchantment-cycle))))
    (academy-size (var-get wizard-count))
    (ritual-moment (default-to u0 (get-block-info? time (- block-height u1))))
    (magical-resonance block-height)
    (destiny-seed (+ ritual-moment magical-resonance (var-get total-mana-pool)))
    (chosen-position (mod destiny-seed academy-size))
  )
    (unwrap-panic (element-at students chosen-position))
  )
)

;; Public functions
(define-public (initiate-new-enchantment)
  (begin
    (asserts! (is-eq tx-sender ARCHMAGE) ERR-NOT-ARCHMAGE)
    (asserts! (not (var-get ritual-in-session)) ERR-RITUAL-NOT-ACTIVE)
    (var-set enchantment-cycle (+ (var-get enchantment-cycle) u1))
    (var-set ritual-in-session true)
    (var-set total-mana-pool u0)
    (var-set wizard-count u0)
    (map-set academy-students (var-get enchantment-cycle) (list))
    (ok true)
  )
)

(define-public (enroll-in-academy)
  (let (
    (current-enchantment (var-get enchantment-cycle))
    (current-academy-size (var-get wizard-count))
  )
    (asserts! (var-get ritual-in-session) ERR-RITUAL-NOT-ACTIVE)
    (asserts! (< current-academy-size MAX-WIZARDS) ERR-ACADEMY-FULL)
    (asserts! (not (has-wizard-enrolled tx-sender)) ERR-ALREADY-ENROLLED)
    
    ;; Transfer spell casting fee from wizard
    (try! (stx-transfer? SPELL-CASTING-FEE tx-sender (as-contract tx-sender)))
    
    ;; Add wizard to academy
    (try! (add-wizard-to-academy tx-sender))
    (map-set wizard-enrollment {enchantment: current-enchantment, mage: tx-sender} true)
    (var-set wizard-count (+ current-academy-size u1))
    (var-set total-mana-pool (+ (var-get total-mana-pool) SPELL-CASTING-FEE))
    
    ;; Check if ritual should complete
    (if (is-eq (+ current-academy-size u1) MAX-WIZARDS)
      (begin
        (try! (complete-ritual))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (complete-ritual)
  (let (
    (current-academy-size (var-get wizard-count))
    (mana-reservoir (var-get total-mana-pool))
    (academy-tithe (/ (* mana-reservoir ACADEMY-TITHE-PERCENT) u100))
    (wizard-reward (- mana-reservoir academy-tithe))
    (divined-wizard (divine-supreme-wizard))
  )
    (asserts! (var-get ritual-in-session) ERR-RITUAL-NOT-ACTIVE)
    (asserts! (>= current-academy-size MIN-WIZARDS) ERR-NOT-ENOUGH-WIZARDS)
    
    ;; Proclaim supreme wizard
    (var-set supreme-wizard divined-wizard)
    
    ;; Transfer reward to supreme wizard
    (try! (as-contract (stx-transfer? wizard-reward tx-sender divined-wizard)))
    
    ;; Transfer academy tithe to archmage
    (try! (as-contract (stx-transfer? academy-tithe tx-sender ARCHMAGE)))
    
    ;; Record in mystical archives
    (map-set mystical-archives (var-get enchantment-cycle) {
      supreme-wizard: divined-wizard,
      mana-reward: wizard-reward,
      apprentices: current-academy-size,
      ritual-completion: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset ritual state
    (var-set ritual-in-session false)
    (var-set total-mana-pool u0)
    (var-set wizard-count u0)
    
    (ok divined-wizard)
  )
)

(define-public (force-complete-ritual)
  (begin
    (asserts! (is-eq tx-sender ARCHMAGE) ERR-NOT-ARCHMAGE)
    (complete-ritual)
  )
)

;; Emergency functions
(define-public (emergency-dispel)
  (begin
    (asserts! (is-eq tx-sender ARCHMAGE) ERR-NOT-ARCHMAGE)
    (var-set ritual-in-session false)
    (ok true)
  )
)

(define-public (emergency-mana-drain)
  (let ((academy-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender ARCHMAGE) ERR-NOT-ARCHMAGE)
    (asserts! (not (var-get ritual-in-session)) ERR-RITUAL-NOT-ACTIVE)
    (try! (as-contract (stx-transfer? academy-vault tx-sender ARCHMAGE)))
    (ok academy-vault)
  )
)

;; Initialize contract
(var-set ritual-in-session false)