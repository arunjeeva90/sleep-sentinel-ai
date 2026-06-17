# Sleep Sentinel AI - UI Design System

## Design Principles

1. **Calm Authority**: Professional and trustworthy without being clinical or cold
2. **Data Clarity**: Complex health data presented simply and intuitively
3. **Privacy Visible**: Users always know their data is safe
4. **Accessible**: Inclusive design that works for all users
5. **Dark-First**: Optimized for nighttime use (monitoring often starts at bedtime)

---

## Color Palette

### Dark Mode (Primary)

| Token | Name | Hex | RGB | Usage |
|-------|------|-----|-----|-------|
| `background` | Deep Navy | `#0A1128` | 10, 17, 40 | Primary background |
| `surface` | Soft Blue | `#1B2838` | 27, 40, 56 | Cards, elevated surfaces |
| `surfaceVariant` | Dark Surface | `#112240` | 17, 34, 64 | Input fields, containers |
| `primary` | Violet | `#6C63FF` | 108, 99, 255 | Primary accent, CTAs |
| `secondary` | Cyan | `#00BCD4` | 0, 188, 212 | Secondary accent, highlights |
| `warning` | Amber | `#FFC107` | 255, 193, 7 | Moderate risk, caution |
| `error` | Red | `#FF5252` | 255, 82, 82 | High risk ONLY |
| `success` | Green | `#4CAF50` | 76, 175, 80 | Low risk, positive |
| `onBackground` | White 87% | `#DEE2E6` | 222, 226, 230 | Primary text |
| `onSurface` | White 60% | `#9EA7B0` | 158, 167, 176 | Secondary text |
| `disabled` | White 38% | `#5F6B7A` | 95, 107, 122 | Disabled, hint text |

### Light Mode

| Token | Name | Hex | RGB | Usage |
|-------|------|-----|-----|-------|
| `background` | Light Gray | `#F8F9FA` | 248, 249, 250 | Primary background |
| `surface` | White | `#FFFFFF` | 255, 255, 255 | Cards, elevated surfaces |
| `surfaceVariant` | Gray 50 | `#ECEFF1` | 236, 239, 241 | Input fields, containers |
| `primary` | Violet | `#6C63FF` | 108, 99, 255 | Primary accent, CTAs |
| `secondary` | Dark Cyan | `#00838F` | 0, 131, 143 | Secondary accent (darker) |
| `warning` | Dark Amber | `#F57C00` | 245, 124, 0 | Moderate risk (darker) |
| `error` | Dark Red | `#D32F2F` | 211, 47, 47 | High risk ONLY |
| `success` | Dark Green | `#388E3C` | 56, 142, 60 | Low risk, positive |
| `onBackground` | Near Black | `#1A1A2E` | 26, 26, 46 | Primary text |
| `onSurface` | Blue Gray | `#546E7A` | 84, 110, 122 | Secondary text |
| `disabled` | Gray 400 | `#BDBDBD` | 189, 189, 189 | Disabled, hint text |

### Risk Level Colors

| Level | Dark Mode | Light Mode | Background (10% opacity) |
|-------|-----------|------------|--------------------------|
| Low | `#4CAF50` | `#388E3C` | `#4CAF50` at 10% |
| Moderate | `#FFC107` | `#F57C00` | `#FFC107` at 10% |
| High | `#FF5252` | `#D32F2F` | `#FF5252` at 10% |

### Gradient Definitions

| Name | Colors | Usage |
|------|--------|-------|
| `primaryGradient` | `#6C63FF` to `#00BCD4` | App bar, hero elements |
| `monitoringPulse` | `#6C63FF` at 60% to transparent | Monitoring animation |
| `sleepDepth` | `#0A1128` to `#1B2838` to `#112240` | Sleep timeline background |
| `riskGradient` | `#4CAF50` to `#FFC107` to `#FF5252` | Risk score meter |

---

## Typography Scale

### Font Family

- **Primary**: System default (Roboto on Android)
- **Monospace**: `RobotoMono` for numeric data display
- **Alternative** (premium feel): Inter or Plus Jakarta Sans

### Type Scale

