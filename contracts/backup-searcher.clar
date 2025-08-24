;; backup-searcher
;;
;; A smart contract for decentralized backup tracking and searching, 
;; enabling users to register, manage, and discover backup metadata 
;; across a distributed network.
;; =============================
;; Constants & Error Codes
;; =============================
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes for precise error handling
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-BACKUP-NOT-FOUND (err u101))
(define-constant ERR-BACKUP-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMETERS (err u103))

;; =============================
;; Data Maps & Variables
;; =============================
;; Backup metadata storage
(define-map backups
  { backup-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    size-bytes: uint,
    hash: (string-ascii 64),
    created-at: uint,
    tags: (list 10 (string-ascii 50)),
  }
)

;; Backup visibility and search index
(define-map backup-searches
  { tag: (string-ascii 50) }
  { backup-ids: (list 100 uint) }
)

;; Counters
(define-data-var backup-id-counter uint u1)

;; =============================
;; Private Functions
;; =============================
;; Generate next unique backup ID
(define-private (get-next-backup-id)
  (let ((next-id (var-get backup-id-counter)))
    (var-set backup-id-counter (+ next-id u1))
    next-id
  )
)

;; Update search index for a backup
(define-private (update-search-index
    (backup-id uint)
    (tags (list 10 (string-ascii 50)))
  )
  (foreach tag tags
    (match (map-get? backup-searches { tag: tag })
      existing-entry
        (map-set backup-searches 
          { tag: tag }
          { backup-ids: (unwrap! (as-max-len? 
              (append existing-entry.backup-ids backup-id) 
              u100) 
            existing-entry.backup-ids) }
      ;; If no existing entry, create new
      (map-set backup-searches 
        { tag: tag }
        { backup-ids: (list backup-id) }
      )
    )
  )
)

;; =============================
;; Read-Only Functions
;; =============================
;; Retrieve backup metadata
(define-read-only (get-backup (backup-id uint))
  (map-get? backups { backup-id: backup-id })
)

;; Search backups by tag
(define-read-only (search-backups-by-tag (tag (string-ascii 50)))
  (map-get? backup-searches { tag: tag })
)

;; =============================
;; Public Functions
;; =============================
;; Register a new backup
(define-public (register-backup
    (name (string-ascii 100))
    (description (string-ascii 500))
    (size-bytes uint)
    (hash (string-ascii 64))
    (tags (list 10 (string-ascii 50)))
  )
  (let (
      (backup-id (get-next-backup-id))
      (owner tx-sender)
    )
    ;; Validate backup parameters
    (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> size-bytes u0) ERR-INVALID-PARAMETERS)
    
    ;; Register backup
    (map-set backups 
      { backup-id: backup-id }
      {
        owner: owner,
        name: name,
        description: description,
        size-bytes: size-bytes,
        hash: hash,
        created-at: block-height,
        tags: tags,
      }
    )
    
    ;; Update search index
    (update-search-index backup-id tags)
    
    (ok backup-id)
  )
)

;; Remove a backup (can only be done by owner)
(define-public (remove-backup (backup-id uint))
  (let (
      (backup (unwrap! 
        (map-get? backups { backup-id: backup-id }) 
        ERR-BACKUP-NOT-FOUND
      ))
    )
    ;; Ensure only owner can remove
    (asserts! (is-eq tx-sender backup.owner) ERR-NOT-AUTHORIZED)
    
    ;; Remove backup
    (map-delete backups { backup-id: backup-id })
    
    (ok true)
  )
)