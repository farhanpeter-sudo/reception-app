# Reception Performance – setup (about 15 minutes)

## 1. Database and logins (Supabase, free)
1. Go to supabase.com, create a free account and a **New project**.
2. Open **SQL Editor**, paste all of `schema.sql`, click **Run**. This creates the tables, permissions and your 4 teams.
3. Open **Project Settings > API**. Copy the **Project URL** and the **anon public key** into `config.js`.
4. Optional: **Authentication > Providers > Email**, switch off "Confirm email" so new users can sign in immediately.

## 2. Publish (Vercel, free)
Option A (command line): install Node.js, open a terminal in this folder, run `npx vercel` and press Enter through the questions, then `npx vercel --prod`.
Option B (no command line): upload this folder to a GitHub repository, then at vercel.com choose **Add New > Project**, import it and click **Deploy**.
You get a link like `your-app.vercel.app` that opens for anyone, with no Claude account.

## 3. Make yourself Operations
Open the link, click **Sign in > Create account** with your email. Then in Supabase **SQL Editor** run:
`update profiles set role='ops' where email='YOUR EMAIL';`
After that, open the **Users** tab in the app. Each team leader creates an account, and you set them to **Team leader** and pick their team.

## Roles
- Operations: edit everything (teams, members, photos, tasks, scores, users).
- Team leader: enter scores, mentions and tick tasks for their own team only.
- Everyone else, including people not signed in: view the dashboard and TV mode (`/#tv`).
To require a login even to view, remove `anon,` from the five `r_...` policies in `schema.sql` before running it.
