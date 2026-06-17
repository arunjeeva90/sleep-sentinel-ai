# Sleep Sentinel AI - Architecture Diagrams

## 1. System Overview

```mermaid
graph TB
    subgraph Device["Android Device"]
        subgraph App["Sleep Sentinel AI"]
            UI["Presentation Layer<br/>(Flutter UI)"]
            Domain["Domain Layer<br/>(Business Logic)"]
            Data["Data Layer<br/>(Storage)"]
            AI["AI Layer<br/>(Detection)"]
            Services["Services Layer<br/>(Platform)"]
        end
        Mic["Microphone"]
        Storage["Encrypted Storage"]
        Keystore["Android Keystore"]
    end

    Mic --> Services
    Services --> AI
    AI --> Domain
    Domain --> UI
    Domain --> Data
    Data --> Storage
    Storage --> Keystore

    style Device fill:#0A1128,stroke:#6C63FF,color:#DEE2E6
    style App fill:#1B2838,stroke:#00BCD4,color:#DEE2E6
```

## 2. Audio Pipeline Flow

```mermaid
flowchart TD
    A[Microphone Input<br/>16kHz Mono PCM] --> B[Rolling Buffer<br/>Max 30 seconds]
    B --> C{Window Extraction<br/>1s window, 0.5s hop}
    C --> D[Feature Extraction]
    
    D --> D1[RMS Energy]
    D --> D2[Peak Amplitude]
    D --> D3[ZCR]
    D --> D4[Spectral Centroid]
    D --> D5[Spectral Rolloff]
    D --> D6[Band Energy]
    D --> D7[Mel Spectrogram*]
    D --> D8[MFCC*]
    
    D1 & D2 & D3 & D4 & D5 & D6 & D7 & D8 --> E[AudioFeatureVector]
    
    E --> F[Event Detectors]
    
    B --> G{Snippet Opt-In?}
    G -->|No| H[Discard after processing]
    G -->|Yes + Event| I[Extract Snippet<br/>Max 15s]
    I --> J[Encrypt AES-256-GCM]
    J --> K[Store Encrypted File]
    
    F --> L[Event Aggregation]
    L --> M[Session Storage<br/>SQLite/Drift]
    
    style A fill:#6C63FF,color:#fff
    style B fill:#FF5252,color:#fff
    style H fill:#4CAF50,color:#fff
    style K fill:#FFC107,color:#000
```

## 3. Event Detection Flow

```mermaid
flowchart LR
    FV[AudioFeatureVector] --> SD[SnoreEventDetector]
    FV --> GC[GaspChokeEventDetector]
    FV --> SP[SilencePauseDetector]
    FV --> MW[MovementWakeDetector]
    
    SP --> BDP[BreathingDisturbancePatternDetector]
    GC --> BDP
    
    SD & GC & SP & MW & BDP --> SWE[SleepWakeEstimator]
    
    SD --> EA[Event Aggregator]
    GC --> EA
    SP --> EA
    MW --> EA
    BDP --> EA
    SWE --> EA
    
    EA --> RSE[RiskScoreEngine]
    EA --> SS[Session Storage]
    RSE --> SS
    
    style FV fill:#6C63FF,color:#fff
    style RSE fill:#FFC107,color:#000
    style SS fill:#00BCD4,color:#fff
```

## 4. Data Flow Diagram

```mermaid
flowchart TD
    subgraph Input["Data Sources"]
        MIC[Microphone]
        USER[User Input]
        MODEL[TFLite Models]
    end
    
    subgraph Processing["Processing"]
        BUFFER[Rolling Buffer]
        FEAT[Feature Extraction]
        DETECT[Event Detection]
        RISK[Risk Scoring]
    end
    
    subgraph Storage["Persistent Storage"]
        DB[(SQLite Database)]
        SNIP[Encrypted Snippets]
        PDF[PDF Reports]
    end
    
    subgraph Output["User-Facing Output"]
        DASH[Dashboard]
        REPORT[Sleep Report]
        TREND[Trends View]
        EXPORT[Doctor Export]
    end
    
    MIC --> BUFFER
    BUFFER --> FEAT
    FEAT --> DETECT
    MODEL --> DETECT
    DETECT --> RISK
    USER --> RISK
    
    DETECT --> DB
    RISK --> DB
    USER --> DB
    DETECT -.->|if opt-in| SNIP
    
    DB --> DASH
    DB --> REPORT
    DB --> TREND
    DB --> PDF
    PDF --> EXPORT
    
    style Input fill:#112240,stroke:#6C63FF,color:#DEE2E6
    style Processing fill:#112240,stroke:#00BCD4,color:#DEE2E6
    style Storage fill:#112240,stroke:#FFC107,color:#DEE2E6
    style Output fill:#112240,stroke:#4CAF50,color:#DEE2E6
```

