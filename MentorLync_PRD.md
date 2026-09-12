# MentorLync

## PRD — Product Requirements Document

**Prepared By:** Qaswar Sarfraz

**Prepared For:** Internship / Portfolio Supervisor Review

**Document Version:** 1.0

**Date:** 2026-09-10

**Status:** Draft for Review

## 1. Document Control

| **Version** | **Date** | **Author** | **Change Description** |
| --- | --- | --- | --- |
| 1.0 | 2026-09-10 | Qaswar Sarfraz | Initial draft |

## 2. Executive Summary

MentorLync is a Flutter mobile app (Android + iOS) that connects people seeking advice — career, tech, business, or personal — with verified human experts for paid one-on-one chat, voice, and video consultations, backed by an in-app Gemini-powered AI assistant that helps seekers prepare sharper questions before (and get quick answers instead of) a paid session. Its core differentiator is doing all communication in-app (chat, voice notes, and real-time audio/video calling) with no personal phone numbers ever exchanged — protecting both seeker privacy and expert safety while keeping every interaction inside a monetizable, moderatable platform.

## 3. Problem Statement

People with a specific, time-boxed question (should I take this job offer, is this code architecture sound, how do I price my freelance service) have no low-friction way to reach a vetted expert for a single paid session. Generic marketplaces (Fiverr-style) are built around delivered work, not live conversation; and once contact info is shared through any of them, both sides lose the safety and record-keeping of staying in-app. Freelance video-call tools (Calendly + Zoom) require the seeker to already know who to book and give experts no built-in discovery, chat pre-screening, or payment protection. Seekers also frequently do not know how to frame their question well before paying for time — wasting paid minutes on preamble.

## 4. Goals & Objectives

- Let a seeker discover, message, and book a relevant verified expert in under 3 minutes from app open.
- Keep 100% of chat, voice, and video communication in-app — zero personal contact info exchanged.
- Use an AI assistant to reduce paid-session friction: seekers arrive with clearer questions, experts spend less time on scoping.
- Convert a meaningful share of free users to paid session credits or a Pro subscription within their first week.
- Give experts a trustworthy, low-effort way to monetize their time without building their own booking/payment infrastructure.
## 5. Target Users & Personas

#### Primary — Seeker

A working professional or student with a specific question (career, technical, business, or personal-growth) who wants a fast, credible answer from a real person rather than generic search results, and values not having to hand out their phone number to a stranger.

#### Primary — Expert / Mentor

A professional with domain expertise (engineer, consultant, coach, career advisor) who wants to monetize spare time through short paid consultations, without managing their own scheduling, invoicing, or safety/privacy exposure.

#### Secondary — Platform Admin

Reviews expert applications and safety reports. In v1, this role operates directly through the Supabase Studio dashboard rather than a dedicated in-app admin surface (see Out of Scope).

## 6. Scope

### 6.1 In Scope (v1 Launch)

- Email + Google OAuth authentication with role selection (Seeker / Expert).
- Expert application & lightweight verification workflow (credential upload, admin approval via Supabase Studio).
- Expert discovery: browse, search, filter, category pages, ranked profile detail pages.
- Booking flow with session type selection (chat / audio / video) and slot picking.
- Real-time in-app chat (text, images, voice notes, file attachments) via Supabase Realtime.
- In-app audio & video calling (including background/killed-app incoming call handling) via ZegoCloud.
- Gemini-powered AI Assistant chat with a daily free-tier quota.
- Freemium monetization: one-time session-credit packs and a Pro monthly/yearly subscription.
- Push notifications (FCM) for messages, call invites, booking and payment events.
- Ratings & reviews, session history/receipts, reporting & blocking, profile & settings management.
### 6.2 Out of Scope (v1)

- Dedicated admin web/mobile app — admin tasks run through Supabase Studio directly.
- Group sessions / webinars (only 1:1 sessions in v1).
- Third-party calendar sync (Google/Outlook Calendar) for expert availability — manual availability grid only.
- In-app payment processor integration is represented as an abstracted payment step in v1 UX flows; a specific gateway (Stripe/PayPal/local processor) is a TRD-level pending decision, not a PRD blocker.
- Multi-language localization beyond English (Urdu UI strings may be added post-v1).
- Native desktop/web client (mobile-only for v1).
## 7. Product Overview & Value Proposition

