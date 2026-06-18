# Sleep Sentinel AI - Requirements Specification

## 1. Product Overview

Sleep Sentinel AI is a privacy-first mobile application that uses on-device audio intelligence to monitor sleep quality. The app detects snoring, suspected breathing disturbances, wake events, and sleep-quality patterns without recording full-night audio. It provides screening-level insights and empowers users to have informed conversations with healthcare providers.

**Platform:** Android-first (Flutter)
**Processing:** Entirely on-device (no cloud audio processing)
**Classification:** Consumer wellness tool (NOT a medical device)

---

## 2. Core Features

### 2.1 Snoring Detection
- Detect snoring events using audio analysis
- Classify snore intensity (light, moderate, heavy)
- Track snoring frequency and duration within a session
- Identify snoring patterns (positional, temporal clustering)
- Calculate snoring burden (percentage of sleep time with snoring)

### 2.2 Suspected Breathing Disturbance Detection
- Detect silence/pause patterns that may indicate breathing disturbances
- Identify gasp/choke sounds following silence periods
- Classify disturbance severity based on duration and associated sounds
- Track suspected disturbance frequency per hour (screening AHI estimate)
- Flag patterns consistent with positional or REM-related disturbances
- Always label as "suspected" or "possible" -- never "confirmed"

### 2.3 Wake Event Detection
- Detect movement-related wake events via audio artifacts
- Identify sudden audio environment changes indicating wakefulness
- Track wake frequency and timing within sleep session
- Distinguish brief arousals from full wake events

### 2.4 Sleep Quality Patterns
- Estimate sleep/wake cycles from audio environment analysis
- Track total estimated sleep time vs. time in bed
- Identify restless periods through audio movement detection
- Monitor ambient noise levels and their impact on sleep quality
- Correlate environmental factors with sleep disturbances

### 2.5 Risk Scoring
- Transparent risk scoring engine combining multiple factors
- Input factors: suspected disturbance count, snoring burden, snoring intensity, disturbance patterns, wake count, morning symptom self-report
- Output levels: Low / Moderate / High
- Show users exactly how their score is calculated
- Track risk score trends over time
- Provide context-appropriate recommendations based on risk level

### 2.6 Reports and Export
- Generate nightly sleep reports with key metrics
- Create trend summaries over configurable time periods (7, 14, 30, 90 days)
- Export doctor-ready PDF reports with charts and metrics
- Include relevant event snippets (if user opted in) as references
- Morning check-in correlation with objective metrics

---

## 3. Privacy Requirements

### 3.1 Audio Handling
- **No full-night audio recording** -- rolling buffer only
- Rolling buffer maximum: 30 seconds
- Audio processed in real-time and immediately discarded after feature extraction
- Event snippets: maximum 15 seconds duration
- Event snippet storage: opt-in, disabled by default
- If enabled, snippets are encrypted at rest
- User can delete all snippets at any time

### 3.2 Data Processing
- All audio processing happens on-device
- No raw audio transmitted to any server
- No cloud-based audio analysis
- Feature vectors and detection results stored locally only
- ML model inference runs entirely on-device (TFLite)

### 3.3 Data Storage
- All data stored locally on device
- Database encrypted at rest
- User can export their data
- User can delete all data at any time
- No telemetry that includes health information
- Crash reporting (if any) must never include audio or health data

### 3.4 Transparency
- Clear privacy policy explaining exactly what is captured
- In-app privacy dashboard showing storage usage
- Real-time indicator when microphone is active
- Detailed explanation of what data each feature requires

---

## 4. Medical Safety Requirements

### 4.1 Language Requirements
- **Always use:** "suspected", "possible", "screening estimate", "may indicate", "consider professional evaluation", "patterns consistent with"
- **Never use:** "confirmed", "diagnosed", "you stopped breathing", "apnea detected", "you have", "clinical-grade"
- All reports include medical disclaimer
- Risk scores labeled as "screening estimates"

### 4.2 Disclaimers
- Prominent disclaimer during onboarding: "This is not a medical device"
- Every report footer: "These results are screening estimates only and do not constitute medical diagnosis"
- High-risk score messaging: "Consider discussing these patterns with a healthcare provider"
- No treatment recommendations -- only suggest professional evaluation

### 4.3 Boundaries
- Never suggest CPAP settings or pressure changes
- Never confirm sleep apnea diagnosis
- Never provide clinical AHI numbers -- use "screening estimate" with confidence range
- Always frame disturbances as "suspected" or "possible"
- Include context about false positive/negative possibilities

---

## 5. AI Pipeline

### 5.1 Audio Capture
- Sample rate: 16kHz mono PCM
- Analysis window: 1 second
- Hop size: 0.5 seconds (50% overlap)
- Rolling buffer: maximum 30 seconds
- Continuous processing during active monitoring session

### 5.2 Feature Extraction
- RMS (Root Mean Square) energy
- Peak amplitude
- ZCR (Zero Crossing Rate)
- Spectral centroid
- Spectral rolloff
- Band energy (configurable frequency bands)
- Mel spectrogram (placeholder for future ML models)
- MFCC (Mel-Frequency Cepstral Coefficients) placeholder

