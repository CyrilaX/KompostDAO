;; kompost-token-v1.clar
;; A SIP-010 fungible token contract for rewarding community composting.
;; Validators (facility managers) can mint tokens to contributors.

;; --- Traits and Interfaces ---
(impl-trait 'SP3FBR2AGK5H6NO4SEMQIAAZfog61VRMMZZQVRESJ.sip-010-ft-trait.ft-trait)

;; --- Constants ---
(define-constant CONTRACT-OWNER tx-sender)
(define-constant TOKEN-NAME "Kompost Token")
(define-constant TOKEN-SYMBOL "KOMP")
(define-constant TOKEN-DECIMALS u6)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-VALIDATOR-EXISTS u101)
(define-constant ERR-VALIDATOR-NOT-FOUND u102)
(define-constant ERR-INSUFFICIENT-BALANCE u103)

;; --- Data Variables and Maps ---
(define-fungible-token kompost-token)

(define-data-var token-uri (optional (string-utf8 256)) 
  (some u"https://kompostdao.xyz/token-metadata.json"))

(define-data-var total-supply uint u0)

;; Whitelist of validators who can mint new tokens
(define-map validators principal bool)

;; --- Contract Admin Functions ---

;; Add a new validator (contract owner only)
(define-public (add-validator (who principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-NOT-AUTHORIZED))
    (asserts! (not (default-to false (map-get? validators who))) (err ERR-VALIDATOR-EXISTS))
    (ok (map-set validators who true))
  )
)

;; Remove a validator (contract owner only)
(define-public (remove-validator (who principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-NOT-AUTHORIZED))
    (asserts! (default-to false (map-get? validators who)) (err ERR-VALIDATOR-NOT-FOUND))
    (ok (map-delete validators who))
  )
)

;; --- Core Public Functions ---

;; Mint new tokens as a reward for a waste drop-off (validators only)
(define-public (mint-reward (recipient principal) (amount uint))
  (begin
    (asserts! (default-to false (map-get? validators tx-sender)) (err ERR-NOT-AUTHORIZED))
    (asserts! (> amount u0) (err ERR-INSUFFICIENT-BALANCE))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ft-mint? kompost-token amount recipient)
  )
)

;; Burn tokens when redeemed or consumed
(define-public (burn (amount uint) (owner principal))
  (begin
    (asserts! (is-eq tx-sender owner) (err ERR-NOT-AUTHORIZED))
    (asserts! (> amount u0) (err ERR-INSUFFICIENT-BALANCE))
    (var-set total-supply (- (var-get total-supply) amount))
    (ft-burn? kompost-token amount owner)
  )
)

;; --- SIP-010 Trait Implementation ---

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) (err ERR-NOT-AUTHORIZED))
    (asserts! (> amount u0) (err ERR-INSUFFICIENT-BALANCE))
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
  (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS)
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

;; --- Custom Read-Only Functions ---

(define-read-only (is-validator (who principal))
  (default-to false (map-get? validators who))
)