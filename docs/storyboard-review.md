# HoneBill Storyboard Review & Improvement Checklist

> **Overall Verdict: Almost ready, but NOT good to go yet.**  
> The visual flow, layout, Honi mascot branding, and end-to-end coverage are strong. However, there are **several factual mismatches against the actual HoneBill app/smart contract**, a few **wrong screen mockups**, **fee & voucher format inaccuracies**, and **Figma layer/typo bugs** that would likely get flagged during a capstone defense or QA review.

This review cross-checks all four Figma storyboard boards against the active codebase (`apps/mobile`, `apps/backend`, `contracts/src/lib.rs`, `packages/pijin_core`, and `docs/capstone-defense-guide.md`).

---

## Quick Summary: Top Must-Fix Items

| Priority | Sequence | Issue | What to Fix |
| :--- | :--- | :--- | :--- |
| **Critical** | Seq 3 & 4 | **Receive Path uses the wrong QR mockup & wrong next screen** | Replace the *Offline Relay Voucher* (`₱9.00`) QR with the *Recipient Payment Request QR* (`ReceiveQrScreen`), and remove the arrow to `Receipt Created (Sent)` |
| **Critical** | Seq 3 & 4 | **Final offline screen labeled "Transaction Complete"** | Rename to **"Voucher Dispatched (Pending Settlement)"** — an offline receipt only records the handoff; settlement happens on-chain |
| **Critical** | Seq 2 | **Send Online Payment uses an Offline receipt & `₱0.50` fee** | Online P2P transfers have **`₱0.00` protocol fee** and produce an **Online Transfer Confirmation** (not `Offline Dispatch / Pending Dispatch`) |
| **Critical** | Seq 3 & 4 & 5 | **Outdated SMS voucher format & wrong fee (`₱5.00` / `₱0.50`)** | Update SMS payload from `v1\|...\|5.00\|...` to the actual 6-part colon format `<tokenId>:<sender>:<receiver>:<amountB62>:<nonce>:<sig>`; fix offline fees (`₱500 → ₱1.50`, `₱1,000 → ₱3.00`) |
| **High** | Seq 1 | **Onboarding order & OTP length mismatch** | Actual app flow is `Phone → Terms → 6-digit OTP → User Details → MPIN → Recovery Phrase → Quiz → Account Confirmation` (not 4-digit OTP before Seed Phrase) |
| **High** | Seq 2 | **Unlock Funds branches from Offline Dashboard** | Withdrawing from Offline Vault → Online Wallet **requires internet**; move it under Online Dashboard (or explicitly label *"Requires Internet"*) |
| **High** | Seq 3 & 4 | **Gateway Feedback States look like offline in-app cards & wrong helper rule** | Label as *Backend/Gateway Webhook Outcomes* (offline phone can't show real-time gateway cards) and remove *"Use an authorized retailer or helper node"* — any phone can relay a signed voucher |
| **High** | Seq 5 | **Brand typo (`"HoneyBill"`) & overlapping/duplicate text layers** | Fix `"HoneyBill:"` → `"HoneBill:"`, remove duplicate `"Confirmed On-Chain Settlement"`, fix patched `"did not go"` text layer, and use 6-char `ID XXXXXX` |
| **Medium** | All | **Figma links point to blank background rectangles & Seq 5 is ungrouped** | Wrap each sequence in a proper **Figma Frame** (with white fill) instead of loose groups sitting on top of `Rectangle 2–5` |

---

## Sequence 1: App Entry, Authentication & Connectivity Routing

**Figma Reference:** `Rectangle 2` (`1552:3008`) / Group `Sequence 1` (`1528:2977`)

### What's Working Well
- Clear split between **New User** and **Existing User** right from App Launch.
- Explicitly shows **Offline Launch without Account** (`"Connect to Internet to Set Up"`) and the **Connectivity Change / Sync** bidirectional transition between Online Dashboard and Offline Dashboard.
- Includes error-recovery loops (`Invalid OTP, Resend`, `Incorrect seed phrase, Retry`, `MPIN not match, Retry`, `Incorrect MPIN, Retry`).

### Things to Improve
1. **Fix the New-User Onboarding Step Order**
   - **Storyboard currently shows:** `Phone Number` → `Verify OTP` → `Seed Phrase` → `Confirm Seed Phrase` → `User Details` → `Secure Your Account (MPIN)`.
   - **Actual mobile app (`apps/mobile`):** `InputNumberScreen` → **`TermsScreen`** → `OtpScreen` → **`UserDetailsScreen`** → **`MpinCreationScreen`** → **`RecoveryPhraseScreen`** → **`RecoveryQuizScreen`** → **`AccountConfirmationScreen` ("Vault Secured")**.
   - **Action:** Reorder the screens so `User Details` and `MPIN` come before `Seed Phrase` & `Confirm Seed Phrase` (or align the caption if summarizing), and consider noting the `Terms & Conditions` acceptance and `Vault Secured` confirmation step.
2. **Fix OTP Input Box Count (4 vs. 6 Digits)**
   - The `Verify OTP` mockup draws **4 boxes**, while the actual app and backend enforce a **6-digit SMS OTP** (`OTP_LENGTH = 6` in `apps/mobile/src/screens/OtpScreen.tsx`).
   - **Action:** Update the OTP mockup to show 6 boxes so it matches the live app.
3. **Add Missing Returning-User Flows (Biometrics & Device Recovery)**
   - The Existing User branch only shows `4-Digit MPIN Unlock`.
   - **Action:** Add a small callout or sub-branch for:
     - **Biometric Unlock** (fingerprint/biometrics on returning devices).
     - **New-Device Wallet Recovery** (`OTP → VerifySeedPhraseScreen` when a user logs in on a new phone without the local keystore) and **Forgot MPIN**.
4. **Mention MPIN Lockout Policy on the Retry Loop**
   - `Incorrect MPIN, Retry` is accurate, and adding a small note (`Max 5 attempts → 15-min lockout, enforced both online & offline`) highlights HoneBill's real security design.
5. **Check Branding / Capitalization on App Launch**
   - Ensure the wordmark and captions consistently use **`HoneBill`** (capital `B`) and that the subtitle under the logo on the App Launch mockup reflects current HoneBill copy (not legacy placeholder text).

---

## Sequence 2: Online Wallet, Funding & Offline Vault Management

**Figma Reference:** `Rectangle 3` (`1552:3009`) / Group `Sequence 2` (`1552:3007`)

### What's Working Well
- Clearly illustrates the **dual-balance model** (Online Balance vs. Offline Vault) and all 5 online operations: Send Online Payment, Top Up (PHPC), Prepare Offline Wallet, Lock Funds, and Unlock Funds.
- Mentions key Stellar/Soroban steps accurately (`PHPC Trustline Check/Setup → SEP-10 Challenge Sign Prompt → SEP-24 Interactive Deposit Session`).

### Things to Improve
1. **Replace Incorrect Mockups in "Send Online Payment" (Critical)**
   - The **Verification** screen shows `₱1,000.00` with `Service Fee: ₱0.50` and `Total deducted: ₱1,000.50`.
     - In the actual app, **Online Transfers have `₱0.00` protocol fee** (only Stellar network gas).
   - The **Receipt** screen under Online Payment displays `Offline Dispatch` / `Pending Dispatch`.
     - That is an **offline** receipt mockup. An online transfer settles immediately on Soroban RPC and shows an **Online Transfer Confirmation** with a Stellar transaction reference.
   - **Action:** Swap in the actual Online Verification (`₱0.00` fee) and Online Receipt mockups.
2. **Fix the "Unlock Funds" Branch Origin (High)**
   - Currently, the arrow for `Unlock Funds (Offline Vault → Online)` starts from the **Offline Dashboard** (`You are offline`).
   - In reality, **withdrawing from the Offline Vault back to the Online Wallet requires an active internet connection** (`TransferToOnlineScreen` blocks when offline).
   - **Action:** Either branch `Unlock Funds` from the **Online Dashboard** (when viewing the Offline Balance card while online), or clearly label the Offline Dashboard on the right as **"Offline Balance Card (While Online)"** so it doesn't look like users can unlock funds with zero internet.
3. **Clarify "Prepare Offline Wallet" Timing**
   - Placing `Prepare Offline Wallet` directly on the arrow between `Online Dashboard` and `Lock Funds` makes it look like a manual screen users go through every time they lock funds.
   - In the actual app (`apps/mobile/src/services/offline/setup.ts`), offline wallet setup runs **automatically when online** (or via Vault Settings if the device key needs rotation).
   - **Action:** Add a short label like *(One-time / automatic while online)* so the flow isn't misread as a manual step before every deposit.
4. **Add Exact Top-Up Limit & Testnet Note**
   - Under `Top Up (PHPC)`, `Exceeds limit` is great—consider specifying the actual cap (`₱5,000/tx, ₱20,000/day`) and noting that the capstone demo uses a simulated SEP-24 Testnet deposit.
5. **Clean Up Arrow Routing Over Phone UI**
   - The orange arrow going down to `Top Up (PHPC)` currently overlaps the bottom tab bar icons of the `Online Dashboard` mockup. Routing it cleanly from the `Top-up` action icon (or curving around the screen) will improve visual polish.

---

## Sequence 3 & 4: Offline Payment Initiation, Direct SMS & Peer Helper Relay

**Figma Reference:** `Rectangle 4` (`1552:3010`) / Group `Sequence 3 and 4` (`1566:4114`)

### What's Working Well
- Clearly shows the three offline entry paths (**Send Money**, **Scan QR**, **Receive**) and the two offline dispatch paths (**Direct SMS** vs. **Peer Helper Relay**).
- Captures the **Online Retry Trigger** when returning online with an unconfirmed pending voucher.

### Things to Improve
1. **Fix the "Receive Path" Mockup and Next Screen (Critical)**
   - The phone mockup under `Receive Path` shows **"Offline Relay Voucher — ₱9.00"** (which is the *sender's* relay QR, accidentally duplicated from the Peer Helper Relay Path).
   - It then arrows straight to **`Receipt Created` (`Sent`)**, which is wrong—a recipient displaying their QR code does *not* generate a "Sent" receipt while offline.
   - **Action:**
     - Replace the QR mockup with the actual **Recipient Payment Request QR** (`ReceiveQrScreen`, encoding `honebill://pay?id=<shortId>` with optional `&amount=`).
     - Replace the `Receipt Created` arrow with a note/state like *"Sender scans QR → Receiver waits for on-chain settlement (notified via SMS or upon reconnecting)"*.
2. **Rename "Transaction Complete" to Avoid Misleading Defense Panelists (Critical)**
   - The final node at the far right is labeled **`Transaction Complete`**, even though the sender is **still offline** and the receipt inside the phone says `Pending Dispatch`.
   - As `docs/capstone-defense-guide.md` emphasizes: *"An offline receipt means the app has recorded the handoff. The recipient's balance changes when the ledger applies the payment."*
   - **Action:** Rename to **`Voucher Dispatched (Pending Settlement)`** or **`Offline Receipt Recorded (Pending)`**.
3. **Update the SMS Voucher String & Offline Fee Amounts (Critical)**
   - **SMS mockup currently shows:** `v1|ABC123|XYZ789|500.00|5.00|nonce|...signature...`
   - **Actual format (`apps/mobile/src/services/offline/voucher.ts`):** 6 colon-delimited parts with **no `v1` prefix and no fee field** (the contract computes the fee on-chain):  
     `<tokenId>:<senderShortId>:<receiverShortId>:<amountBase62>:<nonceB64>:<sigB64>`
   - **Fee mismatches in mockups:**
     - SMS mockup implies `₱5.00` fee on `₱500.00` → actual tiered fee is **`₱1.50`**.
     - `Review Amount` mockup shows `₱0.50` fee on `₱1,000.00` → actual tiered fee is **`₱3.00`** (`Total deducted: ₱1,003.00`).
   - *Reference — Actual Offline Fee Schedule (`packages/pijin_core/src/offline-fee.ts`):*
     - `≤ ₱100`: `₱0.50` | `≤ ₱500`: `₱1.50` | `≤ ₱1,000`: `₱3.00` | `≤ ₱5,000`: `₱7.50` | `> ₱5,000`: `₱15.00`
4. **Fix "Gateway Feedback States" Framing & Remove Inaccurate Helper Rule (High)**
   - The 4 orange cards (`Malformed voucher`, `Duplicate replay`, `Unauthorized sender`, `Rate limit`) look like in-app error screens on the sender's phone, which is impossible while offline.
   - The `REJECTED - Unauthorized sender` card says **"Use an authorized retailer or helper node."** This contradicts HoneBill's actual implementation (`apps/backend/src/modules/sms/sms.service.ts`): **any** peer phone with SMS load can relay a validly signed voucher—there is no helper/retailer whitelist. (Only `/check-balance` requires the sender's registered phone number, and Soroban's `spend_offline` checks the whitelisted *gateway* address.)
   - **Action:**
     - Retitle this section to **"Backend / SMS Gateway Rejection States (Server-Side)"**.
     - Replace `Unauthorized sender` with a real rejection case (e.g., **Unregistered Short ID** or **Invalid Device Signature**), or clarify that sender-phone checks apply to `/check-balance` and gateway authorization applies to the gateway node.
5. **Align Dispatch Option Modal Caption with Actual UI Copy**
   - Caption says `("Send via my SMS" vs. "Ask someone else to send")`, while the actual app UI (and the mockup itself) says **"Send Using My Phone" (`SMS DISPATCH`)** and **"Get Help Sending" (`OFFLINE RELAY`)**.
   - **Action:** Match the caption text to the exact UI labels.
6. **Show `SendToScreen` & the "Did you send the text?" Confirmation**
   - `Send Money Path` caption says *"Enter Receiver's 6-Character Short ID → Enter Amount"*, but the mockup skips `SendToScreen` and jumps directly to `SendAmountScreen`.
   - On the `Direct SMS Path`, returning from the native Messages app triggers **`SmsDispatchPrompt`** (*"Did you send the text?"*) before `SendReceiptScreen`—worth mentioning in the caption.
   - Optional nice-to-have: mention the **"Check balance by SMS" (`/check-balance`)** action available on the Offline Dashboard.

---

## Sequence 5: Settlement Buffering, Validation & Retry Recovery

**Figma Reference:** `Rectangle 5` (`1569:2`) *(loose ungrouped layers on top of `Rectangle 5`)*

### What's Working Well
- Accurately reflects the capstone backend architecture: **TextBee Webhook Accepted → Upstash QStash + Redis buffering → Soroban settlement** with **HTTP 503 auto-retry** for uncertain/transient outcomes.
- Properly includes both ingress paths: **SMS Gateway Webhook Accepted** and **Online Retry Submitted**.
- Failure SMS copy accurately includes the key safety guarantee: *"No money was taken."*

### Things to Improve
1. **Fix Brand Typo (`"HoneyBill"`) (High)**
   - In the SMS frame (`1578:3133`), the text reads:  
     `"HoneyBill: Your offline payment is being processed..."`
   - **Action:** Change **`HoneyBill`** → **`HoneBill`**.
2. **Clean Up Broken / Overlapping Figma Text Layers (High)**
   - **Duplicate layer:** `"Confirmed On-Chain Settlement"` exists twice at the exact same coordinates (`1579:3263` and `1579:3326`). Delete the duplicate.
   - **Patched failure SMS text:** The failure message is split across overlapping layers (`1579:3142`, `1579:3280` with blank spaces, and a separate floating `"did not go"` text box `1579:3284` sitting on top). Merge this into a single clean text node.
   - **Short ID length:** The failure SMS says `ID XXXXX` (5 X's). HoneBill Short IDs are **6 characters** — change to `ID XXXXXX`.
3. **Update the SMS Voucher Format in the Phone Mockup (Critical)**
   - Just like Sequence 3 & 4, update `v1|ABC123|XYZ789|500.00|5.00|nonce|...signature...` to the actual 6-part colon-delimited format (`<tokenId>:<sender>:<receiver>:<amountB62>:<nonce>:<sig>`).
4. **Clarify Scope Boundary Between Sequence 5, Sequence 6, and Sequence 7**
   - Your planning notes on the canvas define:
     - **Seq 5:** Settlement Buffering, Validation & Retry Recovery
     - **Seq 6:** On-Chain Execution & Ledger Outcome States (`spend_offline`)
     - **Seq 7:** Final Receipts, SMS Alerts & Reconnect Reconciliation
   - Currently, Sequence 5 already includes `"Confirmed On-Chain Settlement"`, `"Transaction Complete"`, and `"dual SMS receipts sent"`, which overlaps heavily with Sequences 6 & 7.
   - **Action:** Either clearly mark those right-side outcomes in Sequence 5 as *"→ Continues in Sequence 6 & 7"*, or merge Sequences 5 & 6 intentionally so there's no redundant repetition across boards.
5. **Note Idempotency on Online Retry & Receiver Vault Credit**
   - Under `Online Retry Submitted`, adding a brief note like ***(Reuses original nonce — prevents double-spend)*** strengthens the technical story.
   - Under `Confirmed On-Chain Settlement`, note that settled offline payments credit the **receiver's Offline Vault** (`Vault(receiver, token)`), and the offline fee goes to `Treasury`.

---

## General Polish, Consistency & Figma Organization

1. **Use Figma Frames Instead of Background Rectangles**
   - Currently, `Rectangle 2`, `Rectangle 3`, `Rectangle 4`, and `Rectangle 5` are empty white shapes sitting *behind* the storyboard groups (and Sequence 5's elements aren't grouped at all). Sharing links to those rectangles points to blank white boxes.
   - **Action:** Convert each sequence into a proper **Figma Frame** (e.g., `Frame: Sequence 1`, `Frame: Sequence 2`, `Frame: Sequence 3 & 4`, `Frame: Sequence 5`) with a white fill, and place all screens, arrows, and labels inside each frame.
2. **Add Consistent Sequence Headers on Every Board**
   - Sequence 5 has a bold `"SEQUENCE 5"` title in the top-left, while Sequences 1, 2, and 3 & 4 have no sequence title inside their boards. Adding matching headers (e.g., `SEQUENCE 1 — App Entry & Auth`) makes the whole set look unified.
3. **Use One Consistent End-to-End Example Amount**
   - Across the boards, amounts jump between `₱100,000.00`, `₱20,000.00`, `₱5,000.00`, `₱1,000.00`, `₱500.00`, `₱9.00`, and `₱XX.XX`.
   - **Tip:** Using one realistic narrative across Sequences 2 → 5 (e.g., Juan has `₱1,000` Online → locks `₱500` to Offline Vault → sends `₱200` offline + `₱1.50` fee → `₱298.50` remaining after settlement) makes the storyboard much easier for evaluators to follow!
4. **Fix Minor Wording / Grammar Polish**
   - Seq 1: `"MPIN not match, Retry"` → `"MPINs don't match, Retry"`.
   - Seq 1: `"Register Keys & ShortID"` → `"Register Keys & Short ID"` (consistent spacing with Sequences 2 & 3).
   - Seq 3 & 4: Check the `Pending offline payments` card in Seq 5 (`1579:3297` & `1579:3312`) so its text doesn't repeat `"Pending offline payments"` twice in both the header and body.