## 5. Clean Architecture Layers

```mermaid
graph TB
    subgraph Presentation["Presentation Layer"]
        direction LR
        Screens["Screens"]
        Widgets["Widgets"]
        Providers["Riverpod Providers"]
    end
    
    subgraph DomainLayer["Domain Layer (Core)"]
        direction LR
        Entities["Entities"]
        UseCases["Use Cases"]
        RepoInterfaces["Repository Interfaces"]
    end
    
    subgraph DataLayer["Data Layer"]
        direction LR
        RepoImpl["Repository Implementations"]
        DAOs["DAOs"]
        DTOs["DTOs & Mappers"]
    end
    
    subgraph AILayer["AI Layer"]
        direction LR
        Detectors["Event Detectors"]
        Features["Feature Extractors"]
        Models["Model Inference"]
    end
    
    subgraph ServicesLayer["Services Layer"]
        direction LR
        AudioSvc["Audio Service"]
        StorageSvc["Storage Service"]
        NotifSvc["Notification Service"]
    end
    
    Presentation --> DomainLayer
    DataLayer --> DomainLayer
    AILayer --> DomainLayer
    ServicesLayer --> DataLayer
    ServicesLayer --> AILayer
    
    style Presentation fill:#6C63FF,color:#fff
    style DomainLayer fill:#00BCD4,color:#fff
    style DataLayer fill:#4CAF50,color:#fff
    style AILayer fill:#FFC107,color:#000
    style ServicesLayer fill:#FF5252,color:#fff
```

## 6. Storage Schema

```mermaid
erDiagram
    USER_PROFILES {
        int id PK
        int age
        string sex
        float bmi
        string known_conditions
        string treatments
        string sleep_schedule
        datetime created_at
        datetime updated_at
    }
    
    SLEEP_SESSIONS {
        int id PK
        int user_id FK
        datetime start_time
        datetime end_time
        int duration_minutes
        float risk_score
        string risk_level
        string status
        datetime created_at
    }
    
    AUDIO_EVENTS {
        int id PK
        int session_id FK
        string event_type
        datetime timestamp
        int duration_ms
        float confidence
        string detector_id
        string model_version
        blob feature_summary
    }
    
    SNORE_EVENTS {
        int id PK
        int event_id FK
        string intensity
        float frequency_hz
        string pattern
        float snoring_burden
    }
    
    SUSPECTED_BREATHING_DISTURBANCES {
        int id PK
        int event_id FK
        int silence_duration_ms
        bool followed_by_gasp
        string severity
        float estimated_frequency_per_hour
    }
    
    WAKE_EVENTS {
        int id PK
        int event_id FK
        string wake_type
        float movement_intensity
    }
    
    MORNING_CHECK_INS {
        int id PK
        int session_id FK
        int sleep_quality_rating
        int refreshedness_rating
        string symptoms
        string notes
        datetime submitted_at
    }
    
    NIGHTLY_REPORTS {
        int id PK
        int session_id FK
        blob metrics_json
        float risk_score
        string risk_level
        blob timeline_json
        blob event_summary_json
        datetime generated_at
    }
    
    APP_SETTINGS {
        int id PK
        bool snippet_storage_enabled
        string sensitivity_level
        bool notifications_enabled
        string theme_mode
        int data_retention_days
        int snippet_retention_days
    }
    
    SNIPPET_METADATA {
        int id PK
        int event_id FK
        string file_path
        int duration_ms
        bool encrypted
        int file_size_bytes
        datetime created_at
    }
    
    MODEL_METADATA {
        int id PK
        string model_id
        string version
        string model_type
        float reported_accuracy
        int size_bytes
        string input_format
        string output_format
        datetime trained_date
        datetime loaded_at
    }
    
    USER_PROFILES ||--o{ SLEEP_SESSIONS : "has"
    SLEEP_SESSIONS ||--o{ AUDIO_EVENTS : "contains"
    SLEEP_SESSIONS ||--o| MORNING_CHECK_INS : "has"
    SLEEP_SESSIONS ||--o| NIGHTLY_REPORTS : "generates"
    AUDIO_EVENTS ||--o| SNORE_EVENTS : "may be"
    AUDIO_EVENTS ||--o| SUSPECTED_BREATHING_DISTURBANCES : "may be"
    AUDIO_EVENTS ||--o| WAKE_EVENTS : "may be"
    AUDIO_EVENTS ||--o| SNIPPET_METADATA : "may have"
```

