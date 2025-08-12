;; Quessence - Gaming Guild Honor System
;; A comprehensive honor tracking system for gaming guilds on Stacks blockchain

(define-constant guild-master tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-warrior-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-invalid-honor (err u103))
(define-constant err-invalid-parameter (err u104))
(define-constant err-already-joined (err u105))
(define-constant err-warrior-stats-not-found (err u106))
(define-constant err-combat-rewards-not-found (err u107))
(define-constant err-quest-not-found (err u108))
(define-constant err-creator-not-found (err u109))
(define-constant err-recipient-not-found (err u110))
(define-constant err-invalid-quest-id (err u111))
(define-constant err-invalid-combat (err u112))
(define-constant max-quest-id u1000000)
(define-constant max-honor-points u1000)

;; Enhanced Data Maps
(define-map warrior-stats 
    principal 
    {
        honor-points: uint,
        quests-initiated: uint,
        battles-fought: uint,
        last-combat: uint,
        raids-completed: uint,
        victorious-quests: uint,
        battle-participation-rate: uint,
        guild-respect: uint
    }
)

(define-map combat-rewards
    {combat-type: (string-ascii 24)}
    {
        base-honor: uint,
        multiplier: uint,
        minimum-threshold: uint
    }
)

(define-map quest-chronicles
    uint
    {
        creator: principal,
        status: (string-ascii 12),
        battle-count: uint,
        created-at: uint
    }
)

;; Initialize combat rewards with enhanced parameters
(map-set combat-rewards 
    {combat-type: "quest"} 
    {
        base-honor: u10,
        multiplier: u2,
        minimum-threshold: u5
    }
)
(map-set combat-rewards 
    {combat-type: "battle"} 
    {
        base-honor: u5,
        multiplier: u1,
        minimum-threshold: u10
    }
)
(map-set combat-rewards 
    {combat-type: "raid"} 
    {
        base-honor: u15,
        multiplier: u3,
        minimum-threshold: u3
    }
)

;; Input Validation Functions
(define-private (is-valid-quest-id (quest-id uint))
    (and 
        (> quest-id u0)
        (<= quest-id max-quest-id)
    )
)

(define-private (is-valid-honor-points (points uint))
    (<= points max-honor-points)
)

(define-private (is-valid-combat-type (combat-type (string-ascii 24)))
    (or 
        (is-eq combat-type "quest")
        (is-eq combat-type "battle")
        (is-eq combat-type "raid")
    )
)

;; Enhanced Public Functions

(define-public (join-guild)
    (begin
        (asserts! (is-none (get-warrior-stats tx-sender)) err-already-joined)
        (ok (map-set warrior-stats tx-sender {
            honor-points: u0,
            quests-initiated: u0,
            battles-fought: u0,
            last-combat: stacks-block-height,
            raids-completed: u0,
            victorious-quests: u0,
            battle-participation-rate: u0,
            guild-respect: u0
        }))
    )
)

(define-public (initiate-quest (quest-id uint))
    (begin
        (asserts! (is-valid-quest-id quest-id) err-invalid-quest-id)
        (let (
            (warrior-data (unwrap! (get-warrior-stats tx-sender) err-warrior-stats-not-found))
            (rewards-data (unwrap! (map-get? combat-rewards {combat-type: "quest"}) err-combat-rewards-not-found))
            (new-honor (calculate-weighted-honor 
                (get base-honor rewards-data) 
                (get multiplier rewards-data) 
                (get quests-initiated warrior-data)
            ))
        )
        (begin
            (asserts! (is-none (map-get? quest-chronicles quest-id)) err-invalid-parameter)
            (map-set quest-chronicles quest-id {
                creator: tx-sender,
                status: "active",
                battle-count: u0,
                created-at: stacks-block-height
            })
            (ok (map-set warrior-stats tx-sender (merge warrior-data {
                honor-points: (+ (get honor-points warrior-data) new-honor),
                quests-initiated: (+ (get quests-initiated warrior-data) u1),
                last-combat: stacks-block-height
            })))
        ))
    )
)

(define-public (engage-battle (quest-id uint))
    (begin
        (asserts! (is-valid-quest-id quest-id) err-invalid-quest-id)
        (let (
            (warrior-data (unwrap! (get-warrior-stats tx-sender) err-warrior-stats-not-found))
            (rewards-data (unwrap! (map-get? combat-rewards {combat-type: "battle"}) err-combat-rewards-not-found))
            (quest-data (unwrap! (map-get? quest-chronicles quest-id) err-quest-not-found))
            (new-honor (calculate-weighted-honor 
                (get base-honor rewards-data) 
                (get multiplier rewards-data) 
                (get battles-fought warrior-data)
            ))
            (new-battle-count (+ (get battle-count quest-data) u1))
        )
        (begin
            (asserts! (is-eq (get status quest-data) "active") err-invalid-parameter)
            (map-set quest-chronicles quest-id 
                (merge quest-data {battle-count: new-battle-count}))
            (ok (map-set warrior-stats tx-sender (merge warrior-data {
                honor-points: (+ (get honor-points warrior-data) new-honor),
                battles-fought: (+ (get battles-fought warrior-data) u1),
                battle-participation-rate: (calculate-participation-rate 
                    (+ (get battles-fought warrior-data) u1) 
                    (get quests-initiated warrior-data)
                ),
                last-combat: stacks-block-height
            })))
        ))
    )
)

