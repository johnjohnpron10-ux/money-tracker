# Money Tracker — Family Finance Web App

A responsive React + TypeScript starter application for personal and family money management. Includes a working transaction preview, receipt generator, receipt history, print/PDF workflow, transaction CSV export, and Supabase integration scaffolding.

## Included
- Responsive dashboard and sidebar navigation
- Transaction entry and transaction history
- Income/expense summaries
- Receipt Center: create receipt, receipt history, print, and Save as PDF through the browser print dialog
- Receipt fields: receipt date/number, payer, payee, purpose, amount, payment method, notes, family label
- Print-optimized A4 receipt layout
- CSV export for transactions
- Supabase Auth sign-in/sign-up when configured
- Supabase SQL starter schema with family, financial, and receipt tables and initial RLS policies
- Local browser preview mode when Supabase credentials are absent

## Run locally
1. Install Node.js 20 or later.
2. In this folder run `npm install`.
3. Copy `.env.example` to `.env` and fill in your Supabase project URL and anon key.
4. Run `npm run dev`.

Without Supabase credentials, the app runs in local preview mode using browser localStorage. This mode is for evaluation only and does not synchronize across devices or family members.

## Supabase setup
1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Copy the Project URL and anon/public key into `.env`.
4. Configure Auth email confirmation and allowed redirect URLs in Supabase.
5. For production, complete family creation/invitation flows and verify all RLS policies using separate test accounts before entering real financial data.

## Important implementation status
This is a runnable starter build, not yet a fully production-ready finance platform. The dashboard, transaction capture, local preview persistence, receipt creation/history, printing, and CSV export are implemented. Other modules are represented in navigation and require their full database-backed workflows, scheduled jobs, and validation before production use. The supplied SQL is a starter schema and should undergo a security review; it does not yet implement secure invitation flows or full role-aware shared-record editing.

## Receipt note
The generated document is a private payment acknowledgment. It is not a BIR-registered invoice or official tax receipt. The app intentionally displays this distinction on the printed document.
