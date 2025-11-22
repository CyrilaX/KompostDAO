;;; kompost-token-v1.clar
;;; A SIP-010 fungible token contract for rewarding community composting.
;;; Validators (facility managers) can mint tokens to contributors.

;;; --- Traits and Interfaces ---
(impl-trait .sip-010-ft-trait.ft-trait)

;;; --- Constants ---
(define-constant CONTRACT-OWNER tx-sender)
(define-constant TOKEN_NAME "Kompost Token")
(define-constant TOKEN_SYMBOL "KOMP")
(define-constant TOKEN_DECIMALS u6)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VALIDATOR-ALREADY-EXISTS (err u101))
(define-constant ERR-VALIDATOR-NOT-FOUND (err u102))

;;; --- Data Variables and Maps ---
(define-fungible-token kompost-token)
(define-data-var token-uri (optional (string-utf8 256)) (some u"https://kompostdao.xyz/token-metadata.json"))
(define-data-var total-supply uint u0)

;; Whitelist of validators who can mint new tokens
(define-map validators principal bool)

;;; --- Contract Admin Functions ---
;; Allows the contract owner to add a new validator
(define-public (add-validator (who principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (not (is-some (map-get? validators who))) ERR-VALIDATOR-ALREADY-EXISTS)
        (ok (map-set validators who true))
    )
)

;; Allows the contract owner to remove a validator
(define-public (remove-validator (who principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? validators who)) ERR-VALIDATOR-NOT-FOUND)
        (ok (map-delete validators who))
    )
)

;;; --- Core Public Functions ---

;; Mint new tokens as a reward for a waste drop-off. Only callable by a validator.
(define-public (mint-reward (recipient principal) (amount uint))
    (begin
        (asserts! (default-to false (map-get? validators tx-sender)) ERR-NOT-AUTHORIZED)
        (let ((new-total-supply (+ (var-get total-supply) amount)))
            (var-set total-supply new-total-supply)
            (ft-mint? kompost-token amount recipient)
        )
    )
)

;; Burn tokens, e.g., when they are redeemed for goods or finished compost.
;; Can be called by anyone to burn their own tokens.
(define-public (burn (amount uint) (owner principal))
    (begin
        (asserts! (is-eq tx-sender owner) ERR-NOT-AUTHORIZED)
        (let ((new-total-supply (- (var-get total-supply) amount)))
            (var-set total-supply new-total-supply)
            (ft-burn? kompost-token amount owner)
        )
    )
)


;;; --- SIP-010 Trait Implementation ---

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
        (match (ft-transfer? kompost-token amount sender recipient)
            response (begin
                (print {
                    type: "token_transfer",
                    amount: amount,
                    sender: sender,
                    recipient: recipient,
                    memo: memo
                })
                (ok response)
            )
            error (err error)
        )
    )
)

(define-read-only (get-name)
    (ok TOKEN_NAME)
)

(define-read-only (get-symbol)
    (ok TOKEN_SYMBOL)
)

(define-read-only (get-decimals)
    (ok TOKEN_DECIMALS)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance kompost-token who))
)

(define-read-only (get-total-supply)
    (ok (var-get total-supply))
)

(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;;; --- Custom Read-Only Functions ---

(define-read-only (is-validator (who principal))
    (is-some (map-get? validators who))
)