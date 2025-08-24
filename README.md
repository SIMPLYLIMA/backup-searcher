# Backup Searcher

A decentralized smart contract platform for tracking, discovering, and managing backup metadata across a distributed network.

## Overview

Backup Searcher provides a secure, transparent mechanism for users to register, search, and manage backup information using blockchain technology. By leveraging the immutability and decentralization of the Stacks blockchain, users can confidently track and discover backup resources.

### Key Features
- Decentralized backup metadata registration
- Tag-based backup discovery
- Secure, owner-controlled backup management
- Immutable backup records
- Flexible backup information tracking

## Architecture

```mermaid
graph TD
    A[User] --> |Registers| B[Backup Metadata]
    B --> |Contains| C[Name]
    B --> |Contains| D[Description]
    B --> |Contains| E[Size]
    B --> |Contains| F[Hash]
    B --> |Contains| G[Tags]
    A --> |Searches| H[Backup Index]
    H --> |Retrieves| B
```

### Core Components
- **Backups**: Metadata storage for individual backup entries
- **Backup Searches**: Tag-based search index for discovering backups
- **Access Control**: Owner-based management of backup entries

## Getting Started

### Prerequisites
- Clarinet
- Stacks blockchain wallet
- Development environment for Clarity

### Basic Usage

1. Register a backup:
```clarity
(contract-call? .backup-searcher register-backup 
    "Monthly Project Backup"       ;; Name
    "Comprehensive project files"  ;; Description
    u1024000                       ;; Size in bytes
    "sha256-hash-of-backup"        ;; Hash
    (list "projects" "monthly")    ;; Tags
)
```

2. Search backups by tag:
```clarity
(contract-call? .backup-searcher search-backups-by-tag "projects")
```

3. Remove your backup:
```clarity
(contract-call? .backup-searcher remove-backup u1) ;; Backup ID
```

## Function Reference

### Backup Management

```clarity
(register-backup 
    (name (string-ascii 100)) 
    (description (string-ascii 500))
    (size-bytes uint)
    (hash (string-ascii 64))
    (tags (list 10 (string-ascii 50)))
)

(remove-backup (backup-id uint))
```

### Read-Only Functions

```clarity
(get-backup (backup-id uint))
(search-backups-by-tag (tag (string-ascii 50)))
```

## Development

### Testing
1. Clone the repository
2. Install Clarinet
3. Run `clarinet test` to execute test suite
4. Use `clarinet console` for interactive testing

### Local Development
1. Set up local Clarinet chain
2. Deploy contracts using `clarinet deploy`
3. Interact with contracts through the console or API

## Security Considerations

### Permissions
- Only backup owners can remove their backups
- Immutable backup registration process
- Tag-based search with reasonable limits

### Known Limitations
- Maximum of 10 tags per backup
- Search results limited to 100 backup IDs per tag
- External storage of actual backup files

### Best Practices
- Use unique, descriptive tags
- Include comprehensive backup metadata
- Verify backup integrity before registration
- Regularly review and manage backup entries