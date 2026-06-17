# Sleep Sentinel AI - Design Specification

## 1. Architecture Overview

Sleep Sentinel AI follows Clean Architecture principles with clear separation between layers. The architecture is organized feature-first within each layer.

### 1.1 Architecture Layers

```
┌─────────────────────────────────────────────┐
│            Presentation Layer                │
│   (Screens, Widgets, State Management)      │
├─────────────────────────────────────────────┤
│             Domain Layer                    │
│   (Entities, Use Cases, Repositories)       │
├─────────────────────────────────────────────┤
│              Data Layer                     │
│   (Repository Impl, Data Sources, DTOs)     │
├─────────────────────────────────────────────┤
│               AI Layer                      │
│   (Models, Detectors, Feature Extraction)   │
├─────────────────────────────────────────────┤
│            Services Layer                   │
│   (Audio, Storage, Platform Services)       │
└─────────────────────────────────────────────┘
```

### 1.2 Dependency Rule

Dependencies point inward only:
- Presentation depends on Domain
- Data depends on Domain (implements repository interfaces)
- AI depends on Domain (for entity definitions)
- Services depends on nothing (pure platform abstraction)
- Domain depends on nothing (pure Dart, no Flutter imports)

---

## 2. Folder Structure

```
/lib
├── /app                    # App initialization, routing, DI setup
│   ├── app.dart
│   ├── router.dart
│   └── injection.dart
├── /core                   # Shared utilities, constants, extensions
│   ├── /constants
│   ├── /extensions
│   ├── /errors
│   ├── /utils
│   └── /theme
├── /features               # Feature-first presentation modules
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
├── /domain                 # Business entities and use case interfaces
│   ├── /entities
│   ├── /repositories
│   ├── /usecases
│   └── /value_objects
├── /data                   # Data layer implementation
│   ├── /database           # Drift/SQLite schema and DAOs
│   ├── /repositories       # Repository implementations
│   ├── /models             # DTOs and data transfer objects
│   └── /mappers            # Entity <-> DTO mappers
├── /ai                     # AI/ML processing pipeline
│   ├── /models             # TFLite model loading and inference
│   ├── /detectors          # Event detection algorithms
│   ├── /features           # Audio feature extraction
│   ├── /pipeline           # Processing pipeline orchestration
│   └── /scoring            # Risk score calculation
├── /services               # Platform services abstraction
│   ├── /audio              # Audio capture and processing
│   ├── /storage            # Encrypted file storage
│   ├── /notifications      # Local notifications
│   ├── /pdf                # PDF report generation
│   └── /permissions        # Permission handling
├── /visualization          # Charts and data visualization
│   ├── /charts
│   ├── /painters           # CustomPainter implementations
│   └── /animations
└── /widgets                # Shared reusable widgets
    ├── /cards
    ├── /buttons
    ├── /indicators
    └── /dialogs
```

---

## 3. Audio Pipeline Design

### 3.1 Audio Capture Configuration

| Parameter | Value | Rationale |
|-----------|-------|-----------|
| Sample Rate | 16,000 Hz (16kHz) | Sufficient for speech/snoring analysis, low power |
| Channels | Mono (1 channel) | Reduces processing load, sufficient for detection |
| Format | PCM (16-bit signed integer) | Uncompressed for accurate analysis |
| Window Size | 1 second (16,000 samples) | Good frequency resolution for snoring (40-500 Hz) |
| Hop Size | 0.5 seconds (8,000 samples) | 50% overlap for smooth detection |
| Rolling Buffer | 30 seconds maximum | Privacy constraint: no long-term audio storage |

### 3.2 Audio Pipeline Flow

```
Microphone Input (16kHz mono PCM)
        │
        ▼
┌─────────────────────┐
│   Rolling Buffer    │  ← Max 30 seconds
│   (Ring Buffer)     │
└─────────────────────┘
        │
        ▼ (1s windows, 0.5s hop)
┌─────────────────────┐
│  Feature Extraction │
│  - RMS Energy       │
│  - Peak Amplitude   │
│  - ZCR              │
│  - Spectral Centroid│
│  - Spectral Rolloff │
│  - Band Energy      │
│  - Mel Spectrogram* │
│  - MFCC*           │
└─────────────────────┘
        │
        ▼
┌─────────────────────┐
│   Event Detectors   │  ← Parallel processing
│   (All running)     │
└─────────────────────┘
        │
        ▼
┌─────────────────────┐
│  Event Aggregation  │
│  & State Machine    │
└─────────────────────┘
        │
        ▼
┌─────────────────────┐
│   Session Storage   │  ← Events only, not raw audio
│   (SQLite/Drift)    │
└─────────────────────┘
        │
        ▼ (optional, if user opted in)
┌─────────────────────┐
│  Snippet Extraction │  ← Max 15s, encrypted
│  (Event-triggered)  │
└─────────────────────┘
```

