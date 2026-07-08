# TimeForge — accounts & hosting setup

Your data now lives in a real Postgres database behind sign-in/sign-up,
instead of only in one browser's `localStorage`. Here's how to turn it on.

## 1. Create a free Supabase project
1. Go to https://supabase.com → **New project**.
2. Pick any name/region/password (the password is for the Postgres DB, not for you as a user — ignore it after creation).
3. Wait ~1 minute for it to finish provisioning.

## 2. Create the database table
1. In your Supabase project, open **SQL Editor** (left sidebar).
2. Open `supabase-schema.sql` from this folder, copy its contents, paste into the SQL editor, and click **Run**.
   This creates a `user_data` table with row-level security so each account can only ever see its own data.

## 3. Get your API keys
1. In Supabase, go to **Project Settings → API**.
2. Copy the **Project URL** and the **anon public** key.

## 4. Plug them into the app
Open `shared/supabase-client.js` and edit these two lines near the top:

```js
var SUPABASE_URL = "https://YOUR-PROJECT-REF.supabase.co";
var SUPABASE_ANON_KEY = "YOUR-ANON-PUBLIC-KEY";
```

Save the file. That's it — accounts are now live. Every page (`index.html`,
`Timelog.html`, `ember.html`, and all the leaf pages) will redirect to
`auth.html` until someone signs in, and all TimeLog logs + habit data sync
to your Supabase database in the background as you use the app (with
`localStorage` still used as an instant local cache).

> Until you fill these in, the app keeps working exactly as before —
> local-only, no accounts — so you can always test offline first.

## 5. (Optional) Turn off email confirmation for faster testing
By default Supabase requires confirming your email before you can sign in.
For quick local testing: **Authentication → Providers → Email → toggle off
"Confirm email"**. For a real deployment, leave it on so people confirm their
address.

## 6. Host it anywhere that serves static files
This is a plain static site (no build step, no server code) — any static
host works:
- **Netlify / Vercel / Cloudflare Pages**: drag-and-drop the folder, or connect a git repo.
- **GitHub Pages**: push the folder to a repo and enable Pages.
- **Your own server**: `nginx`/`caddy`/`python3 -m http.server` pointed at this folder.

Once hosted, open the site's URL on any device, sign in with the same
account, and your TimeLog + habit data will be there.

## What's synced vs. local-only
- **Synced across devices**: TimeLog entries, TimeLog theme, all habit data (habits, logs, streak history).
- **Local-only** (small, low-stakes UI state, resets per device): which habit is currently selected in the detail pane, which date is selected in History, the global light/dark toggle default on first load.

## Files added/changed for this
- `auth.html` — sign in / sign up page
- `shared/supabase-client.js` — Supabase client + auth guard + sync (**edit this with your keys**)
- `supabase-schema.sql` — run once in Supabase's SQL editor
- `shared/timelog-shared.js`, `shared/habit-shared.js` — now pull remote data on load and push changes in the background
- `index.html`, `Timelog.html`, `ember.html`, `logs.html`, `insights.html`, `today.html`, `History.html`, `habit-insights.html` — all now require sign-in (once configured) and load the Supabase client
