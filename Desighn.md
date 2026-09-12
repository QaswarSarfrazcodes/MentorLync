# MentorLync — Screens.md
### Expert Consultation & AI Mentorship App — Full Screen-by-Screen UI/UX Specification

Prepared By: Qaswar Sarfraz
Version: 1.0 | Date: 2026-09-10 | Platform: Flutter (Android + iOS)

This document defines **every screen** in MentorLync so a designer (Figma) or developer can
build pixel-accurate, consistent UI without guessing. Companion documents: `MentorLync_PRD.docx`,
`MentorLync_SRS.docx`, `MentorLync_TRD.docx`.

---

## 0. Global Design System (apply to every screen below)

| Token | Rule |
|---|---|
| Grid | 8pt spacing grid. Screen horizontal padding: 20px. |
| Typography | Display/Headline: Poppins SemiBold. Body/UI: Inter Regular/Medium. Min body size 14sp, min tap target 48x48dp. |
| Color roles | **Two-color brand palette only: Primary Teal `#0D9488` + White `#FFFFFF`.** Teal carries every primary action, active state, selected tab, brand mark, and the AI-badge accent — there is no separate secondary/accent hue. White is the base surface for all screens/cards. Text ink is near-black (`#111111`) on white and white-on-teal for contrast/readability (not a brand color, just text ink — required for WCAG AA, not a third brand hue). Status colors (success/warning/error) are used only for functional micro-moments (payment failed, form error) and default to the platform's standard semantic red/green rather than introducing new brand hues. Dark mode: swap surfaces to a near-black background with the same teal as the one accent color throughout (no separate dark-mode brand hue). |
| Corner radius | Cards 16px, buttons 12px, chips/pills full-round, sheets top-corners 24px. |
| Motion | Shared-axis transitions between siblings (e.g., tabs), fade-through for unrelated screens, hero animation for expert avatar (list → detail). Max 250ms, ease-out. |
| States (every screen must design) | Default, Loading (skeleton, not spinner-only), Empty, Error/offline, Success. |
| Accessibility | WCAG 2.1 AA contrast, dynamic text scaling up to 130%, screen-reader labels on all icons/avatars, no color-only status indicators (pair with icon/text). |
| Navigation shell | Bottom nav (Seeker): Home · Search · Chats · AI · Profile. Bottom nav (Expert): Dashboard · Requests · Chats · Profile. Role determines which shell loads post-login. |

---

## 1. Onboarding & Auth

### SCR-01 — Splash Screen
- **Purpose:** Brand load screen while session/auth state resolves.
- **Elements:** Centered logo lockup on brand-gradient background, subtle logo micro-animation (fade+scale, ≤1.2s), app name, version tag (debug builds only).
- **Logic:** Checks Supabase session → routes to Onboarding (first launch), Role Selection (signed up, no role), or Home/Dashboard (returning user).
- **States:** Default only (must resolve in <1.5s; no spinner needed if timed well).
- **Navigation:** Auto-routes; no user interaction.

### SCR-02 — Onboarding 1: "Find the Right Expert"
- **Purpose:** Communicate value prop #1 — curated, verified experts across domains.
- **Elements:** Full-bleed illustration, headline, 1-line subtext, progress dots (1/3), Skip (top-right), Next (bottom CTA).
- **UX note:** Swipeable (PageView), dots also tappable.

### SCR-03 — Onboarding 2: "Chat, Call & Video — All In-App"
- **Purpose:** Value prop #2 — safe, private communication without sharing personal numbers.
- **Elements:** Same shell as SCR-02. Illustration shows chat bubble + call icon overlapping.

### SCR-04 — Onboarding 3: "Prep Smarter with Your AI Assistant"
- **Purpose:** Value prop #3 — AI helps seekers prepare questions before paying for a human expert.
- **Elements:** Same shell; final screen's CTA becomes "Get Started" instead of "Next".
- **Navigation →** Role Selection.

