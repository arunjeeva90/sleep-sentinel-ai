# Sleep Sentinel AI

Privacy-first AI sleep monitoring app that detects snoring, suspected breathing disturbances, wake events, and sleep-quality patterns using on-device audio intelligence -- without ever recording the full night.

## Key Features

- **On-Device AI Processing** - All audio analysis runs locally on the device. No audio is ever sent to any server.
- **Snoring Detection** - Identifies snoring episodes with intensity levels and periodic pattern analysis.
- **Suspected Breathing Disturbance Screening** - Detects silence-to-gasp patterns that may indicate breathing irregularities.
- **Sleep Quality Scoring** - Composite risk scoring with multiple contributing factors.
- **Sleep Timeline Visualization** - Visual timeline of sleep stages, events, and wake periods.
- **Morning Check-in** - Correlates subjective symptoms with detected events.
- **Doctor Report Export** - Generates PDF summaries for healthcare consultations.
- **Trend Tracking** - Weekly and monthly trend analysis of sleep patterns.
- **Demo Mode** - Explore the full UI with sample data before running a real session.

## Privacy Commitment

Sleep Sentinel AI is designed with privacy as the foundational principle:

1. **No Full-Night Recording** - Audio is processed through a 30-second rolling buffer that continuously overwrites old data. Full-night audio files are never created.
2. **On-Device Only** - All AI inference runs locally. No audio data leaves the device.
3. **Snippet Storage is Opt-In** - Short audio clips (max 15 seconds) of detected events are only saved if the user explicitly enables this feature. They are stored encrypted on-device.
4. **Encrypted at Rest** - Any persisted audio snippets are encrypted with AES-256-equivalent encryption.
5. **User Control** - All stored data can be deleted at any time through settings.

For more details, see [docs/privacy.md](docs/privacy.md).

## Architecture Overview

The app follows Clean Architecture with clear separation of concerns:

```
+------------------+     +------------------+     +------------------+
|  Presentation    |     |    Domain        |     |     Data         |
|  (Flutter UI)    |<--->|  (Entities,      |<--->|  (Repositories,  |
|                  |     |   Use Cases)     |     |   Local DB)      |
+------------------+     +------------------+     +------------------+
         |                        |
         v                        v
+------------------+     +------------------+
|   AI Pipeline    |     |    Services      |
| (Audio Capture,  |     | (Foreground,     |
|  Feature Extract,|     |  Permissions,    |
|  Event Detection,|     |  Encryption)     |
|  Risk Scoring)   |     |                  |
+------------------+     +------------------+
```

**AI Pipeline Flow:**
1. Microphone audio feeds into the `RollingAudioBuffer` (30s max)
2. `AudioFeatureExtractor` computes spectral features from 1s windows
3. Event detectors (`SnoreEventDetector`, `GaspChokeEventDetector`, `SilencePauseDetector`, `MovementWakeDetector`, `BreathingDisturbancePatternDetector`) analyze features
4. `RiskScoreEngine` aggregates detected events into a composite risk score
5. Results are stored locally and displayed in the UI

For detailed architecture diagrams, see [docs/architecture_diagrams.md](docs/architecture_diagrams.md).

## Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.24+ (Dart) |
| State Management | Riverpod |
| Navigation | GoRouter |
| Database | Drift (SQLite) |
| Charts | fl_chart |
| AI/ML | TensorFlow Lite (tflite_flutter) |
| Audio | record package |
| PDF Export | pdf package |
| Encryption | Custom AES-equivalent (production: pointycastle) |
| Architecture | Clean Architecture, Repository Pattern |

## Folder Structure

