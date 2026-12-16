# MentorLync

## SRS — Software Requirements Specification

**Prepared By:** Qaswar Sarfraz

**Prepared For:** Internship / Portfolio Supervisor Review

**Document Version:** 1.0

**Date:** 2026-09-10

**Status:** Draft for Review

## 1. Introduction

### 1.1 Purpose

This SRS defines the functional and non-functional requirements for MentorLync v1, a Flutter mobile app for paid expert consultation via in-app chat, voice, and video, with an integrated AI assistant. It is written for the developer (author), and for QA/design reference so every requirement is independently testable.

### 1.2 Scope

Covers Android and iOS client behavior and the client-facing contract with the Supabase backend, FCM, ZegoCloud, and Gemini API. Excludes internal admin tooling (handled via Supabase Studio, not a coded surface in v1).

### 1.3 Definitions, Acronyms, and Abbreviations

| **Term** | **Definition** |
| --- | --- |
| FR / NFR | Functional Requirement / Non-Functional Requirement |
| Seeker | The user paying for advice/consultation |
| Expert | The verified user providing paid consultations |
| Session credit | Purchased unit redeemable for one consultation |
| FCM | Firebase Cloud Messaging — push notification delivery |
| RLS | Row-Level Security (Supabase/Postgres access-control feature) |

### 1.4 References

No direct competitor benchmark was specified; feature scope was originated from the stated business requirement (“Expert Consultation & AI Mentorship App”) and the user-supplied technical architecture (Flutter + Riverpod + GoRouter, Supabase, FCM, ZegoCloud, Gemini API).

### 1.5 Overview

Section 2 describes the product at a high level; Section 3 lists atomic, testable requirements; Section 4 walks through representative use cases; Section 5 summarizes data/logic; Section 6 traces requirements back to the PRD and forward to the TRD.

## 2. Overall Description

### 2.1 Product Perspective

MentorLync is a new, standalone mobile product (not an extension of an existing system). The Flutter client talks directly to Supabase (Postgres + Auth + Realtime + Storage), a Gemini API wrapper for the AI Assistant, ZegoCloud for call signaling/media, and receives FCM pushes for background events.

### 2.2 Product Functions (Summary)

- Authentication & role-based onboarding (Seeker / Expert).
- Expert application, verification-pending state, and public profile listing.
- Search, filter, and browse experts.
- Book a chat/audio/video session against expert availability.
- Real-time chat with text/image/voice-note/file messages.
- Real-time audio/video calling with background/killed-app incoming-call delivery.
- AI Assistant chat with a free-tier daily quota.
- Session-credit purchase and Pro subscription management.
- Ratings/reviews, session history, notifications, reporting/blocking, profile/settings.
### 2.3 User Classes and Characteristics

| **User Class** | **Access Level** | **Technical Proficiency** |
| --- | --- | --- |
| Seeker | Standard authenticated user; can browse, book, chat, call, pay | Low–medium; general smartphone user |
| Expert | Standard authenticated user + expert-only screens (dashboard, availability, requests) after admin approval | Medium; comfortable managing a schedule/pricing |
| Admin (Supabase Studio, out-of-app) | Full database access via Supabase dashboard, not the mobile client | Technical — developer/operator |

### 2.4 Operating Environment

Android 8.0 (API 26) and above; iOS 14 and above. Client built with Flutter (stable channel) using Riverpod for state and GoRouter for navigation. Backend: Supabase-hosted Postgres. No web or desktop client in v1.

### 2.5 Design and Implementation Constraints

- All chat/call communication must stay in-app — no feature may expose a user's raw phone number or email to another user.
- Incoming-call UI must be deliverable via native call-style notification (CallKit on iOS, ConnectionService/full-screen intent on Android) since a normal heads-up notification is insufficient for a ringing-call UX.
- AI Assistant messages must be visually distinguishable from human-expert chat messages at all times (safety/clarity constraint, not just styling preference).
### 2.6 Assumptions and Dependencies

- Supabase, FCM, ZegoCloud, and Gemini API availability/free-tier limits as documented in the PRD §12 and TRD §3.
- Exact session-credit pricing and free AI quota values are configurable constants pending business finalization (see SRS §2.6 dependency and PRD §15 Open Questions).
- Payment gateway is not finalized; FR-44–FR-48 below are written gateway-agnostic and will be finalized once TRD §7 names the provider.
## 3. Specific Requirements

