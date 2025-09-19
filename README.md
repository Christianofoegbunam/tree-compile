# Tree Compile

A blockchain-based platform for tracking, incentivizing, and supporting global reforestation efforts through transparent and verifiable tree planting initiatives.

## Overview

Tree Compile leverages blockchain technology to create a decentralized ecosystem for environmental conservation. The platform provides:

- Immutable tree planting records
- Community-driven reforestation projects
- Carbon offset tracking
- Transparent project funding
- Global environmental impact measurement

## Architecture

The Tree Compile platform is built around a core smart contract that manages planter profiles, tree planting records, and reforestation projects.

```mermaid
graph TD
    A[Planter Registration] --> B[Planter Profile]
    B --> C[Log Tree Plantings]
    B --> D[Join Projects]
    C --> E[Update Project Progress]
    D --> E
    E --> F[Carbon Offset Calculation]
    G[Project Creation] --> H[Active Projects]
    H --> D
```

### Core Components

1. **Planter Management**: Handles planter registration and profile tracking
2. **Tree Planting Records**: Records and validates individual tree planting activities
3. **Reforestation Project System**: Manages creation, participation, and completion of environmental projects
4. **Carbon Impact Tracking**: Monitors and calculates environmental contributions

## Contract Documentation

### tree-tracking.clar

The main contract handling core functionality of the Tree Compile platform.

#### Key Features

- Planter registration and profile management
- Tree planting logging with species validation
- Reforestation project creation and management
- Project participation tracking
- Carbon offset calculation

#### Access Control

- Planters can register, log tree plantings, and join projects
- Project creators can manage their initiatives
- Contract owner can add new tree species

## Getting Started

### Prerequisites

- Clarinet
- Stacks wallet for interaction

### Installation

1. Clone the repository
2. Install dependencies with Clarinet
3. Deploy contracts to the Stacks network

### Basic Usage

```clarity
;; Register a new planter
(contract-call? .tree-tracking register-planter "EcoWarrior")

;; Log a tree planting
(contract-call? .tree-tracking log-tree-planting "oak" "45.6789,-122.3456" u50 none)

;; Create a reforestation project
(contract-call? .tree-tracking create-reforestation-project 
    "Urban Forest Restoration" 
    "Reforest downtown green spaces" 
    u100 u130 u500 u1000 u10000)

;; Join a reforestation project
(contract-call? .tree-tracking join-reforestation-project u1)
```

## Function Reference

### Public Functions

#### `register-planter`
```clarity
(define-public (register-planter (name (string-utf8 50))))
```
Creates a new planter profile.

#### `log-tree-planting`
```clarity
(define-public (log-tree-planting 
    (tree-species (string-utf8 20)) 
    (location-coordinates (string-utf8 100)) 
    (carbon-offset uint) 
    (notes (optional (string-utf8 200)))))
```
Records a new tree planting activity.

#### `create-reforestation-project`
```clarity
(define-public (create-reforestation-project 
    (name (string-utf8 100)) 
    (description (string-utf8 500))
    (start-date uint)
    (end-date uint)
    (tree-goal uint)
    (min-carbon-offset uint)
    (funding-goal uint)))
```
Creates a new reforestation project.

#### `join-reforestation-project`
```clarity
(define-public (join-reforestation-project (project-id uint)))
```
Joins an existing reforestation project.

### Read-Only Functions

#### `get-planter-profile`
```clarity
(define-read-only (get-planter-profile (planter principal)))
```
Retrieves planter profile information.

#### `get-tree-planting`
```clarity
(define-read-only (get-tree-planting (planting-id uint) (planter principal)))
```
Retrieves details of a specific tree planting.

#### `get-reforestation-project`
```clarity
(define-read-only (get-reforestation-project (project-id uint)))
```
Retrieves details of a specific reforestation project.

## Development

### Testing

Run tests using Clarinet:

```bash
clarinet test
```

### Local Development

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```bash
clarinet deploy
```

## Security Considerations

### Limitations

- One tree planting record per transaction
- Project participation requires active planter profile
- Project funding and carbon offset goals are fixed at creation

### Best Practices

1. Verify project parameters before participation
2. Ensure accurate geolocation and species data
3. Monitor project timelines and goals
4. Verify transaction success for all operations

### Data Validation

- Tree species must be pre-approved
- Carbon offset must be a positive value
- Project dates must be logical and in the future
- Planter name length is limited to 50 characters