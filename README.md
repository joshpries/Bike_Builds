# Bike Builds: your own site with a login

One static file (`index.html`) plus a free Supabase project that stores the data and handles logins. Nothing to run on a server. Free tiers are enough for a small team.

## 1. Create the database and logins (Supabase, free)
1. Sign up at supabase.com and create a new project. Save the database password somewhere safe.
2. Open **SQL Editor > New query**, paste the contents of `schema.sql`, and run it.
3. Run one more query with your own email (and anyone else who should get in):
   `insert into public.allowed_users (email) values ('you@example.com');`
4. Open **Authentication > Users > Add user > Create new user**. Enter that email and a password, and tick "Auto confirm user". Repeat for each person.
5. Optional but recommended: **Authentication > Sign In / Providers > Email**, and turn off "Allow new users to sign up". The `allowed_users` list already blocks strangers from the data, but this also stops them creating accounts.
6. Open **Project Settings > API**. Copy the **Project URL** and the **anon public** key.

## 2. Add the keys to the page
Open `index.html` in a text editor, fill in the two lines near the top of the script:

    var SUPABASE_URL='https://xxxx.supabase.co';
    var SUPABASE_ANON_KEY='eyJ...';

The anon key is designed to be public. It cannot read anything on its own, because the database only answers to signed-in people on your allowed list. Never put the `service_role` key in this file.

## 3. Put it online (free)
This folder is a git repository, so the easiest route is to push it to GitHub and connect that repository to the host. Pick one:
- **Cloudflare Pages**: Workers & Pages > Create > Pages > Connect to Git, pick the repository. Leave the build command empty and the output directory as `/`. Or choose Upload assets and upload a folder holding `index.html`.
- **Netlify**: Add new site > Import from Git, no build command, publish directory `.`. Or drag the folder onto app.netlify.com/drop.
- **GitHub Pages**: Settings > Pages > deploy from the `main` branch. Free accounts need a public repository for this.

All three give you a free `https://...` address and let you attach your own domain later.

## 4. Move your existing data over
Quickest: in the SQL Editor, run `seed.sql`. It loads the 2 builds and 176 components that were in the claude.ai version on 2026-12-19.

Or, to bring over newer changes, in the current claude.ai version of Bike Builds:
1. Components tab: **Export CSV**.
2. For each build: **Export** (saves a JSON file).

On the new site, sign in, then use **Import CSV** on the Components tab and **Import build** for each build file. Imports never duplicate components.

## Notes
- Everyone on the allowed list sees and edits the same builds and components, and changes appear live.
- To remove someone: delete their row from `allowed_users` (and their user under Authentication > Users).
- Password resets: Authentication > Users > the user > Send password recovery, or set a new one there.
- If the keys are left blank, the page runs in a local test mode that saves to the browser only, with no login.
- Supabase's free tier pauses projects after about a week with no activity. Opening the site keeps it awake, and a paused project can be restored from the dashboard with no data loss.

## Keeping the keys out of git (optional)
The anon key is safe to commit, because the database only answers to signed-in people on your allowed list. If you would rather not publish your project address in a public repository, keep the repository private (Cloudflare Pages and Netlify both work with private repositories).

## Build photos, variants and the build list

- **Photos**: each build has a header photo. Upload one and choose "Remove background" for the cutout look, or "Use as is". Photos are stored in the same `docs` table with `kind = 'photos'`. If you created the database earlier, run `migrate-photos.sql` once (SQL Editor) or saving a photo will fail.
- **Background removal** runs in the browser with `@imgly/background-removal` (loaded from jsDelivr on first use, model downloaded once, no photo leaves the device). That library is AGPL-3.0; a commercial licence is available from IMG.LY if you plan to sell or distribute this.
- **Variants**: a build can have several variants (for example wheels or groupset options). "This variant only" keeps edits, including memos, to the selected variant. "All variants" also applies edits and added or removed parts to the same line in every variant. Old builds open as a single variant called Main.
- **Build list**: a sidebar on wide screens (search, thumbnails), a slide-out drawer on phones.
- Build JSON exports now include `variants` (and still carry the first variant as `items`, so older files and tools keep working). Photos are not part of the export.
