-- =================================================
-- CIELO Agency Newsletter Subscribers Table
-- =================================================
-- Run this in Supabase SQL Editor
-- =================================================

CREATE TABLE IF NOT EXISTS newsletter_subscribers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  name text,
  subscribed boolean DEFAULT true,
  confirmed boolean DEFAULT false,
  source text DEFAULT 'blog_page',
  subscribed_at timestamptz DEFAULT now(),
  unsubscribed_at timestamptz,
  last_email_sent_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Auto-update timestamp trigger
CREATE OR REPLACE FUNCTION update_newsletter_subscribers_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_newsletter_subscribers_updated_at ON newsletter_subscribers;
CREATE TRIGGER update_newsletter_subscribers_updated_at
  BEFORE UPDATE ON newsletter_subscribers
  FOR EACH ROW
  EXECUTE FUNCTION update_newsletter_subscribers_updated_at();

-- Indexes
CREATE INDEX IF NOT EXISTS idx_newsletter_email ON newsletter_subscribers(email);
CREATE INDEX IF NOT EXISTS idx_newsletter_subscribed ON newsletter_subscribers(subscribed);

-- Enable RLS
ALTER TABLE newsletter_subscribers ENABLE ROW LEVEL SECURITY;

-- Allow public to subscribe (insert only)
CREATE POLICY "public_subscribe_newsletter"
  ON newsletter_subscribers
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Allow service role full access (for sending emails, managing)
CREATE POLICY "service_role_newsletter"
  ON newsletter_subscribers
  FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- Allow authenticated users to view subscribers (admin)
CREATE POLICY "authenticated_view_newsletter"
  ON newsletter_subscribers
  FOR SELECT
  TO authenticated
  USING (true);

-- Verification
SELECT 'newsletter_subscribers' as table_name, COUNT(*) as count FROM newsletter_subscribers;

-- =================================================
-- NEWSLETTER SUBSCRIBERS TABLE CREATED
-- =================================================