*Mel Spectrogram and MFCC are placeholders for future ML model input.

### 3.3 Rolling Buffer Implementation

```dart
class RollingAudioBuffer {
  static const int maxDurationSeconds = 30;
  static const int sampleRate = 16000;
  static const int maxSamples = maxDurationSeconds * sampleRate; // 480,000

  // Circular buffer implementation
  // - New audio overwrites oldest data
  // - Never grows beyond 30 seconds
  // - Provides window extraction for feature computation
  // - Supports snippet extraction for event capture (max 15s)
}
```

---

## 4. Feature Extraction

### 4.1 Time-Domain Features

| Feature | Description | Use |
|---------|-------------|-----|
| RMS Energy | Root mean square of audio samples | Overall loudness, silence detection |
| Peak Amplitude | Maximum absolute sample value in window | Sudden sounds, gasps |
| Zero Crossing Rate (ZCR) | Rate of sign changes in signal | Speech vs. noise discrimination |

### 4.2 Frequency-Domain Features

| Feature | Description | Use |
|---------|-------------|-----|
| Spectral Centroid | Weighted mean of frequencies | Brightness of sound, snore characterization |
| Spectral Rolloff | Frequency below which 85% energy concentrated | Sound type classification |
| Band Energy | Energy in specific frequency bands | Snoring (40-500Hz), breathing (200-2000Hz) |

### 4.3 Advanced Features (Placeholder)

| Feature | Description | Status |
|---------|-------------|--------|
| Mel Spectrogram | Time-frequency representation on mel scale | Placeholder for CNN models |
| MFCC | Mel-frequency cepstral coefficients | Placeholder for audio classification models |

### 4.4 Feature Vector Format

Each 1-second window produces a feature vector:
```dart
class AudioFeatureVector {
  final double rms;
  final double peakAmplitude;
  final double zcr;
  final double spectralCentroid;
  final double spectralRolloff;
  final List<double> bandEnergies; // Configurable bands
  final DateTime timestamp;
  final int windowIndex;
}
```

---

## 5. Event Detection System

### 5.1 Detector Architecture

Each detector implements a common interface:
```dart
abstract class EventDetector<T extends AudioEvent> {
  String get detectorId;
  double get confidenceThreshold;
  
  List<T> process(AudioFeatureVector features, DetectorState state);
  void reset();
}
```

### 5.2 SnoreEventDetector
- **Input:** Spectral features, band energy (40-500Hz), periodicity
- **Logic:** Identifies quasi-periodic broadband sounds in snoring frequency range
- **Output:** SnoreEvent with intensity classification
- **Confidence threshold:** 0.7 (configurable)

### 5.3 GaspChokeEventDetector
- **Input:** Peak amplitude, RMS energy, spectral features
- **Logic:** Detects sudden high-energy inspiratory sounds following silence
- **Output:** AudioEvent tagged as gasp/choke
- **Confidence threshold:** 0.8 (higher to reduce false positives)

### 5.4 SilencePauseDetector
- **Input:** RMS energy, ambient noise baseline
- **Logic:** Identifies periods where audio drops significantly below expected breathing level
- **Parameters:** Minimum silence duration (10s), noise floor calibration
- **Output:** Silence period with duration

### 5.5 MovementWakeDetector
- **Input:** Broadband energy, ZCR, sudden changes in audio environment
- **Logic:** Detects rustling, sudden environmental changes, voice
- **Output:** WakeEvent with type classification

### 5.6 BreathingDisturbancePatternDetector
- **Input:** Outputs from SilencePauseDetector and GaspChokeEventDetector
- **Logic:** Correlates silence periods followed by gasps/chokes to identify suspected breathing disturbance patterns
- **Output:** SuspectedBreathingDisturbance with severity

### 5.7 SleepWakeEstimator
- **Input:** All audio features over time, movement events, environmental audio stability
- **Logic:** Estimates sleep/wake state transitions using audio environment characteristics
- **Output:** Sleep state timeline (awake, light sleep estimate, deep sleep estimate)