### 3.1 Functional Requirements

#### Auth & Onboarding (FR-01–FR-09)

| **ID** | **Requirement** |
| --- | --- |
| FR-01 | The system shall allow a new user to register using email/password or Google OAuth via Supabase Auth. |
| FR-02 | The system shall require a role selection (Seeker or Expert) before completing signup. |
| FR-03 | The system shall allow a Seeker to later apply for Expert status without creating a new account. |
| FR-04 | The system shall display exactly one splash screen and three onboarding screens on first launch only. |
| FR-05 | The system shall allow password reset via an emailed reset link. |
| FR-06 | The system shall verify a new email address via a one-time code before granting full account access. |
| FR-07 | The system shall persist the authenticated session so a returning user is not required to log in on every app open. |
| FR-08 | The system shall route a user with role = Expert and application status = Pending to an “Under Review” screen after login, while still permitting Seeker-mode browsing. |
| FR-09 | The system shall reject signup if the Terms & Privacy checkbox is not acknowledged. |

#### Expert Application & Verification (FR-10–FR-14)

| **ID** | **Requirement** |
| --- | --- |
| FR-10 | The system shall collect basic info, expertise tags (max 5), and a bio in Expert Application Step 1. |
| FR-11 | The system shall require at least one credential/ID upload in Expert Application Step 2. |
| FR-12 | The system shall require at least one session type, its price, and a non-empty availability grid in Expert Application Step 3. |
| FR-13 | The system shall set a new expert application's status to Pending and exclude it from search results until an admin sets status to Approved. |
| FR-14 | The system shall notify the applicant (push + in-app) when their application status changes. |

#### Discovery & Search (FR-15–FR-19)

| **ID** | **Requirement** |
| --- | --- |
| FR-15 | The system shall display experts grouped by category on the Home screen. |
| FR-16 | The system shall allow keyword search across expert name, headline, and expertise tags. |
| FR-17 | The system shall allow filtering search results by price range, minimum rating, session type, and same-day availability. |
| FR-18 | The system shall display an explicit empty state when a search/filter combination returns zero experts. |
| FR-19 | The system shall show only experts with application status = Approved in any search or browse result. |

#### Booking (FR-20–FR-24)

| **ID** | **Requirement** |
| --- | --- |
| FR-20 | The system shall let a Seeker choose a session type (chat/audio/video) and see its price before selecting a time slot. |
| FR-21 | The system shall only display time slots the expert has marked available and not already booked. |
| FR-22 | The system shall require payment (session credit deduction or active Pro-discounted charge) before a booking is marked Confirmed. |
| FR-23 | The system shall allow a Seeker to cancel a Confirmed booking according to the stated cancellation policy. |
| FR-24 | The system shall notify the Expert (push + in-app) immediately when a new booking request is created. |

#### Chat (FR-25–FR-30)

| **ID** | **Requirement** |
| --- | --- |
| FR-25 | The system shall deliver text messages between two users in real time using Supabase Realtime. |
| FR-26 | The system shall support image, voice-note, and file attachments within a chat conversation. |
| FR-27 | The system shall show a typing indicator and read receipts within an active conversation. |
| FR-28 | The system shall allow exactly one free introductory message from a Seeker to an Expert before requiring a paid session or purchased chat credit to continue. |
| FR-29 | The system shall persist full chat history so previously exchanged messages remain visible after the input is locked. |
| FR-30 | The system shall send a push notification for a new message when the recipient's app is backgrounded or closed. |

#### Voice & Video Calling (FR-31–FR-36)

| **ID** | **Requirement** |
| --- | --- |
| FR-31 | The system shall initiate an audio or video call between a Seeker and Expert only within an active/confirmed session. |
| FR-32 | The system shall present a full-screen incoming-call UI to the recipient even when the app is backgrounded or force-quit. |
| FR-33 | The system shall allow the recipient to Accept, Decline, or respond with a chat message instead of answering. |
| FR-34 | The system shall provide in-call controls for mute, camera toggle, camera switch, speaker, and end-call. |
| FR-35 | The system shall display a post-call summary showing duration and cost deducted. |
| FR-36 | The system shall prompt the Seeker to rate the session immediately after a completed call. |

#### AI Assistant (FR-37–FR-40)

