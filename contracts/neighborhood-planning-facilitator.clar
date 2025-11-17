;; Neighborhood Planning Facilitator Contract
;; Manages community planning meeting coordination and resident engagement tools

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-voting-closed (err u106))
(define-constant err-insufficient-quorum (err u107))

;; Proposal status constants
(define-constant status-draft u1)
(define-constant status-active u2)
(define-constant status-approved u3)
(define-constant status-rejected u4)
(define-constant status-implemented u5)

;; Project status constants
(define-constant project-planning u1)
(define-constant project-approved u2)
(define-constant project-in-progress u3)
(define-constant project-completed u4)
(define-constant project-cancelled u5)

;; Data Variables
(define-data-var proposal-nonce uint u0)
(define-data-var meeting-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var comment-nonce uint u0)
(define-data-var quorum-percentage uint u20)

;; Data Maps

;; Planning proposals
(define-map planning-proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        location: (string-ascii 100),
        estimated-budget: uint,
        status: uint,
        votes-for: uint,
        votes-against: uint,
        created-at: uint,
        voting-ends: uint
    }
)

;; Proposal votes
(define-map proposal-votes
    { proposal-id: uint, voter: principal }
    { vote: bool, voted-at: uint, weight: uint }
)

;; Community meetings
(define-map community-meetings
    uint
    {
        organizer: principal,
        title: (string-ascii 100),
        description: (string-ascii 300),
        location: (string-ascii 100),
        scheduled-at: uint,
        attendee-count: uint,
        completed: bool
    }
)

;; Meeting attendance
(define-map meeting-attendance
    { meeting-id: uint, attendee: principal }
    { registered-at: uint, attended: bool }
)

;; Infrastructure projects
(define-map infrastructure-projects
    uint
    {
        proposal-id: uint,
        manager: principal,
        title: (string-ascii 100),
        description: (string-ascii 400),
        budget: uint,
        spent: uint,
        status: uint,
        start-date: uint,
        completion-date: uint,
        milestone-count: uint,
        milestones-completed: uint
    }
)

;; Project milestones
(define-map project-milestones
    { project-id: uint, milestone-index: uint }
    {
        description: (string-ascii 200),
        budget-allocated: uint,
        completed: bool,
        completion-date: uint
    }
)

;; Resident registration
(define-map registered-residents
    principal
    {
        registered-at: uint,
        participation-score: uint,
        verified: bool,
        neighborhood: (string-ascii 50)
    }
)

;; Comments and feedback
(define-map proposal-comments
    uint
    {
        proposal-id: uint,
        commenter: principal,
        comment: (string-ascii 300),
        created-at: uint
    }
)

;; Planning resources
(define-map planning-resources
    (string-ascii 50)
    {
        total-budget: uint,
        allocated: uint,
        available: uint
    }
)

;; Consensus issues
(define-map consensus-issues
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 400),
        facilitator: principal,
        created-at: uint,
        resolved: bool,
        resolution: (string-ascii 300)
    }
)

;; Read-only functions

(define-read-only (get-proposal (proposal-id uint))
    (map-get? planning-proposals proposal-id)
)

(define-read-only (get-proposal-vote (proposal-id uint) (voter principal))
    (map-get? proposal-votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-meeting (meeting-id uint))
    (map-get? community-meetings meeting-id)
)

(define-read-only (get-meeting-attendance (meeting-id uint) (attendee principal))
    (map-get? meeting-attendance { meeting-id: meeting-id, attendee: attendee })
)

(define-read-only (get-project (project-id uint))
    (map-get? infrastructure-projects project-id)
)

(define-read-only (get-milestone (project-id uint) (milestone-index uint))
    (map-get? project-milestones { project-id: project-id, milestone-index: milestone-index })
)

(define-read-only (get-resident (resident principal))
    (map-get? registered-residents resident)
)

(define-read-only (get-comment (comment-id uint))
    (map-get? proposal-comments comment-id)
)

(define-read-only (get-resource (resource-type (string-ascii 50)))
    (map-get? planning-resources resource-type)
)

(define-read-only (is-registered (resident principal))
    (is-some (map-get? registered-residents resident))
)

(define-read-only (get-proposal-nonce)
    (var-get proposal-nonce)
)

(define-read-only (get-project-nonce)
    (var-get project-nonce)
)

(define-read-only (get-quorum-percentage)
    (var-get quorum-percentage)
)

;; Public functions

;; Register as resident
(define-public (register-resident (neighborhood (string-ascii 50)))
    (let
        (
            (existing (map-get? registered-residents tx-sender))
        )
        (asserts! (is-none existing) err-already-exists)
        (map-set registered-residents tx-sender
            {
                registered-at: stacks-block-height,
                participation-score: u0,
                verified: false,
                neighborhood: neighborhood
            }
        )
        (ok true)
    )
)