## 7. Monitoring Session State Machine

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Calibrating: Start Monitoring
    Calibrating --> Active: Calibration Complete
    Calibrating --> Error: Calibration Failed
    Active --> Paused: Interruption (call/alarm)
    Paused --> Active: Resume (after 5s delay)
    Paused --> Stopped: User Stop
    Active --> Stopped: User Stop
    Active --> Error: Audio Error
    Error --> Active: Auto-Retry
    Error --> Stopped: Max Retries Exceeded
    Stopped --> Processing: Generate Report
    Processing --> Complete: Report Ready
    Complete --> [*]
    
    Active --> Active: Process Window (every 0.5s)
```

## 8. Risk Score Calculation Flow

```mermaid
flowchart TD
    subgraph Inputs["Input Factors"]
        DC[Suspected Disturbance Count<br/>Weight: 0.30]
        SB[Snoring Burden %<br/>Weight: 0.20]
        SI[Max Snore Intensity<br/>Weight: 0.10]
        CP[Disturbance Clustering<br/>Weight: 0.15]
        WC[Wake Count<br/>Weight: 0.10]
        MS[Morning Symptoms<br/>Weight: 0.15]
    end
    
    DC --> NORM[Normalize to 0-1 Scale]
    SB --> NORM
    SI --> NORM
    CP --> NORM
    WC --> NORM
    MS --> NORM
    
    NORM --> WEIGHT[Apply Weights]
    WEIGHT --> SUM[Weighted Sum]
    SUM --> THRESH{Score Thresholds}
    
    THRESH -->|"< 0.3"| LOW[Low Risk]
    THRESH -->|"0.3 - 0.6"| MOD[Moderate Risk]
    THRESH -->|"> 0.6"| HIGH[High Risk]
    
    LOW --> DISPLAY[Display with Breakdown]
    MOD --> DISPLAY
    HIGH --> DISPLAY
    
    style LOW fill:#4CAF50,color:#fff
    style MOD fill:#FFC107,color:#000
    style HIGH fill:#FF5252,color:#fff
```

## 9. User Flow - Monitoring Session

```mermaid
flowchart TD
    START[User Opens App] --> DASH[Home Dashboard]
    DASH --> TAP[Tap Start Monitoring]
    TAP --> PERM{Microphone Permission?}
    PERM -->|No| REQ[Request Permission]
    REQ -->|Granted| CAL[Room Calibration Check]
    REQ -->|Denied| MSG[Show Permission Needed Message]
    PERM -->|Yes| CAL
    
    CAL --> MON[Active Monitoring Screen]
    MON --> |Events Detected| LOG[Log Events to DB]
    LOG --> MON
    
    MON --> STOP[User Taps Stop]
    STOP --> CLEAR[Clear Audio Buffer]
    CLEAR --> PROC[Process Session Data]
    PROC --> REPORT[Generate Nightly Report]
    REPORT --> CHECKIN[Morning Check-In Prompt]
    CHECKIN --> SUBMIT[Submit Check-In]
    SUBMIT --> RISK[Calculate Risk Score]
    RISK --> VIEW[View Sleep Report]
    
    style START fill:#6C63FF,color:#fff
    style MON fill:#00BCD4,color:#fff
    style CLEAR fill:#4CAF50,color:#fff
    style VIEW fill:#6C63FF,color:#fff
```
