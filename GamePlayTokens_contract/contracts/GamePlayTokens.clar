
;; title: GamePlayTokens
;; version: 1.0.0
;; summary: A token reward distribution smart contract for in-game achievements and time-based rewards
;; description: This contract manages the distribution of gameplay tokens to players based on achievements and time-based activities

;; traits
;; SIP-010 fungible token standard implementation
;; Note: For production, you would import the official SIP-010 trait

;; token definitions
(define-fungible-token gameplay-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_INVALID_AMOUNT (err u103))
(define-constant ERR_ACHIEVEMENT_NOT_FOUND (err u104))
(define-constant ERR_ACHIEVEMENT_ALREADY_CLAIMED (err u105))
(define-constant ERR_COOLDOWN_ACTIVE (err u106))
(define-constant ERR_PLAYER_NOT_REGISTERED (err u107))

;; Token metadata
(define-constant TOKEN_NAME "GamePlay Token")
(define-constant TOKEN_SYMBOL "GPT")
(define-constant TOKEN_DECIMALS u6)
(define-constant TOKEN_URI u"https://gameplaytokens.com/metadata.json")

;; Reward constants
(define-constant DAILY_LOGIN_REWARD u1000000) ;; 1 GPT (with 6 decimals)
(define-constant BASE_ACHIEVEMENT_REWARD u5000000) ;; 5 GPT
(define-constant DAILY_COOLDOWN u144) ;; ~24 hours in blocks (10 min per block)

;; data vars
(define-data-var contract-admin principal CONTRACT_OWNER)
(define-data-var total-achievements uint u0)
(define-data-var rewards-pool uint u0)

;; data maps
;; Player registration and activity tracking
(define-map players principal {
    registered: bool,
    last-login: uint,
    total-rewards: uint,
    achievements-count: uint
})

;; Achievement definitions
(define-map achievements uint {
    name: (string-ascii 50),
    description: (string-ascii 200),
    reward-amount: uint,
    active: bool
})

;; Player achievement claims
(define-map player-achievements {player: principal, achievement-id: uint} {
    claimed: bool,
    claim-block: uint
})

;; Daily login tracking
(define-map daily-logins principal uint) ;; last claim block

;; public functions

;; SIP-010 standard functions
(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq from tx-sender) (is-eq from contract-caller)) ERR_NOT_TOKEN_OWNER)
        (ft-transfer? gameplay-token amount from to)
    )
)

(define-public (get-name)
    (ok TOKEN_NAME)
)

(define-public (get-symbol)
    (ok TOKEN_SYMBOL)
)

(define-public (get-decimals)
    (ok TOKEN_DECIMALS)
)

(define-public (get-balance (who principal))
    (ok (ft-get-balance gameplay-token who))
)

(define-public (get-total-supply)
    (ok (ft-get-supply gameplay-token))
)

(define-public (get-token-uri)
    (ok (some TOKEN_URI))
)

;; Player registration
(define-public (register-player)
    (let ((player tx-sender))
        (asserts! (is-none (map-get? players player)) (err u108)) ;; Already registered
        (map-set players player {
            registered: true,
            last-login: block-height,
            total-rewards: u0,
            achievements-count: u0
        })
        (ok true)
    )
)

;; Daily login reward claim
(define-public (claim-daily-reward)
    (let (
        (player tx-sender)
        (last-claim (default-to u0 (map-get? daily-logins player)))
        (player-data (unwrap! (map-get? players player) ERR_PLAYER_NOT_REGISTERED))
    )
        (asserts! (>= (- block-height last-claim) DAILY_COOLDOWN) ERR_COOLDOWN_ACTIVE)
        (try! (ft-mint? gameplay-token DAILY_LOGIN_REWARD player))
        (map-set daily-logins player block-height)
        (map-set players player (merge player-data {
            last-login: block-height,
            total-rewards: (+ (get total-rewards player-data) DAILY_LOGIN_REWARD)
        }))
        (ok DAILY_LOGIN_REWARD)
    )
)

