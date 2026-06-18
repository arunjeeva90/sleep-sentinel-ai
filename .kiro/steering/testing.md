# Testing Philosophy - Sleep Sentinel AI

## Testing Strategy

### Unit Tests

**Purpose:** Validate domain logic, AI algorithms, and business rules in isolation.

**Coverage targets:**
- Domain entities and value objects: 100%
- Use cases: 100%
- Event detectors: 95%+
- Feature extraction: 95%+
- Risk score engine: 100%
- Mappers: 100%

**What to test:**
- All domain logic (entities, use cases, value objects)
- Feature extraction algorithms (RMS, ZCR, spectral calculations)
- Event detector logic with known audio patterns
- Risk score engine with various input combinations
- Data mappers (entity <-> DTO conversions)
- Repository implementations (with mocked data sources)
- Privacy boundary conditions (buffer limits, snippet limits)

**Mocking approach:**
- Mock repository interfaces for use case tests
- Mock audio service for detector tests
- Use pre-computed feature vectors for detector unit tests
- Mock TFLite model with deterministic outputs

### Widget Tests

**Purpose:** Verify UI components render correctly and respond to interactions.

**What to test:**
- All screen widgets render without errors
- User interactions trigger expected state changes
- Loading/error/empty states display correctly
- Risk level badges show correct colors and text
- Charts render with sample data
- Medical disclaimers appear where required
- Privacy indicators display correctly

**Testing patterns:**
- Use `ProviderScope` overrides for dependency injection
- Test widgets in isolation with mocked providers
- Verify accessibility labels and semantics
- Test responsive layout behavior

### Integration Tests

**Purpose:** Verify feature flows work end-to-end.

**Key flows to test:**
- Onboarding completion flow
- Start monitoring -> detect events -> stop -> view report
- Morning check-in submission
- Doctor report PDF generation
- Settings changes persisted correctly
- Data deletion (verify complete removal)

### Privacy Tests (Critical)

**These tests MUST pass in CI and block merging if they fail:**

1. **Buffer limit test**: Verify rolling buffer never exceeds 30 seconds
   - Fill buffer past 30 seconds, assert oldest data is overwritten
   - Measure buffer size at all times during simulated session

2. **Snippet limit test**: Verify extracted snippets never exceed 15 seconds
   - Attempt to extract longer snippets, assert truncation
   - Verify snippet metadata records correct duration

3. **Snippet opt-in test**: Verify snippets not stored when disabled
   - With setting disabled, trigger events, assert no snippet files created
   - Verify default setting is disabled

4. **Buffer cleanup test**: Verify buffer cleared on session end
   - End session, attempt to read buffer, assert empty/null
   - Verify no residual audio data in memory

5. **No network audio test**: Verify no audio data in network calls
   - Mock HTTP client, run monitoring session, assert no audio payloads
   - Verify no audio in crash reports or analytics

6. **Data deletion test**: Verify complete data removal
   - Create session with events and snippets
   - Trigger delete all
   - Assert database empty and snippet files removed

## Mock AI Models

For testing, create deterministic mock models:

```dart
class MockSnoreDetector implements EventDetector<SnoreEvent> {
  final List<SnoreEvent> predeterminedResults;
  // Returns predetermined results for given inputs
  // Allows testing downstream logic without real audio
}
```

**Mock strategies:**
- Predetermined output sequences for integration tests
- Configurable confidence thresholds for boundary testing
- Error injection for graceful degradation testing
- Latency simulation for performance testing

## Test Organization

```
/test
├── /unit
│   ├── /domain
│   │   ├── /entities
│   │   ├── /usecases
│   │   └── /value_objects
│   ├── /ai
│   │   ├── /detectors
│   │   ├── /features
│   │   └── /scoring
│   ├── /data
│   │   ├── /repositories
│   │   └── /mappers
│   └── /services
├── /widget
│   ├── /features
│   │   ├── /monitoring
│   │   ├── /sleep_report
│   │   └── ...
│   └── /widgets
├── /integration
│   ├── monitoring_flow_test.dart
│   ├── onboarding_flow_test.dart
│   └── report_generation_test.dart
├── /privacy
│   ├── buffer_limit_test.dart
│   ├── snippet_limit_test.dart
│   ├── snippet_optin_test.dart
│   ├── buffer_cleanup_test.dart
│   ├── no_network_audio_test.dart
│   └── data_deletion_test.dart
└── /fixtures
    ├── /audio_features    # Pre-computed feature vectors
    ├── /mock_models       # Mock detector outputs
    └── /sessions          # Sample session data
```

## Test Naming Convention

```dart
// Pattern: methodUnderTest_condition_expectedResult
void main() {
  group('SnoreEventDetector', () {
    test('process_periodicBroadbandEnergy_returnsSnoreEvent', () {});
    test('process_belowConfidenceThreshold_returnsEmpty', () {});
    test('process_singleNonPeriodicBurst_returnsEmpty', () {});
  });
}
```

## Continuous Integration

- All unit and widget tests run on every commit
- Privacy tests are mandatory and block merges
- Integration tests run on PR merge to main
- Test coverage reported but not blocking (target: 80%)
- Performance tests run weekly
