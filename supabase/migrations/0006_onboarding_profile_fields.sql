-- Migration 0006: Persist all onboarding profile fields (gender, preferences,
-- occupation, lifestyle habits, and editorial prompt Q&A) on public.profiles.

alter table public.profiles
  add column if not exists gender text,
  add column if not exists show_gender_on_profile boolean not null default false,
  add column if not exists looking_for text[] not null default '{}'::text[],
  add column if not exists occupation text,
  add column if not exists exercise_habit text,
  add column if not exists pets_habit text,
  add column if not exists drink_habit text,
  add column if not exists smoke_habit text,
  add column if not exists prompt_question text,
  add column if not exists prompt_answer text;
