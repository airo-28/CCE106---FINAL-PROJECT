# FINISH ADMIN: admin design pass with a handoff-safe progress log

Read AGENTS.md and memory-bank/handoff-2026-12-14.md first. This file overrides the "stop after every step" rule for THIS task only: run the steps below back to back, committing after each one. The student is in a hurry and may switch agents (OpenCode to Antigravity or Cline) when a quota runs out, so the progress log below must always be accurate. The student writes the documentation and the paper separately: do NOT create or edit docs/SCREENSHOT_GUIDE.md or docs/CHANGES_FOR_PAPER.md.

## Already done and approved (do not redo)
Customer side A1 to A5 and B1 to B6, the cleanup commits (Tulunan-only addresses, centered Login, hero radius token), and admin C1 (Manage Orders, commit 474033f). Last known: flutter analyze clean, 72 tests passing.

## Global rules
- No new packages. No logic, data-model or business-rule changes. Do not edit firestore.rules, lib/firebase_options.dart, or android/app/google-services.json.
- Never run firebase deploy, never change the Firebase console, never push, merge, or delete branches. Commit locally only. The student pushes.
- Never put passwords, personal emails or secrets in any file.
- Keep all 23 screens and route names. Check every changed screen at 360x640 and 412x915 for overflow. Respect reduced motion. Animations 400 ms or less.
- After EVERY step: flutter analyze, then flutter test (one after the other, not in parallel), then commit. If analyze or test fails, fix it. If it still fails after two honest attempts, STOP and report instead of hacking around it.
- Do not claim something works unless you ran the command and saw the output. Paste exact outputs in the final report.
- Use the existing design tokens, shared widgets and status colors (lib/core/theme.dart, lib/features/shared/). Match the finished customer screens (Home, My Orders, Tracking): tinted background, gradient hero, white rounded cards with soft shadows, status-color rails, bubble/ripple motif, original illustrations drawn in code.

## PROGRESS LOG (most important rule)
Create memory-bank/PROGRESS.md now and commit it. It must contain: the checklist below (each item TODO / IN PROGRESS / DONE with the commit hash), a "LAST COMMIT" line, a "NEXT ACTION" line, and a "NOTES" section for anything the next agent must know. Update and commit it BEFORE starting each step (mark IN PROGRESS) and AFTER finishing each step (mark DONE + hash). A different agent must be able to resume from this file alone.

## Steps
C2. Admin Dashboard: gradient header with the shop name; stat cards with icons and count-up numbers (today's orders, revenue, pending orders, low-stock items); a cleaner 7-day sales chart in the brand colors; illustrated empty states. Keep all data and logic unchanged.
C3. Inventory and Inventory Item Details: stock level bars, a low-stock badge based on the reorder level, category icons, a clear usage-history list, tidy Add Item and Restock forms. Keep add, edit, restock and deactivate behavior exactly as is.
C4. Remaining admin screens: Order Details, Schedule, Customers, Services, Service Usage Setup, Sales Reports, and the admin drawer / navigation rail header (logo, role label). Apply the shared tokens, status colors and card style. Fix any overflow or clipped content you find.
D3. Update memory-bank/status.md and memory-bank/decisions.md to the true current state.
E. Final verification: flutter analyze, flutter test, git status (must be clean), git log -12 --oneline. Then write the FINAL REPORT in your reply AND at the top of memory-bank/PROGRESS.md: what was built, every commit hash, exact command outputs, every screen that changed (so the student can retake screenshots), assumptions, anything not completed, and what the student must check by hand on the emulator (list the admin screens and what to look for). Then STOP.

## If you cannot finish
If you hit an error you cannot resolve, a rate limit, or a quota message: make sure the working tree compiles (git stash anything half-done and say so in PROGRESS.md NOTES), update PROGRESS.md with the exact next action, commit, and stop.
