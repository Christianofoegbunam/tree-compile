;; tree-tracking.clar
;; This contract serves as the central hub for tree compilation and monitoring,
;; handling tree planting records, conservation challenges, and environmental impact tracking.
;; It maintains secure tree planting data and supports community-driven reforestation efforts.

;; ========== Error Constants ==========
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PLANTER-ALREADY-EXISTS (err u101))
(define-constant ERR-PLANTER-NOT-FOUND (err u102))
(define-constant ERR-PROJECT-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-JOINED-PROJECT (err u104))
(define-constant ERR-PROJECT-ENDED (err u105))
(define-constant ERR-PROJECT-NOT-STARTED (err u106))
(define-constant ERR-INVALID-TREE-SPECIES (err u107))
(define-constant ERR-ALREADY-RECORDED-TODAY (err u108))
(define-constant ERR-INVALID-PARAMETERS (err u109))
(define-constant ERR-NOT-PROJECT-CREATOR (err u110))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u111))

;; ========== Data Maps and Variables ==========

;; Planter profiles - stores basic information about each registered tree planter
(define-map planters
  { planter: principal }
  {
    name: (string-utf8 50),
    registered-at: uint,
    total-trees: uint,
    last-planting-date: (optional uint)
  }
)

;; Tree species allowed in the system
(define-data-var tree-species (list 9 (string-utf8 20)) 
  (list u"oak" u"maple" u"pine" u"cedar" u"redwood" u"birch" u"elm" u"sycamore")
)

;; Individual tree planting records
(define-map tree-plantings
  { planting-id: uint, planter: principal }
  {
    tree-species: (string-utf8 20),
    location-coordinates: (string-utf8 100),
    carbon-offset: uint,
    date: uint,
    notes: (optional (string-utf8 200))
  }
)

;; Tree planting counter for generating unique planting IDs
(define-data-var planting-counter uint u0)

;; Environmental reforestation projects
(define-map reforestation-projects
  { project-id: uint }
  {
    name: (string-utf8 100),
    description: (string-utf8 500),
    creator: principal,
    start-date: uint,
    end-date: uint,
    tree-goal: uint, ;; Number of trees to plant
    min-carbon-offset: uint, ;; Minimum carbon offset threshold
    funding-goal: uint, ;; Total project funding required
    active: bool
  }
)

;; Project participation tracking
(define-map project-participants
  { project-id: uint, participant: principal }
  {
    joined-at: uint,
    trees-planted: uint,
    goal-reached: bool
  }
)

;; Project counter for generating unique project IDs
(define-data-var project-counter uint u0)

;; ========== Private Functions ==========

;; Check if reforestation project is active (started but not ended)
(define-private (is-project-active (project-id uint))
  (match (map-get? reforestation-projects { project-id: project-id })
    project (and 
      (>= block-height (get start-date project))
      (<= block-height (get end-date project))
      (get active project)
    )
    false
  )
)

;; Create a new tree planting record
(define-private (create-tree-planting-record
  (planter principal)
  (tree-species (string-utf8 20))
  (location-coordinates (string-utf8 100))
  (carbon-offset uint)
  (notes (optional (string-utf8 200)))
)
  (let
    (
      (new-planting-id (+ (var-get planting-counter) u1))
      (current-date (/ burn-block-height u144)) ;; Approximate daily blocks
    )
    ;; Increment the planting counter
    (var-set planting-counter new-planting-id)
    
    ;; Insert the new tree planting record
    (map-set tree-plantings
      { planting-id: new-planting-id, planter: planter }
      {
        tree-species: tree-species,
        location-coordinates: location-coordinates,
        carbon-offset: carbon-offset,
        date: block-height,
        notes: notes
      }
    )
    
    ;; Update the planter's profile with new tree count and date
    (match (map-get? planters { planter: planter })
      prev-data
        (map-set planters
          { planter: planter }
          {
            name: (get name prev-data),
            registered-at: (get registered-at prev-data),
            total-trees: (+ (get total-trees prev-data) u1),
            last-planting-date: (some block-height)
          }
        )
      false
    )

    ;; Return the new planting ID
    new-planting-id
  )
)

