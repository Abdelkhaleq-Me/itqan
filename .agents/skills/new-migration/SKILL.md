---
name: new-migration
description: >-
  Use when a database schema change or new RPC function is needed for the Itqan app.
  Guides the agent through checking migration sequence, drafting PostgreSQL 15+ SQL
  with RLS policies, verifying security, and updating documentation.
---

# New Database Migration

Follow this workflow whenever a database schema change or new RPC function is needed:

1. **Check Migrations Sequence**:
   - Inspect `supabase/migrations/` to determine the next sequential prefix (e.g., `0007_...sql`).

2. **Draft Migration**:
   - Write SQL compatible with PostgreSQL 15+.
   - Always ensure `ALTER TABLE <table_name> ENABLE ROW LEVEL SECURITY;` is applied.
   - Define exact RLS policies for `admin` vs `teacher`.
   - Never edit existing applied migration files.
   - **SQL Functions & Permissions**:
     - Every new function must include `set search_path = public;`.
     - Explicitly execute: `revoke all on function ... from public, anon;` and `grant execute on function ... to authenticated;`.
     - Read RPCs must be `SECURITY INVOKER`.
     - Any `SECURITY DEFINER` function must check `auth.uid()` / `is_admin()` and document why.
   - **Client Safety**: Ensure `class_id` and `recorded_by` are never accepted from client inputs, but populated via server triggers.

3. **Verify Security & RLS**:
   - Every new RLS policy MUST have corresponding test cases in `supabase/tests/`.
   - Verify that teachers cannot bypass class boundaries or edit past records beyond `school_settings.edit_window_days`.

4. **Document**:
   - Update `docs/SPEC.md` if schema tables, columns, or views change.
