# Sleep Sentinel AI - Implementation Tasks

## Phase 1: Foundation and Documentation
- [ ] Create project specification documents (requirements, design, tasks)
- [ ] Create steering files for development guidance
- [ ] Create documentation (privacy, medical safety, AI model card, validation plan, UI design system, architecture diagrams)
- [ ] Set up project repository structure

## Phase 2: Project Setup and Core Infrastructure
- [ ] Initialize Flutter project with proper package structure
- [ ] Configure project dependencies (pubspec.yaml)
- [ ] Set up folder structure (/lib/app, /lib/core, /lib/features, /lib/domain, /lib/data, /lib/ai, /lib/services, /lib/visualization, /lib/widgets)
- [ ] Configure linting rules and analysis options
- [ ] Set up Riverpod dependency injection
- [ ] Create app theme (dark mode with deep navy #0A1128, soft blue #1B2838, violet #6C63FF, cyan #00BCD4, amber #FFC107, red #FF5252)
- [ ] Create core constants, error types, and utility classes
- [ ] Set up routing (GoRouter)
- [ ] Create base widget classes and common components

## Phase 3: Domain Layer
- [ ] Define core entities: UserProfile, SleepSession, AudioEvent
- [ ] Define event entities: SnoreEvent, SuspectedBreathingDisturbance, WakeEvent, MovementEvent
- [ ] Define assessment entities: MorningCheckIn, NightlySleepReport, TrendSummary
- [ ] Define configuration entities: AppSettings, EventSnippetMetadata, ModelMetadata
- [ ] Define AI entities: ModelInferenceResult, DoctorReport
- [ ] Create repository interfaces (abstract classes)
- [ ] Define use case interfaces for each feature area
- [ ] Create value objects (RiskLevel, SnoreIntensity, SleepState, etc.)

## Phase 4: Data Layer
- [ ] Set up Drift/SQLite database configuration
- [ ] Create database tables matching domain entities
- [ ] Implement DAOs for each table
- [ ] Create DTO classes and entity mappers
- [ ] Implement repository classes (SleepSessionRepository, AudioEventRepository, etc.)
- [ ] Set up encrypted snippet file storage
- [ ] Implement data retention and cleanup logic
- [ ] Create database migration strategy

## Phase 5: Audio Services and Feature Extraction
- [ ] Implement audio capture service (16kHz mono PCM)
- [ ] Create rolling buffer (30-second max circular buffer)
- [ ] Implement RMS energy extraction
- [ ] Implement peak amplitude extraction
- [ ] Implement Zero Crossing Rate (ZCR)
- [ ] Implement spectral centroid calculation
- [ ] Implement spectral rolloff calculation
- [ ] Implement band energy calculation
- [ ] Create mel spectrogram placeholder
- [ ] Create MFCC placeholder
- [ ] Implement AudioFeatureVector class
- [ ] Create audio processing pipeline orchestrator
- [ ] Implement event snippet extraction (max 15s, opt-in)

## Phase 6: Event Detection and AI
- [ ] Implement base EventDetector interface
- [ ] Implement SnoreEventDetector (spectral analysis, periodicity)
- [ ] Implement GaspChokeEventDetector (sudden energy after silence)
- [ ] Implement SilencePauseDetector (RMS below threshold for duration)
- [ ] Implement MovementWakeDetector (broadband energy changes)
- [ ] Implement BreathingDisturbancePatternDetector (silence + gasp correlation)
- [ ] Implement SleepWakeEstimator (audio environment stability)
- [ ] Implement RiskScoreEngine (weighted factor combination)
- [ ] Create model loading and inference service (TFLite)
- [ ] Implement model metadata tracking and versioning

## Phase 7: UI - Core Screens
- [ ] Implement Onboarding flow (welcome, privacy consent, permissions, disclaimer)
- [ ] Implement Health Profile screen (age, BMI, conditions)
- [ ] Implement Home Dashboard (last night summary, risk trend, quick start)
- [ ] Implement Monitoring screen (real-time visualization, event counts, privacy indicator)
- [ ] Implement Room Calibration screen (ambient noise, mic placement)
- [ ] Implement Morning Check-in screen (quality rating, symptoms, notes)
- [ ] Implement Settings screen (snippet toggle, sensitivity, data management)

## Phase 8: UI - Reports and Visualization
- [ ] Implement Sleep Report screen (timeline, events, metrics, risk score)
- [ ] Implement Trends screen (multi-day charts, correlations)
- [ ] Implement Event Details screen (snippet player, confidence, context)
- [ ] Implement Doctor Report Export screen (date range, PDF generation)
- [ ] Create SleepTimelineChart widget (fl_chart or CustomPainter)
- [ ] Create SnoreIntensityGraph widget
- [ ] Create RiskScoreTrendChart widget
- [ ] Create SleepMetricCard widget
- [ ] Create RiskLevelBadge widget
- [ ] Implement PDF report generation with embedded charts
- [ ] Create visualization animations (monitoring pulse, transitions)

## Phase 9: Integration, Testing, and Polish
- [ ] Integration testing for full monitoring flow
- [ ] Unit tests for all domain logic and use cases
- [ ] Unit tests for feature extraction algorithms
- [ ] Unit tests for event detectors
- [ ] Unit tests for risk score engine
- [ ] Widget tests for all screens
- [ ] Privacy compliance tests (verify no full-night audio storage)
- [ ] Performance profiling (battery, CPU, memory during monitoring)
- [ ] Error handling and graceful degradation testing
- [ ] Accessibility audit and fixes
- [ ] Final UI polish and animation tuning
- [ ] Documentation updates and code comments
