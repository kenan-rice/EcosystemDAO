;; title: EcosystemDAO
;; version: 1.0.0
;; summary: Preservation governance platform for protected zone designation
;; description: A decentralized governance system for ecosystem conservation decisions
;;              through stakeholder participation and expert oracle validation.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-VOTED (err u101))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u102))
(define-constant ERR-PROPOSAL-EXPIRED (err u103))
(define-constant ERR-PROPOSAL-NOT-ACTIVE (err u104))
(define-constant ERR-INVALID-ORACLE (err u105))
(define-constant ERR-ALREADY-ORACLE (err u106))
(define-constant ERR-NOT-ORACLE (err u107))
(define-constant ERR-ORACLE-ALREADY-VALIDATED (err u108))
(define-constant ERR-INSUFFICIENT-VOTES (err u109))
(define-constant ERR-ZONE-ALREADY-EXISTS (err u110))
(define-constant ERR-ZONE-NOT-FOUND (err u111))

;; Proposal states
(define-constant PROPOSAL-STATE-ACTIVE u1)
(define-constant PROPOSAL-STATE-APPROVED u2)
(define-constant PROPOSAL-STATE-REJECTED u3)
(define-constant PROPOSAL-STATE-EXECUTED u4)

;; Voting thresholds (in basis points, 5000 = 50%)
(define-constant QUORUM-THRESHOLD u5000)
(define-constant APPROVAL-THRESHOLD u6000)

;; data vars
;;
(define-data-var proposal-count uint u0)
(define-data-var oracle-count uint u0)
(define-data-var protected-zone-count uint u0)

;; data maps
;;

;; Stakeholder registry - tracks voting power
(define-map stakeholders
    principal
    {
        voting-power: uint,
        joined-at: uint,
        active: bool
    }
)

;; Expert oracle registry
(define-map expert-oracles
    principal
    {
        specialty: (string-ascii 100),
        validated-count: uint,
        active: bool,
        added-at: uint
    }
)

;; Protected zones registry
(define-map protected-zones
    uint ;; zone-id
    {
        name: (string-utf8 100),
        location: (string-utf8 200),
        area-hectares: uint,
        biodiversity-score: uint,
        created-at: uint,
        proposal-id: uint,
        status: (string-ascii 20)
    }
)

;; Proposals for zone designation
(define-map proposals
    uint ;; proposal-id
    {
        proposer: principal,
        zone-name: (string-utf8 100),
        zone-location: (string-utf8 200),
        area-hectares: uint,
        description: (string-utf8 500),
        created-at: uint,
        voting-ends-at: uint,
        state: uint,
        votes-for: uint,
        votes-against: uint,
        total-voting-power: uint,
        oracle-validations: uint,
        required-validations: uint
    }
)

;; Track individual votes
(define-map votes
    { proposal-id: uint, voter: principal }
    {
        vote-for: bool,
        voting-power: uint,
        voted-at: uint
    }
)

;; Track oracle validations
(define-map oracle-validations
    { proposal-id: uint, oracle: principal }
    {
        approved: bool,
        biodiversity-score: uint,
        comments: (string-utf8 500),
        validated-at: uint
    }
)

;; public functions
;;

;; Register as a stakeholder
(define-public (register-stakeholder (voting-power uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? stakeholders caller)) ERR-NOT-AUTHORIZED)
        (ok (map-set stakeholders caller {
            voting-power: voting-power,
            joined-at: stacks-block-height,
            active: true
        }))
    )
)

;; Add expert oracle (only contract owner)
(define-public (add-expert-oracle (oracle principal) (specialty (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? expert-oracles oracle)) ERR-ALREADY-ORACLE)
        (map-set expert-oracles oracle {
            specialty: specialty,
            validated-count: u0,
            active: true,
            added-at: stacks-block-height
        })
        (var-set oracle-count (+ (var-get oracle-count) u1))
        (ok true)
    )
)

;; Remove expert oracle (only contract owner)
(define-public (remove-expert-oracle (oracle principal))
    (let
        (
            (oracle-data (unwrap! (map-get? expert-oracles oracle) ERR-NOT-ORACLE))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set expert-oracles oracle (merge oracle-data { active: false }))
        (ok true)
    )
)

;; Create a new zone designation proposal
(define-public (create-proposal
    (zone-name (string-utf8 100))
    (zone-location (string-utf8 200))
    (area-hectares uint)
    (description (string-utf8 500))
    (voting-duration uint)
    (required-validations uint))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (stakeholder (unwrap! (map-get? stakeholders tx-sender) ERR-NOT-AUTHORIZED))
        )
        (asserts! (get active stakeholder) ERR-NOT-AUTHORIZED)
        (map-set proposals proposal-id {
            proposer: tx-sender,
            zone-name: zone-name,
            zone-location: zone-location,
            area-hectares: area-hectares,
            description: description,
            created-at: stacks-block-height,
            voting-ends-at: (+ stacks-block-height voting-duration),
            state: PROPOSAL-STATE-ACTIVE,
            votes-for: u0,
            votes-against: u0,
            total-voting-power: u0,
            oracle-validations: u0,
            required-validations: required-validations
        })
        (var-set proposal-count proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (stakeholder (unwrap! (map-get? stakeholders tx-sender) ERR-NOT-AUTHORIZED))
            (voter-power (get voting-power stakeholder))
        )
        ;; Verify proposal is active
        (asserts! (is-eq (get state proposal) PROPOSAL-STATE-ACTIVE) ERR-PROPOSAL-NOT-ACTIVE)

        ;; Verify voting period hasn't ended
        (asserts! (< stacks-block-height (get voting-ends-at proposal)) ERR-PROPOSAL-EXPIRED)

        ;; Verify stakeholder is active
        (asserts! (get active stakeholder) ERR-NOT-AUTHORIZED)

        ;; Verify hasn't already voted
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
            ERR-ALREADY-VOTED)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            {
                vote-for: vote-for,
                voting-power: voter-power,
                voted-at: stacks-block-height
            }
        )

        ;; Update proposal vote counts
        (map-set proposals proposal-id (merge proposal {
            votes-for: (if vote-for
                (+ (get votes-for proposal) voter-power)
                (get votes-for proposal)),
            votes-against: (if vote-for
                (get votes-against proposal)
                (+ (get votes-against proposal) voter-power)),
            total-voting-power: (+ (get total-voting-power proposal) voter-power)
        }))

        (ok true)
    )
)

