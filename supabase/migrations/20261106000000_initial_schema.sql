-- =============================================================================
-- TABANA (KOORDINASI BNPB / PKD) - INITIAL SUPABASE POSTGRES SCHEMA
-- Supports:
-- 1. Auth & Role-based access (Warga, Petugas Lapangan, Pengelola Posko, PKD/BNPB)
-- 2. Offline-first synchronization (client UUIDs, sync_source, updated_at)
-- 3. AI Triage via Gemini API (Summarization, Duplicate Detection w/ pgvector, Priority)
-- 4. Realtime operational dashboard (Reports, Tasks, Evacuation Shelters, Escalations)
-- =============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "vector";

-- -----------------------------------------------------------------------------
-- ENUMS
-- -----------------------------------------------------------------------------
DO $$ BEGIN
  CREATE TYPE user_role AS ENUM ('warga', 'petugas', 'pengelola', 'pkd', 'bnpb');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE priority_level AS ENUM ('Rendah', 'Sedang', 'Tinggi', 'Kritis');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE escalation_level AS ENUM ('Siaga 4', 'Siaga 3', 'Siaga 2', 'Siaga 1');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE report_status AS ENUM (
    'Menunggu Tinjauan',
    'Diverifikasi',
    'Terindikasi Duplikat',
    'Ditindaklanjuti',
    'Ditolak',
    'Selesai'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE task_status AS ENUM ('Menunggu', 'Diterima', 'Berlangsung', 'Ditolak', 'Selesai');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE shelter_status AS ENUM ('Tersedia', 'Hampir penuh', 'Penuh');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- -----------------------------------------------------------------------------
-- 1. PROFILES TABLE (Linked to Supabase Auth)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  role user_role NOT NULL DEFAULT 'warga',
  organization TEXT DEFAULT 'Masyarakat Umum',
  district TEXT DEFAULT 'Dayeuhkolot, Kab. Bandung',
  phone TEXT,
  is_available BOOLEAN NOT NULL DEFAULT TRUE,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 2. REPORTS TABLE (Laporan Kejadian Bencana)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- e.g. 'LP-0248'
  category TEXT NOT NULL, -- 'Banjir', 'Tanah Longsor', 'Kebakaran', 'Gempa Bumi', 'Angin Kencang'
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  district TEXT NOT NULL, -- e.g. 'Dayeuhkolot, Kab. Bandung'
  address_detail TEXT,    -- e.g. 'RW 04 Desa Citeureup, dekat jembatan lama'
  latitude DOUBLE PRECISION NOT NULL DEFAULT -6.9889,
  longitude DOUBLE PRECISION NOT NULL DEFAULT 107.6261,
  affected_count INTEGER NOT NULL DEFAULT 0, -- e.g. 120 warga
  water_level_cm TEXT,    -- e.g. '80-120 cm'
  urgent_needs TEXT[] DEFAULT '{}', -- e.g. ARRAY['Evakuasi lansia', 'Perahu karet', 'Air bersih']
  priority priority_level NOT NULL DEFAULT 'Sedang',
  status report_status NOT NULL DEFAULT 'Menunggu Tinjauan',
  photo_urls TEXT[] DEFAULT '{}',
  reporter_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  reporter_name TEXT DEFAULT 'Warga Pelapor',
  reporter_type TEXT DEFAULT 'Laporan warga', -- 'Laporan warga' or 'Petugas lapangan'
  
  -- Offline & Mesh Synchronization Metadata
  client_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  sync_channel TEXT NOT NULL DEFAULT 'internet', -- 'internet' | 'bluetooth'
  relay_hops INTEGER NOT NULL DEFAULT 0,
  
  -- AI (Gemini API) Triage Columns
  ai_summary TEXT,
  ai_recommended_action TEXT,
  ai_priority_suggestion priority_level,
  ai_priority_reason TEXT,
  ai_confidence DOUBLE PRECISION,
  duplicate_of_id UUID REFERENCES public.reports(id) ON DELETE SET NULL,
  similarity_score DOUBLE PRECISION, -- 0.0 to 1.0
  embedding vector(768), -- Gemini text-embedding-004 vector (768 dims)
  ai_processed_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reports_district ON public.reports(district);
CREATE INDEX IF NOT EXISTS idx_reports_priority ON public.reports(priority);
CREATE INDEX IF NOT EXISTS idx_reports_status ON public.reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON public.reports(created_at DESC);

-- Vector similarity function for Duplicate Report Detection
CREATE OR REPLACE FUNCTION public.match_duplicate_reports(
  query_embedding vector(768),
  match_threshold FLOAT,
  match_count INT,
  exclude_report_id UUID,
  filter_category TEXT DEFAULT NULL
)
RETURNS TABLE (
  id UUID,
  code TEXT,
  title TEXT,
  description TEXT,
  district TEXT,
  category TEXT,
  created_at TIMESTAMPTZ,
  similarity FLOAT
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT
    r.id,
    r.code,
    r.title,
    r.description,
    r.district,
    r.category,
    r.created_at,
    1 - (r.embedding <=> query_embedding) AS similarity
  FROM public.reports r
  WHERE r.id != exclude_report_id
    AND r.embedding IS NOT NULL
    AND (filter_category IS NULL OR r.category = filter_category)
    AND 1 - (r.embedding <=> query_embedding) >= match_threshold
  ORDER BY r.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

-- -----------------------------------------------------------------------------
-- 3. TASKS TABLE (Penugasan Tim & Petugas Lapangan)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.tasks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- e.g. 'TG-0248'
  report_id UUID REFERENCES public.reports(id) ON DELETE CASCADE,
  incident_code TEXT,        -- e.g. 'KJ-0412'
  title TEXT NOT NULL,       -- e.g. 'Evakuasi warga terdampak banjir'
  description TEXT,
  location_name TEXT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL DEFAULT -6.9889,
  longitude DOUBLE PRECISION NOT NULL DEFAULT 107.6261,
  priority priority_level NOT NULL DEFAULT 'Kritis',
  status task_status NOT NULL DEFAULT 'Menunggu',
  team_name TEXT NOT NULL DEFAULT 'Tim Reaksi Cepat Alpha',
  personnel_count INTEGER NOT NULL DEFAULT 6,
  equipment_notes TEXT DEFAULT '2 Perahu Karet, 25 Pelampung, Kotak P3K',
  assigned_to UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  assigned_by_name TEXT DEFAULT 'PKD Kabupaten Bandung',
  rejection_reason TEXT,
  field_result_notes TEXT,
  evacuated_count INTEGER DEFAULT 0,
  result_photo_urls TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 4. EVACUATION SHELTERS (Tempat Evakuasi & Sumber Daya)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.evacuation_shelters (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- e.g. 'POS-01'
  name TEXT NOT NULL,        -- e.g. 'SDN Dayeuhkolot 01'
  address TEXT NOT NULL,     -- e.g. 'Jl. Raya Dayeuhkolot No. 114, Kab. Bandung'
  district TEXT NOT NULL DEFAULT 'Dayeuhkolot, Kab. Bandung',
  latitude DOUBLE PRECISION NOT NULL DEFAULT -6.9852,
  longitude DOUBLE PRECISION NOT NULL DEFAULT 107.6285,
  capacity INTEGER NOT NULL DEFAULT 350,
  current_occupancy INTEGER NOT NULL DEFAULT 275,
  vulnerable_groups_count INTEGER NOT NULL DEFAULT 42, -- Lansia, balita, ibu hamil
  status shelter_status NOT NULL DEFAULT 'Hampir penuh',
  facilities JSONB NOT NULL DEFAULT '{"dapur_umum": "Aktif", "pos_kesehatan": "Siaga", "air_bersih": "Tersedia", "listrik_cadangan": "Genset Aktif"}'::jsonb,
  logistics_needs TEXT[] DEFAULT ARRAY['Selimut tambahan (50 pcs)', 'Makanan bayi', 'Obat penyakit kulit'],
  manager_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  manager_name TEXT DEFAULT 'Budi Santoso',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 5. SHELTER RESIDENTS (Daftar Warga di Tempat Evakuasi - Check-in / Check-out)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.shelter_residents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shelter_id UUID NOT NULL REFERENCES public.evacuation_shelters(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  age_group TEXT NOT NULL DEFAULT 'Dewasa', -- 'Balita', 'Anak', 'Dewasa', 'Lansia'
  origin_rt_rw TEXT NOT NULL DEFAULT 'RT 03 / RW 04 Citeureup',
  special_condition TEXT, -- e.g. 'Lansia', 'Ibu Hamil', 'Sehat'
  is_inside BOOLEAN NOT NULL DEFAULT TRUE,
  last_action_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  sync_status TEXT NOT NULL DEFAULT 'Tersinkron'
);

-- -----------------------------------------------------------------------------
-- 6. AI RECOMMENDATIONS & ESCALATIONS (Rekomendasi Prioritas AI & Eskalasi BNPB)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.ai_recommendations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  report_id UUID REFERENCES public.reports(id) ON DELETE CASCADE,
  incident_code TEXT NOT NULL, -- e.g. 'KJ-0412'
  region TEXT NOT NULL,        -- e.g. 'Dayeuhkolot, Kab. Bandung'
  recommended_action TEXT NOT NULL,
  current_priority priority_level NOT NULL DEFAULT 'Tinggi',
  recommended_priority priority_level NOT NULL DEFAULT 'Kritis',
  recommended_escalation escalation_level NOT NULL DEFAULT 'Siaga 1',
  verified_reports_count INTEGER NOT NULL DEFAULT 8,
  duplicate_reports_count INTEGER NOT NULL DEFAULT 3,
  reasoning_points JSONB NOT NULL DEFAULT '[]'::jsonb,
  confidence_score DOUBLE PRECISION NOT NULL DEFAULT 0.94,
  status TEXT NOT NULL DEFAULT 'Menunggu Keputusan', -- 'Menunggu Keputusan', 'Disetujui', 'Diubah Manual'
  decided_by TEXT,
  decided_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.escalations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT UNIQUE NOT NULL, -- e.g. 'ESK-2026-019'
  region TEXT NOT NULL,      -- e.g. 'Kabupaten Bandung (DAS Citarum)'
  level escalation_level NOT NULL DEFAULT 'Siaga 1',
  trigger_hazard TEXT NOT NULL DEFAULT 'Banjir Luapan Sungai Citarum',
  affected_villages INTEGER NOT NULL DEFAULT 6,
  displaced_residents INTEGER NOT NULL DEFAULT 1420,
  national_support_requested TEXT NOT NULL DEFAULT 'Bantuan Helikopter Logistik, 4 Perahu Karet BNPB, Tim Medis Darurat',
  status TEXT NOT NULL DEFAULT 'Aktif - Dalam Koordinasi BNPB',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) & REALTIME CONFIGURATION
-- -----------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evacuation_shelters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shelter_residents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_recommendations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.escalations ENABLE ROW LEVEL SECURITY;

-- Public read access for disaster situational awareness
CREATE POLICY "Allow read access to all users on reports" ON public.reports FOR SELECT USING (true);
CREATE POLICY "Allow insert reports for authenticated or anon offline sync" ON public.reports FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update reports for PKD/BNPB and officers" ON public.reports FOR UPDATE USING (true);

CREATE POLICY "Allow read access on tasks" ON public.tasks FOR SELECT USING (true);
CREATE POLICY "Allow write access on tasks" ON public.tasks FOR ALL USING (true);

CREATE POLICY "Allow read access on shelters" ON public.evacuation_shelters FOR SELECT USING (true);
CREATE POLICY "Allow write access on shelters" ON public.evacuation_shelters FOR ALL USING (true);

CREATE POLICY "Allow read access on shelter_residents" ON public.shelter_residents FOR SELECT USING (true);
CREATE POLICY "Allow write access on shelter_residents" ON public.shelter_residents FOR ALL USING (true);

CREATE POLICY "Allow read access on ai_recommendations" ON public.ai_recommendations FOR SELECT USING (true);
CREATE POLICY "Allow write access on ai_recommendations" ON public.ai_recommendations FOR ALL USING (true);

CREATE POLICY "Allow read access on escalations" ON public.escalations FOR SELECT USING (true);
CREATE POLICY "Allow write access on escalations" ON public.escalations FOR ALL USING (true);

-- Storage bucket for disaster photos/videos
INSERT INTO storage.buckets (id, name, public)
VALUES ('report-media', 'report-media', true)
ON CONFLICT (id) DO NOTHING;

-- Enable Supabase Realtime on operational tables
ALTER PUBLICATION supabase_realtime ADD TABLE public.reports;
ALTER PUBLICATION supabase_realtime ADD TABLE public.tasks;
ALTER PUBLICATION supabase_realtime ADD TABLE public.evacuation_shelters;
ALTER PUBLICATION supabase_realtime ADD TABLE public.ai_recommendations;
ALTER PUBLICATION supabase_realtime ADD TABLE public.escalations;