- Privacy-first communication: chat/voice/video entirely in-app, no personal numbers exchanged — unlike generic freelance/social contact flows.
- AI-assisted preparation: the Gemini assistant reduces wasted paid-session time and gives free-tier users standalone value, improving activation before any payment is asked for.
- Dual monetization paths (pay-per-session credits vs. Pro subscription) so both light and frequent users have a natural pricing fit, rather than a single forced tier.
## 8. Features — Functional Overview

#### 8.1 Authentication & Onboarding

Email/password and Google OAuth sign-up/login, role selection, and a 3-screen onboarding carousel communicating the three value props above. Maps to screens SCR-01–SCR-13 in the companion Screens.md.

#### 8.2 Expert Application & Verification

A 3-step form (basic info → credentials → pricing/availability) followed by an admin-reviewed pending state, so seekers only ever discover experts who have been screened.

#### 8.3 Discovery & Search

Category browsing, keyword search, and a filter sheet (price, rating, session type, availability) so a seeker with a specific need can narrow to the right expert quickly.

#### 8.4 Booking & Scheduling

Seekers pick a session type and an open slot from the expert's availability grid; price is computed live per session type before confirmation.

#### 8.5 In-App Chat

Real-time text, image, voice-note, and file messaging with typing indicators, read receipts, and a locked-input state once a paid session's allotted access has been used, prompting the seeker to book again.

#### 8.6 In-App Voice & Video Calling

Full-screen incoming-call UI that works even when the app is backgrounded or killed, in-call controls (mute, camera toggle, speaker, minimize-to-bubble), and a post-call summary with cost and a rating prompt.

#### 8.7 AI Assistant

A visually distinct AI chat (never confusable with a real expert) that helps seekers draft questions or get quick answers, gated by a daily quota on the free tier and unlimited on Pro.

#### 8.8 Payments, Wallet & Subscription

One-time session-credit packages and a Pro subscription (monthly/yearly) that unlocks a session-price discount, unlimited AI queries, and priority booking.

#### 8.9 Reviews, History & Safety

Post-session star ratings and reviews, full session history with downloadable receipts, and a report/block flow so users can protect themselves without leaving the app.

#### 8.10 Expert Dashboard

Earnings summary, incoming request queue, availability calendar, and rating stats for the expert side of the app.

## 9. Business Model

| **Tier** | **Price** | **Included** |
| --- | --- | --- |
| Free | PKR 0 | Browse & search experts, 1 intro chat message per expert, AI Assistant limited to 5 queries/day, standard session pricing |
| Session Credit Packs | Pay-per-use (e.g., 1 / 3 / 5-session packs, per-unit discount on larger packs) | Credits redeemable for any chat/audio/video session at any expert's listed rate |
| Pro Subscription | Monthly or Yearly (yearly discounted) | Unlimited AI Assistant queries, discounted per-session rate, priority booking placement, Pro badge |

Conversion strategy: the free AI Assistant quota and single intro message are deliberately generous enough to demonstrate value, but the quota wall and the locked-chat-after-one-message state are the two moments designed to prompt a credit purchase or Pro upgrade — both surfaced with a clear, non-punitive upgrade prompt rather than a hard dead-end.

## 10. Key User Stories

- As a Seeker, I want to search experts by category and price, so that I can find someone relevant within my budget.
- As a Seeker, I want to ask the AI Assistant a quick question for free, so that I can decide whether I actually need a paid human session.
- As a Seeker, I want to book a video session and be confident the expert will actually receive the call invite, so that I don't waste my purchased credits.
- As an Expert, I want to set my own rates and availability, so that consultations fit around my existing schedule.
- As an Expert, I want to see my earnings and upcoming sessions in one dashboard, so that I can manage my time without a spreadsheet.
- As a Seeker, I want to report or block an expert who behaves inappropriately during a call, so that I feel safe using the platform again.
## 11. Success Metrics (KPIs)

