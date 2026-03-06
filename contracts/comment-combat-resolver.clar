;; Comment Combat Resolver
;; A contract that monitors and gamifies code review debates,
;; particularly focusing on bikeshedding and style wars.
;; Spend 3 hours debating tabs vs spaces in PR reviews!

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-debate-closed (err u204))
(define-constant err-unauthorized (err u205))

;; Scoring constants
(define-constant points-per-comment u50)
(define-constant points-per-thread-depth u100)
(define-constant classic-debate-bonus u500)
(define-constant long-comment-threshold u100)
(define-constant long-comment-bonus u200)

;; Achievement thresholds
(define-constant hall-of-fame-threshold u5000)
(define-constant master-debater-threshold u10000)

;; Classic debate topics (get bonus points)
(define-constant topic-tabs "tabs")
(define-constant topic-spaces "spaces")
(define-constant topic-semicolons "semicolons")
(define-constant topic-naming "naming")

;; Data Variables
(define-data-var total-debaters uint u0)
(define-data-var total-debates uint u0)
(define-data-var total-comments uint u0)
(define-data-var longest-debate-thread uint u0)

;; Data Maps

;; Debater profile
(define-map debaters
  principal
  {
    username: (string-ascii 50),
    total-points: uint,
    debate-count: uint,
    comment-count: uint,
    classic-debates-won: uint,
    achievement-title: (string-ascii 30),
    registered-at: uint,
    last-activity: uint
  }
)

;; Debate/PR tracking
(define-map debates
  uint  ;; PR number
  {
    topic: (string-ascii 50),
    initiator: principal,
    total-comments: uint,
    thread-depth: uint,
    is-classic: bool,
    status: (string-ascii 20),
    started-at: uint,
    ended-at: uint
  }
)

;; Individual comments in debates
(define-map comments
  { pr-number: uint, comment-id: uint }
  {
    author: principal,
    content-length: uint,
    points-earned: uint,
    timestamp: uint,
    parent-comment: (optional uint)
  }
)

;; Debate participation tracking
(define-map debate-participants
  { pr-number: uint, participant: principal }
  {
    comments-made: uint,
    points-earned: uint
  }
)

;; Read-only functions

;; Get debater profile
(define-read-only (get-debater (debater principal))
  (map-get? debaters debater)
)

;; Get debate information
(define-read-only (get-debate (pr-number uint))
  (map-get? debates pr-number)
)

;; Get specific comment
(define-read-only (get-comment (pr-number uint) (comment-id uint))
  (map-get? comments { pr-number: pr-number, comment-id: comment-id })
)

;; Get participant stats for a debate
(define-read-only (get-participant-stats (pr-number uint) (participant principal))
  (map-get? debate-participants { pr-number: pr-number, participant: participant })
)

;; Get global statistics
(define-read-only (get-total-debaters)
  (ok (var-get total-debaters))
)

(define-read-only (get-total-debates)
  (ok (var-get total-debates))
)

(define-read-only (get-total-comments)
  (ok (var-get total-comments))
)

(define-read-only (get-longest-debate-thread)
  (ok (var-get longest-debate-thread))
)

;; Check if topic is a classic debate
(define-read-only (is-classic-topic (topic (string-ascii 50)))
  (ok (or
    (is-eq topic topic-tabs)
    (is-eq topic topic-spaces)
    (is-eq topic topic-semicolons)
    (is-eq topic topic-naming)
  ))
)

;; Calculate achievement title based on points
(define-read-only (calculate-achievement-title (points uint))
  (if (>= points master-debater-threshold)
    (ok "Master Bikeshedder")
    (if (>= points hall-of-fame-threshold)
      (ok "Hall of Fame Debater")
      (ok "Apprentice Arguer")
    )
  )
)

;; Calculate comment points
(define-read-only (calculate-comment-points (content-length uint) (is-classic bool))
  (let
    (
      (base-points points-per-comment)
      (length-bonus (if (>= content-length long-comment-threshold)
        long-comment-bonus
        u0
      ))
      (topic-bonus (if is-classic
        classic-debate-bonus
        u0
      ))
    )
    (ok (+ base-points length-bonus topic-bonus))
  )
)

;; Public functions

;; Register as a debater
(define-public (register-debater (username (string-ascii 50)))
  (let
    (
      (debater tx-sender)
    )
    (asserts! (is-none (map-get? debaters debater)) err-already-exists)
    (asserts! (> (len username) u0) err-invalid-input)
    
    (map-set debaters
      debater
      {
        username: username,
        total-points: u0,
        debate-count: u0,
        comment-count: u0,
        classic-debates-won: u0,
        achievement-title: "Apprentice Arguer",
        registered-at: burn-block-height,
        last-activity: burn-block-height
      }
    )
    
    (var-set total-debaters (+ (var-get total-debaters) u1))
    (ok true)
  )
)

