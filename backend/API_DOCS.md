# MoMo Credit Mini-App API Documentation 🚀

**Base URL:** `https://momo-credit.pasekamabitsela22.workers.dev`

---

## 1. Authentication & Users

### `POST /v1/auth/momo-sso`
Logs the user in seamlessly using their MoMo Mini App token. Creates the user if they don't exist.
* **Body:** 
  ```json
  {
    "momo_mini_app_token": "token123",
    "phone_number": "27830000000"
  }
  ```

### `POST /v1/users/:userId/sync-history`
Syncs transaction history from MTN to build their credit profile.
* **Params:** `userId` (The ID returned from SSO)

### `GET /v1/users/:userId/summary`
Returns user status, KYC tier, XP, Level, and account age.

### `DELETE /v1/users/:userId/account`
POPIA Compliance: Deletes user data permanently (fails if they owe money).

---

## 2. Gamification & AI

### `POST /v1/users/:userId/gamification/login`
Awards the user +5 XP for checking the app today.

### `POST /v1/users/:userId/gamification/quiz`
Awards the user +20 XP for completing a financial literacy tip.

### `GET /v1/users/:userId/ai-coach`
Passes their transaction history and loan balances to Gemini AI to generate a highly personalized, encouraging message on how to level up.

---

## 3. Loans & Micro-Ledger

### `GET /v1/users/:userId/loan-eligibility-preview`
Returns the exact amount the user is currently allowed to borrow based on their Level and XP.

### `POST /v1/loans/apply`
Requests a loan. If approved, immediately triggers the MoMo Disbursement API to drop real money in their wallet.
* **Body:**
  ```json
  {
    "user_id": "01M...",
    "amount": 50
  }
  ```

### `POST /v1/loans/:loanId/repay`
Allows for micro-repayments. Triggers the MoMo Request-To-Pay popup on the user's phone for the specified amount.
* **Body:**
  ```json
  {
    "amount": 15.50
  }
  ```

### `POST /v1/loans/:loanId/rollover`
Extends the due date by 14 days and applies a flat R50 rollover fee to their outstanding balance.

### `GET /v1/loans/:loanId/statement`
Returns a beautifully formatted HTML page acting as the official loan ledger/statement. Can be embedded directly into a Web View in your Mini App.

---

## 4. Support & Compliance

### `POST /v1/support/disputes/:userId`
Creates a support ticket. If they report a delayed payment, it automatically pauses their penalty fees.
* **Body:**
  ```json
  {
    "loan_id": "01M...",
    "reason": "payment_not_reflected",
    "description": "I paid R50 but MTN SMS was delayed."
  }
  ```

---

## 5. Automated System Crons (For testing)
*These run automatically at 2:00 AM on Cloudflare, but you can POST to them manually via Postman to test.*
* `POST /v1/system/jobs/assess-penalties` (Adds late fees to overdue loans, ignores hardship users).
* `POST /v1/system/jobs/hardship-check` (Moves users into hardship mode if >30 days late).
* `POST /v1/system/jobs/score-decay` (Lowers XP for inactive users).