| Token | Size | Weight | Line Height | Letter Spacing | Usage |
|-------|------|--------|-------------|----------------|-------|
| `displayLarge` | 32sp | Bold (700) | 40sp | -0.5 | Screen titles |
| `displayMedium` | 28sp | Bold (700) | 36sp | 0 | Major sections |
| `headline` | 24sp | SemiBold (600) | 32sp | 0 | Section headers |
| `titleLarge` | 20sp | Medium (500) | 28sp | 0.15 | Card titles |
| `titleMedium` | 16sp | Medium (500) | 24sp | 0.15 | Subtitles |
| `bodyLarge` | 16sp | Regular (400) | 24sp | 0.5 | Primary content |
| `bodyMedium` | 14sp | Regular (400) | 20sp | 0.25 | Secondary content |
| `labelLarge` | 14sp | Medium (500) | 20sp | 0.1 | Buttons |
| `labelMedium` | 12sp | Medium (500) | 16sp | 0.5 | Badges, tags |
| `caption` | 11sp | Regular (400) | 16sp | 0.4 | Timestamps, metadata |

### Metrics Display

| Context | Size | Weight | Font |
|---------|------|--------|------|
| Hero metric (risk score) | 48sp | Bold | Monospace |
| Primary metric (hours slept) | 32sp | SemiBold | Monospace |
| Secondary metric (event count) | 20sp | Medium | Monospace |
| Inline metric | 16sp | Medium | Monospace |

---

## Spacing System

Base unit: 4dp

| Token | Value | Usage |
|-------|-------|-------|
| `space_xs` | 4dp | Icon-to-text gap, tight spacing |
| `space_sm` | 8dp | Related elements, list item padding |
| `space_md` | 16dp | Standard padding, card content inset |
| `space_lg` | 24dp | Section separation, card margin |
| `space_xl` | 32dp | Major section separation |
| `space_xxl` | 48dp | Screen top padding, hero spacing |

### Component Spacing Rules

- Card padding: 16dp (all sides)
- Card margin: 8dp horizontal, 12dp vertical
- Section gap: 24dp
- Screen horizontal padding: 16dp
- Screen top padding: 48dp (below app bar)
- Button height: 48dp minimum
- Icon size (standard): 24dp
- Icon size (large): 32dp

---

## Border Radius

| Token | Value | Usage |
|-------|-------|-------|
| `radius_sm` | 8dp | Buttons, input fields |
| `radius_md` | 12dp | Cards, containers |
| `radius_lg` | 16dp | Bottom sheets, modals |
| `radius_xl` | 24dp | Large cards, feature highlights |
| `radius_full` | 999dp | Pills, circular badges |

---

## Elevation/Shadow

### Dark Mode
- No drop shadows (use subtle borders or surface color differentiation)
- Elevated surface = lighter shade (`#1B2838` for cards on `#0A1128` background)

### Light Mode

| Level | Offset | Blur | Spread | Color |
|-------|--------|------|--------|-------|
| Level 1 | 0, 1dp | 3dp | 0 | Black 12% |
| Level 2 | 0, 2dp | 6dp | 0 | Black 12% |
| Level 3 | 0, 4dp | 12dp | 0 | Black 12% |

---

## Component Catalog

### SleepMetricCard

A card displaying a single sleep metric with trend indicator.

**Structure:**
```
┌─────────────────────────┐
│  [icon]  Label          │
│                         │
│      42 min             │  ← Large metric value
│      ▲ 12% vs avg      │  ← Trend indicator
└─────────────────────────┘
```

**Variants:**
- Default (soft blue background)
- Highlighted (violet border for primary metric)
- Compact (smaller, for grid layout)

**Properties:**
- `icon`: IconData
- `label`: String
- `value`: String
- `unit`: String (optional)
- `trend`: TrendDirection (up, down, flat)
- `trendLabel`: String

### RiskLevelBadge

A pill-shaped badge showing risk level.

**Variants:**

| Size | Height | Padding | Font Size |
|------|--------|---------|-----------|
| Small | 24dp | 8dp horizontal | 11sp |
| Medium | 32dp | 12dp horizontal | 14sp |
| Large | 40dp | 16dp horizontal | 16sp |

**Colors:**
- Low: Green background (10% opacity), green text
- Moderate: Amber background (10% opacity), amber text
- High: Red background (10% opacity), red text

**Rules:**
- Always includes text label (never color-only)
- Icon prefix for large variant (shield/warning icon)
- Animated color transition when level changes

### SnoreIntensityGraph

Time-series chart showing snoring intensity throughout the night.

**Implementation:** fl_chart `BarChart` or `LineChart`

**Visual specification:**
- X-axis: Time of night (30-minute intervals)
- Y-axis: Intensity (light, moderate, heavy)
- Colors: Gradient from cyan (light) to amber/orange (heavy)
- Tap interaction: Show event details popup
- Background: Subtle grid lines at 30% opacity