### 5.8 RiskScoreEngine
- **Input:** All events from a session, morning check-in data, user profile
- **Logic:** Weighted combination of:
  - Suspected disturbance count per hour (weight: 0.30)
  - Snoring burden percentage (weight: 0.20)
  - Maximum snore intensity (weight: 0.10)
  - Disturbance clustering patterns (weight: 0.15)
  - Wake count (weight: 0.10)
  - Morning symptom severity (weight: 0.15)
- **Output:** Risk level (Low / Moderate / High) with score breakdown
- **Transparency:** Users can see exactly which factors contributed to their score

---

## 6. Storage Design

### 6.1 Database (SQLite/Drift)

**Tables:**
- `user_profiles` - User health information
- `sleep_sessions` - Individual monitoring sessions
- `audio_events` - All detected events
- `morning_check_ins` - Self-reported data
- `nightly_reports` - Generated report data
- `app_settings` - Application configuration
- `model_metadata` - AI model versioning info
- `snippet_metadata` - References to encrypted audio files

**Relationships:**
- SleepSession 1:N AudioEvents
- SleepSession 1:1 MorningCheckIn
- SleepSession 1:1 NightlyReport
- AudioEvent 1:0..1 SnippetMetadata

### 6.2 Encrypted Snippet Storage

```
/app_data/
├── /database/
│   └── sleep_sentinel.db     # Drift/SQLite database
├── /snippets/                 # Encrypted audio snippets
│   ├── {event_id}.enc        # AES-256 encrypted PCM
│   └── ...
├── /models/                   # TFLite model files
│   ├── snore_detector_v1.tflite
│   └── ...
└── /exports/                  # Generated PDF reports
    └── ...
```

**Encryption:**
- Algorithm: AES-256-GCM
- Key derivation: PBKDF2 from user-provided or device-generated key
- Each snippet encrypted independently
- Key stored in Android Keystore

### 6.3 Data Retention

- Default retention: 90 days for sessions and events
- Snippets follow separate retention (30 days default)
- User can configure retention period
- Automatic cleanup job on app start
- Manual "delete all data" option

---

## 7. Privacy Architecture

### 7.1 Privacy by Design Principles

1. **Data Minimization:** Only extract and store what is needed for detection
2. **Purpose Limitation:** Audio used only for sleep event detection
3. **Storage Limitation:** Automatic retention and cleanup
4. **Integrity:** Encrypted storage for sensitive data
5. **Transparency:** User can see exactly what is stored and why

### 7.2 Audio Lifecycle

```
Capture → Buffer (30s max) → Extract Features → Discard Raw Audio
                                      │
                                      ▼
                              Store Feature Vectors
                              & Detected Events
                                      │
                                      ▼ (only if user opted in AND event detected)
                              Extract Snippet (max 15s)
                              → Encrypt → Store
```

### 7.3 Privacy Controls

- Microphone indicator always visible during monitoring
- Snippet storage explicitly opt-in (disabled by default)
- One-tap delete all data
- Per-session data visible in privacy dashboard
- Export all data in standard format

---

## 8. State Management

### 8.1 Approach

- **Riverpod** for dependency injection and state management
- Providers organized by feature
- AsyncNotifier for async state (database, AI processing)
- StateNotifier for complex UI state
- StreamProvider for real-time audio monitoring data

### 8.2 Key State Flows

- **Monitoring:** StreamProvider from audio service, StateNotifier for session state
- **Reports:** FutureProvider with family for session-specific reports
- **Settings:** StateNotifierProvider with persistence

---

## 9. PDF Report Generation

### 9.1 Approach

- Local PDF generation using `pdf` package
- Charts rendered as images and embedded
- Medical disclaimers in header and footer
- Doctor-friendly formatting with clear data tables

### 9.2 Report Sections

1. Patient information (from UserProfile)
2. Date range and session count
3. Summary statistics
4. Risk score trend chart
5. Nightly breakdown table
6. Event frequency charts
7. Morning check-in correlations
8. Medical disclaimer footer

---

## 10. Error Handling Strategy

### 10.1 Error Types

- **AudioCaptureError:** Microphone access issues
- **ModelLoadError:** TFLite model file issues
- **StorageError:** Database or file system issues
- **ProcessingError:** Feature extraction or detection failures
- **ExportError:** PDF generation or sharing failures

### 10.2 Recovery Strategy

- Audio interruptions: automatic resume after 5-second delay
- Model load failure: fall back to rule-based detection
- Storage errors: retry with exponential backoff, notify user
- Processing errors: skip window, log error, continue monitoring
- Graceful degradation: app remains functional even if individual components fail
