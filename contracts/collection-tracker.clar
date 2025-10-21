;; WasteManagementTracking - Collection Tracker Contract
;; Waste management tracking system monitoring collection routes, recycling rates, and disposal methods with environmental impact reporting

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u4000))
(define-constant ERR_ROUTE_NOT_FOUND (err u4001))
(define-constant ERR_VEHICLE_NOT_FOUND (err u4002))
(define-constant ERR_FACILITY_NOT_FOUND (err u4003))
(define-constant ERR_COLLECTION_NOT_FOUND (err u4004))
(define-constant ERR_INVALID_STATUS (err u4005))
(define-constant ERR_INVALID_WASTE_TYPE (err u4006))
(define-constant ERR_ALREADY_EXISTS (err u4007))
(define-constant ERR_INVALID_WEIGHT (err u4008))
(define-constant ERR_ROUTE_IN_PROGRESS (err u4009))
(define-constant ERR_INVALID_COORDINATES (err u4010))
(define-constant ERR_CAPACITY_EXCEEDED (err u4011))

;; Waste types
(define-constant WASTE_GENERAL u1)
(define-constant WASTE_RECYCLABLE u2)
(define-constant WASTE_ORGANIC u3)
(define-constant WASTE_HAZARDOUS u4)
(define-constant WASTE_ELECTRONIC u5)
(define-constant WASTE_CONSTRUCTION u6)

;; Route status
(define-constant ROUTE_PLANNED u1)
(define-constant ROUTE_ACTIVE u2)
(define-constant ROUTE_COMPLETED u3)
(define-constant ROUTE_CANCELLED u4)

;; Vehicle status  
(define-constant VEHICLE_AVAILABLE u1)
(define-constant VEHICLE_COLLECTING u2)
(define-constant VEHICLE_IN_TRANSIT u3)
(define-constant VEHICLE_DUMPING u4)
(define-constant VEHICLE_MAINTENANCE u5)

;; Facility types
(define-constant FACILITY_LANDFILL u1)
(define-constant FACILITY_RECYCLING u2)
(define-constant FACILITY_COMPOSTING u3)
(define-constant FACILITY_TRANSFER u4)
(define-constant FACILITY_TREATMENT u5)

;; Collection status
(define-constant COLLECTION_SCHEDULED u1)
(define-constant COLLECTION_IN_PROGRESS u2)
(define-constant COLLECTION_COMPLETED u3)
(define-constant COLLECTION_SKIPPED u4)

;; Permission levels
(define-constant PERM_OPERATOR u1)
(define-constant PERM_SUPERVISOR u2)
(define-constant PERM_MANAGER u3)
(define-constant PERM_ADMIN u4)

;; Data Maps and Variables

;; Collection routes
(define-map collection-routes
  { route-id: uint }
  {
    name: (string-ascii 100),
    area: (string-ascii 100),
    zone: (string-ascii 50),
    assigned-vehicle: (optional uint),
    estimated-distance: uint,
    estimated-duration: uint,
    collection-points: uint,
    status: uint,
    scheduled-date: uint,
    start-time: (optional uint),
    completion-time: (optional uint),
    created-by: principal,
    active: bool
  }
)

;; Collection vehicles
(define-map vehicles
  { vehicle-id: uint }
  {
    license-plate: (string-ascii 20),
    vehicle-type: (string-ascii 50),
    capacity: uint,
    current-load: uint,
    fuel-efficiency: uint,
    status: uint,
    current-route: (optional uint),
    driver: (optional principal),
    last-maintenance: uint,
    total-collections: uint,
    total-distance: uint,
    active: bool
  }
)

;; Waste disposal facilities
(define-map disposal-facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    facility-type: uint,
    location: (string-ascii 100),
    capacity: uint,
    current-load: uint,
    accepted-waste-types: (list 10 uint),
    processing-rate: uint,
    environmental-rating: uint,
    operating-hours: (string-ascii 50),
    contact-info: (string-ascii 100),
    active: bool
  }
)

;; Collection records
(define-map collections
  { collection-id: uint }
  {
    route-id: uint,
    vehicle-id: uint,
    collection-point: (string-ascii 100),
    coordinates: (string-ascii 50),
    waste-type: uint,
    weight-collected: uint,
    volume-collected: uint,
    collection-time: uint,
    status: uint,
    notes: (string-ascii 300),
    photo-hash: (string-ascii 100),
    collector: principal
  }
)

