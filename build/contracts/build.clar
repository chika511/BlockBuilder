;; BlockBuilder - No-Code Smart Contract Builder on Stacks
;; A platform for creating and deploying smart contracts without writing code

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-template (err u104))

;; Data Variables
(define-data-var contract-counter uint u0)
(define-data-var template-counter uint u0)

;; Data Maps
(define-map contracts
    uint
    {
        creator: principal,
        name: (string-ascii 50),
        template-id: uint,
        deployed: bool,
        created-at: uint,
        config: (string-ascii 500)
    }
)

(define-map templates
    uint
    {
        creator: principal,
        name: (string-ascii 50),
        description: (string-ascii 200),
        category: (string-ascii 30),
        active: bool,
        uses: uint
    }
)

(define-map user-contracts
    principal
    (list 100 uint)
)

;; Template categories: "token", "nft", "dao", "defi", "game"

;; Read-only functions
(define-read-only (get-contract (contract-id uint))
    (map-get? contracts contract-id)
)

(define-read-only (get-template (template-id uint))
    (map-get? templates template-id)
)

(define-read-only (get-user-contracts (user principal))
    (default-to (list) (map-get? user-contracts user))
)

(define-read-only (get-contract-count)
    (ok (var-get contract-counter))
)

(define-read-only (get-template-count)
    (ok (var-get template-counter))
)

;; Public functions

;; Create a new contract template
(define-public (create-template 
    (name (string-ascii 50))
    (description (string-ascii 200))
    (category (string-ascii 30)))
    (let
        ((template-id (+ (var-get template-counter) u1)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set templates template-id
            {
                creator: tx-sender,
                name: name,
                description: description,
                category: category,
                active: true,
                uses: u0
            }
        )
        (var-set template-counter template-id)
        (ok template-id)
    )
)

;; Create a new contract from template
(define-public (create-contract
    (name (string-ascii 50))
    (template-id uint)
    (config (string-ascii 500)))
    (let
        (
            (contract-id (+ (var-get contract-counter) u1))
            (template (unwrap! (get-template template-id) err-not-found))
            (user-contract-list (get-user-contracts tx-sender))
        )
        (asserts! (get active template) err-invalid-template)
        
        ;; Create contract record
        (map-set contracts contract-id
            {
                creator: tx-sender,
                name: name,
                template-id: template-id,
                deployed: false,
                created-at: block-height,
                config: config
            }
        )
        
        ;; Update template usage count
        (map-set templates template-id
            (merge template { uses: (+ (get uses template) u1) })
        )
        
        ;; Add to user's contract list
        (map-set user-contracts tx-sender
            (unwrap! (as-max-len? (append user-contract-list contract-id) u100) err-owner-only)
        )
        
        (var-set contract-counter contract-id)
        (ok contract-id)
    )
)

;; Mark contract as deployed
(define-public (mark-deployed (contract-id uint))
    (let
        ((contract-data (unwrap! (get-contract contract-id) err-not-found)))
        (asserts! (is-eq tx-sender (get creator contract-data)) err-unauthorized)
        (asserts! (not (get deployed contract-data)) err-already-exists)
        
        (map-set contracts contract-id
            (merge contract-data { deployed: true })
        )
        (ok true)
    )
)

;; Toggle template active status
(define-public (toggle-template (template-id uint))
    (let
        ((template (unwrap! (get-template template-id) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set templates template-id
            (merge template { active: (not (get active template)) })
        )
        (ok true)
    )
)

;; Initialize with default templates
(define-public (initialize-templates)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (create-template "Simple Token" "Create a fungible token with basic transfer functionality" "token"))
        (try! (create-template "NFT Collection" "Launch your own NFT collection with minting capabilities" "nft"))
        (try! (create-template "DAO Governance" "Build a decentralized autonomous organization" "dao"))
        (try! (create-template "Staking Pool" "Create a staking mechanism for token holders" "defi"))
        (ok true)
    )
)