```
lib/
  app/            - App configuration, router, theme setup
  core/           - Theme, constants, shared utilities
  ai/
    audio_capture/    - RollingAudioBuffer, AudioCaptureService
    feature_extraction/ - AudioFeatureExtractor, AudioFeatures
    event_detection/  - Snore, Gasp/Choke, Silence, Movement, Breathing detectors
    risk_scoring/     - RiskScoreEngine, RiskLevel, RiskScoreResult
    models/           - TFLite model infrastructure
  domain/
    entities/     - Core data models (SleepSession, SnoreEvent, etc.)
  data/
    local_db/     - Drift database schema and DAOs
  features/       - Feature-first screen modules
    monitoring/   - Home dashboard, active monitoring, morning check-in
    sleep_report/ - Nightly sleep report
    settings/     - App settings and privacy controls
    trends/       - Weekly/monthly trend analysis
    events/       - Event detail view
    calibration/  - Room noise calibration
    onboarding/   - First-time setup
    profile/      - Health profile
    doctor_export/- PDF report generation
    demo_mode/    - Sample data provider
  services/
    foreground/   - Foreground service management
    permissions/  - Permission handling
    encryption/   - Encrypted snippet storage
  widgets/        - Shared reusable UI components
docs/             - Architecture diagrams, design docs, privacy policy
test/
  ai/             - AI pipeline unit tests
  domain/         - Entity and domain logic tests
  services/       - Service layer tests
  widgets/        - Widget rendering tests
  features/       - Screen-level widget tests
  privacy/        - Privacy invariant verification tests
  integration/    - End-to-end pipeline integration tests
```

## Setup and Development

### Prerequisites

- Flutter SDK 3.24 or later
- Dart SDK 3.5 or later
- Android Studio or VS Code with Flutter extensions
- Android SDK (for Android builds)

### Getting Started

```bash
# Clone the repository
git clone <repository-url>
cd sleep-sentinel-ai

# Install dependencies
flutter pub get

# Verify setup
flutter doctor

# Run the app in debug mode
flutter run

# Build APK
flutter build apk --debug
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test categories
flutter test test/ai/           # AI pipeline tests
flutter test test/privacy/      # Privacy invariant tests
flutter test test/widgets/      # Widget tests
flutter test test/integration/  # Integration tests

# Run with coverage
flutter test --coverage

# Run static analysis
flutter analyze
```

### Test Categories

- **AI Pipeline Tests** (`test/ai/`) - Unit tests for RollingAudioBuffer, AudioFeatureExtractor, event detectors, and RiskScoreEngine
- **Privacy Tests** (`test/privacy/`) - Verify 30s buffer limit, disabled-by-default snippets, 15s snippet max, no full-night storage, buffer cleared on stop
- **Widget Tests** (`test/widgets/`) - UI component rendering tests for SleepMetricCard, RiskLevelBadge, SnoreIntensityGraph, SleepTimelineChart
- **Feature Tests** (`test/features/`) - Screen-level tests for Home Dashboard, Sleep Report, Settings
- **Integration Tests** (`test/integration/`) - End-to-end monitoring pipeline flow
- **Domain Tests** (`test/domain/`) - Entity validation and domain model tests
- **Service Tests** (`test/services/`) - EncryptedSnippetStorage and service layer tests

## Screenshots

<!-- Screenshots will be added after the first production build -->
| Home Dashboard | Sleep Report | Monitoring |
|:-:|:-:|:-:|
| *Coming soon* | *Coming soon* | *Coming soon* |

| Settings | Trends | Doctor Export |
|:-:|:-:|:-:|
| *Coming soon* | *Coming soon* | *Coming soon* |

## Contributing

Contributions are welcome! Please ensure:

1. All code follows the existing architecture patterns (Clean Architecture, feature-first structure)
2. Privacy invariants are maintained (never store full-night audio, buffer max 30s, snippets max 15s and disabled by default)
3. Medical safety language is used (screening, not diagnosis)
4. All tests pass before submitting (`flutter test && flutter analyze`)
5. New features include appropriate test coverage

See [docs/design.md](docs/design.md) for detailed design decisions and [docs/medical_safety.md](docs/medical_safety.md) for medical language guidelines.

## Medical Disclaimer

**Sleep Sentinel AI is NOT a medical device.** It is a screening and informational tool only.

- This app does NOT provide medical diagnoses
- Results are NOT a substitute for professional medical advice, diagnosis, or treatment
- If you suspect you have a sleep disorder (including sleep apnea), please consult a qualified healthcare professional
- Do not make medical decisions based solely on this app's output
- Always seek the advice of your physician or other qualified health provider with any questions about a medical condition

The risk scores and event detections presented by this app are algorithmic estimates based on audio patterns. They have NOT been clinically validated and should be interpreted with appropriate caution.

## License

<!-- License to be determined -->
This project's license will be specified here once determined.