;; Disposal records
(define-map disposals
  { disposal-id: uint }
  {
    collection-id: uint,
    facility-id: uint,
    waste-type: uint,
    weight-disposed: uint,
    disposal-method: (string-ascii 100),
    disposal-time: uint,
    processing-fee: uint,
    environmental-impact: uint,
    recycling-rate: uint,
    disposal-receipt: (string-ascii 100),
    operator: principal
  }
)

;; Route optimization data
(define-map route-analytics
  { route-id: uint, period: uint }
  {
    total-collections: uint,
    total-weight: uint,
    total-distance: uint,
    fuel-consumed: uint,
    time-taken: uint,
    efficiency-score: uint,
    cost-per-ton: uint,
    carbon-emissions: uint,
    optimization-suggestions: (string-ascii 300)
  }
)

;; Environmental impact tracking
(define-map environmental-metrics
  { metric-id: uint }
  {
    period: uint,
    total-waste-collected: uint,
    waste-recycled: uint,
    waste-composted: uint,
    waste-landfilled: uint,
    recycling-rate: uint,
    diversion-rate: uint,
    carbon-footprint: uint,
    energy-recovered: uint,
    cost-savings: uint
  }
)

;; Operator profiles
(define-map operators
  { operator-id: principal }
  {
    name: (string-ascii 100),
    role: (string-ascii 50),
    permission-level: uint,
    assigned-routes: (list 20 uint),
    total-collections: uint,
    performance-score: uint,
    training-status: (string-ascii 100),
    hire-date: uint,
    active: bool
  }
)

;; Global counters
(define-data-var next-route-id uint u1)
(define-data-var next-vehicle-id uint u1)
(define-data-var next-facility-id uint u1)
(define-data-var next-collection-id uint u1)
(define-data-var next-disposal-id uint u1)
(define-data-var next-metric-id uint u1)
(define-data-var total-waste-collected uint u0)
(define-data-var total-recycled uint u0)
(define-data-var total-routes uint u0)
(define-data-var total-vehicles uint u0)

;; Private Functions

;; Check if user has required permission level
(define-private (has-permission (user principal) (required-level uint))
  (match (map-get? operators { operator-id: user })
    operator-data
      (or (is-eq user CONTRACT_OWNER)
          (>= (get permission-level operator-data) required-level))
    false
  )
)

;; Calculate route efficiency score
(define-private (calculate-efficiency-score (distance uint) (time-taken uint) (weight uint))
  (if (and (> distance u0) (> time-taken u0) (> weight u0))
      (let ((distance-efficiency (/ weight distance))
            (time-efficiency (/ weight time-taken)))
        (/ (+ distance-efficiency time-efficiency) u2))
      u0
  )
)

;; Calculate recycling rate
(define-private (calculate-recycling-rate (total-waste uint) (recycled-waste uint))
  (if (> total-waste u0)
      (/ (* recycled-waste u100) total-waste)
      u0
  )
)

;; Calculate environmental impact score
(define-private (calculate-environmental-impact (waste-type uint) (disposal-method (string-ascii 100)) (weight uint))
  ;; Simplified impact calculation based on waste type and disposal method
  (let ((base-impact (if (is-eq waste-type WASTE_HAZARDOUS)
                         u100  ;; High impact for hazardous waste
                         (if (is-eq waste-type WASTE_RECYCLABLE)
                             u10   ;; Low impact for recyclables
                             u50   ;; Medium impact for general waste
                         ))))
    (* base-impact weight)
  )
)

;; Validate coordinates format
(define-private (validate-coordinates (coordinates (string-ascii 50)))
  (and (> (len coordinates) u5)
       (< (len coordinates) u51))
)

;; Check vehicle capacity
(define-private (check-vehicle-capacity (vehicle-id uint) (additional-weight uint))
  (match (map-get? vehicles { vehicle-id: vehicle-id })
    vehicle-data
      (let ((available-capacity (- (get capacity vehicle-data) (get current-load vehicle-data))))
        (>= available-capacity additional-weight))
    false
  )
)