### 5.3 Event Detection System
- **SnoreEventDetector**: Identifies snoring patterns from spectral features
- **GaspChokeEventDetector**: Detects sudden inspiratory sounds after silence
- **SilencePauseDetector**: Identifies significant silence periods during expected breathing
- **MovementWakeDetector**: Detects movement artifacts indicating wakefulness
- **BreathingDisturbancePatternDetector**: Correlates silence + gasp patterns
- **SleepWakeEstimator**: Estimates sleep/wake state from audio environment
- **RiskScoreEngine**: Combines all detection outputs into risk assessment

### 5.4 Model Management
- TFLite format for on-device inference
- Model versioning with metadata tracking
- Confidence thresholds configurable per detector
- Graceful degradation if model fails to load
- A/B testing support for model versions

---

## 6. UI Screens

### 6.1 Onboarding
- Welcome and value proposition
- Privacy explanation and consent
- Microphone permission request with context
- Medical disclaimer acknowledgment
- Optional health profile setup

### 6.2 Health Profile
- Age, sex, BMI (optional)
- Known conditions (self-reported)
- Current treatments
- Sleep schedule preferences
- Used for contextualizing risk scores

### 6.3 Home Dashboard
- Last night summary card
- Risk score trend (7-day mini chart)
- Quick-start monitoring button
- Recent nights list
- Streak/consistency indicator

### 6.4 Monitoring Screen
- Real-time audio level visualization
- Elapsed time counter
- Event count indicators (snoring, disturbances, wakes)
- Privacy indicator (microphone active, no recording)
- Stop/pause controls
- Current buffer status (visual feedback that audio is not stored)

### 6.5 Room Calibration
- Ambient noise level assessment
- Microphone placement guidance
- Test recording with playback verification
- Noise floor baseline establishment
- Recommendations for optimal placement

### 6.6 Morning Check-in
- Subjective sleep quality rating (1-5)
- Refreshedness scale
- Notable symptoms (headache, dry mouth, excessive daytime sleepiness)
- Dream recall (for REM estimation context)
- Free-text notes

### 6.7 Sleep Report (Nightly)
- Sleep timeline visualization
- Event markers on timeline (snoring, disturbances, wakes)
- Key metrics summary (total sleep, snoring burden, disturbance count)
- Risk score with explanation
- Comparison to recent nights
- Morning check-in correlation

### 6.8 Trends
- Configurable time range (7, 14, 30, 90 days)
- Snoring burden over time chart
- Suspected disturbance frequency chart
- Risk score progression
- Sleep duration trends
- Correlation insights (e.g., weekday vs. weekend patterns)

### 6.9 Event Details
- Individual event audio snippet player (if opted in)
- Event classification and confidence level
- Surrounding context (time of night, position in session)
- Similar events from same night
- Option to mark as false positive (for model improvement)

### 6.10 Settings
- Audio snippet storage toggle (opt-in, default off)
- Monitoring sensitivity controls
- Notification preferences
- Data export options
- Delete all data option
- Privacy dashboard
- About and disclaimer info
- Model version info

### 6.11 Doctor Report Export
- Date range selection
- Metrics to include (checkboxes)
- PDF generation with charts
- Summary statistics
- Event log table
- Share/export options
- Doctor-friendly formatting with medical disclaimers

---

## 7. Data Models

### 7.1 Core Models
- **UserProfile**: age, sex, bmi, known conditions, treatments, sleep schedule
- **SleepSession**: id, startTime, endTime, duration, events, metrics, riskScore, morningCheckIn
- **AudioEvent**: id, sessionId, timestamp, type, duration, confidence, features
- **SnoreEvent** (extends AudioEvent): intensity, frequency, pattern
- **SuspectedBreathingDisturbance** (extends AudioEvent): silenceDuration, followedByGasp, severity
- **WakeEvent** (extends AudioEvent): wakeType (brief arousal / full wake), movementIntensity
- **MovementEvent** (extends AudioEvent): intensity, audioArtifactType

### 7.2 Assessment Models
- **MorningCheckIn**: sessionId, sleepQualityRating, refreshedness, symptoms, notes, timestamp
- **NightlySleepReport**: sessionId, metrics, riskScore, timeline, eventSummary
- **TrendSummary**: dateRange, aggregateMetrics, riskProgression, insights

### 7.3 Configuration Models
- **AppSettings**: snippetStorageEnabled, sensitivity, notifications, theme, dataRetention
- **EventSnippetMetadata**: eventId, filePath, duration, encrypted, createdAt
- **ModelMetadata**: modelId, version, type, accuracy, lastUpdated, size

### 7.4 AI Models
- **ModelInferenceResult**: modelId, inputFeatures, output, confidence, latencyMs
- **DoctorReport**: dateRange, includedMetrics, generatedAt, pdfPath, summary

---

## 8. Non-Functional Requirements

### 8.1 Performance
- Audio processing latency < 100ms per window
- Event detection within 2 seconds of occurrence
- App startup < 3 seconds
- Monitoring battery drain < 15% per 8-hour session
- Database queries < 50ms for common operations

### 8.2 Storage
- SQLite database with Drift ORM
- Encrypted snippet storage (AES-256)
- Database size < 100MB for 90 days of data (without snippets)
- Automatic data cleanup based on retention settings

### 8.3 Reliability
- Graceful handling of interruptions (calls, alarms)
- Auto-resume after brief interruptions
- No data loss on unexpected termination
- Background processing stability throughout night

### 8.4 Accessibility
- Screen reader compatible
- Minimum touch target sizes (48dp)
- Color contrast ratios meeting WCAG 2.1 AA
- Text scaling support
- Haptic feedback for critical alerts