### SCR-05 — Role Selection
- **Purpose:** Decide account type before signup — determines entire nav shell downstream.
- **Elements:** Two large tappable cards — "I want advice" (Seeker) / "I'm an expert" (Expert), short 1-line descriptor each, "Not sure? You can add expert mode later" helper text.
- **Logic:** Selection stored as pending role; applied after signup completes (FR-01).

### SCR-06 — Sign Up
- **Elements:** Email field, password field (strength meter), "Continue with Google" button (primary, top position per OAuth-first best practice), Terms/Privacy checkbox, link to Login.
- **States:** Inline validation errors, loading state on submit button (not full-screen blocker).

### SCR-07 — Login
- **Elements:** Email + password, Google button, "Forgot password?" link, error banner for invalid credentials (generic message — never reveal which field is wrong, for security).

### SCR-08 — Forgot / Reset Password
- **Elements:** Step 1: email input → "reset link sent" confirmation state (same screen, swapped content, not a new push) → Step 2 (from email deep link): new password + confirm.

### SCR-09 — Email/OTP Verification
- **Elements:** 6-digit OTP input (auto-advancing boxes), countdown resend timer, "Change email" link.

### SCR-10 — Expert Application: Step 1 (Basic Info)
- **Purpose:** Only shown if role = Expert. Multi-step form, step indicator at top (1/3).
- **Elements:** Full name, headline (e.g., "Senior iOS Engineer, 8 yrs"), category/expertise tags (multi-select chips, max 5), short bio (char-counted textarea), profile photo upload.

### SCR-11 — Expert Application: Step 2 (Credentials / KYC-lite)
- **Elements:** Upload ID/credential doc, LinkedIn URL field, years of experience stepper, optional certificate uploads (multi-file), disclosure text on why this is collected.

### SCR-12 — Expert Application: Step 3 (Pricing & Availability)
- **Elements:** Session types offered (chat/audio/video toggle chips), rate-per-session input per type, weekly availability grid (day x time-slot tap-to-toggle), timezone auto-detected display.

### SCR-13 — Application Under Review
- **Purpose:** Holding screen after submission; sets expectations.
- **Elements:** Illustration, "Usually reviewed within 24–48 hrs" copy, status badge (Pending), "Explore as a Seeker meanwhile" secondary CTA (lets user browse while waiting — good retention UX), push notification opt-in prompt triggered here.

---

## 2. Seeker Core Flow

### SCR-14 — Home / Discover Feed
- **Elements:** Top greeting + notification bell, search bar (tap → SCR-16), horizontal category chips, "Top Rated Experts" carousel, "New on MentorLync" carousel, "Recommended for you" section (AI-assisted matching badge), promo banner for Pro subscription.
- **States:** Skeleton shimmer cards on load; empty-category fallback if no experts yet in a category.

### SCR-15 — Category Browse
- **Elements:** Grid of category tiles (icon + label + expert count), tapping opens Search Results pre-filtered.

### SCR-16 — Search Results
- **Elements:** Search bar (sticky top), result count, sort control, list of expert cards (avatar, name, headline, rating stars, price, "Chat"/"Book" quick actions), Filter button opens SCR-17.
- **States:** Empty state ("No experts match — try widening filters") with clear-filters CTA.

### SCR-17 — Filter & Sort Bottom Sheet
- **Elements:** Category multi-select, price range slider, rating minimum, session type (chat/audio/video), availability ("Available today"), Apply / Reset buttons pinned to bottom.

### SCR-18 — Expert Profile Detail
- **Elements:** Cover header (avatar, name, headline, verified badge, rating + review count), About section, Expertise tags, Pricing table by session type, Availability preview (next 3 open slots), Reviews list (paginated), sticky bottom bar: "Message" (secondary) + "Book Session" (primary).

### SCR-19 — Book Consultation
- **Elements:** Session type selector (chat/audio/video — price updates live), calendar date picker, time-slot chips (grouped morning/afternoon/evening), duration display, running price total, "Continue" CTA.