;; Update vehicle load
(define-private (update-vehicle-load (vehicle-id uint) (weight-change uint) (increase bool))
  (match (map-get? vehicles { vehicle-id: vehicle-id })
    vehicle-data
      (let ((new-load (if increase
                          (+ (get current-load vehicle-data) weight-change)
                          (if (>= (get current-load vehicle-data) weight-change)
                              (- (get current-load vehicle-data) weight-change)
                              u0))))
        (map-set vehicles { vehicle-id: vehicle-id }
          {
            license-plate: (get license-plate vehicle-data),
            vehicle-type: (get vehicle-type vehicle-data),
            capacity: (get capacity vehicle-data),
            current-load: new-load,
            fuel-efficiency: (get fuel-efficiency vehicle-data),
            status: (get status vehicle-data),
            current-route: (get current-route vehicle-data),
            driver: (get driver vehicle-data),
            last-maintenance: (get last-maintenance vehicle-data),
            total-collections: (get total-collections vehicle-data),
            total-distance: (get total-distance vehicle-data),
            active: (get active vehicle-data)
          }
        )
        true
      )
    false
  )
)

;; Public Functions

;; Register operator
(define-public (register-operator (operator principal) (name (string-ascii 100)) (role (string-ascii 50)) (permission-level uint))
  (begin
    (asserts! (has-permission tx-sender PERM_ADMIN) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? operators { operator-id: operator })) ERR_ALREADY_EXISTS)
    (asserts! (<= permission-level PERM_ADMIN) ERR_INVALID_STATUS)
    
    (map-set operators { operator-id: operator }
      {
        name: name,
        role: role,
        permission-level: permission-level,
        assigned-routes: (list),
        total-collections: u0,
        performance-score: u50,
        training-status: "Initial",
        hire-date: stacks-block-height,
        active: true
      }
    )
    
    (ok true)
  )
)

;; Create collection route
(define-public (create-route (name (string-ascii 100)) (area (string-ascii 100)) (zone (string-ascii 50)) (estimated-distance uint) (collection-points uint))
  (let ((route-id (var-get next-route-id)))
    (asserts! (has-permission tx-sender PERM_SUPERVISOR) ERR_UNAUTHORIZED)
    (asserts! (> (len name) u3) ERR_INVALID_STATUS)
    (asserts! (> estimated-distance u0) ERR_INVALID_STATUS)
    (asserts! (> collection-points u0) ERR_INVALID_STATUS)
    
    (map-set collection-routes { route-id: route-id }
      {
        name: name,
        area: area,
        zone: zone,
        assigned-vehicle: none,
        estimated-distance: estimated-distance,
        estimated-duration: (/ (* estimated-distance u60) u30), ;; Rough estimate: 30 km/h average
        collection-points: collection-points,
        status: ROUTE_PLANNED,
        scheduled-date: u0,
        start-time: none,
        completion-time: none,
        created-by: tx-sender,
        active: true
      }
    )
    
    (var-set next-route-id (+ route-id u1))
    (var-set total-routes (+ (var-get total-routes) u1))
    
    (ok route-id)
  )
)

;; Register vehicle
(define-public (register-vehicle (license-plate (string-ascii 20)) (vehicle-type (string-ascii 50)) (capacity uint) (fuel-efficiency uint))
  (let ((vehicle-id (var-get next-vehicle-id)))
    (asserts! (has-permission tx-sender PERM_MANAGER) ERR_UNAUTHORIZED)
    (asserts! (> (len license-plate) u3) ERR_INVALID_STATUS)
    (asserts! (> capacity u0) ERR_INVALID_STATUS)
    
    (map-set vehicles { vehicle-id: vehicle-id }
      {
        license-plate: license-plate,
        vehicle-type: vehicle-type,
        capacity: capacity,
        current-load: u0,
        fuel-efficiency: fuel-efficiency,
        status: VEHICLE_AVAILABLE,
        current-route: none,
        driver: none,
        last-maintenance: stacks-block-height,
        total-collections: u0,
        total-distance: u0,
        active: true
      }
    )
    
    (var-set next-vehicle-id (+ vehicle-id u1))
    (var-set total-vehicles (+ (var-get total-vehicles) u1))
    
    (ok vehicle-id)
  )
)

