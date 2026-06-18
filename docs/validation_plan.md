# Sleep Sentinel AI - Validation Plan

## Overview

This document describes the validation approach for Sleep Sentinel AI, covering detection accuracy validation, privacy compliance testing, performance validation, and user acceptance criteria.

---

## 1. Detection Accuracy Validation

### 1.1 Ground Truth Dataset

**Construction:**
- Collect labeled sleep audio recordings from consenting participants
- Annotations performed by at least 2 trained reviewers per recording
- Inter-rater reliability must exceed Cohen's kappa > 0.75
- Dataset stratified by: age group, sex, snoring severity, environment type

**Minimum dataset size:**
- 200 hours of annotated sleep audio
- At least 50 unique participants
- At least 5,000 labeled snoring events
- At least 500 labeled breathing disturbance patterns
- Multiple recording environments (quiet bedroom, urban, with fan/AC)

### 1.2 Validation Protocol

**Offline validation:**
1. Process all test recordings through the detection pipeline
2. Compare detected events against ground truth annotations
3. Calculate per-event-type metrics: precision, recall, F1, specificity
4. Analyze error patterns (false positive categories, missed event types)

**Acceptance thresholds:**

| Metric | Snoring | Breathing Disturbance | Wake Events |
|--------|---------|----------------------|-------------|
| Precision | >= 85% | >= 80% | >= 75% |
| Recall | >= 80% | >= 70% | >= 70% |
| F1 Score | >= 82% | >= 74% | >= 72% |

**Failure modes to characterize:**
- Environmental noise causing false positives (fan, traffic, partner)
- Light snoring missed (false negatives at low intensity)
- Non-snoring sounds classified as snoring (TV, pets, talking)
- Silence falsely flagged as breathing pause (normal inter-breath intervals)

### 1.3 Environmental Robustness Testing

Test detection performance across:
- Ambient noise levels: < 30dB, 30-45dB, 45-60dB
- Phone distances: 0.3m, 0.5m, 1.0m, 1.5m, 2.0m
- Phone models: minimum 5 different Android devices
- Room types: carpeted bedroom, tiled room, large vs. small
- Bed types: with/without partner, various bedding

### 1.4 Regression Testing

For every model update:
- Run full validation suite against held-out test set
- Compare metrics to previous version (no regression > 2% on any metric)
- Check for new failure patterns not present in previous version
- Verify backward compatibility with stored session data

---

## 2. Privacy Compliance Testing

### 2.1 Automated Privacy Tests

These tests run in CI and block releases if they fail:

**Buffer Limit Test:**
```
Given: Monitoring is active for 60 seconds
When: I inspect the audio buffer
Then: Buffer contains at most 30 seconds of audio (480,000 samples)
And: Oldest audio has been overwritten
```

**Snippet Duration Test:**
```
Given: An event is detected and snippet extraction is triggered
When: The snippet is extracted
Then: Snippet duration is at most 15 seconds
And: Snippet file size corresponds to <= 15s at 16kHz mono 16-bit
```

**Snippet Opt-In Test:**
```
Given: AppSettings.snippetStorageEnabled is false (default)
When: Events are detected during monitoring
Then: No snippet files are created on disk
And: No snippet metadata is written to database
```

**Buffer Cleanup Test:**
```
Given: A monitoring session is in progress
When: The user stops monitoring
Then: The rolling buffer is cleared immediately
And: No residual audio data remains in memory
```

**Network Isolation Test:**
```
Given: A full monitoring session completes
When: I inspect all network calls made during the session
Then: No call contains audio data (raw, features, or encoded)
And: No call contains health-related data
```

**Data Deletion Test:**
```
Given: The user has session data, events, and snippets stored
When: The user triggers "Delete All Data"
Then: All database tables are empty
And: All snippet files are removed from disk
And: App settings are reset to defaults
```

### 2.2 Manual Privacy Audit

Performed before each release:
1. Install app on clean device
2. Complete full monitoring session
3. Use file explorer to verify no unexpected audio files
4. Check app's data directory for only expected file types
5. Monitor network traffic during session (expect zero audio traffic)
6. Verify microphone indicator appears during monitoring
7. Verify microphone access stops when monitoring stops

### 2.3 Third-Party Audit

Annually or upon major release:
- Independent code review focusing on audio handling
- Network traffic analysis by security team
- Storage inspection for data leakage
- Permission usage audit

