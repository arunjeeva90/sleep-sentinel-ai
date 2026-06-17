# Sleep Sentinel AI - Architecture and Design Documentation

## System Overview

Sleep Sentinel AI is built with Flutter using Clean Architecture principles. The app processes audio in real-time on-device, detects sleep-related events, and presents screening-level insights to users.

## Architecture Layers

### Presentation Layer (Flutter UI)
- Feature-first organization
- Riverpod for state management
- GoRouter for navigation
- Responsive design with dark/light themes
- Real-time monitoring visualization

### Domain Layer (Pure Dart)
- Business entities (SleepSession, AudioEvent, etc.)
- Repository interfaces (abstract contracts)
- Use cases (single-responsibility business operations)
- Value objects (RiskLevel, SnoreIntensity, SleepState)
- No Flutter or package dependencies

### Data Layer
- SQLite database via Drift ORM
- Repository implementations
- DTOs and entity mappers
- Encrypted file storage for audio snippets
- Data retention and cleanup

### AI Layer
- Audio feature extraction (time-domain and frequency-domain)
- Event detection algorithms
- TFLite model inference
- Risk score calculation
- Processing pipeline orchestration

### Services Layer
- Audio capture (platform microphone access)
- Encrypted storage
- Local notifications
- PDF generation
- Permission management

## Audio Processing Pipeline

### Capture
- 16kHz sample rate, mono, 16-bit PCM
- Continuous capture during monitoring session
- Data flows into 30-second circular buffer

### Feature Extraction
Each 1-second window (with 0.5s hop) produces:
- RMS energy (overall loudness)
- Peak amplitude (sudden sounds)
- Zero Crossing Rate (signal characteristics)
- Spectral centroid (sound brightness)
- Spectral rolloff (frequency distribution)
- Band energy (energy in specific frequency ranges)

### Event Detection
Multiple detectors run in parallel on extracted features:
- SnoreEventDetector: periodic broadband patterns in 40-500Hz
- GaspChokeEventDetector: sudden high-energy sounds after silence
- SilencePauseDetector: extended low-energy periods
- MovementWakeDetector: broadband energy changes
- BreathingDisturbancePatternDetector: silence + gasp correlation
- SleepWakeEstimator: audio environment stability analysis

### Risk Scoring
Weighted combination of detected patterns:
- Suspected disturbance count (30%)
- Snoring burden percentage (20%)
- Maximum snore intensity (10%)
- Disturbance clustering (15%)
- Wake count (10%)
- Morning symptom report (15%)

## Data Storage

### Database (SQLite/Drift)
- User profiles and settings
- Sleep sessions with all detected events
- Morning check-in responses
- Generated reports and trend data
- Model metadata and versioning

### File Storage
- Encrypted audio snippets (AES-256-GCM)
- TFLite model files
- Generated PDF reports
- All stored in app-private directory

## Security Architecture

- Database encryption at rest
- Audio snippets individually encrypted (AES-256-GCM)
- Encryption keys stored in Android Keystore
- No plaintext audio on disk at any time
- Automatic data retention enforcement

## State Management

Riverpod provider hierarchy:
1. Service providers (audio, storage, notifications)
2. Repository providers (depend on services)
3. Use case providers (depend on repositories)
4. Feature providers (depend on use cases)
5. UI state providers (depend on feature providers)

## Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Architecture | Clean Architecture | Testability, separation of concerns |
| State Management | Riverpod | Type-safe, testable, good async support |
| Database | Drift (SQLite) | Type-safe, reactive, good Flutter integration |
| ML Runtime | TFLite | On-device, performant, industry standard |
| Charts | fl_chart / CustomPainter | Customizable, performant |
| PDF | pdf package | Local generation, no server needed |
| Routing | GoRouter | Declarative, deep linking support |
| Audio | Platform channels | Direct microphone access for buffer control |

## Error Handling

- Domain failures modeled as sealed classes
- Audio interruptions: automatic retry after 5s
- Model load failures: fall back to rule-based detection
- Storage errors: retry with backoff, notify user
- Never crash during monitoring session
