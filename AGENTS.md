# AGENTS.md

WashNow is a Flutter (Android) laundry-booking app for DC Laundry (Tulunan, North Cotabato). It is a student final project (CCE106/L). Stack: Flutter, Provider, Firebase Auth + Firestore (project washnow-dc-laundry), flutter_svg, flutter_animate.

## Read first
1. memory-bank/handoff-2026-12-14.md (current state and next tasks)
2. memory-bank/status.md and memory-bank/decisions.md
3. docs/FINISH_PROMPT.md (stages and stop protocol)

## Commands
- flutter pub get
- flutter analyze
- flutter test
- flutter run (Pixel 4 API 34 emulator)

## Rules
- Branch is v3-firebase. Never push to main, never merge, never delete branches.
- One task at a time. After each task: flutter analyze, flutter test, then commit.
- Never commit lib/firebase_options.dart, android/app/google-services.json, passwords, or personal emails. Do not write them into any file.
- Never run firebase deploy and never change the Firebase console. If rules need changing, show me the diff and wait.
- Do not add packages without asking.
- Keep the 23 screens and their route names.
- Ask before any change to firestore.rules or business rules.
- At the end of each stage, stop and wait for my approval.
- Student is a beginner: give literal, step-by-step instructions for manual steps.
