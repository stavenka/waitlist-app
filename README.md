# arbitrica.com website

Source of the arbitrica.com website: static pages plus a small Node/Express server (`server.js`) for the waitlist (Google Sheets), Google Analytics reports and email.

- Repository (private): https://github.com/mygambit-ai/arbitrica-site-public
- Working copy on Art's Mac: `~/Sites/arbitrica-site`
- How we work with git: see [AGENTS.md](AGENTS.md)

## Run it locally

```bash
npm install
cp .env.example .env      # then fill in the values, see "Secrets"
npm start                 # http://localhost:3000
```

## Deployment

The live site is hosted on **Render**. Render rebuilds arbitrica.com every time the `arbitrica` branch of the repository **stavenka/waitlist-app** changes (that repository stays the deploy target for now).

To publish:

1. Make sure the change is committed and pushed to `main` (see AGENTS.md).
2. Run:
   ```bash
   scripts/deploy.sh
   ```
3. The script:
   - refuses to run if you are not on `main`, have uncommitted changes, or your `main` differs from GitHub;
   - refuses if someone changed the live branch directly, so nothing gets overwritten;
   - removes everything listed in `.deployignore` (docs, scripts, test files);
   - pushes the result to `stavenka/waitlist-app` branch `arbitrica` as one commit `Deploy <commit>: <message>` (never a force-push);
   - waits until https://arbitrica.com answers again (usually 1-3 minutes).

To stop publishing a file, add its path to `.deployignore`, commit, push, deploy.

To move deployment to this repository later: in Render, open the service, Settings, Build & Deploy, change the repository to `mygambit-ai/arbitrica-site-public` and branch `main`; then `scripts/deploy.sh` is no longer needed (any push to `main` deploys).

Requirements on the computer that deploys: `git`, `curl`, and a GitHub login with push rights to both repositories (`gh auth login`, then `gh auth setup-git`).

## Secrets

No secret is stored in this repository. Locally they go in `.env` (and optional JSON key files), which git ignores. On the live server they are set in **Render, service, Environment**.

| Name | What it is | Where to get it |
|---|---|---|
| `SPREADSHEET_ID` | ID of the waitlist Google Sheet | The sheet URL: `docs.google.com/spreadsheets/d/<ID>/edit` |
| `SHEET_NAME` | Tab name in that sheet | Usually `Waitlist` |
| `GOOGLE_CREDENTIALS_JSON` | Google service-account key, whole JSON on one line | Google Cloud Console, IAM & Admin, Service accounts, the account, Keys, Add key (JSON). Share the sheet and the GA property with the service-account email. Or copy the value from Render's Environment tab |
| `GOOGLE_CREDENTIALS_FILE` | Alternative to the above: path to that JSON file on your computer | Same key file, saved e.g. as `google-credentials.json` (ignored by git) |
| `GA_PROPERTY_ID` | Google Analytics 4 property number | Google Analytics, Admin, Property details |
| `SMTP_USER` / `SMTP_PASS` | Login of the mailbox that sends email | Your email provider (for Gmail/Google Workspace: an app password) or Render's Environment tab |
| `INDEXNOW` | Optional, `on` to ping search engines when running outside Render | Not secret |

**Still missing on this computer:** there is no `.env`, `google-credentials.json` or `ga-key.json` in `~/Sites/arbitrica-site` yet. The old copies are in `Desktop/Waitlist-app/Version B` (iCloud keeps them offline). In Finder, right-click each one, choose **Download Now**, and copy it into `~/Sites/arbitrica-site`. Otherwise get the values from Render as above.

The IndexNow key in `server.js` and `40673e15be9d875fb58af388e98ce574.txt` is public by design: search engines read it from the site.