### SCR-20 — Booking Confirmation
- **Elements:** Summary card (expert, date/time, type, price), cancellation policy text, "Confirm & Pay" CTA → routes to SCR-21 if insufficient credits/no active subscription, else direct success.

### SCR-21 — Select Package / Payment
- **Elements:** Tabs: "Session Credits" (one-time packs, e.g., 1/3/5-pack with per-unit discount shown) vs "Subscribe to Pro" (monthly/yearly toggle, feature comparison list). Selected plan detail card, payment method selector, Pay button.

### SCR-22 — Wallet (Session Credits)
- **Elements:** Current credit balance (large numeral), transaction history list (earned/spent, timestamped), "Buy More Credits" CTA, linked payment methods management.

### SCR-23 — Subscription Plans (Pro)
- **Elements:** Monthly/Yearly toggle (yearly shows "Save X%" badge), feature comparison table (Free vs Pro rows: AI queries/day, session discount %, priority support, badge on profile), Subscribe CTA, current-plan state if already subscribed (shows "Manage/Cancel").

### SCR-24 — Payment Result (Success / Failure)
- **Elements:** Full-screen status illustration + message, transaction ID, "Done" (success → Home) or "Try Again"/"Contact Support" (failure).

---

## 3. Communication (Chat, Voice, Video)

### SCR-25 — Chat Inbox
- **Elements:** List of conversations (avatar, name, last message preview, timestamp, unread badge, online-status dot), search icon, swipe-to-archive/mute gesture.
- **States:** Empty state ("Your conversations will appear here — message an expert to start").

### SCR-26 — Chat Conversation
- **Elements:** Header (avatar, name, online status, call + video icons top-right), message bubbles (text/image/voice-note/file, timestamp on long-press, read receipts), typing indicator, input bar (text field, attach icon, mic-hold-to-record icon, send button), locked-input banner if session/credits expired ("Book a session to continue chatting").

### SCR-27 — Voice Note Recorder (overlay)
- **Elements:** Waveform animation while holding, slide-to-cancel gesture with visual arrow, lock-to-record option, timer.

### SCR-28 — Attachment Picker (overlay)
- **Elements:** Bottom sheet: Camera, Gallery, Document options, recent-photos quick grid.

### SCR-29 — Outgoing Call Screen
- **Elements:** Expert avatar (large, centered), "Calling…" status text, ringtone, cancel (red) button, speaker/mute pre-toggle.

### SCR-30 — Incoming Call Screen
- **Elements:** Full-screen (also renders over lock screen via native call integration), caller avatar + name, Accept (green, slide or tap) / Decline (red) buttons, "Message instead" quick option.
- **Critical UX/Security note:** Must work even when app is backgrounded/killed (FCM high-priority + CallKit/ConnectionService via Zego), to avoid missed-call trust issues.

### SCR-31 — In-Call Screen
- **Elements:** Video: full-screen remote feed + draggable self-preview PiP, control dock (mute, camera toggle, switch camera, speaker, end-call). Audio-only: avatar + waveform + same control dock minus camera. Call duration timer top-center. Minimize-to-bubble option (floating overlay while browsing app).

### SCR-32 — Call Summary
- **Elements:** Duration, cost deducted (credits/subscription note), "Rate this session" prompt → SCR-37, "Book again" CTA.

---

## 4. AI Assistant

### SCR-33 — AI Assistant Chat
- **Elements:** Distinct visual treatment from human chat (gradient header/AI badge to avoid confusion with a real expert), suggested-prompt chips ("Help me prepare questions for a career call"), message input, daily-quota indicator for Free tier ("3/5 queries left today" pill), upgrade nudge when quota hit.
- **Safety UX:** Persistent small disclaimer ("AI-generated, not a substitute for the human expert") pinned near input.

### SCR-34 — AI Conversation History
- **Elements:** List of past AI threads (title auto-summarized, date), tap to resume, swipe to delete.

---

## 5. Post-Session & Account

### SCR-35 — Session History (Seeker)
- **Elements:** Tabs: Upcoming / Completed / Cancelled. Card per session (expert, date, type, status chip), tap → SCR-36.

