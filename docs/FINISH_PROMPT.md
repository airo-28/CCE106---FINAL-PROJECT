You are a senior Flutter/Firebase engineer finishing WashNow (DC Laundry) on branch v3-firebase. First read memory-bank/, docs/POLISH_V3_PROMPT.md, docs/DATA_MODEL.md, docs/FIREBASE_TEST_CHECKLIST.md and firestore.rules. The previous round reported every phase "done" in one pass without live testing, so this round is VERIFICATION and REPAIR first, polish second.

STOP PROTOCOL (most important)
- Work in the stages below, in order. At each "STOP", end your message with a line "WAITING FOR: <what you need from me>" and make no further tool calls until I reply.
- You may not approve anything on my behalf (logo, design direction, rules changes, merging). If a choice is needed, present options and wait.
- Never claim "done" or "verified" without real command output. Finish every stage with a table: Verified (with the command or evidence) / Not verified (and why).
- If a command cannot run in your sandbox, say so and give me the exact command to run myself.

FORBIDDEN
- No firebase deploy, no changes in the Firebase console, no writing to my live Firebase project from scripts or tests.
- No push to main, no merge, no deleting branches. Pushing to origin v3-firebase is allowed.
- No new packages. No secrets in git (lib/firebase_options.dart and android/app/google-services.json stay ignored).
- Do not change the 23-screen list or route names.
- Never invent shop data.

STAGE 1: Security review of firestore.rules (READ-ONLY, no edits)
- Build a table: collection x action (get, list, create, update, delete) x role (signed-out, customer, cashier, admin): INTENDED (from the permission matrix in docs/POLISH_V3_PROMPT.md) vs ACTUAL (from the rules).
- Try to break the rules on paper. For each, say BLOCKED or ALLOWED and cite the rule line:
  1. a customer registers or edits their own users doc with role admin or cashier
  2. a customer creates an order with isPaid true, a status other than orderPlaced, isWalkIn true, a different customerId, or a fake serviceRate/total
  3. a customer updates their own order (status, isPaid, finalQuantity, inventoryDeducted)
  4. a customer reads another customer's orders, any users doc except their own, inventoryItems, or stockMovements
  5. a cashier changes status, rates, serviceId, inventoryDeducted, or any field except finalQuantity and isPaid; or writes inventory or services
  6. anyone changes settings/orderCounter by something other than exactly +1 (decrease, jump, delete)
  7. stockMovements updated or deleted by anyone
  8. an admin skips or reverses a status step, or flips inventoryDeducted from true to false
  9. a signed-out user reads or writes anything
  10. any unlisted collection
- Check the Washing transaction (moveToWashingAndDeduct): does every write in it pass the rules for an admin? Check Firestore's current limits on access calls (get/exists) per transaction or batched write against how many role lookups one deduction with several consumables causes, and tell me if it is at risk.
- Check that the rules reading users/{uid}.role cannot be bypassed by a user who can write their own users doc.
- Output: findings ranked by severity with a proposed fix for each. STOP and wait for me to approve the fix list.

STAGE 2: Apply approved rules fixes
- Edit firestore.rules and any repository code needed. Add each attack from Stage 1 as a row in docs/FIREBASE_TEST_CHECKLIST.md with the exact Rules Playground inputs (path, auth uid, role document, request data) and the expected result, so I can run them in the Firebase console.
- Run analyze and test, then commit. STOP: tell me to deploy (I will run the command myself) and run the Playground cases.

STAGE 3: Build verification
- Run flutter pub get, flutter analyze, flutter test, and flutter build apk --debug. Fix build-only problems (Gradle, minSdk, google-services plugin, missing assets). Report exact output. STOP.

STAGE 4: Design gap pass
- Screens not redesigned last round: Login, Register, Pickup and Delivery, Checkout and Payment, Order Confirmation, Admin Orders, Admin Order Details, Schedule, Customers, Sales Report, Inventory, Inventory Item Details, Service Usage Setup. Using the unslop audit method, make a table: screen | what still looks plain (specific widget) | proposed change. Also tell me whether theme.dart (colors, type, radii, elevation) needs changes for the app to look clearly different from v2, with before/after values. STOP for my approval.
- After approval, implement in two batches (customer, then admin), stopping after each. Keep behavior and tests intact, use the theme tokens and the motion tokens in core/motion.dart, no animation over 400ms, respect reduced motion. Never remove required Flutter widgets.

STAGE 5: Facts for my paper
- Update docs/SCREENSHOT_GUIDE.md for all 23 screens: account to use, exact taps, data that must exist first, and what state to show.
- Write docs/CHANGES_FOR_PAPER.md with facts only (do not write chapters): new and changed features, the new Cashier actor and its use cases, the permission matrix, the 23 screens with route names, a data model summary, a list of every unit test by name with what it checks (for white-box test cases), and an honest limitations list (for example weight edits after Washing do not re-deduct, no push notifications, anything unverified).
- Commit. STOP.

STAGE 6: Handover
- Give me: stage reached; files changed; real output of git --no-pager log --oneline -10, git status --short, git ls-files | grep -E "firebase_options|google-services", flutter analyze, flutter test; the Verified / Not verified table; and the exact manual steps I must do next. Do not start anything else.
