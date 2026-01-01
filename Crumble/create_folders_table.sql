-- Create folders table in Supabase
-- Run this SQL in your Supabase SQL Editor

CREATE TABLE IF NOT EXISTS public.folders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.folders ENABLE ROW LEVEL SECURITY;

-- Create policy: Users can only see their own folders
CREATE POLICY "Users can view their own folders"
    ON public.folders
    FOR SELECT
    USING (auth.uid() = owner_id);

-- Create policy: Users can insert their own folders
CREATE POLICY "Users can insert their own folders"
    ON public.folders
    FOR INSERT
    WITH CHECK (auth.uid() = owner_id);

-- Create policy: Users can update their own folders
CREATE POLICY "Users can update their own folders"
    ON public.folders
    FOR UPDATE
    USING (auth.uid() = owner_id);

-- Create policy: Users can delete their own folders
CREATE POLICY "Users can delete their own folders"
    ON public.folders
    FOR DELETE
    USING (auth.uid() = owner_id);

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS folders_owner_id_idx ON public.folders(owner_id);
CREATE INDEX IF NOT EXISTS folders_created_at_idx ON public.folders(created_at DESC);

