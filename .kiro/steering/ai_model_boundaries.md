# AI Model Boundaries - Sleep Sentinel AI

## Deployment Constraints

### On-Device Only

- All ML model inference runs locally on the user's device
- No audio data, feature vectors, or inference results are sent to external servers
- Models are bundled with the app APK or downloaded as a one-time update (not per-session)
- No cloud fallback for inference
- App must function fully without network connectivity during monitoring

### Model Format

- **Format:** TensorFlow Lite (.tflite)
- **Runtime:** TFLite Flutter plugin (tflite_flutter)
- **Quantization:** INT8 quantized for mobile performance
- **Max model size:** 10MB per model file
- **Target inference time:** < 50ms per window on mid-range devices

## Model Management

### Versioning

Every model has associated metadata:

```dart
class ModelMetadata {
  final String modelId;        // e.g., "snore_detector"
  final String version;        // Semantic versioning: "1.2.0"
  final String type;           // "tflite"
  final DateTime trainedDate;
  final double reportedAccuracy;
  final int sizeBytes;
  final String inputFormat;    // Description of expected input
  final String outputFormat;   // Description of output format
  final Map<String, dynamic> hyperparameters;
}
```

### Model Registry

- Each model tracked in local SQLite (model_metadata table)
- Version history maintained for rollback capability
- Model files stored in app-private directory
- Integrity verified on load (checksum)

## Confidence Thresholds

### Per-Detector Thresholds

| Detector | Default Threshold | Rationale |
|----------|------------------|-----------|
| SnoreEventDetector | 0.70 | Balance sensitivity/specificity for common event |
| GaspChokeEventDetector | 0.80 | Higher threshold to reduce alarming false positives |
| SilencePauseDetector | 0.75 | Moderate threshold, silence is relatively unambiguous |
| MovementWakeDetector | 0.65 | Lower threshold, movement detection is supplementary |
| BreathingDisturbancePatternDetector | 0.80 | Higher threshold for compound pattern detection |

### Threshold Configuration

- Thresholds are configurable per user (Settings screen)
- Exposed as sensitivity slider (Low/Medium/High maps to threshold adjustments)
- "Low sensitivity" = higher thresholds = fewer detections, fewer false positives
- "High sensitivity" = lower thresholds = more detections, more false positives
- Default: "Medium"

## False Positive Handling

### User Feedback Loop

1. User can mark any detected event as "not accurate" in Event Details screen
2. Marked events are excluded from risk score calculation for that session
3. Marked events are stored for potential future model improvement
4. Aggregate false positive rate tracked per detector

### Automatic Safeguards

- Minimum event duration requirements (e.g., snoring must persist > 3 seconds)
- Debouncing: same event type not reported within configurable cooldown
- Environmental noise floor calibration (Room Calibration screen)
- Confidence scores always displayed alongside detections

## Model Inference Pipeline

### Input/Output Contracts

```dart
abstract class ModelInference<I, O> {
  ModelMetadata get metadata;
  
  /// Load model from file system
  Future<void> loadModel(String modelPath);
  
  /// Run inference on input, return typed output
  Future<ModelInferenceResult<O>> infer(I input);
  
  /// Release model resources
  void dispose();
}

class ModelInferenceResult<O> {
  final O output;
  final double confidence;
  final int latencyMs;
  final String modelVersion;
}
```

### Graceful Degradation

If a TFLite model fails to load or inference fails:

1. Log the error with model metadata
2. Fall back to rule-based detection for that detector
3. Mark affected events with lower confidence
4. Notify user subtly (not alarming): "Using simplified detection mode"
5. Retry model load on next session start

### Rule-Based Fallback Detectors

Each ML-based detector has a rule-based counterpart:
- Snoring: periodic energy in 40-500Hz band with minimum duration
- Breathing disturbance: silence > 10 seconds followed by energy spike
- Movement: sudden broadband energy > 3x ambient baseline

Rule-based detectors are:
- Always available (no model dependency)
- Lower accuracy but functional
- Clearly marked in results as "rule-based detection"

## Model Safety Rules

### What Models Must NOT Do

- Provide clinical diagnoses
- Predict specific medical conditions
- Recommend treatments
- Override user-reported data
- Make decisions without confidence scores

### What Models Are Allowed To Do

- Classify audio patterns into event categories
- Estimate confidence levels for detections
- Identify patterns across multiple events
- Contribute to screening-level risk scores
- Flag unusual patterns for user attention

## A/B Testing Support

For future model improvement:
- Multiple model versions can be stored simultaneously
- Session can be processed by multiple models (for comparison)
- Results compared offline, not shown to user during A/B test
- Model selection determined by configuration (not random)
- Comparison metrics logged locally for aggregation

## Ethical Considerations

- Models trained on diverse audio data (multiple demographics, environments)
- Regular bias audits on detection rates across populations
- No demographic data used as model input (detection based solely on audio)
- Users informed about model limitations in AI model card documentation
- No surveillance capability: microphone only active during user-initiated sessions
