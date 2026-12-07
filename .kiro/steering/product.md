# LifeOS Product Definition

## Vision

LifeOS is a personal life management application.

It helps the user balance work, learning, software
development, content creation, and healthy routines.

## Target User

Single individual user (the owner first).

No multi-user functionality.

## Product Principles

- Simple and practical.
- Local-first and offline-first.
- Privacy by default. The app sends personal data to no server. Android's
  own device backup is left at the system default.
- Sustainable habits over productivity pressure.
- User has full control over schedules. The owner's routine is a starting
  template, never hard-coded.
- No unnecessary gamification. No streak pressure or guilt-driven UX.
- Reminders are opt-in, quiet, and easy to snooze or skip.

## Modules

MVP (done):

1. Today Dashboard
2. Task Management
3. Schedule Management
4. Habit Tracking
5. Weekly Review

Version 1.0 (approved scope, see `.kiro/specs/lifeos-v1-polish/`):

6. Quick Capture / Inbox
7. Daily Wrap-up
8. Rolling Review (every few days)
9. Local Reminders (on-device notifications only)
10. Settings
11. Data safety: local backup export and restore

The bottom navigation keeps four tabs (Today, Schedule, Habits, Review).
New screens are full-screen routes outside the tab shell.

## Out of Scope

- Cloud synchronization and app-managed cloud backup
- Social features
- AI assistant
- Subscription and payment
- Multi-user accounts
- Advanced analytics (charts, trends, streaks, KPIs)
- Push notifications from a server