;; Oracle validation of proposal
(define-public (validate-proposal
    (proposal-id uint)
    (approved bool)
    (biodiversity-score uint)
    (comments (string-utf8 500)))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (oracle (unwrap! (map-get? expert-oracles tx-sender) ERR-INVALID-ORACLE))
        )
        ;; Verify oracle is active
        (asserts! (get active oracle) ERR-INVALID-ORACLE)

        ;; Verify proposal is active
        (asserts! (is-eq (get state proposal) PROPOSAL-STATE-ACTIVE) ERR-PROPOSAL-NOT-ACTIVE)

        ;; Verify hasn't already validated
        (asserts! (is-none (map-get? oracle-validations
            { proposal-id: proposal-id, oracle: tx-sender }))
            ERR-ORACLE-ALREADY-VALIDATED)

        ;; Record validation
        (map-set oracle-validations
            { proposal-id: proposal-id, oracle: tx-sender }
            {
                approved: approved,
                biodiversity-score: biodiversity-score,
                comments: comments,
                validated-at: stacks-block-height
            }
        )

        ;; Update proposal validation count
        (map-set proposals proposal-id (merge proposal {
            oracle-validations: (+ (get oracle-validations proposal) u1)
        }))

        ;; Update oracle validated count
        (map-set expert-oracles tx-sender (merge oracle {
            validated-count: (+ (get validated-count oracle) u1)
        }))

        (ok true)
    )
)

;; Execute proposal (finalize voting and create protected zone if approved)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (votes-for (get votes-for proposal))
            (votes-against (get votes-against proposal))
            (total-votes (get total-voting-power proposal))
            (oracle-validation-count (get oracle-validations proposal))
            (required-validations (get required-validations proposal))
        )
        ;; Verify proposal is active
        (asserts! (is-eq (get state proposal) PROPOSAL-STATE-ACTIVE) ERR-PROPOSAL-NOT-ACTIVE)

        ;; Verify voting period has ended
        (asserts! (>= stacks-block-height (get voting-ends-at proposal)) ERR-PROPOSAL-NOT-ACTIVE)

        ;; Verify sufficient oracle validations
        (asserts! (>= oracle-validation-count required-validations) ERR-INSUFFICIENT-VOTES)

        ;; Check if quorum reached and proposal approved
        (let
            (
                (quorum-reached (>= (* total-votes u10000)
                    (* QUORUM-THRESHOLD (calculate-total-voting-power))))
                (approval-ratio (if (> total-votes u0)
                    (/ (* votes-for u10000) total-votes)
                    u0))
                (approved (and quorum-reached (>= approval-ratio APPROVAL-THRESHOLD)))
            )

            (if approved
                ;; Create protected zone
                (begin
                    (let
                        (
                            (zone-id (+ (var-get protected-zone-count) u1))
                        )
                        (map-set protected-zones zone-id {
                            name: (get zone-name proposal),
                            location: (get zone-location proposal),
                            area-hectares: (get area-hectares proposal),
                            biodiversity-score: u0, ;; Could be calculated from oracle scores
                            created-at: stacks-block-height,
                            proposal-id: proposal-id,
                            status: "protected"
                        })
                        (var-set protected-zone-count zone-id)
                        (map-set proposals proposal-id (merge proposal {
                            state: PROPOSAL-STATE-APPROVED
                        }))
                        (ok zone-id)
                    )
                )
                ;; Reject proposal
                (begin
                    (map-set proposals proposal-id (merge proposal {
                        state: PROPOSAL-STATE-REJECTED
                    }))
                    (ok u0)
                )
            )
        )
    )
)

;; Update stakeholder voting power
(define-public (update-voting-power (new-power uint))
    (let
        (
            (stakeholder (unwrap! (map-get? stakeholders tx-sender) ERR-NOT-AUTHORIZED))
        )
        (asserts! (get active stakeholder) ERR-NOT-AUTHORIZED)
        (ok (map-set stakeholders tx-sender (merge stakeholder {
            voting-power: new-power
        })))
    )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get protected zone details
(define-read-only (get-protected-zone (zone-id uint))
    (map-get? protected-zones zone-id)
)

;; Get stakeholder info
(define-read-only (get-stakeholder (stakeholder principal))
    (map-get? stakeholders stakeholder)
)

;; Get oracle info
(define-read-only (get-oracle (oracle principal))
    (map-get? expert-oracles oracle)
)

;; Get vote info
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get oracle validation info
(define-read-only (get-oracle-validation (proposal-id uint) (oracle principal))
    (map-get? oracle-validations { proposal-id: proposal-id, oracle: oracle })
)

;; Get total proposal count
(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

;; Get total protected zone count
(define-read-only (get-protected-zone-count)
    (ok (var-get protected-zone-count))
)

;; Get total oracle count
(define-read-only (get-oracle-count)
    (ok (var-get oracle-count))
)

;; private functions
;;

;; Calculate total voting power in system
(define-private (calculate-total-voting-power)
    ;; Simplified: in production, this would iterate over all stakeholders
    ;; For now, returning a placeholder that can be enhanced
    u100000
)
