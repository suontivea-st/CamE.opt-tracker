-- ============================================================================
-- CAM.E.S CO., LTD. — ENGINEERING & QUALITY SOLUTION
-- Supabase / PostgreSQL Live Real-Time Schema (Final Production Version)
-- ============================================================================

-- 1. Workspace & General Manager Master Profile Settings
CREATE TABLE IF NOT EXISTS public.cames_workspace_settings (
  id TEXT PRIMARY KEY DEFAULT 'default',
  manager_name TEXT NOT NULL DEFAULT 'General Manager',
  manager_title TEXT NOT NULL DEFAULT 'General Manager (Full Control)',
  manager_site TEXT NOT NULL DEFAULT 'Phnom Penh HQ',
  manager_pin TEXT NOT NULL DEFAULT '8888',
  default_manager_pin TEXT NOT NULL DEFAULT '8888',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Active Project Contracts (Includes Assigned Member IDs Array)
CREATE TABLE IF NOT EXISTS public.cames_projects (
  id TEXT PRIMARY KEY,
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  client TEXT NOT NULL DEFAULT 'Cam.E.S Client Contract',
  site TEXT NOT NULL DEFAULT 'Phnom Penh HQ',
  lead_id TEXT DEFAULT '',
  member_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
  start_date TEXT NOT NULL,
  deadline TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'Active',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.cames_projects
  ADD COLUMN IF NOT EXISTS member_ids JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 3. Project Schedule Milestone Checkpoints
CREATE TABLE IF NOT EXISTS public.cames_project_milestones (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES public.cames_projects(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  due_date TEXT NOT NULL,
  done BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Team Roster, Access Roles & Reporting Hierarchy
CREATE TABLE IF NOT EXISTS public.cames_members (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  access_role TEXT NOT NULL DEFAULT 'staff', -- 'manager' | 'supervisor' | 'staff'
  department TEXT NOT NULL DEFAULT 'Field Supervision',
  site TEXT NOT NULL DEFAULT 'Phnom Penh HQ',
  pin TEXT NOT NULL DEFAULT '1111',
  default_pin TEXT NOT NULL DEFAULT '1111',
  score INTEGER NOT NULL DEFAULT 90,
  is_supervisor BOOLEAN NOT NULL DEFAULT FALSE,
  supervisor_id TEXT DEFAULT '',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Project Deliverables, Manual Subtasks, QA/QC Stages & Audit Trail
CREATE TABLE IF NOT EXISTS public.cames_tasks (
  id TEXT PRIMARY KEY,
  project_id TEXT DEFAULT '',
  member_id TEXT DEFAULT '',
  title TEXT NOT NULL,
  site TEXT NOT NULL DEFAULT 'Phnom Penh HQ',
  start_date TEXT NOT NULL,
  due_date TEXT NOT NULL,
  priority TEXT NOT NULL DEFAULT 'normal', -- 'normal' | 'high'
  stage TEXT NOT NULL DEFAULT 'todo',       -- 'todo' | 'in_progress' | 'blocked' | 'qa_review' | 'approved'
  progress INTEGER NOT NULL DEFAULT 0,
  hours_logged NUMERIC(6,1) NOT NULL DEFAULT 0,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  overdue BOOLEAN NOT NULL DEFAULT FALSE,
  assigned_by TEXT NOT NULL DEFAULT 'General Manager',
  blocker JSONB DEFAULT NULL,
  subtasks JSONB NOT NULL DEFAULT '[]'::jsonb,
  timeline JSONB NOT NULL DEFAULT '[]'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.cames_tasks
  ADD COLUMN IF NOT EXISTS subtasks JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 6. Daily Field Check-Ins, Survey Equipment Kits & Effort Log
CREATE TABLE IF NOT EXISTS public.cames_field_checkins (
  id TEXT PRIMARY KEY,
  member_id TEXT NOT NULL,
  site TEXT NOT NULL,
  kit TEXT NOT NULL,
  hours_today NUMERIC(5,1) NOT NULL DEFAULT 0,
  note TEXT NOT NULL DEFAULT '',
  checkin_date TEXT NOT NULL,
  checkin_time TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Recurring Inspection & Deliverable Schedules
CREATE TABLE IF NOT EXISTS public.cames_recurring_templates (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  project_id TEXT DEFAULT '',
  member_id TEXT DEFAULT '',
  site TEXT NOT NULL DEFAULT 'Phnom Penh HQ',
  frequency TEXT NOT NULL DEFAULT 'Weekly', -- 'Daily' | 'Weekly' | 'Monthly'
  priority TEXT NOT NULL DEFAULT 'normal',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Morning & Priority Team Notifications
CREATE TABLE IF NOT EXISTS public.cames_notifications (
  id TEXT PRIMARY KEY,
  target_member_id TEXT NOT NULL DEFAULT 'ALL',
  notif_type TEXT NOT NULL DEFAULT 'morning',
  title TEXT NOT NULL,
  body TEXT NOT NULL DEFAULT '',
  notif_time TEXT NOT NULL DEFAULT '',
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- ENABLE ROW LEVEL SECURITY & GRANT API ACCESS FOR LIVE WEB DASHBOARD
-- ============================================================================
ALTER TABLE public.cames_workspace_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_project_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_field_checkins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_recurring_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cames_notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "cames_open_access_settings" ON public.cames_workspace_settings;
CREATE POLICY "cames_open_access_settings" ON public.cames_workspace_settings FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_projects" ON public.cames_projects;
CREATE POLICY "cames_open_access_projects" ON public.cames_projects FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_milestones" ON public.cames_project_milestones;
CREATE POLICY "cames_open_access_milestones" ON public.cames_project_milestones FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_members" ON public.cames_members;
CREATE POLICY "cames_open_access_members" ON public.cames_members FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_tasks" ON public.cames_tasks;
CREATE POLICY "cames_open_access_tasks" ON public.cames_tasks FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_checkins" ON public.cames_field_checkins;
CREATE POLICY "cames_open_access_checkins" ON public.cames_field_checkins FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_recurring" ON public.cames_recurring_templates;
CREATE POLICY "cames_open_access_recurring" ON public.cames_recurring_templates FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "cames_open_access_notifications" ON public.cames_notifications;
CREATE POLICY "cames_open_access_notifications" ON public.cames_notifications FOR ALL USING (true) WITH CHECK (true);

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;

CREATE INDEX IF NOT EXISTS idx_cames_tasks_project_id ON public.cames_tasks(project_id);
CREATE INDEX IF NOT EXISTS idx_cames_tasks_member_id ON public.cames_tasks(member_id);
CREATE INDEX IF NOT EXISTS idx_cames_milestones_project_id ON public.cames_project_milestones(project_id);

-- Enable Supabase Realtime replication on all Cam.E.S tables
DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE
    public.cames_workspace_settings,
    public.cames_projects,
    public.cames_project_milestones,
    public.cames_members,
    public.cames_tasks,
    public.cames_field_checkins,
    public.cames_recurring_templates,
    public.cames_notifications;
EXCEPTION
  WHEN OTHERS THEN NULL;
END $$;

-- Insert default General Manager row if empty
INSERT INTO public.cames_workspace_settings (
  id, manager_name, manager_title, manager_site, manager_pin, default_manager_pin
)
VALUES (
  'default', 'General Manager', 'General Manager (Full Control)', 'Phnom Penh HQ', '8888', '8888'
)
ON CONFLICT (id) DO NOTHING;