;; Register disposal facility
(define-public (register-facility (name (string-ascii 100)) (facility-type uint) (location (string-ascii 100)) (capacity uint) (accepted-waste-types (list 10 uint)))
  (let ((facility-id (var-get next-facility-id)))
    (asserts! (has-permission tx-sender PERM_MANAGER) ERR_UNAUTHORIZED)
    (asserts! (> (len name) u3) ERR_INVALID_STATUS)
    (asserts! (<= facility-type FACILITY_TREATMENT) ERR_INVALID_STATUS)
    (asserts! (> capacity u0) ERR_INVALID_STATUS)
    
    (map-set disposal-facilities { facility-id: facility-id }
      {
        name: name,
        facility-type: facility-type,
        location: location,
        capacity: capacity,
        current-load: u0,
        accepted-waste-types: accepted-waste-types,
        processing-rate: u100, ;; Default processing rate
        environmental-rating: u50, ;; Default environmental rating
        operating-hours: "24/7",
        contact-info: "",
        active: true
      }
    )
    
    (var-set next-facility-id (+ facility-id u1))
    
    (ok facility-id)
  )
)

;; Assign vehicle to route
(define-public (assign-vehicle-to-route (route-id uint) (vehicle-id uint) (driver principal))
  (let ((route-data (unwrap! (map-get? collection-routes { route-id: route-id }) ERR_ROUTE_NOT_FOUND))
        (vehicle-data (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) ERR_VEHICLE_NOT_FOUND)))
    
    (asserts! (has-permission tx-sender PERM_SUPERVISOR) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status route-data) ROUTE_PLANNED) ERR_ROUTE_IN_PROGRESS)
    (asserts! (is-eq (get status vehicle-data) VEHICLE_AVAILABLE) ERR_INVALID_STATUS)
    
    ;; Update route with assigned vehicle
    (map-set collection-routes { route-id: route-id }
      {
        name: (get name route-data),
        area: (get area route-data),
        zone: (get zone route-data),
        assigned-vehicle: (some vehicle-id),
        estimated-distance: (get estimated-distance route-data),
        estimated-duration: (get estimated-duration route-data),
        collection-points: (get collection-points route-data),
        status: (get status route-data),
        scheduled-date: (get scheduled-date route-data),
        start-time: (get start-time route-data),
        completion-time: (get completion-time route-data),
        created-by: (get created-by route-data),
        active: (get active route-data)
      }
    )
    
    ;; Update vehicle with route assignment and driver
    (map-set vehicles { vehicle-id: vehicle-id }
      {
        license-plate: (get license-plate vehicle-data),
        vehicle-type: (get vehicle-type vehicle-data),
        capacity: (get capacity vehicle-data),
        current-load: (get current-load vehicle-data),
        fuel-efficiency: (get fuel-efficiency vehicle-data),
        status: VEHICLE_COLLECTING,
        current-route: (some route-id),
        driver: (some driver),
        last-maintenance: (get last-maintenance vehicle-data),
        total-collections: (get total-collections vehicle-data),
        total-distance: (get total-distance vehicle-data),
        active: (get active vehicle-data)
      }
    )
    
    (ok true)
  )
)

;; Start route collection
(define-public (start-route (route-id uint))
  (let ((route-data (unwrap! (map-get? collection-routes { route-id: route-id }) ERR_ROUTE_NOT_FOUND)))
    (asserts! (has-permission tx-sender PERM_OPERATOR) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status route-data) ROUTE_PLANNED) ERR_INVALID_STATUS)
    (asserts! (is-some (get assigned-vehicle route-data)) ERR_VEHICLE_NOT_FOUND)
    
    (map-set collection-routes { route-id: route-id }
      {
        name: (get name route-data),
        area: (get area route-data),
        zone: (get zone route-data),
        assigned-vehicle: (get assigned-vehicle route-data),
        estimated-distance: (get estimated-distance route-data),
        estimated-duration: (get estimated-duration route-data),
        collection-points: (get collection-points route-data),
        status: ROUTE_ACTIVE,
        scheduled-date: (get scheduled-date route-data),
        start-time: (some stacks-block-height),
        completion-time: (get completion-time route-data),
        created-by: (get created-by route-data),
        active: (get active route-data)
      }
    )
    
    (ok true)
  )
)

