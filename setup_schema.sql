-- ========================================================
-- ResearchTech Database Schema & RLS Policies Setup Script
-- Run this in the Supabase SQL Editor (https://supabase.com)
-- ========================================================

-- Enable UUID extension (usually enabled by default in Supabase)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Create Tables

-- Students Table
CREATE TABLE IF NOT EXISTS students (
    auth_user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    id UUID DEFAULT gen_random_uuid() UNIQUE,
    student_id TEXT NOT NULL,
    varsity_email TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    department TEXT NOT NULL,
    extra_phone TEXT DEFAULT '' NOT NULL,
    extra_email TEXT DEFAULT '' NOT NULL,
    is_verified BOOLEAN DEFAULT false NOT NULL
);

-- Teachers Table
CREATE TABLE IF NOT EXISTS teachers (
    auth_user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    id UUID DEFAULT gen_random_uuid() UNIQUE,
    teacher_id TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    department TEXT NOT NULL,
    initials TEXT NOT NULL,
    designation TEXT DEFAULT 'Lecturer' NOT NULL,
    research_interest TEXT DEFAULT 'General Computer Science' NOT NULL,
    additional_designation TEXT DEFAULT '' NOT NULL,
    experience_years INTEGER DEFAULT 0 NOT NULL
);

-- Proposals Table
CREATE TABLE IF NOT EXISTS proposals (
    id UUID PRIMARY KEY,
    faculty_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    faculty_initials TEXT NOT NULL,
    faculty_name TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    department TEXT NOT NULL,
    requirements TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- Requests Table
CREATE TABLE IF NOT EXISTS requests (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    teacher_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    student_name TEXT NOT NULL,
    student_email TEXT NOT NULL,
    student_department TEXT NOT NULL,
    description TEXT NOT NULL,
    status TEXT DEFAULT 'pending' NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- 2. Enable Row Level Security (RLS)
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE requests ENABLE ROW LEVEL SECURITY;

-- 3. Create RLS Policies

-- Students Policies
CREATE POLICY "Allow select for authenticated users" ON students
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "Allow insert for users matching their auth uid" ON students
    FOR INSERT TO authenticated WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Allow update for users matching their auth uid" ON students
    FOR UPDATE TO authenticated USING (auth.uid() = auth_user_id);

-- Teachers Policies
CREATE POLICY "Allow select for authenticated users" ON teachers
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "Allow insert for users matching their auth uid" ON teachers
    FOR INSERT TO authenticated WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Allow update for users matching their auth uid" ON teachers
    FOR UPDATE TO authenticated USING (auth.uid() = auth_user_id);

-- Proposals Policies
CREATE POLICY "Allow select for authenticated users" ON proposals
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "Allow insert for teachers matching their auth uid" ON proposals
    FOR INSERT TO authenticated WITH CHECK (auth.uid() = faculty_id);

CREATE POLICY "Allow update for teachers matching their auth uid" ON proposals
    FOR UPDATE TO authenticated USING (auth.uid() = faculty_id);

CREATE POLICY "Allow delete for teachers matching their auth uid" ON proposals
    FOR DELETE TO authenticated USING (auth.uid() = faculty_id);

-- Requests Policies
CREATE POLICY "Allow select for involved users" ON requests
    FOR SELECT TO authenticated USING (auth.uid() = student_id OR auth.uid() = teacher_id);

CREATE POLICY "Allow insert for students" ON requests
    FOR INSERT TO authenticated WITH CHECK (auth.uid() = student_id);

CREATE POLICY "Allow update for involved users" ON requests
    FOR UPDATE TO authenticated USING (auth.uid() = student_id OR auth.uid() = teacher_id);

CREATE POLICY "Allow delete for involved users" ON requests
    FOR DELETE TO authenticated USING (auth.uid() = student_id OR auth.uid() = teacher_id);

-- 4. Grant Permissions Explicitly
GRANT SELECT, INSERT, UPDATE, DELETE ON students TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON teachers TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON proposals TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON requests TO authenticated;
