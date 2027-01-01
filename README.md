# MentorLync

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

MentorLync is a Flutter app that connects people who want advice with experts for 1:1 sessions. A seeker finds an expert and sends a request. Once the expert accepts, the two can chat, start a video call and get an AI summary of the conversation.

> **Status: in progress.** The main flow is written, from sign in to chat. It needs your own Supabase project to run (see [Getting Started](#getting-started)). Payments, expert verification and safety reporting are planned and not built.

---

## Architecture Overview

The codebase is organized into a modular, testable architecture:

```
lib/
├── main.dart                      # App entry point, onboarding flow and role selection
├── core/
│   └── backend.dart               # Supabase settings and current user helpers
├── screens/
│   ├── splash_screen.dart         # SCR-01: Splash
│   ├── onboarding_screen_1_find_expert.dart # SCR-02: Find an expert
│   ├── onboarding_screen_2_chat_call.dart   # SCR-03: Chat and calls
│   ├── onboarding_screen_3_ai_copilot.dart  # SCR-04: AI co-pilot
│   ├── auth_screen.dart           # Email sign up and sign in
│   ├── home_screen.dart           # Experts, Sessions and Profile tabs
│   └── chat_screen.dart           # Real time chat, video call and AI summary
├── theme/
│   └── mentorlync_colors.dart     # Colours and text styles
└── widgets/
    └── onboarding_common.dart     # Shared onboarding components
supabase/
├── schema.sql                     # Tables and row level security policies
└── functions/session-summary/     # Edge Function that calls the Groq API
```

---

## Design System

MentorLync adheres strictly to the locked two-color brand system:
- **Primary Teal (`#0D9488`)**: Primary actions, active states, brand marks, and AI badges.
- **Teal Tint (`#E6F5F3`)**: Chip/badge backgrounds and highlights.
- **White (`#FFFFFF`)**: Base surface and background.
- **Neutral Ink (`#111111`)**: High-contrast readable typography (WCAG 2.1 AA compliant).
- **Typography**: Inter / Poppins SemiBold.

---

## Screen Workflow Diagrams (Ground Level)

### 1. Master Navigation & State Orchestration Workflow
The root coordinator (`OnboardingFlowCoordinator`) manages a non-scrollable `PageView` with an animated `PageController` stepping through the initial lifecycle before handing off to the Flutter `Navigator` stack for role selection, sign in and the home screen.

The mentor, prices, ratings and figures shown on the onboarding screens are sample content.

```mermaid
flowchart TD
    Start(["App Launch: main()"]) --> InitBinding["WidgetsFlutterBinding.ensureInitialized()"]
    InitBinding --> MountApp["Mount MentorLyncApp (MaterialApp, Material3 Theme)"]
    MountApp --> Coordinator["Mount OnboardingFlowCoordinator (Stateful PageView)"]

    subgraph PageView_Orchestration ["PageView Index Controller (320ms easeInOutCubic)"]
        Coordinator --> SCR01["Index 0: SplashScreen (SCR-01)"]
        SCR01 -- "onFinished() [Timer/Anim Complete]" --> SCR02["Index 1: OnboardingFindExpertScreen (SCR-02)"]
        
        SCR02 -- "Explore Experts CTA" --> SCR03["Index 2: OnboardingChatCallScreen (SCR-03)"]
        SCR02 -- "Skip Button" --> SCR04["Index 3: OnboardingAiCoPilotScreen (SCR-04)"]
        
        SCR03 -- "Back Arrow" --> SCR02
        SCR03 -- "Continue CTA" --> SCR04
        SCR03 -- "Skip Button" --> SCR04
        
        SCR04 -- "Back Arrow" --> SCR03
        SCR04 -- "Get Started CTA" --> NavPush["Navigator.push()"]
    end

    subgraph Stack_Navigation ["Route Stack"]
        NavPush --> SCR05["SCR-05: RoleSelectionScreen"]
        SCR05 -- "AppBar Back Button" --> SCR04
        SCR05 -- "Select 'I want advice'" --> Auth["AuthScreen (email sign up / sign in)"]
        SCR05 -- "Select 'I'm an expert'" --> Auth
        Auth -- "Seeker signs in" --> Experts["HomeScreen: Experts tab"]
        Auth -- "Expert signs in" --> Profile["HomeScreen: Profile tab"]
        Experts -- "Request" --> Sessions["HomeScreen: Sessions tab"]
        Profile --> Sessions
        Sessions -- "Open accepted session" --> Chat["ChatScreen"]
    end
```

---

### 2. SCR-01: Splash Screen & Credential Resolution Workflow
Detailed ground-level execution flow for the animated brand entry screen in [`lib/screens/splash_screen.dart`](lib/screens/splash_screen.dart).

```mermaid
flowchart TD
    subgraph Lifecycle ["Component Initialization"]
        S1Init["initState()"] --> Ticker["Attach SingleTickerProviderStateMixin"]
        Ticker --> Ctrl["AnimationController(duration: 1800ms)"]
        Ctrl --> Tween["Tween(begin: 0.0, end: 0.54).animate(CurvedAnimation: easeOutCubic)"]
        Tween --> Fwd["_controller.forward()"]
    end

    subgraph RenderTree ["Visual Layer Assembly"]
        StackMount["Stack with SafeArea (Padding: 24px)"]
        StackMount --> Glow["RadialGradient Background Aura (#0D9488 Tint 90% to 0%)"]
        StackMount --> Header["_SystemConnectedBadge: PillBadge ('SYSTEM CONNECTED', Green Dot)"]
        StackMount --> BrandMark["_MentorLyncMark: CustomPaint(_SwooshPainter) + Rounded Icon"]
        BrandMark --> TextBlock["Title: 'MentorLync' + Subtitle: 'Executive Mentorship & Real-Time Advisory'"]
        TextBlock --> ProgressSection["_CredentialProgressBar: LinearProgressIndicator"]
        
        Fwd -.-> AnimUpdate["AnimatedBuilder: listens to _progress"]
        AnimUpdate ==> ProgressSection
        ProgressSection --> LabelUpdate["'Resolving verified credentials... ' + (progress * 100)%"]
        StackMount --> SecurityBadges["PillBadge: 'Enterprise Grade • Verified Advisory Network' + Escrow Caption"]
    end

    subgraph Trigger ["Completion Dispatch"]
        Tween --> Listener["addStatusListener((status) => ...)"]
        Listener -- "status == AnimationStatus.completed" --> Callback["Invoke widget.onFinished?.call()"]
        Callback --> PageCtrl["PageController.animateToPage(1)"]
    end
```

---

### 3. SCR-02: Onboarding 1 — Find the Right Expert Workflow
Ground-level execution of the mentor discovery value proposition screen in [`lib/screens/onboarding_screen_1_find_expert.dart`](lib/screens/onboarding_screen_1_find_expert.dart).

```mermaid
flowchart TD
    subgraph UI_SCR02 ["Screen Assembly: OnboardingFindExpertScreen"]
        Scaffold02["Scaffold (SurfaceGrey: #F6F7F8)"] --> TopRow["Top Row: StatusDotLabel('CURATED DISCOVERY') + SkipAction"]
        Scaffold02 --> VettedCount["PillBadge('9,400+ Vetted Mentors', Verified Icon)"]
        Scaffold02 --> MentorCard["FeaturePreviewCard (_MentorPreviewCard)"]
        
        subgraph MentorPreviewCard_Structure ["Live Mentor Preview Card Architecture"]
            MentorCard --> ScoreRow["'AI Match Score: 98% Match' + 'Request Session'"]
            MentorCard --> ProfileRow["_AvatarWithOnlineDot ('EV' + Green Online Dot) + Elena Vance + Rate ($120/session)"]
            MentorCard --> RatingRow["Star Rating (4.98, 142 reviews) + 'Available Today' Chip"]
            MentorCard --> TagsWrap["Tags Wrap: #B2B SaaS | #PLG Funnels | #Scale 50M+"]
        end

        Scaffold02 --> HeadlineBlock["OnboardingHeadlineBlock ('Find the Right Expert, Faster')"]
        Scaffold02 --> Dots02["OnboardingProgressDots (activeIndex: 0 / 3)"]
        Scaffold02 --> CTA02["OnboardingPrimaryButton ('Explore Experts')"]
        Scaffold02 --> Footer02["OnboardingFooterCaption ('Step 1 of 3 • Swipe to explore features')"]
    end

    subgraph UserInteraction_SCR02 ["User Decision Engine"]
        CTA02 -- "Tap CTA" --> OnExplore["Trigger onExploreExperts()"]
        OnExplore --> AnimateNext["PageController.animateToPage(2)"]
        
        TopRow -- "Tap 'Skip'" --> OnSkip["Trigger onSkip()"]
        OnSkip --> AnimateFinal["_skipToEnd() -> PageController.animateToPage(3)"]
    end
```

---

### 4. SCR-03: Onboarding 2 — In-App Chat, Voice & Video Workflow
Ground-level execution of the chat and call preview in [`lib/screens/onboarding_screen_2_chat_call.dart`](lib/screens/onboarding_screen_2_chat_call.dart).

```mermaid
flowchart TD
    subgraph UI_SCR03 ["Screen Assembly: OnboardingChatCallScreen"]
        Scaffold03["Scaffold (SurfaceGrey: #F6F7F8)"] --> TopNav03["OnboardingTopBar (Back Arrow + activeIndex: 1 + SkipAction)"]
        Scaffold03 --> Subheader03["Row: StatusDotLabel('IN-APP ADVISORY') + SkipAction"]
        Scaffold03 --> PreviewCard03["_ChatAndCallPreviewCard"]
        
        subgraph ChatAndCall_Components ["Dual Feature Preview Structure"]
            PreviewCard03 --> PrivacyPill["PillBadge ('100% Private • No Phone Numbers')"]
            PreviewCard03 --> ChatCard["_ChatBubbleCard (Elena Vance avatar, 10:42 AM, deck review bubble, double-checks)"]
            PreviewCard03 --> CallCard["_ActiveCallCard (Encrypted Call • 12:48, audio waveform, 'Speaking' badge)"]
            CallCard --> CallControls["Control Dock: Mute Button | Speaker (Active Teal) | Video Button"]
        end

        Scaffold03 --> FeatureChips["Chips: 'Video Calls' + 'Private Chat'"]
        Scaffold03 --> HeadlineBlock03["OnboardingHeadlineBlock ('Chat, Call & Video — All In-App')"]
        Scaffold03 --> Dots03["OnboardingProgressDots (activeIndex: 1 / 3)"]
        Scaffold03 --> CTA03["OnboardingPrimaryButton ('Continue')"]
        Scaffold03 --> Footer03["OnboardingFooterCaption ('Step 2 of 3 • Swipe to explore features')"]
    end

    subgraph UserInteraction_SCR03 ["User Decision Engine"]
        TopNav03 -- "Tap Back Icon" --> NavBack["onBack() -> PageController.animateToPage(1)"]
        CTA03 -- "Tap 'Continue'" --> NavContinue["onContinue() -> PageController.animateToPage(3)"]
        TopNav03 -- "Tap 'Skip'" --> NavSkip["onSkip() -> PageController.animateToPage(3)"]
    end
```

---

### 5. SCR-04: Onboarding 3 — AI Co-Pilot & Agenda Synthesizer Workflow
Ground-level execution of Gemini AI pre-session brief preview in [`lib/screens/onboarding_screen_3_ai_copilot.dart`](lib/screens/onboarding_screen_3_ai_copilot.dart).

```mermaid
flowchart TD
    subgraph UI_SCR04 ["Screen Assembly: OnboardingAiCoPilotScreen"]
        Scaffold04["Scaffold (SurfaceGrey: #F6F7F8)"] --> TopNav04["OnboardingTopBar (Back Arrow + activeIndex: 2)"]
        Scaffold04 --> Subheader04["StatusDotLabel('AI PRE-SESSION BRIEF') + 'Included Free with Every Booking'"]
        Scaffold04 --> PreviewCard04["_AiAgendaPreviewCard"]
        
        subgraph AiAgenda_Components ["Synthesized Pre-Session Agenda Architecture"]
            PreviewCard04 --> AiHeader["AI Co-Pilot Title + 'Smart Agenda Generator' + PillBadge('v2.4 Active')"]
            PreviewCard04 --> MentorContext["Consultation Card: '1:1 Pricing Strategy with Elena Vance' + CheckBadge"]
            PreviewCard04 --> AgendaHeader["Header: SYNTHESIZED AGENDA (3 Target Focus Areas)"]
            PreviewCard04 --> Item1["_AgendaItem(1): 'Unit Economics Audit' (LTV/CAC ratio benchmarks)"]
            PreviewCard04 --> Item2["_AgendaItem(2): 'Tiered Packaging Model' (Self-serve vs Enterprise)"]
            PreviewCard04 --> Item3["_AgendaItem(3): 'Discounting Guardrails' (Upfront incentives & churn rules)"]
            PreviewCard04 --> MetricFooter["Metric Banner: 'Saves ~20 mins of session intro time' + ROI Graph"]
        end

        Scaffold04 --> StatChips["Chips: '3x Higher Session ROI' + 'Pre-Session Brief Auto-Sent'"]
        Scaffold04 --> HeadlineBlock04["OnboardingHeadlineBlock ('Prep Smarter with Your AI Assistant')"]
        Scaffold04 --> Dots04["OnboardingProgressDots (activeIndex: 2 / 3)"]
        Scaffold04 --> CTA04["OnboardingPrimaryButton ('Get Started')"]
        Scaffold04 --> Footer04["OnboardingFooterCaption ('Step 3 of 3 • Ready to find your mentor')"]
    end

    subgraph UserInteraction_SCR04 ["User Decision Engine"]
        TopNav04 -- "Tap Back Icon" --> NavBack04["onBack() -> PageController.animateToPage(2)"]
        CTA04 -- "Tap 'Get Started'" --> OnGetStarted["Trigger onGetStarted()"]
        OnGetStarted --> PushRoute["Navigator.push(context, MaterialPageRoute(RoleSelectionScreen))"]
    end
```

---

### 6. SCR-05: Role Selection Screen Workflow
Ground-level execution for account type bifurcation in [`lib/main.dart`](lib/main.dart).

```mermaid
flowchart TD
    subgraph UI_SCR05 ["Screen Assembly: RoleSelectionScreen"]
        Scaffold05["Scaffold (White Surface)"] --> AppBar05["AppBar: Back Navigation Arrow"]
        Scaffold05 --> Header05["StatusDotLabel('GETTING STARTED')"]
        Scaffold05 --> Title05["Headline: 'How will you use MentorLync?' + Body subtitle"]
        
        Scaffold05 --> CardSeeker["_RoleCard: 'I want advice' (Seeker)"]
        subgraph SeekerCard_Detail ["Recommended Seeker Card"]
            CardSeeker --> SeekerIcon["Person Search Icon (Teal Highlight)"]
            CardSeeker --> SeekerBadge["PillBadge('SEEKER')"]
            CardSeeker --> SeekerCopy["'Connect 1:1 with vetted leaders for career, strategy, and business'"]
        end

        Scaffold05 --> CardExpert["_RoleCard: 'I'm an expert' (Expert)"]
        subgraph ExpertCard_Detail ["Expert Mode Card"]
            CardExpert --> ExpertIcon["Verified Shield Icon"]
            CardExpert --> ExpertBadge["PillBadge('EXPERT')"]
            CardExpert --> ExpertCopy["'Monetize your knowledge, host private calls, and advise ambitious operators'"]
        end

        Scaffold05 --> RoleFooter["Footer: 'You can change your role later from the Profile tab'"]
    end

    subgraph UserDecisions_SCR05 ["Account Selection Handling"]
        AppBar05 -- "Tap Back" --> PopRoute["Navigator.pop() -> Returns to Onboarding 3"]
        CardSeeker -- "Tap Seeker Card" --> SeekerAction["Navigator.push(AuthScreen(asExpert: false))"]
        CardExpert -- "Tap Expert Card" --> ExpertAction["Navigator.push(AuthScreen(asExpert: true))"]
    end
```

---

## Project Specifications & Current Scope

The planning documents in [`docs/`](docs/) describe the full product, including parts that are not built yet:
- **[Product Requirements Document (PRD)](docs/MentorLync_PRD.md)**
- **[Software Requirements Specification (SRS)](docs/MentorLync_SRS.md)**
- **[Technical Requirements Document (TRD)](docs/MentorLync_TRD.md)**
- **[UI/UX Screen Specifications](docs/Design.md)**

### Built

- Splash screen, three onboarding screens and role selection
- Email sign up and sign in with Supabase Auth
- Expert profiles and a list of experts to choose from
- Session requests that an expert can accept or decline
- Real time chat for accepted sessions, using Supabase Realtime
- A video call button that opens a Jitsi Meet room in the browser or the Jitsi app
- An AI summary of the chat with action items, through a Supabase Edge Function and the Groq API
- Row level security on all three tables, so only the two people in a session can read its request and messages

There is one widget test, which checks that the app opens on the splash screen. The sign in, session and chat code has no automated tests yet.

### Planned

- Calls inside the app (WebRTC)
- Credits, payments and escrow
- Expert identity checks
- Safety reporting
- An AI agenda before each session

---

## Getting Started

### Prerequisites
- A Flutter SDK that includes Dart 3.12.2 or later
- Android Studio / Xcode

### Set up the backend

1. Create a new [Supabase](https://supabase.com) project.
2. Open the SQL Editor and run [`supabase/schema.sql`](supabase/schema.sql).
3. For the AI summary, add a Groq API key and deploy the function with the Supabase CLI:

```bash
supabase secrets set GROQ_API_KEY=your-key
supabase functions deploy session-summary
```

### Run the app

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=your-project-url --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Without the two Supabase values the app still opens, but it stops at sign in with a message.

### Check the code

```bash
flutter analyze
flutter test
```

## License
Licensed under the [MIT License](LICENSE).