| **ID** | **Requirement** |
| --- | --- |
| FR-37 | The system shall provide a Gemini-powered AI Assistant chat visually distinct from human-expert chat. |
| FR-38 | The system shall limit Free-tier users to a configurable maximum number of AI Assistant queries per rolling 24-hour period. |
| FR-39 | The system shall display the remaining daily AI query count to Free-tier users at all times within the AI Assistant screen. |
| FR-40 | The system shall grant Pro subscribers unlimited AI Assistant queries. |

#### Notifications (FR-41–FR-43)

| **ID** | **Requirement** |
| --- | --- |
| FR-41 | The system shall deliver push notifications via FCM for new messages, call invites, booking updates, and payment events. |
| FR-42 | The system shall allow a user to toggle notification categories independently in Settings. |
| FR-43 | The system shall display an in-app notification list grouped by Today/Earlier, independent of whether push was delivered. |

#### Payments, Wallet & Subscription (FR-44–FR-48)

| **ID** | **Requirement** |
| --- | --- |
| FR-44 | The system shall allow a Seeker to purchase a session-credit pack via the integrated payment gateway. |
| FR-45 | The system shall allow a Seeker to subscribe to Pro (monthly or yearly) and reflect the discounted session price immediately upon successful payment. |
| FR-46 | The system shall display a wallet screen showing current credit balance and a full transaction history. |
| FR-47 | The system shall allow a subscribed user to view and cancel their Pro subscription from Settings. |
| FR-48 | The system shall never deduct a session credit or charge a subscription-gated action without a corresponding successful payment/credit-check server-side. |

#### Reviews, History & Safety (FR-49–FR-59)

| **ID** | **Requirement** |
| --- | --- |
| FR-49 | The system shall allow a Seeker to submit a 1–5 star rating and optional text review after a completed session. |
| FR-50 | The system shall recompute and display an expert's average rating whenever a new review is submitted. |
| FR-51 | The system shall prevent a Seeker from submitting more than one review per completed session. |
| FR-52 | The system shall display an Expert's booking requests, allowing Accept or Decline actions. |
| FR-53 | The system shall display an Expert dashboard summarizing earnings, completed session count, and average rating. |
| FR-54 | The system shall allow an Expert to block out or open availability slots on a calendar view. |
| FR-55 | The system shall display full session history (Upcoming/Completed/Cancelled) for both roles. |
| FR-56 | The system shall generate a downloadable receipt for each completed, paid session. |
| FR-57 | The system shall allow a user to report another user with a reason and optional evidence attachment. |
| FR-58 | The system shall allow a user to block another user, independent of whether a report was filed, immediately preventing further chat/call contact from that user. |
| FR-59 | The system shall allow a user to request account deletion from Settings, with a confirmation step. |

### 3.2 Non-Functional Requirements

| **Category** | **Requirement** |
| --- | --- |
| Performance | Chat message delivery latency shall not exceed 1 second under normal network conditions; screen transitions shall complete within 250ms. |
| Security | All data in transit shall use TLS 1.2+; Supabase Row-Level Security (RLS) shall enforce that a user can only read/write their own records or records of an active counterparty session. |
| Usability | All primary actions shall be reachable within 3 taps from the relevant home screen; the app shall support Dynamic Type up to 130% without layout breakage. |
| Reliability | Incoming call notifications shall be delivered with at least 99% success rate under normal connectivity, including backgrounded/killed-app states. |
| Availability | The app shall degrade gracefully (cached read-only content) rather than crash when offline. |
| Maintainability | Business logic (pricing, quota, credit deduction) shall live server-side (Supabase Edge Functions) so client updates are not required for business-rule changes. |
| Scalability | The database schema shall support pagination on all list endpoints (experts, messages, reviews) to remain performant beyond initial launch scale. |
| Accessibility | The app shall meet WCAG 2.1 AA color contrast and provide screen-reader labels on all icon-only controls. |

### 3.3 External Interface Requirements

#### User Interfaces

Native-feeling Flutter Material 3 (Android) / Cupertino-aligned (iOS) UI per the design tokens in MentorLync_SCREENS.md §0.

#### Software Interfaces