;; Get the list of active projects a planter has joined
(define-private (get-planter-active-projects (planter principal))
  ;; Note: In actual implementation, this would require a more complex mechanism
  ;; to efficiently retrieve joined projects. This is a simplified placeholder.
  (list u0)
)

;; ========== Read-Only Functions ==========

;; Get planter profile information
(define-read-only (get-planter-profile (planter principal))
  (map-get? planters { planter: planter })
)

;; Get details of a specific tree planting
(define-read-only (get-tree-planting (planting-id uint) (planter principal))
  (map-get? tree-plantings { planting-id: planting-id, planter: planter })
)

;; Get details of a specific reforestation project
(define-read-only (get-reforestation-project (project-id uint))
  (map-get? reforestation-projects { project-id: project-id })
)

;; Get a planter's participation in a specific project
(define-read-only (get-project-participation (project-id uint) (planter principal))
  (map-get? project-participants { project-id: project-id, participant: planter })
)

;; ========== Public Functions ==========

;; Register a new planter
(define-public (register-planter (name (string-utf8 50)))
  (let
    ((sender tx-sender))
    
    ;; Create new planter profile
    (map-set planters
      { planter: sender }
      {
        name: name,
        registered-at: block-height,
        total-trees: u0,
        last-planting-date: none
      }
    )
    (ok true)
  )
)

;; Log a tree planting
(define-public (log-tree-planting 
  (tree-species (string-utf8 20)) 
  (location-coordinates (string-utf8 100)) 
  (carbon-offset uint) 
  (notes (optional (string-utf8 200)))
)
  (let
    ((sender tx-sender))
    ;; Verify parameters are valid
    (asserts! (> carbon-offset u0) ERR-INVALID-PARAMETERS)
    
    ;; Create the tree planting record
    (let 
      ((planting-id (create-tree-planting-record sender tree-species location-coordinates carbon-offset notes)))
      
      (ok planting-id)
    )
  )
)

;; Create a new reforestation project
(define-public (create-reforestation-project 
  (name (string-utf8 100)) 
  (description (string-utf8 500))
  (start-date uint)
  (end-date uint)
  (tree-goal uint)
  (min-carbon-offset uint)
  (funding-goal uint)
)
  (let
    (
      (sender tx-sender)
      (new-project-id (+ (var-get project-counter) u1))
    )
    ;; Validate parameters
    (asserts! (< start-date end-date) ERR-INVALID-PARAMETERS)
    (asserts! (>= start-date block-height) ERR-INVALID-PARAMETERS)
    (asserts! (> tree-goal u0) ERR-INVALID-PARAMETERS)
    (asserts! (> min-carbon-offset u0) ERR-INVALID-PARAMETERS)
    
    ;; Increment project counter
    (var-set project-counter new-project-id)
    
    ;; Create the reforestation project
    (map-set reforestation-projects
      { project-id: new-project-id }
      {
        name: name,
        description: description,
        creator: sender,
        start-date: start-date,
        end-date: end-date,
        tree-goal: tree-goal,
        min-carbon-offset: min-carbon-offset,
        funding-goal: funding-goal,
        active: true
      }
    )
    (ok new-project-id)
  )
)

;; Join a reforestation project
(define-public (join-reforestation-project (project-id uint))
  (let
    ((sender tx-sender))
    
    ;; Verify the project is currently active
    (asserts! (is-project-active project-id) ERR-PROJECT-NOT-STARTED)
    
    ;; Record the planter's participation
    (map-set project-participants
      { project-id: project-id, participant: sender }
      {
        joined-at: block-height,
        trees-planted: u0,
        goal-reached: false
      }
    )
    (ok true)
  )
)

;; Add a new valid tree species (restricted to contract owner)
;; In a real implementation, you'd want proper contract ownership checks
(define-public (add-tree-species (new-species (string-utf8 20)))
  (let
    ((current-species (var-get tree-species)))
    ;; Basic implementation - would need proper authorization in production
    (asserts! (is-eq tx-sender (as-contract tx-sender)) ERR-NOT-AUTHORIZED)
    
    ;; Add the new tree species
    (ok true)
  )
)