-- set_profile_pin accepted any caller, so anyone with the anon key could
-- replace an existing PIN. Only allow setting a PIN where none exists yet
-- (new profiles, and pre-PIN profiles being claimed).
create or replace function set_profile_pin(p_profile_id uuid, p_pin text)
returns void
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  if p_pin is null or length(p_pin) < 4 then
    raise exception 'PIN must be at least 4 characters';
  end if;
  update profiles
  set pin_hash = crypt(p_pin, gen_salt('bf'))
  where id = p_profile_id and pin_hash is null;
  if not found then
    raise exception 'PIN is already set';
  end if;
end;
$$;

-- Also close the direct route (updating pin_hash, or deleting the profile,
-- through the REST API). The app only ever inserts a display_name.
revoke insert, update, delete, truncate on profiles from anon, authenticated;
grant insert (display_name) on profiles to anon, authenticated;
