# Pastel calendar

A cute pastel calendar. On each day you can:
- add pixel-art stickers (birthday, holiday, trip, work and more)
- write notes in soft pastel colours
- add photos

It also has a Year view and Monthly / Yearly summaries.

## Folders

| Folder | What it is |
|---|---|
| `web/` | The version for your own website (GitHub Pages). Saves online with Supabase. |
| `web/index.html` | The whole app in one file. |
| `web/supabase-setup.sql` | Creates the database, the photo storage and the privacy rules. Run it once in Supabase. |
| `web/supabase-sharing.sql` | Adds sharing: invite people by email to view and edit your calendar. Run it once, after the setup file. |
| `claude-artifact/` | The version hosted on Claude (https://claude.ai/artifact/1tHh8scu7vmMs5gMkA1gNq). Saves to your Claude account. Keep it as a copy of that page. |

## Set up the web version

1. Create a free project at supabase.com.
2. Open **SQL Editor**, paste `web/supabase-setup.sql`, and click **Run**.
3. In **Project Settings → API Keys**, copy the **Project URL** and the **publishable (anon)** key.
4. In `web/index.html`, fill in:
   ```js
   const SUPABASE_URL="https://your-project.supabase.co";
   const SUPABASE_KEY="your-publishable-key";
   ```
5. In **Authentication → URL Configuration**, set **Site URL** to your site address,
   for example `https://quinnie-qq.github.io/pastel_calendar/`.
6. Upload `web/index.html` to the GitHub repository and turn on **Settings → Pages**.

If the two keys are left empty, the app still works, but it saves in the browser only.

## Sharing

1. Run `web/supabase-sharing.sql` once in Supabase **SQL Editor**.
2. On the site, click **Share**, type a friend's email, and click **Invite**.
3. Click **Copy invite** and send the message to your friend.
4. Your friend opens the site and signs in with that email. They pick your calendar from the menu at the top.
5. They can view and edit everything. Click **Remove** any time to stop sharing.

If two people change the same day at the same moment, the last save wins. The page refreshes shared calendars every 30 seconds.

## How the data is stored

- Table `calendar_days`: one row per person per day. The `data` column holds
  `{ icons: [...], notes: [{id, text, color}], imgs: [{path}] }`.
- Storage bucket `photos` (private): each person's photos sit in a folder named after their user id.
- Table `calendar_shares`: who you invited (`owner_id`, `owner_email`, `member_email`).
- Row-level security: each person can only read and change their own calendar and photos, plus calendars that were shared with their email.

## Notes

- Free Supabase projects pause after a week with no use. Log in to supabase.com and press **Restore** to wake it up. Your data stays safe while it's paused.
- The publishable key is safe in public code. The privacy rules in the SQL file protect the data.
