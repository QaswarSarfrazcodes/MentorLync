# MentorLync

**Executive Mentorship & Real-Time Advisory Platform**

MentorLync is a production-grade Flutter application (Android + iOS) that connects individuals seeking high-impact advice with verified human experts for 1:1 chat, voice, and video consultations. It features an integrated Gemini-powered AI Assistant to help seekers synthesize agendas and prepare sharper questions prior to consultations, while guaranteeing escrow protection and keeping all communication securely in-app without exchanging personal phone numbers.

---

## Architecture Overview

The codebase is organized into a modular, testable architecture:

```
lib/
├── main.dart                      # App entry point & OnboardingFlowCoordinator
├── screens/                       # Screen routes and views
│   ├── splash_screen.dart         # SCR-01: Determinate credential loading splash
│   ├── onboarding_screen_1_find_expert.dart # SCR-02: Vetted mentor discovery
│   ├── onboarding_screen_2_chat_call.dart   # SCR-03: WebRTC in-app calling & chat
│   └── onboarding_screen_3_ai_copilot.dart  # SCR-04: AI Co-Pilot & agenda builder
├── theme/
│   └── mentorlync_colors.dart     # Two-color brand design system (Teal #0D9488 + White)
└── widgets/
    └── onboarding_common.dart     # Reusable components (PillBadge, FeatureCards, CTA buttons)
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

## Project Specifications

Full documentation specifications converted from official project deliverables:
- **[Product Requirements Document (PRD)](MentorLync_PRD.md)**
- **[Software Requirements Specification (SRS)](MentorLync_SRS.md)**
- **[Technical Requirements Document (TRD)](MentorLync_TRD.md)**
- **[UI/UX Screen Specifications](Desighn.md)**

---

## Getting Started

### Prerequisites
- Flutter SDK `^3.12.2` / `^3.44.0`
- Android Studio / Xcode

### Installation & Execution
```bash
# Get dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Launch on emulator/device
flutter run
```