### SCR-36 — Session Receipt / Detail
- **Elements:** Full booking details, price breakdown, invoice-style layout, "Download Receipt" (PDF), "Report an issue" link, "Book again" CTA.

### SCR-37 — Rate & Review
- **Elements:** Star rating (1–5, large tappable), optional tag chips ("Knowledgeable", "Punctual", "Great communicator"), free-text review box, Submit.

### SCR-38 — Notifications
- **Elements:** Grouped by Today/Earlier, icon per type (message/call/booking/payment/system), tap routes contextually, mark-all-read action, notification-settings gear icon → deep link into Settings.

### SCR-39 — My Requests (Expert side)
- **Elements:** Incoming booking requests list (seeker name, requested slot, type, price), Accept/Decline swipe actions or buttons, filter by status.

### SCR-40 — Expert Dashboard
- **Elements:** Earnings summary card (this month, all-time, pending payout), sessions-completed stat, average rating stat, upcoming sessions mini-list, quick links to Availability (SCR-41) and Payout settings.

### SCR-41 — Expert Availability Calendar
- **Elements:** Week/month toggle calendar view, tap-to-block/unblock time slots, recurring-availability template setter, sync note if calendar integration added later (Out of Scope v1 — manual only).

### SCR-42 — My Profile (self-view)
- **Elements:** Same layout family as SCR-18 (expert public profile) but with "Edit Profile" CTA replacing "Book", plus for Experts: verification badge status, profile completeness meter.

### SCR-43 — Edit Profile
- **Elements:** Editable fields matching SCR-10-12 for experts (name, bio, tags, pricing, photo) or simpler subset for seekers (name, photo, preferred categories).

### SCR-44 — Settings
- **Elements:** Grouped list: Account (email/password/linked Google), Notifications (push toggles per category), Privacy (blocked users list, data export/delete request), App (theme: light/dark/system, language), Subscription/Wallet shortcuts, Help & Support, Logout, Delete Account (destructive, double-confirm).

---

## 6. Safety & Support

### SCR-45 — Report / Block User
- **Elements:** Reason list (Inappropriate behavior, Scam/fraud, Harassment, Other), optional detail textarea, screenshot attach option, Block toggle (separate from report — user can block without reporting), submit confirmation state.

### SCR-46 — Help Center / FAQ
- **Elements:** Search bar, categorized FAQ accordion list, "Contact Support" CTA at bottom.

### SCR-47 — Contact Support
- **Elements:** Category dropdown (Payment/Technical/Account/Other), subject, description, attach screenshot, submit → ticket confirmation with reference number.

### SCR-48 — Permission Request (overlay)
- **Elements:** Contextual pre-permission explainer *before* the OS system dialog (e.g., "MentorLync needs camera access for video calls") with Continue/Not now — improves grant rates vs. cold OS prompts.

### SCR-49 — Empty State (reusable component, not a route)
- **Elements:** Illustration + short message + optional single CTA. Reused across Search, Chats, Notifications, History wherever no data exists.

### SCR-50 — No Internet / Error State (reusable)
- **Elements:** Illustration, "You're offline" or specific error message, Retry button, cached-content note where applicable (e.g., previously loaded chat history still visible read-only).

---

## Screen Count Summary

| Group | Screens |
|---|---|
| Onboarding & Auth | 13 (SCR-01 to SCR-13) |
| Seeker Core Flow | 11 (SCR-14 to SCR-24) |
| Communication | 8 (SCR-25 to SCR-32) |
| AI Assistant | 2 (SCR-33 to SCR-34) |
| Post-Session & Account | 10 (SCR-35 to SCR-44) |
| Safety & Support | 6 (SCR-45 to SCR-50, 2 reusable) |
| **Total distinct routed screens** | **~46 unique routes** (48 incl. reusable states as documented variants) |

Splash (1) + exactly 3 onboarding screens (SCR-02–04) are included as requested, plus every
supporting screen needed for a complete, production-credible in-app chat/call/AI experience.
