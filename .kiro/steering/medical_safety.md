# Medical Safety Wording Rules - Sleep Sentinel AI

## Classification

Sleep Sentinel AI is a **consumer wellness tool** for screening purposes only. It is NOT:
- A medical device
- A diagnostic tool
- A replacement for professional sleep evaluation
- A treatment recommendation system

## Approved Language

### Always Use These Terms

| Context | Approved Phrasing |
|---------|-------------------|
| Breathing disturbances | "suspected breathing disturbance", "possible pause in breathing" |
| Apnea-like events | "suspected breathing disturbance pattern", "pattern consistent with..." |
| Severity | "screening estimate", "preliminary indication" |
| AHI equivalent | "estimated disturbance frequency (screening)", "suspected events per hour" |
| Recommendations | "consider professional evaluation", "discuss with your healthcare provider" |
| Results | "may indicate", "patterns suggest", "possible indication of" |
| Confidence | "with moderate/high confidence based on audio patterns" |
| General | "screening-level insight", "preliminary estimate" |

### Never Use These Terms

| Forbidden Term | Why | Use Instead |
|---------------|-----|-------------|
| "confirmed" | Implies clinical confirmation | "suspected", "possible" |
| "diagnosed" | Only doctors diagnose | "patterns consistent with" |
| "you stopped breathing" | Medical claim | "suspected pause in breathing detected" |
| "apnea detected" | Clinical terminology | "possible breathing disturbance pattern" |
| "you have [condition]" | Diagnosis language | "patterns may be consistent with" |
| "clinical-grade" | Overstates capability | "screening-level" |
| "accurate diagnosis" | We do not diagnose | "screening estimate" |
| "treatment needed" | Medical advice | "consider discussing with a provider" |
| "CPAP recommended" | Treatment advice | Never suggest specific treatments |
| "severe apnea" | Clinical classification | "high-frequency disturbance pattern" |

## Required Disclaimers

### Onboarding Disclaimer (Must be acknowledged)

> Sleep Sentinel AI is a wellness screening tool and is not a medical device. Results are screening estimates based on audio analysis and do not constitute medical diagnosis. Always consult a qualified healthcare provider for medical concerns about sleep disorders.

### Report Footer (Every generated report)

> DISCLAIMER: These results are screening estimates produced by audio pattern analysis. They do not constitute a medical diagnosis. False positives and false negatives are possible. If you have concerns about sleep-disordered breathing, please consult a qualified healthcare professional for proper evaluation.

### High Risk Score Message

> Your screening estimate suggests patterns that may warrant professional evaluation. Consider discussing these results with your healthcare provider. This is not a diagnosis.

### Event Description Template

> A [suspected/possible] [event type] was detected at [time] with [confidence level] confidence based on audio pattern analysis. This is a screening observation and should not be interpreted as a clinical finding.

## Risk Score Presentation

### Labels

- **Low**: "Your screening patterns appear within typical ranges"
- **Moderate**: "Some patterns were detected that you may wish to monitor over time"
- **High**: "Patterns detected that may be worth discussing with a healthcare provider"

### Score Breakdown

Always show the transparent breakdown:
- "Based on: [N] suspected disturbances, [X]% snoring burden, [Y] wake events, and morning symptom report"
- Never present a single number without context
- Always explain what factors contributed

## Code Implementation Rules

1. All user-facing strings related to health findings MUST go through a `MedicalLanguageService` that validates against approved terms
2. No string concatenation that could produce forbidden medical claims
3. Risk score labels defined in a single constants file for easy audit
4. Unit tests verify no forbidden terms appear in any user-facing string resources
5. Doctor report export includes full disclaimer header and footer

## Review Checklist

Before merging any UI or report-related code:
- [ ] No forbidden medical terms in user-facing text
- [ ] Disclaimer present where results are shown
- [ ] Risk scores include explanation
- [ ] Events labeled as "suspected" or "possible"
- [ ] No treatment or device recommendations
- [ ] Language reviewed for clinical overreach
