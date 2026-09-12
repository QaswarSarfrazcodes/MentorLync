# MentorLync

## TRD — Technical Requirements Document

**Prepared By:** Qaswar Sarfraz

**Prepared For:** Internship / Portfolio Supervisor Review

**Document Version:** 1.0

**Date:** 2026-09-10

**Status:** Draft for Review

## 1. Document Control

| **Version** | **Date** | **Author** | **Change Description** |
| --- | --- | --- | --- |
| 1.0 | 2026-09-10 | Qaswar Sarfraz | Initial draft |

## 2. System Architecture Overview

Three-tier client-serverless architecture. (1) Flutter client (Riverpod state, GoRouter navigation) on Android/iOS. (2) Supabase as the primary backend-as-a-service layer: Postgres database with Row-Level Security, Realtime subscriptions for chat, Auth (email + Google OAuth), and Storage for avatars/attachments/credential uploads; business-rule logic (pricing, quota, credit deduction) runs in Supabase Edge Functions rather than client-side. (3) Three specialized third-party services sit alongside Supabase: Firebase Cloud Messaging (push delivery only — no Firestore/Firebase DB is used), ZegoCloud (call signaling + media transport), and Google Gemini API (AI Assistant inference). The client never talks directly to a database driver — all reads/writes go through the Supabase client SDK, which enforces RLS.

ASCII overview:

[Flutter App] → (Supabase SDK: Auth/Postgres/Realtime/Storage) → [Supabase Edge Functions] → (webhook) → [FCM]
[Flutter App] → (Gemini SDK) → [Google Gemini API]
[Flutter App] ↔ (Zego SDK, call invite + media) ↔ [ZegoCloud] ↔ (Flutter App, peer)

## 3. Technology Stack

| **Layer** | **Technology** | **Why** |
| --- | --- | --- |
| Frontend framework | Flutter (stable channel) | Single codebase for Android + iOS, per stated project goal |
| State management | Riverpod | As specified; testable, compile-safe DI over Provider |
| Routing | GoRouter | As specified; declarative routing, deep-link support for FCM taps |
| Auth & Database | Supabase (Postgres + Auth + Realtime + Storage) | Free-tier friendly (50k MAU), Google OAuth built in, Realtime for chat |
| Push notifications | Firebase Cloud Messaging | Free, unlimited background push; required for call/message alerts |
| Audio/video calling | ZegoCloud (zego_uikit_prebuilt_call) | 10,000 free minutes/month; built-in call invitation service handles backgrounded/killed-app ringing |
| AI Assistant | Google Gemini API (google_generative_ai package) | As specified; model gemini-1.5-flash for cost/latency balance |
| Backend business logic | Supabase Edge Functions (Deno/TypeScript) | Keeps pricing/quota/credit logic server-authoritative, not trusting client-computed values |

Note: model name gemini-1.5-flash is used as specified in the original stack requirements. Google's available Gemini model lineup changes over time — confirm the current equivalent model name is still active before final build (see PRD §12 Assumptions).

## 4. Frontend Architecture

Routing structure (GoRouter, role-aware):

