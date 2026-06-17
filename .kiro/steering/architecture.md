# Code Architecture - Sleep Sentinel AI

## Architecture Pattern

Sleep Sentinel AI follows **Clean Architecture** with feature-first organization within the presentation layer. Dependencies flow inward: Presentation -> Domain <- Data/AI/Services.

## Layer Definitions

### 1. Domain Layer (`/lib/domain/`)

The innermost layer containing pure Dart business logic with zero external dependencies.

- **Entities**: Core business objects (UserProfile, SleepSession, AudioEvent, etc.)
- **Repositories**: Abstract interfaces defining data contracts
- **Use Cases**: Single-responsibility business operations
- **Value Objects**: Immutable domain primitives (RiskLevel, SnoreIntensity, SleepState)

Rules:
- No Flutter imports
- No third-party package dependencies
- No I/O operations
- Pure functions where possible
- Immutable data classes (use `freezed` or manual implementation)

### 2. Data Layer (`/lib/data/`)

Implements domain repository interfaces with concrete storage mechanisms.

- **Database**: Drift/SQLite schema definitions and DAOs
- **Repositories**: Concrete implementations of domain repository interfaces
- **Models**: DTOs for database/serialization (separate from domain entities)
- **Mappers**: Bidirectional conversion between entities and DTOs

Rules:
- Depends only on Domain layer (implements its interfaces)
- All database access through DAOs
- Mappers are pure functions
- Error handling wraps infrastructure exceptions into domain failures

### 3. Presentation Layer (`/lib/features/`)

Feature-first organization where each feature module contains its own screens, widgets, and state management.

Structure per feature:
```
/features/monitoring/
├── /screens/        # Full-page widgets
├── /widgets/        # Feature-specific widgets
├── /providers/      # Riverpod providers and notifiers
└── /models/         # View models (UI-specific state)
```

Rules:
- Each feature is self-contained
- Cross-feature communication through domain use cases
- State management via Riverpod (providers, notifiers)
- No direct database access

### 4. AI Layer (`/lib/ai/`)

Contains all machine learning and signal processing logic.

- **Models**: TFLite model loading and inference wrappers
- **Detectors**: Event detection algorithm implementations
- **Features**: Audio feature extraction (RMS, ZCR, spectral, etc.)
- **Pipeline**: Orchestration of capture -> extract -> detect flow
- **Scoring**: Risk score calculation engine

Rules:
- Depends on Domain for entity definitions
- No UI dependencies
- Stateless where possible (state managed by pipeline orchestrator)
- Each detector implements the `EventDetector` interface
- Feature extractors are pure functions

### 5. Services Layer (`/lib/services/`)

Platform abstraction layer for system-level operations.

- **Audio**: Microphone capture, buffer management
- **Storage**: Encrypted file operations
- **Notifications**: Local notification scheduling
- **PDF**: Report document generation
- **Permissions**: Runtime permission handling

Rules:
- Thin wrappers around platform capabilities
- Exposes abstract interfaces (allows testing with mocks)
- No business logic
- Handles platform-specific error conditions

### 6. App Layer (`/lib/app/`)

Application bootstrap and configuration.

- `app.dart`: MaterialApp configuration
- `router.dart`: GoRouter route definitions
- `injection.dart`: Riverpod provider overrides, DI setup

### 7. Core Layer (`/lib/core/`)

Shared utilities used across all layers.

- **Constants**: App-wide constants, magic numbers, configuration
- **Extensions**: Dart/Flutter extension methods
- **Errors**: Domain failure types and error handling utilities
- **Utils**: Date formatting, validators, converters
- **Theme**: Color palette, typography, spacing definitions

## Folder Structure

```
/lib
├── /app
│   ├── app.dart
│   ├── router.dart
│   └── injection.dart
├── /core
│   ├── /constants
│   ├── /extensions
│   ├── /errors
│   ├── /utils
│   └── /theme
├── /features
│   ├── /onboarding
│   ├── /health_profile
│   ├── /home_dashboard
│   ├── /monitoring
│   ├── /room_calibration
│   ├── /morning_checkin
│   ├── /sleep_report
│   ├── /trends
│   ├── /event_details
│   ├── /settings
│   └── /doctor_report
├── /domain
│   ├── /entities
│   ├── /repositories
│   ├── /usecases
│   └── /value_objects
├── /data
│   ├── /database
│   ├── /repositories
│   ├── /models
│   └── /mappers
├── /ai
│   ├── /models
│   ├── /detectors
│   ├── /features
│   ├── /pipeline
│   └── /scoring
├── /services
│   ├── /audio
│   ├── /storage
│   ├── /notifications
│   ├── /pdf
│   └── /permissions
├── /visualization
│   ├── /charts
│   ├── /painters
│   └── /animations
└── /widgets
    ├── /cards
    ├── /buttons
    ├── /indicators
    └── /dialogs
```

## Dependency Injection

Use Riverpod for DI:
- Services registered as providers
- Repositories depend on database/services providers
- Use cases depend on repository providers
- Feature providers depend on use case providers
- Override providers in tests for mocking

## Naming Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Entities | PascalCase noun | `SleepSession` |
| Repositories | PascalCase + Repository | `SleepSessionRepository` |
| Use Cases | PascalCase + verb phrase | `GetNightlyReport` |
| Providers | camelCase + Provider suffix | `sleepSessionRepositoryProvider` |
| Screens | PascalCase + Screen | `MonitoringScreen` |
| Widgets | PascalCase descriptive | `RiskLevelBadge` |
| Database tables | snake_case plural | `sleep_sessions` |
| File names | snake_case | `sleep_session_repository.dart` |

## Import Conventions

- Use package imports (`package:sleep_sentinel_ai/...`)
- Order: dart, flutter, packages, project
- No relative imports between layers
- Each layer exports via barrel files where practical