(define-public (update-quest-status (quest-id uint) (new-status (string-ascii 12)))
    (begin
        (asserts! (is-valid-quest-id quest-id) err-invalid-quest-id)
        (let (
            (quest-data (unwrap! (map-get? quest-chronicles quest-id) err-quest-not-found))
            (creator-data (unwrap! (get-warrior-stats (get creator quest-data)) err-creator-not-found))
        )
        (begin
            (asserts! (is-eq tx-sender guild-master) err-admin-only)
            (asserts! (or (is-eq new-status "victorious") (is-eq new-status "defeated")) err-invalid-parameter)
            (if (is-eq new-status "victorious")
                (map-set warrior-stats (get creator quest-data) 
                    (merge creator-data {
                        victorious-quests: (+ (get victorious-quests creator-data) u1),
                        honor-points: (+ (get honor-points creator-data) u50)
                    })
                )
                true
            )
            (ok (map-set quest-chronicles quest-id 
                (merge quest-data {status: new-status})))
        ))
    )
)

(define-public (show-respect (warrior principal))
    (let (
        (recipient-data (unwrap! (get-warrior-stats warrior) err-recipient-not-found))
    )
    (begin
        (asserts! (not (is-eq tx-sender warrior)) err-access-denied)
        (ok (map-set warrior-stats warrior (merge recipient-data {
            guild-respect: (+ (get guild-respect recipient-data) u1),
            honor-points: (+ (get honor-points recipient-data) u5)
        })))
    ))
)

;; Enhanced Private Functions

(define-private (calculate-weighted-honor (base uint) (multiplier uint) (count uint))
    (let (
        (activity-bonus (if (> count u10) u2 u1))
    )
    (* base (* multiplier activity-bonus))
    )
)

(define-private (calculate-participation-rate (battles uint) (total-quests uint))
    (if (> total-quests u0)
        (* (/ battles total-quests) u100)
        u0
    )
)

(define-private (calculate-decay (initial-honor uint) (blocks-elapsed uint))
    (let (
        (decay-rate (/ blocks-elapsed u1000))
        (minimum-honor (/ initial-honor u10))
        (decayed-honor (if (> decay-rate u0)
            (/ initial-honor decay-rate)
            initial-honor))
    )
    (if (< decayed-honor minimum-honor)
        minimum-honor
        decayed-honor)
    )
)

;; Enhanced Read-only Functions

(define-read-only (get-warrior-stats (warrior principal))
    (map-get? warrior-stats warrior)
)

(define-read-only (get-quest-data (quest-id uint))
    (map-get? quest-chronicles quest-id)
)

(define-read-only (get-combat-rewards (combat-type (string-ascii 24)))
    (map-get? combat-rewards {combat-type: combat-type})
)

(define-read-only (get-current-honor (warrior principal))
    (let (
        (warrior-data (unwrap! (get-warrior-stats warrior) err-warrior-not-found))
        (blocks-inactive (- stacks-block-height (get last-combat warrior-data)))
        (base-honor (get honor-points warrior-data))
        (participation-bonus (if (> (get battle-participation-rate warrior-data) u75) u50 u0))
        (victory-bonus (* (get victorious-quests warrior-data) u25))
    )
    (ok (+ 
        (+ (calculate-decay base-honor blocks-inactive) participation-bonus)
        victory-bonus
    )))
)

;; Administrative Functions

(define-public (adjust-reward-parameters 
    (combat-type (string-ascii 24)) 
    (base-honor uint) 
    (multiplier uint) 
    (minimum-threshold uint)
)
    (begin
        (asserts! (is-eq tx-sender guild-master) err-admin-only)
        (asserts! (is-valid-combat-type combat-type) err-invalid-combat)
        (asserts! (is-valid-honor-points base-honor) err-invalid-parameter)
        (asserts! (is-valid-honor-points multiplier) err-invalid-parameter)
        (asserts! (is-valid-honor-points minimum-threshold) err-invalid-parameter)
        (ok (map-set combat-rewards 
            {combat-type: combat-type} 
            {
                base-honor: base-honor,
                multiplier: multiplier,
                minimum-threshold: minimum-threshold
            }
        ))
    )
)