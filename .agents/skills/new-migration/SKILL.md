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

3. **Verify Security & RLS**:
   - Write corresponding test cases in `supabase/tests/`.
   - Verify that teachers cannot bypass class boundaries or edit past records beyond `school_settings.edit_window_days`.

4. **Document**:
   - Update `docs/SPEC.md` if schema tables, columns, or views change.