### SleepTimelineChart

Horizontal timeline showing sleep stages and events.

**Implementation:** CustomPainter

**Visual specification:**
- Full width of screen
- Height: 64dp (compact) or 120dp (expanded)
- Bands for estimated sleep depth (color-coded)
- Markers: Dots for events (color by type)
- Zoomable with pinch gesture
- Time labels every hour

**Legend:**
- Deep sleep estimate: Deep navy
- Light sleep estimate: Soft blue
- Awake: Surface variant
- Snoring event: Violet dot
- Disturbance: Amber dot
- Wake event: Cyan dot

### MonitoringPulseIndicator

Animated indicator showing active monitoring.

**Animation:**
- Concentric circles pulsing outward
- 2-second cycle duration
- Colors: Violet to transparent gradient
- Subtle glow effect

**States:**
- Active: Pulsing animation
- Paused: Static with reduced opacity
- Connecting: Faster pulse

### PrivacyShieldIcon

Small indicator showing privacy-safe operation.

**Specification:**
- Size: 20dp
- Shape: Shield with checkmark
- Color: Success green when monitoring
- Tooltip: "Audio analyzed locally, not recorded"

### EventTimelineMarker

Individual event marker on the sleep timeline.

**Specification:**
- Size: 8dp (normal), 12dp (selected)
- Shape: Circle
- Colors by type: snore=violet, disturbance=amber, wake=cyan
- Tap: Expand to show event details card
- Long press: Navigate to event details screen

### MorningCheckInCard

Quick-entry card for morning assessment.

**Structure:**
```
┌─────────────────────────────────────┐
│  Good morning! How did you sleep?   │
│                                     │
│  ★ ★ ★ ★ ☆   (quality rating)     │
│                                     │
│  How refreshed do you feel?         │
│  [───●────────]  (slider)          │
│                                     │
│  Symptoms:                          │
│  [Headache] [Dry Mouth] [Tired]    │
│                                     │
│  [Submit Check-In]                  │
└─────────────────────────────────────┘
```

### DoctorReportPreview

Preview card for generated PDF report.

**Structure:**
```
┌─────────────────────────────────────┐
│  📄 Sleep Screening Report          │
│  Period: Jan 1 - Jan 14, 2024       │
│                                     │
│  14 nights monitored                │
│  Average risk: Moderate             │
│  Key finding: Elevated snoring      │
│                                     │
│  [View PDF]     [Share]             │
└─────────────────────────────────────┘
```

---

## Icon System

### Icon Style
- Outlined icons (not filled) for navigation
- Filled icons for active/selected states
- Custom icons for domain-specific concepts

### Domain Icons

| Concept | Icon Description |
|---------|-----------------|
| Snoring | Sound waves / Zzz |
| Breathing disturbance | Pause/break indicator |
| Wake event | Eye or sun |
| Risk score | Shield with level indicator |
| Privacy | Lock or shield with check |
| Monitoring | Microphone with pulse |
| Report | Document with chart |
| Trends | Upward line chart |

---

## Animation Specifications

### Micro-interactions
- **Duration**: 200-300ms
- **Easing**: `Curves.easeInOut`
- **Examples**: Button press, toggle switch, badge appear

### Page Transitions
- **Duration**: 300-400ms
- **Easing**: `Curves.easeOut` for enter, `Curves.easeIn` for exit
- **Type**: Shared axis (horizontal for navigation depth)

### Data Animations
- **Chart entry**: 800ms with staggered delay per element (50ms)
- **Counter animation**: 600ms with `Curves.decelerate`
- **Risk level change**: 400ms color crossfade

### Monitoring Animations
- **Pulse**: 2000ms cycle, infinite repeat
- **Audio level**: 100ms updates, smooth interpolation
- **Event appear**: 300ms scale + fade in

### Accessibility
- All animations respect `MediaQuery.disableAnimations`
- Reduced motion: instant transitions, no loops
- No flashing content (seizure risk)

---

## Responsive Layout

### Breakpoints

| Range | Layout |
|-------|--------|
| < 360dp | Compact (single column, reduced padding) |
| 360-600dp | Standard (phone, default layout) |
| 600-840dp | Medium (tablet portrait, 2 columns for cards) |
| > 840dp | Expanded (tablet landscape, side panel) |

### Grid System
- Phone: 4 columns, 16dp margins, 8dp gutters
- Tablet portrait: 8 columns, 24dp margins, 16dp gutters
- Tablet landscape: 12 columns, 32dp margins, 16dp gutters