- /splash → /onboarding (3 pages) → /role-select → /signup | /login
- Seeker shell: /home, /search, /chats, /ai, /profile (bottom nav) with nested routes for expert detail, booking, wallet, etc.
- Expert shell: /dashboard, /requests, /chats, /profile (bottom nav) with nested routes for availability, application steps.
- Shared modal/full-screen routes: /call/incoming, /call/active, /chat/:id, /report, /settings/*.
Shared components: ExpertCard, SessionTypeChip, RatingStars, EmptyState, OfflineBanner, AiBadge — built once in a /widgets library and reused per Screens.md §0 design tokens, so no screen invents its own card/button style.

Gated-feature rendering: a locked chat input (after the one free message) renders the historical thread normally but replaces the input bar with an inline “Book a session to continue” CTA — never a blurred/fake-preview pattern, since chat content itself isn't the gated asset, continued access is. AI Assistant quota-exhausted state replaces the input bar similarly with an upgrade CTA. Both states are driven by a server-computed flag (can_send: boolean) returned with the conversation/quota fetch — the client never decides gating locally.

## 5. Backend Architecture

Request lifecycle: Client → Supabase client SDK (attaches JWT) → Postgres RLS policy check → (for business-rule actions) Edge Function → Postgres write → Realtime broadcast to subscribed clients → (if recipient offline) Edge Function calls FCM HTTP v1 API.

Folder/module structure (Edge Functions, one responsibility per function):

- functions/create-booking — validates slot availability, computes price (§8), deducts credit or validates Pro coverage, writes booking row, triggers Expert notification.
- functions/redeem-ai-query — checks/decrements daily quota before proxying to Gemini API; returns Gemini response only on success.
- functions/submit-review — validates one-review-per-session, inserts review, recomputes expert average rating.
- functions/on-new-message (DB trigger → function) — sends FCM push to recipient if not currently subscribed to the Realtime channel.
- functions/zego-call-token — issues a short-lived ZegoCloud auth token per call, scoped to the two participants of a Confirmed booking only.
Pure business-logic (pricing math, quota math, rating math) is written as plain, unit-testable TypeScript functions imported by the Edge Functions above, kept separate from the HTTP-handling wrapper code, per SRS NFR “Maintainability” and enabling §13 unit tests.

## 6. Database Schema

#### profiles

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK | = auth.users.id |
| role | enum(seeker, expert) | Primary role; an expert row also implies seeker-mode access |
| full_name | text |  |
| avatar_url | text | Supabase Storage path |
| fcm_token | text | Latest device token for push |
| created_at | timestamptz |  |

#### expert_profiles

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| profile_id | uuid, PK, FK → profiles.id |  |
| headline | text |  |
| bio | text |  |
| expertise_tags | text[] | Max 5 enforced at application step |
| credential_url | text | Storage path to uploaded ID/certificate |
| application_status | enum(pending, approved, rejected) | Drives search visibility — FR-13, FR-19 |
| rate_chat | numeric | Price per chat session |
| rate_audio | numeric | Price per audio session |
| rate_video | numeric | Price per video session |
| avg_rating | numeric | Denormalized, recomputed on review insert |

#### availability_slots

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK |  |
| expert_id | uuid, FK → expert_profiles.profile_id |  |
| start_time | timestamptz |  |
| end_time | timestamptz |  |
| is_booked | boolean | Set true atomically on booking confirmation |

#### bookings

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK |  |
| seeker_id | uuid, FK → profiles.id |  |
| expert_id | uuid, FK → expert_profiles.profile_id |  |
| slot_id | uuid, FK → availability_slots.id |  |
| session_type | enum(chat, audio, video) |  |
| price_charged | numeric | Server-computed at booking time, per §8 |
| status | enum(pending_payment, confirmed, completed, cancelled) |  |
| created_at | timestamptz |  |

#### chats / messages

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| chats.id | uuid, PK |  |
| chats.user1_id / user2_id | uuid, FK → profiles.id |  |
| messages.id | uuid, PK |  |
| messages.chat_id | uuid, FK → chats.id |  |
| messages.sender_id | uuid, FK → profiles.id |  |
| messages.content | text | Nullable if attachment-only |
| messages.attachment_url | text | Storage path; nullable |
| messages.is_read | boolean |  |
| messages.created_at | timestamptz |  |

#### calls

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK |  |
| booking_id | uuid, FK → bookings.id |  |
| zego_call_id | text | ZegoCloud session reference |
| duration_seconds | int |  |
| ended_reason | enum(completed, declined, missed, dropped) |  |

#### wallets / credit_transactions

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| wallets.profile_id | uuid, PK, FK → profiles.id |  |
| wallets.credit_balance | int |  |
| credit_transactions.id | uuid, PK |  |
| credit_transactions.profile_id | uuid, FK |  |
| credit_transactions.delta | int | Positive = purchased, negative = spent |
| credit_transactions.reason | text | e.g. 'purchase', 'booking:<id>' |
| credit_transactions.created_at | timestamptz |  |

#### subscriptions

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| profile_id | uuid, PK, FK |  |
| plan | enum(monthly, yearly) |  |
| status | enum(active, cancelled, expired) |  |
| current_period_end | timestamptz |  |

#### reviews

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK |  |
| booking_id | uuid, FK, UNIQUE | Enforces one review per session — FR-51 |
| stars | int (1–5) |  |
| comment | text | Nullable |

#### reports

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| id | uuid, PK |  |
| reporter_id | uuid, FK |  |
| reported_id | uuid, FK |  |
| reason | text |  |
| evidence_url | text | Nullable |
| status | enum(open, reviewed, closed) | Reviewed via Supabase Studio in v1 |

#### ai_conversations / ai_messages

| **Field** | **Type** | **Notes** |
| --- | --- | --- |
| ai_conversations.id | uuid, PK |  |
| ai_conversations.profile_id | uuid, FK |  |
| ai_messages.conversation_id | uuid, FK |  |
| ai_messages.role | enum(user, assistant) |  |
| ai_messages.content | text |  |
| ai_quota.profile_id | uuid, PK, FK | Separate small table tracking window_start and queries_used |

## 7. API Endpoint Specification

#### Auth

| **Method** | **Endpoint** | **Auth** | **Description** |
| --- | --- | --- | --- |
| POST | (Supabase Auth) /signup | No | Email/password or OAuth signup |
| POST | (Supabase Auth) /token | No | Login, returns JWT |

#### Core Features

| **Method** | **Endpoint** | **Auth** | **Description** |
| --- | --- | --- | --- |
| GET | /rest/v1/expert_profiles?application_status=eq.approved | Yes | Search/browse experts (filters as query params) |
| POST | /functions/v1/create-booking | Yes | Validates slot + computes price + deducts credit, per §6 bookings |
| GET | /rest/v1/availability_slots?expert_id=eq.:id | Yes | Fetch open slots for booking screen |
| POST | /functions/v1/redeem-ai-query | Yes | Quota-checked proxy to Gemini API |
| POST | /functions/v1/submit-review | Yes, booking participant only | One review per booking, recomputes avg_rating |
| POST | /functions/v1/zego-call-token | Yes, booking participant only | Issues scoped ZegoCloud token |
| POST | /rest/v1/reports | Yes | File a report |
| PATCH | /rest/v1/profiles?id=eq.:id (blocked_users array) | Yes, self only | Block a user |

#### Billing/Account

| **Method** | **Endpoint** | **Auth** | **Description** |
| --- | --- | --- | --- |
| POST | /functions/v1/purchase-credits | Yes | Payment-gateway webhook confirms → credits wallet |
| POST | /functions/v1/subscribe-pro | Yes | Payment-gateway webhook confirms → activates subscriptions row |
| POST | /functions/v1/cancel-subscription | Yes, self only | Sets status = cancelled at period end |
| GET | /rest/v1/credit_transactions?profile_id=eq.:id | Yes, self only | Wallet transaction history |

## 8. Calculation Engine / Core Logic — Verified Formulas

#### 8.1 Session Pricing

Formula: final_price = base_rate[session_type] × (1 − PRO_DISCOUNT_PCT) if the seeker has an active Pro subscription, else final_price = base_rate[session_type].

Verification status: Modeled/Assumed — the discount mechanism is a standard percentage-off model, but PRO_DISCOUNT_PCT itself is not yet a business-finalized number (see PRD §15 Open Questions). Recommend storing it as a named config constant (e.g., pro_discount_pct in an app_config table), not a hardcoded literal, so it can be tuned without a redeploy.

Worked example (assuming a placeholder 15% Pro discount): base_rate[video] = 1500 PKR. Non-Pro seeker: final_price = 1500 × 1 = 1500 PKR. Pro seeker: final_price = 1500 × (1 − 0.15) = 1500 × 0.85 = 1275 PKR.

#### 8.2 AI Assistant Daily Quota

Formula: on each query attempt, if now() − ai_quota.window_start > 24h, reset window_start = now() and queries_used = 0. Then: allow if queries_used < DAILY_LIMIT (else reject with quota-exceeded response); on allow, increment queries_used and forward the prompt to Gemini.

Verification status: Verified — logic shape is a standard rolling-window rate limiter. DAILY_LIMIT itself (assumed 5 in this document) is Modeled/Assumed pending business finalization, same as §8.1's discount constant — store as a named config value.

Worked example: DAILY_LIMIT = 5. User's window_start = 10:00 AM today, queries_used = 4. A query attempt at 2:00 PM (within 24h): queries_used (4) < 5 → allowed, queries_used becomes 5. Next attempt at 3:00 PM same day: queries_used (5) is not < 5 → rejected until window resets at 10:00 AM the next day.

#### 8.3 Expert Average Rating

Formula: avg_rating = SUM(reviews.stars WHERE expert_id = :id) / COUNT(reviews WHERE expert_id = :id), recomputed and written to expert_profiles.avg_rating on every new review insert (trigger-based, not computed client-side).

Verification status: Verified Exact — simple arithmetic mean, no ambiguity.

Worked example: An expert has 3 existing reviews of 5, 4, and 5 stars (avg 4.67). A 4th review of 3 stars is submitted: new avg = (5+4+5+3)/4 = 17/4 = 4.25.

## 9. Authentication & Authorization

Supabase Auth issues a JWT (access token, short-lived) plus a refresh token, stored via flutter_secure_storage on-device (never plain SharedPreferences, since these are session credentials). Every Postgres request carries the JWT; Row-Level Security policies enforce that: a profiles row is readable by anyone (public profile data) but writable only by its owner; a bookings/messages/calls row is readable/writable only by its two participants; an expert_profiles row with application_status != approved is excluded from any policy allowing search-role SELECT. Role/tier gating (Pro-only unlimited AI, Expert-only dashboard routes) is enforced inside the relevant Edge Function — never trusted from a client-sent flag — returning a structured 403 with a reason code (e.g., quota_exceeded, not_pro) so the client can render the correct upgrade prompt rather than a generic error.

## 10. Security Requirements

- Passwords are never handled directly by the app — delegated entirely to Supabase Auth's hashing (bcrypt-based).
- All traffic over HTTPS/TLS 1.2+; ZegoCloud media encrypted per its SDK defaults (SRTP).
- Rate limiting on functions/redeem-ai-query and functions/create-booking at the Edge Function layer to prevent abuse beyond the documented quota logic.
- All client-supplied values that affect money or access (price, credit balance, quota) are re-validated server-side in the Edge Function — never trusted from the request body as final truth.
- Payment-gateway webhooks (once a provider is chosen) must have their signature verified before crediting a wallet or activating a subscription.
- Uploaded credential/report-evidence files are stored in a private Supabase Storage bucket, not publicly readable by URL guessing.
## 11. Performance & Scalability

Pricing, quota, and rating calculations in §8 are all O(1) or O(1)-amortized (simple arithmetic or a single aggregate on insert) — no scaling concern at any realistic session volume. Client vs. server split: all monetized or safety-relevant computation (price, quota, gating) runs server-side in Edge Functions; purely presentational computation (e.g., formatting a countdown timer) runs client-side. The API layer is stateless (JWT-based), so horizontal scaling of Edge Functions requires no session affinity. Indexing plan: expert_profiles(application_status), availability_slots(expert_id, is_booked), messages(chat_id, created_at), bookings(seeker_id), bookings(expert_id) — covering every filtered list query in §7.

## 12. Deployment & DevOps

- Client: Flutter build → Play Store (Android) and App Store (iOS) via standard Flutter release signing; staged rollout recommended for first release.
- Backend: Supabase-hosted Postgres + Edge Functions deployed via the Supabase CLI (supabase functions deploy).
- CI/CD pipeline (recommended order): lint → unit tests (§13) → flutter build → supabase db diff/migration check → deploy Edge Functions → deploy DB migration → submit client build.
- Migration strategy: Supabase CLI migrations (supabase migration new / db push) run in CI before any Edge Function referencing a new column/table is deployed, to avoid a function referencing schema that doesn't exist yet.
## 13. Testing Strategy

#### Unit tests

Directly from the worked examples in §8: a pricing test asserting 1500 → 1275 for a Pro seeker; a quota test asserting the 6th same-window query is rejected; a rating test asserting the (5,4,5,3) → 4.25 recomputation.

#### Integration tests

RLS policy tests (a Seeker cannot read another Seeker's bookings; a non-approved expert does not appear in a search-policy-scoped SELECT); Edge Function auth/role-gating tests (a non-Pro user hitting a Pro-only path receives the not_pro reason code, not a raw 500).

#### End-to-end flows

Mirrors SRS §4 use cases as executable test paths: UC-1 (free AI query), UC-2 (gated booking → payment → confirmed), UC-3 (quota exhaustion → upgrade → unlocked), UC-4 (incoming call while backgrounded, tested on a real device/emulator with the app force-quit, not just foregrounded), UC-5 (report + independent block).

## 14. Risks & Technical Debt

- PRO_DISCOUNT_PCT and DAILY_LIMIT are placeholder config values (§8.1, §8.2) pending business finalization — tracked as an open item, not silently hardcoded into logic without a config seam.
- Payment gateway is unselected; §7 Billing endpoints are written against a generic webhook-confirms-then-credits pattern that will need endpoint-specific adjustment once a provider (Stripe/PayPal/JazzCash/Easypaisa) is chosen.
- ZegoCloud's 10,000 free minutes/month is a hard ceiling for a growing user base; Agora is the documented fallback (same SDK integration shape) if usage exceeds it.
- Expert credential verification is manual (admin reviews via Supabase Studio) — accepted as a v1 simplification, flagged for an automated KYC service if the platform scales.
## 15. Appendix — Environment Configuration / Glossary

| **Variable** | **Purpose** |
| --- | --- |
| SUPABASE_URL | Supabase project endpoint |
| SUPABASE_ANON_KEY | Public client key (RLS-scoped) |
| GEMINI_API_KEY | Google Gemini API authentication |
| ZEGO_APP_ID / ZEGO_APP_SIGN | ZegoCloud project credentials |
| FCM_SERVER_KEY / FCM service account JSON | Firebase Cloud Messaging server-side auth for Edge Function push triggers |
| PAYMENT_GATEWAY_SECRET | Placeholder — to be named once a payment provider is selected |

