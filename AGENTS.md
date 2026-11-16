# Itqan (إِتْقَان) - Quran School Tracker - Agent Instructions

## Source of truth
- Read `docs/SPEC.md` and `docs/DECISIONS.md` before any task.
- If a prompt conflicts with them, stop and ask instead of guessing.

## Stack & Configuration
- **Platform:** Flutter (Android only), Dart.
- **State Management & DI:** Riverpod (`AsyncNotifier`).
- **Routing:** `go_router` with role-based redirect guards (admin / teacher).
- **Backend:** Supabase (PostgreSQL + Row Level Security (RLS) + Edge Functions).
- **Quran Narration:** Warsh 'an Nafi' (6214 ayahs, 480 thumns, 240 rubs, 60 hizbs, 604 pages).
- **Schema:** Schema changes live ONLY in `supabase/migrations/*.sql`. Never edit an applied migration; create a new numbered migration file.

## Critical Rules
- **Arabic & RTL:** Arabic only, RTL default. All user-facing strings must go into `lib/l10n/app_ar.arb`.
- **Architectural Boundary:** UI never calls Supabase directly: `Widget -> Riverpod Provider -> Repository -> Supabase Client`.
- **Client Payload Integrity:** For attendance and recitations, the client never sends `class_id` or `recorded_by` (derived server-side). When teachers register a new student, `class_id` is validated via `teaches_class(class_id)` and status is forced to `pending_approval`.
- **Profile & Account Self-Service:** Teachers and admin can update their own profile details (`full_name`, `phone`, `whatsapp`, `avatar_url`, `bio`) and change their passwords via `complete_password_change()`. Modifying `username`, `role`, or `is_active` is strictly prohibited and guarded at the DB level (`guard_profile_update`).
- **SQL Functions & RPCs:** Every new SQL function must: `set search_path = public; revoke all from public, anon; grant execute to authenticated explicitly`.
- **Security Mode of RPCs:** Read RPCs are `SECURITY INVOKER`. Any `SECURITY DEFINER` function must check `auth.uid()` / `is_admin()` and document why.
- **Security & Secrets:** Never put `service_role` / secret keys in the app code, assets, or repository. Only publishable anon keys via `--dart-define-from-file=env.json`.
- **Enforce RLS:** Every table must have RLS enabled. Never disable RLS to make a query pass. Every new RLS policy gets a test in `supabase/tests/`.
- **Pure Logic:** Period calculations, ayah conversions (`ayah_id` <-> `surah`/`ayah`/`thumn`), and quality scores live in standalone pure functions with dedicated unit tests.
- **UX States:** Every screen must gracefully handle `loading`, `empty`, and `error` states with meaningful Arabic feedback and retry actions.
- **Data Integrity:** No hard deletes for students, teachers, or classes. Use status / active flags (`is_active`, `status`).
- **Mobile Ergonomics:** Touch targets must be >= 48dp. Teachers use the app standing up during recitation.
- **Quran Data:** Never invent or randomize Quranic data. Use strictly the seeded reference tables and `assets/quran/` metadata files for Warsh.

## Workflow
- **Plan first:** In Antigravity Agent Manager, always use Planning mode and keep tasks granular (one feature or one screen per task).
- **Mandatory Documentation Rule (قاعدة التوثيق الإلزامية):** كل تعديل أو إصلاح أو ميزة برمجية أو معمارية تتم في المشروع (سواء في الكود، قاعدة البيانات، الهجرات، التصميم، أو الإعدادات) **يجب توثيقها فوراً وبشكل إلزامي** في ملف `docs/CHANGELOG.md` مع ذكر رقم الإصدار، تاريخ التعديل، وصف المشكلة أو الطلب، والملفات المعدلة ونتائج الاختبار.
- **Verification:** After each task, run: `dart format .`, `flutter analyze`, and `flutter test`. Fix any warnings or issues before committing.
- **Git:** Make clean, focused commits at the end of each sub-task.
