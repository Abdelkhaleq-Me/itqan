---
description: Supabase PostgreSQL, RLS, and Edge Functions standards for Itqan
globs: supabase/**/*.sql, supabase/**/*.ts, lib/core/supabase/**/*.dart
---

# Supabase & PostgreSQL Guidelines for Itqan

- **Row Level Security (RLS)**: Must be enabled on every table without exception.
  - Teachers can ONLY read and write data for students in their assigned classes (`class_teachers`).
  - Teachers have an edit window (default 3 days) for their own attendance and recitation records.
  - Admins (Director) have unrestricted access.
- **Migrations**:
  - Saved under `supabase/migrations/` with sequential naming `000X_name.sql`.
  - Never edit an existing applied migration; create a new migration.
  - Migrations must be idempotent or clean.
- **Edge Functions**:
  - Located in `supabase/functions/<function_name>/index.ts`.
  - Sensitive operations like user creation (`admin-create-user`) and password reset (`admin-reset-password`) must verify caller is admin from the JWT.
- **Security**:
  - Never expose `service_role` key in Flutter client. Client only uses public `anon` key.