;; Record collection
(define-public (record-collection (route-id uint) (vehicle-id uint) (collection-point (string-ascii 100)) (coordinates (string-ascii 50)) (waste-type uint) (weight-collected uint) (volume-collected uint) (notes (string-ascii 300)))
  (let ((collection-id (var-get next-collection-id)))
    (asserts! (has-permission tx-sender PERM_OPERATOR) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? collection-routes { route-id: route-id })) ERR_ROUTE_NOT_FOUND)
    (asserts! (is-some (map-get? vehicles { vehicle-id: vehicle-id })) ERR_VEHICLE_NOT_FOUND)
    (asserts! (<= waste-type WASTE_CONSTRUCTION) ERR_INVALID_WASTE_TYPE)
    (asserts! (> weight-collected u0) ERR_INVALID_WEIGHT)
    (asserts! (validate-coordinates coordinates) ERR_INVALID_COORDINATES)
    (asserts! (check-vehicle-capacity vehicle-id weight-collected) ERR_CAPACITY_EXCEEDED)
    
    (map-set collections { collection-id: collection-id }
      {
        route-id: route-id,
        vehicle-id: vehicle-id,
        collection-point: collection-point,
        coordinates: coordinates,
        waste-type: waste-type,
        weight-collected: weight-collected,
        volume-collected: volume-collected,
        collection-time: stacks-block-height,
        status: COLLECTION_COMPLETED,
        notes: notes,
        photo-hash: "",
        collector: tx-sender
      }
    )
    
    ;; Update vehicle load
    (update-vehicle-load vehicle-id weight-collected true)
    
    ;; Update global counters
    (var-set next-collection-id (+ collection-id u1))
    (var-set total-waste-collected (+ (var-get total-waste-collected) weight-collected))
    
    ;; Update recycled total if it's recyclable waste
    (if (is-eq waste-type WASTE_RECYCLABLE)
        (var-set total-recycled (+ (var-get total-recycled) weight-collected))
        true)
    
    (ok collection-id)
  )
)

;; Record disposal
(define-public (record-disposal (collection-id uint) (facility-id uint) (disposal-method (string-ascii 100)) (processing-fee uint))
  (let ((disposal-id (var-get next-disposal-id))
        (collection-data (unwrap! (map-get? collections { collection-id: collection-id }) ERR_COLLECTION_NOT_FOUND))
        (facility-data (unwrap! (map-get? disposal-facilities { facility-id: facility-id }) ERR_FACILITY_NOT_FOUND)))
    
    (asserts! (has-permission tx-sender PERM_OPERATOR) ERR_UNAUTHORIZED)
    (asserts! (> (len disposal-method) u3) ERR_INVALID_STATUS)
    
    (let ((waste-weight (get weight-collected collection-data))
          (waste-type (get waste-type collection-data))
          (environmental-impact (calculate-environmental-impact waste-type disposal-method waste-weight))
          (recycling-rate (if (is-eq (get facility-type facility-data) FACILITY_RECYCLING)
                              u95  ;; High recycling rate for recycling facilities
                              u0)))
      
      (map-set disposals { disposal-id: disposal-id }
        {
          collection-id: collection-id,
          facility-id: facility-id,
          waste-type: waste-type,
          weight-disposed: waste-weight,
          disposal-method: disposal-method,
          disposal-time: stacks-block-height,
          processing-fee: processing-fee,
          environmental-impact: environmental-impact,
          recycling-rate: recycling-rate,
          disposal-receipt: "",
          operator: tx-sender
        }
      )
      
      ;; Update facility load
      (match (map-get? disposal-facilities { facility-id: facility-id })
        current-facility
          (map-set disposal-facilities { facility-id: facility-id }
            {
              name: (get name current-facility),
              facility-type: (get facility-type current-facility),
              location: (get location current-facility),
              capacity: (get capacity current-facility),
              current-load: (+ (get current-load current-facility) waste-weight),
              accepted-waste-types: (get accepted-waste-types current-facility),
              processing-rate: (get processing-rate current-facility),
              environmental-rating: (get environmental-rating current-facility),
              operating-hours: (get operating-hours current-facility),
              contact-info: (get contact-info current-facility),
              active: (get active current-facility)
            }
          )
        false
      )
      
      ;; Update vehicle load (reduce after disposal)
      (update-vehicle-load (get vehicle-id collection-data) waste-weight false)
      
      (var-set next-disposal-id (+ disposal-id u1))
      
      (ok disposal-id)
    )
  )
)

