# Design Batch 1: fixes first, then a real visual upgrade

Read AGENTS.md and memory-bank/handoff-2026-12-14.md first. This file replaces the Batch 1 plan in the handoff.
The student tested Step 1 (white AppBar, commit 4292367) on the emulator and the app still looks plain, with several visible bugs.
Work in the numbered steps below. ONE step at a time. After each step: flutter analyze, flutter test, commit, then STOP and report what changed and exactly what to check on the emulator. Wait for "approved, next step".
Global rules: no new packages (flutter_animate and flutter_svg are allowed), no behavior or data changes, no firestore.rules changes, keep all 23 screens and route names, check every changed screen at 360x640 for overflow, respect reduced motion (MediaQuery.disableAnimations), every animation 400ms or less.

## PART A: Bugs seen in the student's screenshots (do these first, one commit each)

A1. My Orders: the Active / Past tab labels are invisible (blank band under the title, only a blue indicator shows). Most likely the labels are white and the Step 1 AppBar became white. Fix the TabBar in the theme or at the widget (selected label cobalt or navy, unselected muted grey, visible indicator). Then audit EVERY screen, admin included, for the same problem: any white or light text, icon, or button that relied on the old navy AppBar (TabBar, actions, search fields, badges). Report what you found.

A2. Order Confirmation: the success icon is just a plain green circle with no checkmark. Find out why (Lottie asset, icon colour, or size). Replace it with a custom animated checkmark: a CustomPainter that draws the tick inside a circle, with two soft expanding ripple rings behind it. Reduced motion shows the finished tick instantly. No dependency on a Lottie file that can fail to load.

A3. Order Tracking: the vertical stepper has a stray blue vertical line near the middle and a broken gap in the connector under step 1. Fix the layout. Keep the live pulse on the current step only.

A4. Home: the floating "Book a Pickup" button covers part of the "Free Home Pickup" card. Make sure no content is ever hidden under it: add scroll padding at least equal to the button height plus 16, or dock the button in a bottom bar.

A5. Blank or clipped space at the bottom: the student reports empty space at the bottom of the order-placed screens. Scroll every customer screen to the very end at 360x640 and 412x915, then fix dead space, clipped content, or content hidden behind the bottom navigation bar (use SafeArea and bottom padding). Report which screens had the problem.

## PART B: Visual upgrade ("fresh and bubbly", built from the logo)

The professor called the app basic and plain. Cause: white cards on a flat grey-blue, one blue, no imagery, no depth, no personality. Direction, all derived from the logo palette (navy #07254E, cobalt #0D63C5, aqua #2FB7E8):
- Background: a very light aqua tint instead of flat grey. Cards stay white.
- Depth: soft shadows tinted with navy at 6 to 10 percent opacity, radii 16 to 20, no heavy borders.
- Gradient: one navy-to-cobalt gradient token for hero areas and the primary button. Aqua only as an accent.
- Laundry personality: translucent bubbles and rings (CustomPainter) as a background motif in hero areas and empty states. Draw them once; they may drift very slowly only if reduced motion is off.
- Illustrations: simple original spot illustrations (washing machine, laundry basket, folded clothes, bubbles) drawn as inline SVG or CustomPainter. They replace the generic icons in empty states, service cards, and the confirmation screen. Do NOT copy any existing app's artwork.
- Typography: Plus Jakarta Sans scale. Money always large, bold, tabular figures. One size for headings, one for body, one for captions.
- Status: every status gets an icon AND a colour AND text (never colour alone). Plain customer language.
- Motion: staggered card entrance on first load, button press scale, animated progress fill, count-up on totals.

B1. Theme tokens: tinted background, gradient, shadow, radius, tab bar, chip, segmented/selectable card, button styles. Update lib/core/theme.dart and shared widgets only. Show me a before/after of the tokens.

B2. Home: gradient hero with bubbles, a time-based greeting ("Good evening, <first name>"), the shop name and the student tag if enabled. The active-order card overlaps the hero edge and includes a mini progress bar of the 5 stages and one "Track" button. Services become cards with a coloured illustration tile and a "per kg" price pill. The free-pickup note becomes a soft aqua banner. One dominant primary action, "Book a Pickup", never covering content.

B3. My Orders: replace the tabs with a pill segmented control (Active, Past) showing counts. Order cards get the 4px status-coloured left rail, a status chip with icon, and a mini progress bar for active orders. Illustrated empty states for each tab.

B4. Booking flow (Select Service, Pickup & Delivery, Checkout): the step header becomes a clear 3-step progress bar. Pickup and return methods become two large selectable cards with an icon and a one-line description each, not the default lavender segmented buttons; fix the wrapped "Delivery (+ ₱30.00)" label. A sticky bottom bar shows the running total with count-up and one primary button. Checkout shows a receipt-style summary.

B5. Confirmation and Tracking:
- Confirmation: animated checkmark (from A2), a receipt-style "ticket" card with a dashed divider and notched edges, a large total, a "what happens next" line, and a primary "Track Order" button plus a secondary "Back to Home".
- Tracking: lead with the CURRENT status as a large header card (icon, status name, short plain-language sentence, "last updated" time). Below it, a vertical timeline with an icon per stage (receipt, bag, washing machine, box, check) instead of numbers: completed = filled cobalt with tick, current = pulsing aqua ring, upcoming = muted outline. Show a timestamp on completed stages and "Pending" on future ones. The order details card sits below and never leaves dead space at the bottom.

B6. Login, Register, Profile: apply the hero and ripple/bubble top, rounded inputs with clear focus states, one gradient primary button, consistent spacing.

## PART C: Not now
Admin screens (Batch 2) wait until the customer side is approved. In Part A, only fix admin screens for the white-on-white problem if A1 finds any.

## Finish
After B6: run flutter analyze and flutter test, update memory-bank/status.md and decisions.md with what changed, list every screen that changed so the student can retake paper screenshots, commit, push to origin v3-firebase, and STOP.
