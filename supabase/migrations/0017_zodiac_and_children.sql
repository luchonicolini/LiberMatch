-- Optional profile lifestyle attributes: zodiac sign and children preference.

alter table public.profiles
  add column if not exists zodiac_sign text,
  add column if not exists children_preference text;
