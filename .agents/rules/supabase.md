---
description: Supabase PostgreSQL, RLS, and Edge Functions standards for Itqan
globs: supabase/**/*.sql, supabase/**/*.ts, lib/core/supabase/**/*.dart
---

# Supabase & PostgreSQL Guidelines for Itqan

- **Row Level Security (RLS)**: Must be enabled on every table without exception.
  - Teachers can ONLY read and write data for students in their assigned classes (`class_teachers`).
  - Teachers have an edit window (default 3 days) for their own attendance and recitation records.
  - Admins (Director) have unrestricted access.
  - **Testing Requirement**: Every new RLS policy MUST have corresponding automated test scenarios in `supabase/tests/`.
- **Client Payload Constraints**:
  - The client application NEVER sends `class_id` or `recorded_by`. These must always be set/derived server-side (via DB triggers or defaults).
- **SQL Functions & RPC Standards**:
  - Every new SQL function must include: `set search_path = public;`.
  - Permissions must be locked down: `revoke all on function <func_name> from public, anon; grant execute on function <func_name> to authenticated;` explicitly.
  - **Read RPCs are `SECURITY INVOKER`**: Read queries must respect caller RLS automatically.
  - **`SECURITY DEFINER` Restrictions**: Any `SECURITY DEFINER` function MUST validate `auth.uid()` / `is_admin()` and explicitly document the rationale in comments.
- **Migrations**:
  - Saved under `supabase/migrations/` with sequential naming `000X_name.sql`.
  - Never edit an existing applied migration; create a new migration.
  - Migrations must be idempotent or clean.
- **Edge Functions**:
  - Located in `supabase/functions/<function_name>/index.ts`.
  - Sensitive operations like user creation (`admin-create-user`) and password reset (`admin-reset-password`) must verify caller is admin from the JWT.
- **Security**:
  - Never expose `service_role` key in Flutter client. Client only uses public `anon` key.
