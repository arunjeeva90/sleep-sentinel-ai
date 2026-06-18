# Sleep Sentinel AI - Privacy Policy and Technical Privacy Documentation

## Privacy Summary

Sleep Sentinel AI is designed from the ground up with privacy as the primary architectural constraint. No full-night audio recording ever occurs. All processing happens on your device. Your audio never leaves your phone.

## What We Collect

### During Monitoring

| Data Type | Stored? | Duration | Details |
|-----------|---------|----------|---------|
| Raw audio | NO | 30 seconds max (rolling buffer) | Discarded immediately after analysis |
| Audio features | Temporarily | Session duration | Numerical values (loudness, frequency info) used for detection |
| Detected events | YES | Per retention settings (default 90 days) | Type, timestamp, confidence, duration |
| Event snippets | ONLY if you opt in (off by default) | Per retention settings (default 30 days) | Max 15 seconds, encrypted |

### User-Provided Data

| Data Type | Purpose | Required |
|-----------|---------|----------|
| Health profile | Contextualize risk assessment | Optional |
| Morning check-in | Correlate with monitoring data | Optional |
| Settings | Personalize experience | Stored locally |

## What We Never Do

- Record full-night audio
- Send audio to any server
- Share your health data with third parties
- Use cloud-based audio analysis
- Include health data in crash reports
- Track your location during monitoring
- Access your microphone outside of active monitoring sessions
- Store audio longer than 30 seconds in the buffer

## Technical Architecture

### Rolling Buffer

The core privacy mechanism is the rolling (circular) buffer:

```
Audio Input --> [30-second circular buffer] --> Feature Extraction --> Discard Audio
                                                      |
                                                      v
                                              Event Detection
                                                      |
                                                      v
                                              Store Events Only
```

- Maximum buffer size: 30 seconds (480,000 samples at 16kHz)
- New audio continuously overwrites the oldest audio
- Buffer is completely cleared when monitoring stops
- No mechanism exists to dump the full buffer to storage

### Event Snippet Extraction

If (and only if) you enable event snippets in Settings:
- When an event is detected, a snippet of up to 15 seconds is extracted
- The snippet is encrypted immediately using AES-256-GCM
- The encrypted file is stored in the app's private directory
- You can listen to snippets in the Event Details screen
- You can delete individual snippets or all snippets at once

### Encryption

- **Snippets**: AES-256-GCM encryption, key stored in Android Keystore
- **Database**: SQLCipher encryption for the SQLite database
- **In transit**: Not applicable (no data leaves the device)

### Data Retention

Default retention periods (configurable):
- Sleep sessions and events: 90 days
- Audio snippets: 30 days
- Reports: Until manually deleted
- Automatic cleanup runs on app startup

## Your Controls

### Privacy Dashboard (Settings)
- View exactly what data is stored
- See storage space used by category
- Monitor microphone access history

### Data Management
- **Export**: Download all your data in a standard format
- **Delete snippets**: Remove all audio snippets
- **Delete all data**: Complete removal of all app data (factory reset)
- **Snippet toggle**: Enable/disable event snippet storage (default: disabled)

### During Monitoring
- Active microphone indicator always visible
- Clear display that audio is being analyzed, not recorded
- Stop monitoring at any time with one tap

## Permissions

| Permission | Why | When Requested |
|-----------|-----|----------------|
| Microphone | Required for audio analysis during monitoring | During onboarding, with full explanation |
| Storage | Save encrypted snippets and reports | Only when snippet storage is enabled |
| Notifications | Morning check-in reminders | Optional, during settings |

## Third-Party Services

Sleep Sentinel AI does NOT use:
- Cloud analytics services for health data
- Third-party audio processing services
- Advertising SDKs
- Social media integrations
- Any service that receives your audio or health data

## Children's Privacy

Sleep Sentinel AI is designed for adults (18+). We do not knowingly collect data from children under 18.

## Data Breach Response

In the unlikely event of a data breach:
- All sensitive data is encrypted at rest
- Audio snippets are individually encrypted
- No personally identifiable information is stored without encryption
- Users would be notified through app update channels

## Contact

For privacy questions or data requests, contact the development team through the app's settings page or the project repository.

## Changes to This Policy

Privacy policy changes will be communicated through app updates with a required re-acknowledgment of significant changes.