- Supabase (Auth, Postgres, Realtime, Storage) — primary backend.
- Google Gemini API (google_generative_ai package) — AI Assistant.
- ZegoCloud SDK (zego_uikit_prebuilt_call) — audio/video calling and call invitation service.
- Firebase Cloud Messaging — push notification delivery.
- Payment gateway — provider TBD (see Open Questions); integrated behind a single abstracted payment-service interface.
#### Communication Interfaces

All network communication over HTTPS/TLS; Supabase Realtime over secure WebSocket; call media negotiated by ZegoCloud's SDK (typically SRTP over UDP with TCP fallback).

## 4. Use Cases

#### UC-1: Free-path AI query (unauthenticated value, no payment)

Actor: Seeker. Precondition: Logged in, within daily AI quota. Main flow: (1) Open AI Assistant tab. (2) Type a question. (3) Receive Gemini-generated response. (4) Quota counter decrements. (5) Option to continue chatting or search for a human expert.

#### UC-2: Gated paid booking

Actor: Seeker. Precondition: Logged in, insufficient session credits. Main flow: (1) Select expert, choose session type/slot. (2) Attempt to confirm booking. (3) System detects zero credits and no active Pro discount coverage. (4) Redirect to Package/Payment screen. (5) Complete purchase. (6) Return to booking confirmation, now payable. (7) Booking status set to Confirmed.

#### UC-3: Upgrade/conversion path

Actor: Seeker. Precondition: Free-tier, AI quota exhausted mid-conversation. Main flow: (1) Quota-exhausted message shown in place of a response. (2) Upgrade prompt with Pro benefits shown. (3) Seeker taps Subscribe. (4) Completes payment on Subscription Plans screen. (5) Returns to AI Assistant with unlimited queries unlocked immediately.

#### UC-4: Incoming call while app is backgrounded

Actor: Expert. Precondition: App open earlier this session but currently backgrounded. Main flow: (1) Seeker initiates video call for a Confirmed booking. (2) FCM high-priority + ZegoCloud call invite triggers native call UI on Expert's device. (3) Expert accepts from lock screen. (4) App foregrounds directly into the in-call screen.

#### UC-5: Safety report

Actor: Seeker. Precondition: Completed or in-progress session with an Expert behaving inappropriately. Main flow: (1) Open chat or call screen options. (2) Select Report. (3) Choose reason, optionally attach evidence. (4) Submit — report queued for admin review in Supabase; Seeker separately given the option to Block, which takes effect immediately regardless of report outcome.

## 5. Data & Formula Dictionary

| **Module** | **Core Logic (summary)** |
| --- | --- |
| Session pricing | final_price = base_rate[session_type] × (1 − pro_discount_pct if subscriber else 0). Full derivation and worked example: TRD §8. |
| AI quota reset | remaining_queries resets to daily_limit at 24h rolling window from first query of the window, tracked server-side. Full logic: TRD §8. |
| Average rating | avg_rating = SUM(review.stars) / COUNT(review) for a given expert_id, recomputed on each new review insert. Full logic: TRD §8. |

## 6. Requirements Traceability Matrix

| **PRD Feature** | **SRS Requirement ID(s)** | **TRD Section** |
| --- | --- | --- |
| 8.1 Authentication & Onboarding | FR-01–FR-09 | §9 Authentication & Authorization |
| 8.2 Expert Application & Verification | FR-10–FR-14 | §6 Database Schema (expert_profiles) |
| 8.3 Discovery & Search | FR-15–FR-19 | §7 API Endpoint Specification |
| 8.4 Booking & Scheduling | FR-20–FR-24 | §8 Calculation Engine (pricing) |
| 8.5 In-App Chat | FR-25–FR-30 | §5 Backend Architecture (Realtime) |
| 8.6 Voice & Video Calling | FR-31–FR-36 | §4 Frontend Architecture (Zego integration) |
| 8.7 AI Assistant | FR-37–FR-40 | §8 Calculation Engine (quota logic) |
| 8.8 Payments, Wallet & Subscription | FR-44–FR-48 | §7 API Endpoint Specification (Billing) |
| 8.9 Reviews, History & Safety | FR-49–FR-59 | §6 Database Schema (reviews, reports) |

## 7. Approval & Sign-off

| **Name** | **Role** | **Date** | **Approval** |
| --- | --- | --- | --- |
|  | Supervisor / Reviewer |  |  |
| Qaswar Sarfraz | Developer / Author | 2026-09-10 | Self-submitted for review |