;; Achievement management (admin only)
(define-public (create-achievement (id uint) (name (string-ascii 50)) (description (string-ascii 200)) (reward uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_OWNER_ONLY)
        (asserts! (> reward u0) ERR_INVALID_AMOUNT)
        (asserts! (is-none (map-get? achievements id)) (err u109)) ;; Achievement already exists
        (map-set achievements id {
            name: name,
            description: description,
            reward-amount: reward,
            active: true
        })
        (var-set total-achievements (+ (var-get total-achievements) u1))
        (ok true)
    )
)

;; Grant achievement to player (admin only)
(define-public (grant-achievement (player principal) (achievement-id uint))
    (let (
        (achievement (unwrap! (map-get? achievements achievement-id) ERR_ACHIEVEMENT_NOT_FOUND))
        (player-data (unwrap! (map-get? players player) ERR_PLAYER_NOT_REGISTERED))
        (claim-key {player: player, achievement-id: achievement-id})
    )
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_OWNER_ONLY)
        (asserts! (get active achievement) ERR_ACHIEVEMENT_NOT_FOUND)
        (asserts! (is-none (map-get? player-achievements claim-key)) ERR_ACHIEVEMENT_ALREADY_CLAIMED)
        
        (try! (ft-mint? gameplay-token (get reward-amount achievement) player))
        (map-set player-achievements claim-key {
            claimed: true,
            claim-block: block-height
        })
        (map-set players player (merge player-data {
            total-rewards: (+ (get total-rewards player-data) (get reward-amount achievement)),
            achievements-count: (+ (get achievements-count player-data) u1)
        }))
        (ok (get reward-amount achievement))
    )
)

;; Admin functions
(define-public (set-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_OWNER_ONLY)
        (var-set contract-admin new-admin)
        (ok true)
    )
)

(define-public (mint-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_OWNER_ONLY)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (ft-mint? gameplay-token amount recipient)
    )
)

(define-public (deactivate-achievement (achievement-id uint))
    (let ((achievement (unwrap! (map-get? achievements achievement-id) ERR_ACHIEVEMENT_NOT_FOUND)))
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_OWNER_ONLY)
        (map-set achievements achievement-id (merge achievement {active: false}))
        (ok true)
    )
)

;; read only functions

(define-read-only (get-player-info (player principal))
    (map-get? players player)
)

(define-read-only (get-achievement (id uint))
    (map-get? achievements id)
)

(define-read-only (has-claimed-achievement (player principal) (achievement-id uint))
    (is-some (map-get? player-achievements {player: player, achievement-id: achievement-id}))
)

(define-read-only (get-daily-cooldown-remaining (player principal))
    (let ((last-claim (default-to u0 (map-get? daily-logins player))))
        (if (>= (- block-height last-claim) DAILY_COOLDOWN)
            u0
            (- DAILY_COOLDOWN (- block-height last-claim))
        )
    )
)

(define-read-only (get-contract-admin)
    (var-get contract-admin)
)

(define-read-only (get-total-achievements)
    (var-get total-achievements)
)

;; private functions

;; Initialize with some default achievements
(define-private (initialize-achievements)
    (begin
        (unwrap-panic (create-achievement u1 "First Steps" "Complete your first game session" (* u2 BASE_ACHIEVEMENT_REWARD)))
        (unwrap-panic (create-achievement u2 "Speed Runner" "Complete a level in under 60 seconds" (* u3 BASE_ACHIEVEMENT_REWARD)))
        (unwrap-panic (create-achievement u3 "Collector" "Collect 100 items in a single game" (* u5 BASE_ACHIEVEMENT_REWARD)))
        (unwrap-panic (create-achievement u4 "Marathon Player" "Play for 5 consecutive hours" (* u10 BASE_ACHIEVEMENT_REWARD)))
        (unwrap-panic (create-achievement u5 "Social Butterfly" "Invite 10 friends to play" (* u15 BASE_ACHIEVEMENT_REWARD)))
    )
)

;; Initialize the contract
(initialize-achievements)
