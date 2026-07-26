# 🔧 What Was Broken & How It's Fixed

## Bug 1: Login never reached the dashboard (the main issue)

**Root cause:** The original `supabase-schema.sql` turned on Row Level
Security for every table but never added an `INSERT` policy for
`profiles`, `members`, or `trainers`. By default, RLS **denies**
everything that isn't explicitly allowed.

So during signup, the app's `INSERT INTO profiles ...` call was
silently rejected. Even worse: when Supabase requires email
confirmation (the default), there is **no active session** between
calling `signUp()` and the user clicking the verification link — so
even *with* a correct policy, the client has no permission to write
anything yet.

Net effect: the auth user existed, but their `profiles` row never
did. So after verifying and signing in, the app looked up a profile
that was never created, got nothing back, and had no dashboard to
send them to.

**The fix:** a Postgres trigger (`handle_new_user`) that runs
server-side with `SECURITY DEFINER` the instant a new row appears in
`auth.users`. It creates the `profiles` row (and the matching
`members`/`trainers` row) automatically, bypassing RLS entirely —
so it always works, regardless of email confirmation timing.

- **New Supabase project?** Just run the updated `supabase-schema.sql`.
- **Already ran the old schema?** Run **`supabase-fix.sql`** instead —
  it adds the missing policies + trigger AND backfills profiles for
  any accounts you already created that are stuck without one.

## Bug 2: Errors were swallowed

The old sign-in/sign-up code went through a helper (`auth.signIn()`,
`auth.signUp()`) that returned `{ success: false, error }` on failure,
but several code paths didn't check `result.success` correctly, and
profile lookup failures weren't distinguished from auth failures — so
you'd see a generic "welcome back" or nothing at all instead of the
real reason. All auth pages (`signin.html`, `signup.html`,
`callback.html`) and `dashboard.js` now call `supabaseClient`
directly and surface the actual Supabase error message via toast.

## Bug 3: Owner/Trainer dashboards had no auth check

`dashboard/owner.html` and `dashboard/trainer.html` were static
placeholders — no session check, no Supabase script tags. If you
signed in as an owner or trainer, you'd land on a page that never
loaded your name and never told you why. Both now check the session,
load the profile, and redirect if the role doesn't match — same
pattern as `dashboard/member.html`.

## Bug 4: Background particles were invisible

`.particle` used `mix-blend-mode: multiply`, which on a **dark**
background makes colors blend toward black — i.e. invisible. Changed
to `mix-blend-mode: screen` (correct for dark themes) and bumped
opacity slightly so the floating glow orbs are actually visible.

## Bug 5: Unconfigured credentials failed silently

If `js/supabase-config.js` still has the placeholder
`SUPABASE_URL` / `SUPABASE_ANON_KEY`, every request would fail with a
cryptic network error. There's now a loud red banner + console error
telling you exactly that, instead of a mysteriously broken app.

---

## What YOU need to do

1. **If this is a fresh Supabase project:** run `supabase-schema.sql`
   in the SQL Editor (this now includes the trigger + policies).

2. **If you already ran the old schema:** run `supabase-fix.sql`
   instead — it's safe to run even if some policies already exist,
   and it backfills any accounts stuck without a profile.

3. Make sure `js/supabase-config.js` has your **real** Project URL
   and anon key (Settings → API in Supabase) — you'll see a red
   banner at the top of the site if you forgot.

4. Try signing up with a **brand-new** email, verify it, then sign
   in. You should land on the correct dashboard.

If you already had test accounts stuck before this fix, the backfill
step in `supabase-fix.sql` recovers them — no need to re-signup.
