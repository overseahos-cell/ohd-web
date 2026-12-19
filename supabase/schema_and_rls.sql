BEGIN;

CREATE TABLE IF NOT EXISTS public.units (
  id text PRIMARY KEY,
  approval_status text NOT NULL DEFAULT 'pending'
    CHECK (approval_status IN ('pending', 'approved', 'rejected')),
  data jsonb NOT NULL DEFAULT '{}'::jsonb
    CHECK (jsonb_typeof(data) = 'object'),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.proposals (
  proposal_id text PRIMARY KEY,
  approval_status text NOT NULL DEFAULT 'pending'
    CHECK (approval_status IN ('pending', 'approved', 'rejected')),
  data jsonb NOT NULL DEFAULT '{}'::jsonb
    CHECK (jsonb_typeof(data) = 'object'),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.inquiries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  data jsonb NOT NULL DEFAULT '{}'::jsonb
    CHECK (jsonb_typeof(data) = 'object'),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.field_qa (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  data jsonb NOT NULL DEFAULT '{}'::jsonb
    CHECK (jsonb_typeof(data) = 'object'),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.field_qa ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.units FORCE ROW LEVEL SECURITY;
ALTER TABLE public.proposals FORCE ROW LEVEL SECURITY;
ALTER TABLE public.inquiries FORCE ROW LEVEL SECURITY;
ALTER TABLE public.field_qa FORCE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE
  public.units,
  public.proposals,
  public.inquiries,
  public.field_qa
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.units TO anon;
GRANT INSERT ON TABLE public.proposals, public.inquiries, public.field_qa TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.units,
  public.proposals,
  public.inquiries,
  public.field_qa
TO authenticated;

DROP POLICY IF EXISTS units_public_read_approved ON public.units;
CREATE POLICY units_public_read_approved
  ON public.units
  FOR SELECT
  TO anon
  USING (approval_status = 'approved');

DROP POLICY IF EXISTS units_admin_all ON public.units;
CREATE POLICY units_admin_all
  ON public.units
  FOR ALL
  TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS proposals_public_insert ON public.proposals;
CREATE POLICY proposals_public_insert
  ON public.proposals
  FOR INSERT
  TO anon
  WITH CHECK (approval_status = 'pending');

DROP POLICY IF EXISTS proposals_admin_all ON public.proposals;
CREATE POLICY proposals_admin_all
  ON public.proposals
  FOR ALL
  TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS inquiries_public_insert ON public.inquiries;
CREATE POLICY inquiries_public_insert
  ON public.inquiries
  FOR INSERT
  TO anon
  WITH CHECK (true);

DROP POLICY IF EXISTS inquiries_admin_all ON public.inquiries;
CREATE POLICY inquiries_admin_all
  ON public.inquiries
  FOR ALL
  TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS field_qa_public_insert ON public.field_qa;
CREATE POLICY field_qa_public_insert
  ON public.field_qa
  FOR INSERT
  TO anon
  WITH CHECK (true);

DROP POLICY IF EXISTS field_qa_admin_all ON public.field_qa;
CREATE POLICY field_qa_admin_all
  ON public.field_qa
  FOR ALL
  TO authenticated
  USING ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

COMMIT;