;; Start a new debate on a PR
(define-public (start-debate (pr-number uint) (topic (string-ascii 50)) (initial-comment (string-ascii 500)))
  (let
    (
      (initiator tx-sender)
      (is-classic (unwrap-panic (is-classic-topic topic)))
      (debater-data (unwrap! (map-get? debaters initiator) err-not-found))
    )
    (asserts! (is-none (map-get? debates pr-number)) err-already-exists)
    (asserts! (> (len topic) u0) err-invalid-input)
    (asserts! (> (len initial-comment) u0) err-invalid-input)
    
    ;; Create debate
    (map-set debates
      pr-number
      {
        topic: topic,
        initiator: initiator,
        total-comments: u1,
        thread-depth: u1,
        is-classic: is-classic,
        status: "active",
        started-at: burn-block-height,
        ended-at: u0
      }
    )
    
    ;; Add first comment
    (let
      (
        (comment-points (unwrap-panic (calculate-comment-points (len initial-comment) is-classic)))
      )
      (map-set comments
        { pr-number: pr-number, comment-id: u0 }
        {
          author: initiator,
          content-length: (len initial-comment),
          points-earned: comment-points,
          timestamp: burn-block-height,
          parent-comment: none
        }
      )
      
      ;; Initialize participant stats
      (map-set debate-participants
        { pr-number: pr-number, participant: initiator }
        {
          comments-made: u1,
          points-earned: comment-points
        }
      )
      
      ;; Update debater profile
      (map-set debaters
        initiator
        (merge debater-data {
          total-points: (+ (get total-points debater-data) comment-points),
          debate-count: (+ (get debate-count debater-data) u1),
          comment-count: (+ (get comment-count debater-data) u1),
          last-activity: burn-block-height
        })
      )
      
      ;; Update global stats
      (var-set total-debates (+ (var-get total-debates) u1))
      (var-set total-comments (+ (var-get total-comments) u1))
      
      (ok comment-points)
    )
  )
)

;; Add a comment to an existing debate
(define-public (add-comment (pr-number uint) (comment-content (string-ascii 500)) (parent-id (optional uint)))
  (let
    (
      (commenter tx-sender)
      (debate-data (unwrap! (map-get? debates pr-number) err-not-found))
      (debater-data (unwrap! (map-get? debaters commenter) err-not-found))
      (comment-id (get total-comments debate-data))
      (is-classic (get is-classic debate-data))
      (comment-points (unwrap-panic (calculate-comment-points (len comment-content) is-classic)))
      (new-thread-depth (+ (get thread-depth debate-data) u1))
    )
    (asserts! (is-eq (get status debate-data) "active") err-debate-closed)
    (asserts! (> (len comment-content) u0) err-invalid-input)
    
    ;; Add comment
    (map-set comments
      { pr-number: pr-number, comment-id: comment-id }
      {
        author: commenter,
        content-length: (len comment-content),
        points-earned: comment-points,
        timestamp: burn-block-height,
        parent-comment: parent-id
      }
    )
    
    ;; Update debate stats
    (map-set debates
      pr-number
      (merge debate-data {
        total-comments: (+ (get total-comments debate-data) u1),
        thread-depth: new-thread-depth
      })
    )
    
    ;; Update participant stats
    (let
      (
        (participant-stats (default-to
          { comments-made: u0, points-earned: u0 }
          (map-get? debate-participants { pr-number: pr-number, participant: commenter })
        ))
      )
      (map-set debate-participants
        { pr-number: pr-number, participant: commenter }
        {
          comments-made: (+ (get comments-made participant-stats) u1),
          points-earned: (+ (get points-earned participant-stats) comment-points)
        }
      )
    )
    
    ;; Update debater profile
    (let
      (
        (new-total-points (+ (get total-points debater-data) comment-points))
        (new-achievement (unwrap-panic (calculate-achievement-title new-total-points)))
      )
      (map-set debaters
        commenter
        (merge debater-data {
          total-points: new-total-points,
          comment-count: (+ (get comment-count debater-data) u1),
          achievement-title: new-achievement,
          last-activity: burn-block-height
        })
      )
    )
    
    ;; Update global stats
    (var-set total-comments (+ (var-get total-comments) u1))
    (if (> new-thread-depth (var-get longest-debate-thread))
      (var-set longest-debate-thread new-thread-depth)
      true
    )
    
    (ok comment-points)
  )
)

;; Close a debate (by initiator only)
(define-public (close-debate (pr-number uint))
  (let
    (
      (closer tx-sender)
      (debate-data (unwrap! (map-get? debates pr-number) err-not-found))
    )
    (asserts! (is-eq closer (get initiator debate-data)) err-unauthorized)
    (asserts! (is-eq (get status debate-data) "active") err-debate-closed)
    
    (map-set debates
      pr-number
      (merge debate-data {
        status: "closed",
        ended-at: burn-block-height
      })
    )
    
    (ok true)
  )
)

;; title: comment-combat-resolver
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