;; Complete route
(define-public (complete-route (route-id uint) (total-distance uint))
  (let ((route-data (unwrap! (map-get? collection-routes { route-id: route-id }) ERR_ROUTE_NOT_FOUND)))
    (asserts! (has-permission tx-sender PERM_OPERATOR) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status route-data) ROUTE_ACTIVE) ERR_INVALID_STATUS)
    
    (map-set collection-routes { route-id: route-id }
      {
        name: (get name route-data),
        area: (get area route-data),
        zone: (get zone route-data),
        assigned-vehicle: (get assigned-vehicle route-data),
        estimated-distance: (get estimated-distance route-data),
        estimated-duration: (get estimated-duration route-data),
        collection-points: (get collection-points route-data),
        status: ROUTE_COMPLETED,
        scheduled-date: (get scheduled-date route-data),
        start-time: (get start-time route-data),
        completion-time: (some stacks-block-height),
        created-by: (get created-by route-data),
        active: (get active route-data)
      }
    )
    
    ;; Update assigned vehicle status
    (match (get assigned-vehicle route-data)
      vehicle-id
        (match (map-get? vehicles { vehicle-id: vehicle-id })
          vehicle-data
            (map-set vehicles { vehicle-id: vehicle-id }
              {
                license-plate: (get license-plate vehicle-data),
                vehicle-type: (get vehicle-type vehicle-data),
                capacity: (get capacity vehicle-data),
                current-load: (get current-load vehicle-data),
                fuel-efficiency: (get fuel-efficiency vehicle-data),
                status: VEHICLE_AVAILABLE,
                current-route: none,
                driver: (get driver vehicle-data),
                last-maintenance: (get last-maintenance vehicle-data),
                total-collections: (+ (get total-collections vehicle-data) u1),
                total-distance: (+ (get total-distance vehicle-data) total-distance),
                active: (get active vehicle-data)
              }
            )
          false
        )
      true
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get route details
(define-read-only (get-route (route-id uint))
  (map-get? collection-routes { route-id: route-id })
)

;; Get vehicle details
(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

;; Get facility details
(define-read-only (get-facility (facility-id uint))
  (map-get? disposal-facilities { facility-id: facility-id })
)

;; Get collection record
(define-read-only (get-collection (collection-id uint))
  (map-get? collections { collection-id: collection-id })
)

;; Get disposal record
(define-read-only (get-disposal (disposal-id uint))
  (map-get? disposals { disposal-id: disposal-id })
)

;; Get operator profile
(define-read-only (get-operator (operator-id principal))
  (map-get? operators { operator-id: operator-id })
)

;; Get system statistics
(define-read-only (get-system-stats)
  {
    total-routes: (var-get total-routes),
    total-vehicles: (var-get total-vehicles),
    total-waste-collected: (var-get total-waste-collected),
    total-recycled: (var-get total-recycled),
    recycling-rate: (calculate-recycling-rate (var-get total-waste-collected) (var-get total-recycled)),
    next-route-id: (var-get next-route-id),
    next-vehicle-id: (var-get next-vehicle-id),
    next-facility-id: (var-get next-facility-id),
    next-collection-id: (var-get next-collection-id)
  }
)

;; Get environmental metrics
(define-read-only (get-environmental-summary)
  (let ((total-waste (var-get total-waste-collected))
        (recycled (var-get total-recycled)))
    {
      total-waste-collected: total-waste,
      waste-recycled: recycled,
      waste-landfilled: (- total-waste recycled),
      recycling-rate: (calculate-recycling-rate total-waste recycled),
      diversion-rate: (calculate-recycling-rate total-waste recycled),
      environmental-benefit-score: (if (> total-waste u0)
                                      (/ (* recycled u100) total-waste)
                                      u0)
    }
  )
)