;; Verify resident (owner only)
(define-public (verify-resident (resident principal))
    (let
        (
            (resident-data (unwrap! (map-get? registered-residents resident) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set registered-residents resident (merge resident-data { verified: true }))
        (ok true)
    )
)

;; Create planning proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500))
                                (category (string-ascii 50)) (location (string-ascii 100))
                                (estimated-budget uint) (voting-duration uint))
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
        )
        (asserts! (is-registered tx-sender) err-unauthorized)
        (map-set planning-proposals proposal-id
            {
                proposer: tx-sender,
                title: title,
                description: description,
                category: category,
                location: location,
                estimated-budget: estimated-budget,
                status: status-draft,
                votes-for: u0,
                votes-against: u0,
                created-at: stacks-block-height,
                voting-ends: (+ stacks-block-height voting-duration)
            }
        )
        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Activate proposal for voting
(define-public (activate-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? planning-proposals proposal-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-draft) err-invalid-status)
        (map-set planning-proposals proposal-id (merge proposal { status: status-active }))
        (ok true)
    )
)

;; Vote on proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? planning-proposals proposal-id) err-not-found))
            (resident (unwrap! (map-get? registered-residents tx-sender) err-unauthorized))
            (existing-vote (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender }))
            (vote-weight u1)
        )
        (asserts! (get verified resident) err-unauthorized)
        (asserts! (is-eq (get status proposal) status-active) err-voting-closed)
        (asserts! (<= stacks-block-height (get voting-ends proposal)) err-voting-closed)
        (asserts! (is-none existing-vote) err-already-voted)
        (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for, voted-at: stacks-block-height, weight: vote-weight }
        )
        (if vote-for
            (map-set planning-proposals proposal-id 
                (merge proposal { votes-for: (+ (get votes-for proposal) vote-weight) }))
            (map-set planning-proposals proposal-id 
                (merge proposal { votes-against: (+ (get votes-against proposal) vote-weight) }))
        )
        ;; Update participation score
        (map-set registered-residents tx-sender
            (merge resident { participation-score: (+ (get participation-score resident) u1) })
        )
        (ok true)
    )
)

;; Finalize proposal voting
(define-public (finalize-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? planning-proposals proposal-id) err-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approved (> (get votes-for proposal) (get votes-against proposal)))
        )
        (asserts! (is-eq (get status proposal) status-active) err-invalid-status)
        (asserts! (> stacks-block-height (get voting-ends proposal)) err-voting-closed)
        (map-set planning-proposals proposal-id 
            (merge proposal { status: (if approved status-approved status-rejected) })
        )
        (ok approved)
    )
)

;; Schedule community meeting
(define-public (schedule-meeting (title (string-ascii 100)) (description (string-ascii 300))
                                 (location (string-ascii 100)) (scheduled-at uint))
    (let
        (
            (meeting-id (+ (var-get meeting-nonce) u1))
        )
        (asserts! (is-registered tx-sender) err-unauthorized)
        (map-set community-meetings meeting-id
            {
                organizer: tx-sender,
                title: title,
                description: description,
                location: location,
                scheduled-at: scheduled-at,
                attendee-count: u0,
                completed: false
            }
        )
        (var-set meeting-nonce meeting-id)
        (ok meeting-id)
    )
)

;; Register for meeting
(define-public (register-for-meeting (meeting-id uint))
    (let
        (
            (meeting (unwrap! (map-get? community-meetings meeting-id) err-not-found))
            (existing (map-get? meeting-attendance { meeting-id: meeting-id, attendee: tx-sender }))
        )
        (asserts! (is-registered tx-sender) err-unauthorized)
        (asserts! (is-none existing) err-already-exists)
        (map-set meeting-attendance { meeting-id: meeting-id, attendee: tx-sender }
            { registered-at: stacks-block-height, attended: false }
        )
        (map-set community-meetings meeting-id
            (merge meeting { attendee-count: (+ (get attendee-count meeting) u1) })
        )
        (ok true)
    )
)

;; Mark attendance
(define-public (mark-attendance (meeting-id uint) (attendee principal))
    (let
        (
            (meeting (unwrap! (map-get? community-meetings meeting-id) err-not-found))
            (attendance (unwrap! (map-get? meeting-attendance { meeting-id: meeting-id, attendee: attendee }) err-not-found))
            (resident (unwrap! (map-get? registered-residents attendee) err-not-found))
        )
        (asserts! (is-eq tx-sender (get organizer meeting)) err-unauthorized)
        (map-set meeting-attendance { meeting-id: meeting-id, attendee: attendee }
            (merge attendance { attended: true })
        )
        ;; Increase participation score
        (map-set registered-residents attendee
            (merge resident { participation-score: (+ (get participation-score resident) u2) })
        )
        (ok true)
    )
)

