-- 1. Site Configuration Table (stores full website JSON under id = 'main')
CREATE TABLE IF NOT EXISTS public.site_config (
  id         TEXT PRIMARY KEY,
  payload    JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.site_config ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public can read site_config" ON public.site_config;
CREATE POLICY "Public can read site_config"
  ON public.site_config
  FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Authenticated admins can insert site_config" ON public.site_config;
CREATE POLICY "Authenticated admins can insert site_config"
  ON public.site_config
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

DROP POLICY IF EXISTS "Authenticated admins can update site_config" ON public.site_config;
CREATE POLICY "Authenticated admins can update site_config"
  ON public.site_config
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- 2. Inquiries & Leads Table (Quotes, ₹199 Express, Creator Collabs, Careers)
CREATE TABLE IF NOT EXISTS public.inquiries (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type       TEXT NOT NULL CHECK (type IN ('quote', 'express_order', 'creator_collab', 'career_application')),
  name       TEXT NOT NULL,
  phone      TEXT,
  email      TEXT,
  details    JSONB NOT NULL DEFAULT '{}'::jsonb,
  status     TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'contacted', 'closed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.inquiries ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Visitors can submit inquiries" ON public.inquiries;
CREATE POLICY "Visitors can submit inquiries"
  ON public.inquiries
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

DROP POLICY IF EXISTS "Authenticated admins can read inquiries" ON public.inquiries;
CREATE POLICY "Authenticated admins can read inquiries"
  ON public.inquiries
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Authenticated admins can update inquiries" ON public.inquiries;
CREATE POLICY "Authenticated admins can update inquiries"
  ON public.inquiries
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Authenticated admins can delete inquiries" ON public.inquiries;
CREATE POLICY "Authenticated admins can delete inquiries"
  ON public.inquiries
  FOR DELETE
  TO authenticated
  USING (true);

-- 3. Public Media Storage Bucket (portfolio-media)
INSERT INTO storage.buckets (id, name, public)
VALUES ('portfolio-media', 'portfolio-media', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public can view portfolio-media" ON storage.objects;
CREATE POLICY "Public can view portfolio-media"
  ON storage.objects
  FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'portfolio-media');

DROP POLICY IF EXISTS "Authenticated admins can upload portfolio-media" ON storage.objects;
CREATE POLICY "Authenticated admins can upload portfolio-media"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'portfolio-media');

DROP POLICY IF EXISTS "Authenticated admins can update portfolio-media" ON storage.objects;
CREATE POLICY "Authenticated admins can update portfolio-media"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'portfolio-media')
  WITH CHECK (bucket_id = 'portfolio-media');

DROP POLICY IF EXISTS "Authenticated admins can delete portfolio-media" ON storage.objects;
CREATE POLICY "Authenticated admins can delete portfolio-media"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (bucket_id = 'portfolio-media');