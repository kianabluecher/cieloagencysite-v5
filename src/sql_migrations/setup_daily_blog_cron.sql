-- =================================================
-- CIELO Agency - Daily Blog Auto-Generation Cron Job
-- =================================================
-- Run this in Supabase SQL Editor to schedule daily blog generation
-- Requires pg_cron extension (enabled by default on Supabase Pro+)
-- =================================================

-- Enable pg_cron extension (if not already enabled)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Enable pg_net for HTTP requests from within Postgres
CREATE EXTENSION IF NOT EXISTS pg_net;

-- Schedule daily blog generation at 6:00 AM UTC every day
-- This calls the edge function endpoint to generate and publish a new blog post
SELECT cron.schedule(
  'daily-blog-generation',           -- Job name
  '0 6 * * *',                       -- Cron expression: every day at 6:00 AM UTC
  $$
  SELECT net.http_post(
    url := 'https://bagdhpqzwxelbgbvubfr.supabase.co/functions/v1/make-server-27c238f7/blog/generate-daily',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || current_setting('app.settings.service_role_key', true)
    ),
    body := '{}'::jsonb
  );
  $$
);

-- =================================================
-- ALTERNATIVE: If service_role_key is not available via current_setting,
-- set up a CRON_SECRET environment variable in your edge function
-- and use that instead:
-- =================================================
--
-- SELECT cron.schedule(
--   'daily-blog-generation',
--   '0 6 * * *',
--   $$
--   SELECT net.http_post(
--     url := 'https://bagdhpqzwxelbgbvubfr.supabase.co/functions/v1/make-server-27c238f7/blog/generate-daily',
--     headers := jsonb_build_object(
--       'Content-Type', 'application/json',
--       'X-Cron-Secret', 'YOUR_CRON_SECRET_HERE'
--     ),
--     body := '{}'::jsonb
--   );
--   $$
-- );

-- Schedule daily newsletter send at 7:00 AM UTC (1 hour after blog generation)
-- Sends styled email with latest posts to all subscribers
SELECT cron.schedule(
  'daily-newsletter-send',             -- Job name
  '0 7 * * *',                         -- Cron expression: every day at 7:00 AM UTC
  $$
  SELECT net.http_post(
    url := 'https://bagdhpqzwxelbgbvubfr.supabase.co/functions/v1/make-server-27c238f7/newsletter/send-daily',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || current_setting('app.settings.service_role_key', true)
    ),
    body := '{}'::jsonb
  );
  $$
);

-- =================================================
-- Useful Commands
-- =================================================

-- View all scheduled cron jobs:
-- SELECT * FROM cron.job;

-- View recent cron job runs:
-- SELECT * FROM cron.job_run_details ORDER BY start_time DESC LIMIT 20;

-- Unschedule the daily blog job:
-- SELECT cron.unschedule('daily-blog-generation');

-- Change the schedule (e.g., to 9:00 AM UTC):
-- SELECT cron.schedule('daily-blog-generation', '0 9 * * *', ...);

-- =================================================
-- EXTERNAL SCHEDULER ALTERNATIVE (if pg_cron is not available)
-- =================================================
-- Use cron-job.org (free) or similar service to call:
-- POST https://bagdhpqzwxelbgbvubfr.supabase.co/functions/v1/make-server-27c238f7/blog/generate-daily
-- Headers:
--   X-Cron-Secret: YOUR_CRON_SECRET
--   Content-Type: application/json
-- Schedule: Daily at 6:00 AM UTC
-- =================================================
