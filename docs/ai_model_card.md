# Sleep Sentinel AI - AI Model Card

## Model Overview

### Model Name
Sleep Sentinel AI Audio Event Detection System

### Version
1.0.0 (Initial release)

### Model Type
Ensemble of specialized audio classifiers for sleep event detection

### Purpose
Detect and classify sleep-related audio events (snoring, suspected breathing disturbances, wake events) from real-time microphone input for consumer wellness screening.

---

## Intended Use

### Primary Use
- Real-time classification of audio patterns during sleep monitoring
- Consumer-grade screening for snoring and suspected breathing disturbances
- Sleep quality pattern estimation from audio environment analysis

### Intended Users
- Adults (18+) interested in sleep quality awareness
- Individuals preparing for conversations with healthcare providers
- Users who want objective data about their snoring patterns

### Out-of-Scope Uses
- Clinical diagnosis of sleep apnea or any medical condition
- Monitoring patients with known sleep disorders as a replacement for medical devices
- Pediatric sleep monitoring
- Environments with significant background noise interference (factories, airports)
- Recording or surveillance purposes

---

## Model Architecture

### Detection Components

| Component | Type | Input | Output |
|-----------|------|-------|--------|
| SnoreEventDetector | TFLite CNN + Rules | Spectral features | Snore event + intensity |
| GaspChokeEventDetector | TFLite + Rules | Energy/spectral features | Gasp/choke event |
| SilencePauseDetector | Rule-based | RMS energy | Silence period + duration |
| MovementWakeDetector | Rule-based | Broadband energy, ZCR | Wake event + type |
| BreathingDisturbancePatternDetector | Rule-based (compound) | Silence + gasp events | Suspected disturbance |
| SleepWakeEstimator | Statistical | All features over time | Sleep state timeline |
| RiskScoreEngine | Weighted formula | All events + check-in | Risk level (Low/Mod/High) |

### Input Specifications

- Audio: 16kHz, mono, 16-bit PCM
- Window: 1 second (16,000 samples)
- Hop: 0.5 seconds (50% overlap)
- Feature vector: RMS, peak amplitude, ZCR, spectral centroid, spectral rolloff, band energies

### Model Size and Performance

| Metric | Target |
|--------|--------|
| Total model size (all components) | < 20MB |
| Single inference latency | < 50ms |
| Memory footprint during monitoring | < 100MB |
| Battery impact (8-hour session) | < 15% |

---

## Training Data

### Data Sources (Planned)

- Publicly available sleep audio datasets (e.g., PSG audio recordings with annotations)
- Synthetic snoring audio generated from acoustic models
- Controlled recording sessions with consenting volunteers
- Environmental noise databases for negative examples

### Data Characteristics

- Demographics: Mixed age (18-80), mixed sex, multiple body types
- Environments: Bedroom environments with varying noise floors
- Devices: Multiple Android phone models at varying distances
- Languages: Language-independent (focuses on non-speech audio patterns)

### Data Limitations

- Training data may not represent all snoring patterns
- Environmental conditions in training may not cover all real-world scenarios
- Phone microphone characteristics vary significantly between models
- Limited representation of certain demographics in available datasets

---

## Performance Metrics

### Detection Accuracy Targets

| Event Type | Precision Target | Recall Target | F1 Target |
|-----------|-----------------|---------------|-----------|
| Snoring | > 85% | > 80% | > 82% |
| Gasp/Choke | > 80% | > 70% | > 74% |
| Silence/Pause | > 90% | > 85% | > 87% |
| Movement/Wake | > 75% | > 70% | > 72% |
| Breathing Disturbance Pattern | > 75% | > 65% | > 70% |

### Validation Methodology

- Held-out test set (20% of labeled data)
- Cross-validation across different environments
- Comparison against manual annotation by trained reviewers
- Note: NOT validated against clinical PSG (screening tool only)

### Known Performance Variations

- Performance degrades with high ambient noise (TV, traffic, fan)
- Distance from phone affects detection sensitivity
- Bed partner audio may cause false positives
- Nasal vs. oral snoring may have different detection rates

---

## Limitations

### Technical Limitations

1. **Not clinically validated**: Has not been compared to polysomnography gold standard
2. **Environmental sensitivity**: Performance varies with room acoustics, phone placement, bedding
3. **Single-source audio**: Cannot distinguish between user and bed partner
4. **No positional data**: Cannot determine sleep position from audio alone
5. **Device variation**: Microphone quality and sensitivity differs across phone models

### Demographic Limitations

1. Training data may underrepresent certain age groups or body types
2. Snoring characteristics vary significantly across individuals
3. Breathing disturbance patterns differ between obstructive and central types
4. Cultural and environmental factors may affect sleep audio patterns

### Contextual Limitations

1. Cannot detect events that do not produce audible sound
2. May misclassify environmental sounds as sleep events
3. Does not account for medication effects on breathing patterns
4. Cannot assess oxygen saturation or other physiological parameters
5. Single-night results have limited clinical significance

---

## Ethical Considerations

### Bias and Fairness

- Audio-based detection does not use demographic data as input features
- Detection algorithms operate on acoustic properties, not personal characteristics
- Regular audits planned to check for differential performance across demographics
- Users can flag false detections to help identify bias patterns

### Privacy

- All inference runs on-device (no cloud processing)
- No audio is transmitted, stored permanently, or shared
- Models cannot be used to identify individuals by voice
- No microphone access outside of user-initiated monitoring sessions

### Potential for Harm

- False positives may cause unnecessary anxiety
- False negatives may provide false reassurance
- Users may delay seeking professional help if results appear "normal"
- Screening language may be misinterpreted as clinical findings

### Mitigations

- Clear communication that results are screening estimates
- Disclaimers on every result screen and report
- Professional evaluation encouraged regardless of results if symptoms present
- Confidence levels shown with all detections
- Multi-night consistency emphasized over single-night results

---

## Model Updates and Governance

### Update Process

1. New models are trained on expanded/improved datasets
2. Validation on held-out test set plus regression testing
3. A/B comparison with previous model version
4. Staged rollout via app update
5. User notification of model updates in release notes

### Version Tracking

- Every model version tracked with metadata (version, date, metrics)
- Previous versions retained for rollback capability
- Change log maintained for model improvements
- No silent model updates

### Monitoring

- Aggregate false positive rates tracked via user feedback
- Detection patterns monitored for drift over time
- User-reported inaccuracies collected for model improvement
- Regular revalidation against new test data

---

## Contact and Feedback

For questions about the AI model, detection accuracy, or to report unexpected behavior:
- Use the "Report Issue" feature in the app's settings
- Provide context about the event and why you believe it was incorrectly classified
- Your feedback helps improve detection accuracy for all users
