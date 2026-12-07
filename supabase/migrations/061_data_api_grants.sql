-- ============================================================
-- 061_data_api_grants
--
-- Supabase projects created after the May 2026 Data API change do
-- not grant `anon` / `authenticated` / `service_role` access to new
-- public tables. This project's tables were created entirely by
-- migrations, so every one of them landed with RLS on and zero
-- table privileges. PostgREST then rejects the first read the
-- dashboard makes (`profiles`) with SQLSTATE 42501
-- "permission denied for table profiles" — before RLS runs — and
-- the UI treats the session as read-only.
--
-- Grants are the privilege layer. RLS policies from the earlier
-- migrations stay the row layer. Two exceptions that migrations
-- already narrowed are restored after the blanket grant:
--   * pending_message_statuses stays off the Data API
--   * notifications updates stay limited to read_at
-- ============================================================

GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

GRANT SELECT, INSERT, UPDATE, DELETE
  ON ALL TABLES IN SCHEMA public
  TO anon, authenticated, service_role;

GRANT USAGE, SELECT
  ON ALL SEQUENCES IN SCHEMA public
  TO anon, authenticated, service_role;

-- Future tables created by the migration role (postgres) get the
-- same Data API privileges. Explicit REVOKEs in later migrations
-- still win for tables that must stay private.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES
  TO anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES
  TO anon, authenticated, service_role;

-- Webhook status buffer is service-role only (054).
REVOKE ALL ON TABLE public.pending_message_statuses FROM anon, authenticated;

-- Clients may mark a notification read and nothing else (027).
REVOKE UPDATE ON public.notifications FROM authenticated;
GRANT UPDATE (read_at) ON public.notifications TO authenticated;
