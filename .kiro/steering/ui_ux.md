# UI/UX Quality Guidelines - Sleep Sentinel AI

## Design Philosophy

The app should convey **calm clinical precision with consumer warmth**. Users should feel confident in the technology without feeling anxious about results. Think premium health-tech: clean, modern, trustworthy, and soothing.

## Color Palette

### Dark Mode (Primary)

| Name | Hex | Usage |
|------|-----|-------|
| Deep Navy | `#0A1128` | Primary background |
| Soft Blue | `#1B2838` | Card backgrounds, elevated surfaces |
| Violet | `#6C63FF` | Primary accent, CTAs, active states |
| Cyan | `#00BCD4` | Secondary accent, highlights, links |
| Amber | `#FFC107` | Moderate risk indicator, warnings |
| Red | `#FF5252` | High risk only, critical alerts |
| White 87% | `#DEE2E6` | Primary text |
| White 60% | `#9EA7B0` | Secondary text |
| White 38% | `#5F6B7A` | Disabled/hint text |
| Surface | `#112240` | Input fields, subtle containers |
| Success Green | `#4CAF50` | Low risk, positive states |

### Light Mode

| Name | Hex | Usage |
|------|-----|-------|
| Background | `#F8F9FA` | Primary background |
| Surface | `#FFFFFF` | Card backgrounds |
| Violet | `#6C63FF` | Primary accent (same as dark) |
| Cyan | `#00838F` | Secondary accent (darker for contrast) |
| Amber | `#F57C00` | Moderate risk (darker for contrast) |
| Red | `#D32F2F` | High risk only |
| Text Primary | `#1A1A2E` | Primary text |
| Text Secondary | `#546E7A` | Secondary text |

### Risk Level Colors

- **Low**: Success Green (`#4CAF50`) -- calm, reassuring
- **Moderate**: Amber (`#FFC107`) -- attention without alarm
- **High**: Red (`#FF5252`) -- only for genuinely concerning patterns

**Rule**: Red is reserved for high-risk indicators only. Never use red for decorative purposes, navigation, or non-critical UI elements.

## Typography

### Font

- Primary: System default (Roboto on Android)
- Numeric/data: Monospace variant for metrics display
- Consider: Inter or Plus Jakarta Sans for premium feel

### Scale

| Style | Size | Weight | Usage |
|-------|------|--------|-------|
| Display Large | 32sp | Bold | Screen titles |
| Headline | 24sp | SemiBold | Section headers |
| Title | 20sp | Medium | Card titles |
| Body Large | 16sp | Regular | Primary content |
| Body | 14sp | Regular | Secondary content |
| Label | 12sp | Medium | Badges, captions |
| Caption | 11sp | Regular | Timestamps, metadata |

### Metrics Display

- Large metrics: 48sp Bold (e.g., risk score number)
- Medium metrics: 32sp SemiBold (e.g., hours slept)
- Small metrics: 20sp Medium (e.g., event counts)

## Spacing System

Base unit: 4dp

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4dp | Tight element spacing |
| sm | 8dp | Related element spacing |
| md | 16dp | Standard padding |
| lg | 24dp | Section spacing |
| xl | 32dp | Major section separation |
| xxl | 48dp | Screen top padding |

## Component Catalog

### SleepMetricCard
- Elevated card on soft blue background
- Icon + label on top
- Large metric value centered
- Trend indicator (up/down/flat) with subtle color
- Gentle corner radius (12dp)
- Subtle shadow in light mode, no shadow in dark mode

### RiskLevelBadge
- Pill shape with risk-appropriate background color
- White text on colored background
- Size variants: small (inline), medium (card), large (report header)
- Always includes text label (never color-only)
- Animated transition when risk level changes

### SnoreIntensityGraph
- Bar chart or area chart showing intensity over time
- X-axis: time of night
- Y-axis: intensity level (light, moderate, heavy)
- Color gradient from cyan (light) to amber (heavy)
- Tap to see event details

### SleepTimelineChart
- Horizontal timeline spanning sleep session
- Color-coded bands for sleep states
- Event markers (dots/icons) for snoring, disturbances, wakes
- Zoomable and pannable
- Time labels at intervals

### Monitoring Pulse Animation
- Subtle pulsing circle or wave animation during active monitoring
- Indicates microphone is active
- Uses violet/cyan gradient
- Non-distracting, peripheral attention

### Privacy Indicator
- Small shield or lock icon
- Always visible during monitoring
- Tooltip: "Audio analyzed in real-time, not recorded"
- Green dot indicating secure local processing

## Animation Guidelines

- Duration: 200-300ms for micro-interactions, 400-600ms for transitions
- Easing: ease-in-out for most, ease-out for enter, ease-in for exit
- No jarring animations
- Respect reduced motion accessibility setting
- Chart animations: 800ms with staggered element entry

## Interaction Patterns

### Monitoring Screen
- Single large button to start/stop
- Minimal distractions during monitoring
- Ambient information (event counts) updates subtly
- No loud or startling notifications during sleep

### Report Viewing
- Progressive disclosure: summary first, details on tap
- Swipe between nights
- Pinch to zoom on charts
- Long-press for data point details

### Critical Information
- High risk scores displayed with context (never just a red number)
- Always pair concerning metrics with "what this means" and "what to do"
- Medical disclaimers accessible but not overwhelming

## Accessibility Requirements

- Minimum touch target: 48dp x 48dp
- Color contrast ratio: 4.5:1 minimum (WCAG 2.1 AA)
- All images have content descriptions
- Screen reader announces risk levels with full context
- Charts provide data table alternative
- Text scaling supported up to 200%
- No information conveyed by color alone
- Haptic feedback for critical state changes (optional)
