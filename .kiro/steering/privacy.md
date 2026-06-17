# Privacy Constraints - Sleep Sentinel AI

## Absolute Rules

These rules are non-negotiable and must be enforced at every level of the codebase:

### 1. No Full-Night Audio Recording

- **NEVER** store a continuous audio recording of any duration beyond the rolling buffer
- The rolling buffer MUST NOT exceed 30 seconds of audio data at any point
- Raw audio from the rolling buffer MUST be discarded after feature extraction
- No mechanism to "dump" or "export" the rolling buffer contents in full

### 2. Event Snippets

- Event snippet storage is OPT-IN and DISABLED BY DEFAULT
- Maximum snippet duration: 15 seconds
- Snippets are ONLY captured when a significant event is detected
- Snippets MUST be encrypted at rest (AES-256-GCM)
- User can delete all snippets with a single action
- Snippet storage location must not be accessible to other apps

### 3. On-Device Only

- All audio processing happens locally on the device
- No audio data (raw, features, or snippets) is ever transmitted over the network
- No cloud-based inference or analysis
- ML models are bundled with the app or downloaded separately (not audio)
- Crash reporting must NEVER include audio data or health information

### 4. Data Minimization

- Store only what is necessary: detected events, feature summaries, metrics
- Raw feature vectors may be stored temporarily for session analysis, then reduced to summaries
- Do not store more context than needed for event classification

## Implementation Requirements

### Audio Service

```dart
// The audio service MUST:
// 1. Operate on a fixed-size circular buffer (max 30s)
// 2. Overwrite oldest data continuously
// 3. Never copy buffer contents to persistent storage (except permitted snippets)
// 4. Clear buffer immediately when monitoring stops
```

### Snippet Extraction

```dart
// Before extracting a snippet:
// 1. Check AppSettings.snippetStorageEnabled == true
// 2. Verify snippet duration <= 15 seconds
// 3. Encrypt before writing to disk
// 4. Record metadata in database
// 5. Respect retention policy
```

### Data Lifecycle

- Session start: Initialize rolling buffer, begin feature extraction
- During session: Extract features, detect events, discard raw audio
- Event detected: Optionally capture encrypted snippet (if enabled)
- Session end: Clear rolling buffer, persist session summary
- Retention expiry: Delete old sessions, snippets, and reports

### Privacy Tests

Every PR must pass these privacy verification tests:
- No code path stores more than 30 seconds of audio
- Snippet extraction respects the 15-second limit
- Snippet storage check verifies opt-in is enabled
- Buffer is cleared on session end
- No network calls contain audio data

## User Controls

- Toggle snippet storage on/off (default: off)
- View storage usage breakdown
- Delete individual snippets
- Delete all data (factory reset)
- Export personal data
- View active microphone indicator during monitoring