- Time-to-first-booking (median, from signup) — target under 3 minutes of active browsing.
- Free-to-paid conversion rate (session credit purchase or Pro subscribe within 7 days).
- AI Assistant daily-active-usage rate among free-tier seekers.
- Call-connect success rate (incoming call answered or explicitly declined, not silently missed).
- Expert application approval throughput and post-approval time-to-first-booking.
- 30-day retention rate for both seeker and expert roles.
## 12. Assumptions & Constraints

- Supabase free-tier limits (50k MAU auth, 1GB storage) are sufficient for a portfolio/early-launch scale; a paid-tier upgrade path exists if usage grows.
- ZegoCloud's 10,000 free call-minutes/month ceiling is acceptable for v1 demo/early-user scale; Agora is documented in the TRD as a drop-in alternative if minutes are exceeded.
- Gemini API model choice (gemini-1.5-flash, per stated stack) is assumed available and priced acceptably at call time — flagged in the TRD as a value to reconfirm against Google's current model lineup before final build, since model names/availability change over time.
- A specific payment gateway is not yet chosen; the booking/payment UX is designed to be gateway-agnostic (see PRD §6.2 and TRD §7).
- Expert identity/credential verification in v1 is manual admin review, not an automated KYC service.
## 13. Risks & Mitigations

| **Risk** | **Mitigation** |
| --- | --- |
| Scope creep from the very large screen list requested | Screens.md locks the v1 screen set explicitly; anything beyond it requires an updated PRD scope entry before development. |
| Missed/undelivered incoming call notifications (background/killed app) | Use FCM high-priority data messages plus ZegoCloud's native CallKit/ConnectionService integration, tested explicitly per TRD §13 for backgrounded and force-quit states. |
| Low free-to-paid conversion | Two clearly designed upgrade moments (AI quota wall, single-free-chat-message limit) rather than an aggressive paywall; measured via KPI in §11 and tunable post-launch. |
| Expert-side trust (fake credentials) | Manual admin review gate before any expert appears in search results; report/block flow as an ongoing safety net. |
| Third-party service cost/limit changes (Zego/Gemini/Supabase free tiers) | All three are abstracted behind a service layer in the TRD (§5) so a provider swap does not require a UI rewrite. |

## 14. Milestones (High-Level)

- Phase 1: Auth, onboarding, role selection, expert application flow.
- Phase 2: Discovery, search, expert profile, booking flow (no payment yet, credits stubbed).
- Phase 3: Real-time chat (Supabase Realtime) and push notifications (FCM).
- Phase 4: Voice/video calling (ZegoCloud) including background incoming-call handling.
- Phase 5: AI Assistant (Gemini) with quota logic.
- Phase 6: Payments/wallet/subscription, reviews, expert dashboard, safety/reporting, polish pass against Screens.md.
## 15. Open Questions

- Which payment gateway will actually be integrated (Stripe, PayPal, or a Pakistan-specific processor like JazzCash/Easypaisa)? — needed before Phase 6.
- Exact free-tier AI quota number and session-credit pricing/discount tiers — currently placeholder values pending business decision.
- Will expert payouts be handled manually (admin-triggered bank transfer) or via an automated payout API in v1? Currently assumed manual for v1.
## 16. Approval & Sign-off

| **Name** | **Role** | **Date** | **Approval** |
| --- | --- | --- | --- |
|  | Supervisor / Reviewer |  |  |
| Qaswar Sarfraz | Developer / Author | 2026-09-10 | Self-submitted for review |

## 17. Related Documents / Glossary

- Companion documents: MentorLync_SRS.docx, MentorLync_TRD.docx, MentorLync_SCREENS.md.
- Seeker: the user paying for advice.
- Expert: the verified user providing paid consultations.
- Session credit: a purchased unit redeemable for one consultation at an expert's listed rate.
- Pro: the paid subscription tier offering unlimited AI queries and a session discount.
- AI Assistant: the Gemini-powered in-app chat distinct from human expert chat.
