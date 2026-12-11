# Money Tracker — Personal Finance App

A responsive React + TypeScript starter application for one person's private financial management. It includes a dashboard, transaction entry/history, income and expense summaries, a receipt generator, receipt history, print / Save as PDF, CSV export, Supabase authentication scaffolding, and a single-user Supabase schema.

## Personal-only design
- One account owner; no family groups, invitations, member roles, or shared workspaces.
- Financial records are owned by the authenticated Supabase user.
- Row Level Security policies restrict each user's records to their own `auth.uid()`.
- The app starts with an empty ledger; it does not insert fabricated salary or expense examples.
- The receipt generator creates private payment acknowledgments. These are not BIR-registered invoices or official tax receipts.

## Run locally
1. Install Node.js 20 or later.
2. Run `npm install`.
3. Copy `.env.example` to `.env` and add your Supabase project URL and anon/public key.
4. Run `npm run dev`.
5. Run `npm run build` to verify the production build.

Without Supabase credentials, the app uses browser localStorage for preview only. This does not sync across devices and is not a secure cloud database.

## Supabase setup
1. Create a new Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to your deployment environment variables.
4. Configure the Auth site URL and redirect URLs for your deployed domain.
5. Keep the service-role key private; never put it in frontend environment variables.

The SQL is intended for a fresh Supabase project. It creates personal tables and owner-only RLS policies. If you previously ran the old family schema, use a fresh project or carefully migrate existing data before replacing it.

## Deployment
- Framework: Vite
- Build command: `npm run build`
- Output directory: `dist`
- Install command: `npm install`

## Current implementation status
The initial build is a starter, not yet a complete production-ready finance system. Dashboard summaries, basic income/expense transactions, receipt creation/history/printing, and CSV export are implemented. Accounts, transfers, savings, debts, payday allocation, budgets, recurring automation, reminders, full PDF/Excel reporting, and ledger reconciliation require further implementation and testing before using it for live financial records.