;; Create infrastructure project
(define-public (create-project (proposal-id uint) (title (string-ascii 100)) 
                               (description (string-ascii 400)) (budget uint) (start-date uint))
    (let
        (
            (project-id (+ (var-get project-nonce) u1))
            (proposal (unwrap! (map-get? planning-proposals proposal-id) err-not-found))
        )
        (asserts! (is-eq (get status proposal) status-approved) err-invalid-status)
        (asserts! (is-registered tx-sender) err-unauthorized)
        (map-set infrastructure-projects project-id
            {
                proposal-id: proposal-id,
                manager: tx-sender,
                title: title,
                description: description,
                budget: budget,
                spent: u0,
                status: project-planning,
                start-date: start-date,
                completion-date: u0,
                milestone-count: u0,
                milestones-completed: u0
            }
        )
        (map-set planning-proposals proposal-id (merge proposal { status: status-implemented }))
        (var-set project-nonce project-id)
        (ok project-id)
    )
)

;; Add project milestone
(define-public (add-milestone (project-id uint) (description (string-ascii 200)) (budget-allocated uint))
    (let
        (
            (project (unwrap! (map-get? infrastructure-projects project-id) err-not-found))
            (milestone-index (+ (get milestone-count project) u1))
        )
        (asserts! (is-eq tx-sender (get manager project)) err-unauthorized)
        (map-set project-milestones { project-id: project-id, milestone-index: milestone-index }
            {
                description: description,
                budget-allocated: budget-allocated,
                completed: false,
                completion-date: u0
            }
        )
        (map-set infrastructure-projects project-id
            (merge project { milestone-count: milestone-index })
        )
        (ok milestone-index)
    )
)

;; Complete milestone
(define-public (complete-milestone (project-id uint) (milestone-index uint))
    (let
        (
            (project (unwrap! (map-get? infrastructure-projects project-id) err-not-found))
            (milestone (unwrap! (map-get? project-milestones { project-id: project-id, milestone-index: milestone-index }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get manager project)) err-unauthorized)
        (map-set project-milestones { project-id: project-id, milestone-index: milestone-index }
            (merge milestone { completed: true, completion-date: stacks-block-height })
        )
        (map-set infrastructure-projects project-id
            (merge project { 
                milestones-completed: (+ (get milestones-completed project) u1),
                spent: (+ (get spent project) (get budget-allocated milestone))
            })
        )
        (ok true)
    )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
    (let
        (
            (project (unwrap! (map-get? infrastructure-projects project-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get manager project)) err-unauthorized)
        (asserts! (and (>= new-status project-planning) (<= new-status project-cancelled)) err-invalid-status)
        (map-set infrastructure-projects project-id
            (merge project { 
                status: new-status,
                completion-date: (if (is-eq new-status project-completed) stacks-block-height u0)
            })
        )
        (ok true)
    )
)

;; Add comment to proposal
(define-public (add-comment (proposal-id uint) (comment (string-ascii 300)))
    (let
        (
            (comment-id (+ (var-get comment-nonce) u1))
            (proposal (unwrap! (map-get? planning-proposals proposal-id) err-not-found))
        )
        (asserts! (is-registered tx-sender) err-unauthorized)
        (map-set proposal-comments comment-id
            {
                proposal-id: proposal-id,
                commenter: tx-sender,
                comment: comment,
                created-at: stacks-block-height
            }
        )
        (var-set comment-nonce comment-id)
        (ok comment-id)
    )
)

;; Allocate planning resources (owner only)
(define-public (allocate-resources (resource-type (string-ascii 50)) (amount uint))
    (let
        (
            (existing (map-get? planning-resources resource-type))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (match existing
            resource
            (map-set planning-resources resource-type
                {
                    total-budget: (+ (get total-budget resource) amount),
                    allocated: (get allocated resource),
                    available: (+ (get available resource) amount)
                }
            )
            (map-set planning-resources resource-type
                {
                    total-budget: amount,
                    allocated: u0,
                    available: amount
                }
            )
        )
        (ok true)
    )
)

;; Set quorum percentage (owner only)
(define-public (set-quorum-percentage (percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= percentage u100) err-invalid-status)
        (var-set quorum-percentage percentage)
        (ok true)
    )
)

;; title: neighborhood-planning-facilitator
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

