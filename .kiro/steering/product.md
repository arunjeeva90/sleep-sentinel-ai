# Product Direction - Sleep Sentinel AI

## Vision

Sleep Sentinel AI is a privacy-first AI sleep monitoring application that empowers users to understand their sleep patterns and have informed conversations with healthcare providers. It is a screening tool, not a diagnostic device.

## Core Principles

1. **Privacy First**: All processing happens on-device. No full-night audio is ever recorded or stored. The rolling buffer (max 30 seconds) ensures audio is analyzed and immediately discarded.

2. **Screening, Not Diagnosis**: We provide screening estimates and pattern identification. We never diagnose conditions, confirm diseases, or replace professional medical evaluation.

3. **On-Device Processing**: All AI inference, feature extraction, and event detection runs locally. No audio is sent to any server. No cloud-based analysis.

4. **Premium Health-Tech Feel**: The app should feel modern, calm, and trustworthy. Think clinical precision with consumer warmth. Users should feel confident in the technology without feeling anxious about results.

5. **Android-First Flutter**: Built with Flutter for cross-platform potential, but optimized and tested primarily for Android. iOS support is a future consideration.

## Target User

- Adults concerned about sleep quality
- People who suspect they snore heavily or may have breathing disturbances
- Users preparing for sleep study conversations with doctors
- Health-conscious individuals wanting objective sleep data

## Competitive Position

- Unlike consumer apps that just record audio: we analyze in real-time without storing recordings
- Unlike clinical devices: accessible, affordable, no prescription needed
- Unlike wearables: captures audio-specific events (snoring, breathing patterns) that accelerometers miss
- Privacy advantage: no cloud dependency, no data sharing

## Key Differentiators

- Rolling buffer architecture (never stores full-night audio)
- Transparent risk scoring (users see exactly how scores are calculated)
- Doctor-ready reports with appropriate medical disclaimers
- On-device AI (no internet required for monitoring)
- Event snippet opt-in (user controls audio retention)

## Success Metrics

- User completes full night monitoring without battery death (< 15% drain)
- Detection accuracy exceeds 80% for snoring events (validated against labeled data)
- Users report feeling informed (not anxious) after viewing results
- Doctor report exports are useful in clinical consultations
