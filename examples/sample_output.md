# Sample Output — PL/SQL Explainer

**Input file:** `examples/sample_input.sql`  
**Mode:** Explain (no schema)

---

## What this code does

This code is a monthly "safety checker" for a bank's loan portfolio. It looks at every active loan position, checks whether the bank is lending too much to any single borrower, flags the ones that are over the limit, and then saves a total summary of how much risk the bank is carrying that month.

## Step by step

**1. It opens a list of all active positions**

The code starts by pulling together all the active loans for a specific portfolio and month. For each borrower (called a "counterparty"), it adds up the loan amounts — but not just the raw numbers. It multiplies each loan by a "risk weight", which is basically a score that says how risky that type of loan is. A risky loan counts for more than a safe one.

**2. For each borrower, it checks the credit limit**

The bank has pre-approved limits for each borrower — a maximum amount the bank is allowed to lend them. The code looks up that limit from a separate table.

**3. It flags any borrower who has gone over their limit**

If the borrower's total weighted exposure is higher than their approved limit, the code writes a record into a "breach" table. Think of this like a red flag being raised: "Warning — we've lent too much to this person."

**4. It adds everything up**

As it goes through each borrower, it keeps a running total of all the risk exposure across the whole portfolio.

**5. It saves the monthly summary**

At the end, it saves (or updates) a summary record showing the total risk for that portfolio and month. If a summary for that month already exists, it updates it. If not, it creates a new one. This is called a MERGE — it's like an "update if exists, create if not" operation.

**6. It handles errors cleanly**

If something goes wrong — for example, if a borrower doesn't have a limit on record — the code cancels everything it just did (this is called a ROLLBACK) and returns an error message explaining what happened.

## The end result

After this runs:
- Any borrowers who exceeded their credit limit will appear in the `limit_breaches` table
- The `exposure_summary` table will have an up-to-date record of the total portfolio risk for that month
- The calling system receives either `'OK'` or an error message