---

## 3. Performance Validation

### 3.1 Battery Impact

**Test protocol:**
1. Fully charge test device
2. Start monitoring session
3. Let run for 8 hours (simulated night)
4. Record battery level at end

**Acceptance criteria:**
- Battery consumption < 15% for 8-hour session
- No thermal throttling during normal operation
- Background processing does not wake screen

### 3.2 Processing Latency

**Measurements:**
- Feature extraction: < 10ms per 1-second window
- Single detector inference: < 50ms
- Full detector pipeline: < 100ms total
- Event to user notification: < 2 seconds

**Test across:**
- Low-end devices (2GB RAM, older processor)
- Mid-range devices (4GB RAM, recent midrange)
- High-end devices (8GB+ RAM, flagship processor)

### 3.3 Storage Efficiency

**Targets:**
- Database size: < 1MB per night (events and metadata)
- 90 days of data: < 100MB total (without snippets)
- Individual snippet: < 500KB (15s at 16kHz, 16-bit, encrypted)
- App binary size: < 50MB (including bundled models)

### 3.4 Reliability

**Long-running stability:**
- 10-hour continuous monitoring without crash
- Handle 100+ events per session without degradation
- Recover gracefully from interruptions (calls, alarms)
- No memory leaks over extended monitoring period

---

## 4. User Acceptance Criteria

### 4.1 Usability Testing

**Participants:** 10-20 adults representing target demographic
**Tasks:**
1. Complete onboarding without assistance
2. Start and stop a monitoring session
3. Complete morning check-in
4. Understand their sleep report
5. Find and interpret risk score explanation
6. Locate privacy settings and understand options
7. Generate and share a doctor report

**Success metrics:**
- Task completion rate >= 90%
- Time on task within expected bounds
- System Usability Scale (SUS) score >= 70
- No critical usability issues (task failures)

### 4.2 Comprehension Testing

Verify users correctly understand:
- That results are screening estimates, not diagnoses
- What the risk score means and its limitations
- That audio is not recorded (rolling buffer concept)
- How to enable/disable snippet storage
- When to seek professional evaluation

**Method:** Post-session questionnaire with comprehension questions
**Target:** >= 85% correct understanding on key concepts

### 4.3 Emotional Response

After viewing results, users should:
- Feel informed, not anxious (measure with emotional response scale)
- Understand their options (seek care, continue monitoring, adjust settings)
- Trust the app's privacy claims
- Feel the app is professional and credible

### 4.4 Clinical Utility Feedback

Survey healthcare providers:
- Is the doctor report format useful for clinical consultation?
- Are screening estimates presented appropriately?
- Are disclaimers clear and sufficient?
- Would they recommend this as a pre-screening tool?

---

## 5. Accessibility Validation

### 5.1 Automated Testing
- Run Flutter accessibility checker on all screens
- Verify semantic labels on all interactive elements
- Check color contrast ratios (minimum 4.5:1)
- Verify touch target sizes (minimum 48dp)

### 5.2 Screen Reader Testing
- Navigate all screens with TalkBack enabled
- Verify meaningful announcements for charts and metrics
- Check that risk levels are announced with full context
- Verify data tables provide alternative to visual charts

### 5.3 Visual Accessibility
- Test with system font size at maximum
- Verify layout with display size adjustments
- Check dark mode contrast compliance
- Test with color blindness simulation

---

## 6. Validation Schedule

| Phase | Timing | Focus |
|-------|--------|-------|
| Unit validation | Every commit | Algorithm correctness |
| Privacy tests | Every commit (CI) | Data handling compliance |
| Integration tests | Every PR | Feature flow integrity |
| Performance tests | Weekly | Battery, latency, storage |
| Usability testing | Pre-release | User experience |
| Detection accuracy | Pre-release + quarterly | Model performance |
| Security audit | Annually | Data security |
| Accessibility audit | Pre-release | Inclusive design |

---

## 7. Release Criteria

A release is approved when:
- [ ] All automated tests pass (unit, widget, integration, privacy)
- [ ] Detection accuracy meets or exceeds thresholds
- [ ] Battery consumption < 15% for 8-hour session
- [ ] No critical usability issues
- [ ] Privacy audit passed (no unexpected data storage or transmission)
- [ ] Medical disclaimers present on all result screens
- [ ] Accessibility minimum requirements met
- [ ] Performance targets met on minimum 3 device categories
