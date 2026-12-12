# পড়ো (PORO) — Cloudflare Blog

Bangla-first bilingual blog with a public reading site, multi-admin dashboard, Cloudflare Worker API and Cloudflare D1 database.

## Included
- `public/`: responsive public website and admin dashboard
- `worker.js`: API, password hashing, signed admin sessions, posts/categories/admins and analytics
- `schema.sql`: D1 database schema
- `wrangler.toml`: Cloudflare Worker and D1 configuration

## Cloudflare setup (Dashboard-first)

### 1. Create D1 database
1. Cloudflare Dashboard → **Workers & Pages** → **D1 SQL Database** (or Storage & databases → D1).
2. Create database named `poro-db`.
3. Open the database → **Console**.
4. Paste the full contents of `schema.sql` and run it.
5. Copy the database ID from the database details.

### 2. Configure Worker project
For a Git-connected deployment, put all project files in the GitHub repository root, keeping the `public` folder as a folder.
1. Cloudflare Dashboard → Workers & Pages → Create → Workers.
2. Connect to Git and select the PORO repository.
3. Build/deploy settings should use the Wrangler configuration in this repository. If prompted for a build command, leave it empty for this plain Worker project.
4. In the Worker settings, confirm the static assets directory is `./public` and binding name is `ASSETS`.
5. Add D1 binding: variable name **DB**, select database **poro-db**.
6. Add Worker secrets:
   - `SESSION_SECRET`: long random secret (at least 32 random characters).
   - `BOOTSTRAP_SECRET`: another long random secret. Keep it private.
7. Replace `REPLACE_WITH_YOUR_D1_DATABASE_ID` in `wrangler.toml` with the real D1 database ID, then commit and deploy.

### 3. Create first owner/admin
After deployment, send one POST request to:
`https://YOUR-WORKER-DOMAIN/api/bootstrap`

Headers:
- `Content-Type: application/json`
- `x-bootstrap-secret: YOUR_BOOTSTRAP_SECRET`

JSON body:
```json
{"name":"Site Owner","email":"you@example.com","password":"Use-A-Strong-Password-Here"}
```
Use a password of at least 10 characters. This endpoint works only while the admins table is empty and only with the secret header. Do not share the secret or password.

You can use a REST client (such as Hoppscotch) to make this one-time request. Then open `https://YOUR-WORKER-DOMAIN/admin.html` and log in.

### 4. Add more admins
Admin dashboard → Admins → create account. Choose `Editor` for writing/publishing, or `Admin` for full admin access. Admins can create other admin accounts.

### 5. Check
- `https://YOUR-WORKER-DOMAIN/api/health` should return `{"ok":true,"service":"poro-blog"}`.
- Homepage: `https://YOUR-WORKER-DOMAIN/`
- Admin: `https://YOUR-WORKER-DOMAIN/admin.html`

## Analytics meaning
- Page views: recorded homepage visits.
- Article reads: recorded when a reader opens an article.
- Unique visitors: distinct browser-generated visitor IDs in recorded events.
- Active readers: distinct visitor IDs with an event in the last 5 minutes.
These are approximate browser-based analytics, not verified human identities. Blocking JavaScript/storage or repeat devices can affect counts. This starter records events; it does not yet provide advanced charts, bot filtering, consent management, or IP-based analytics.

## Important production notes
- Use HTTPS (Cloudflare Worker domains provide HTTPS).
- Keep `SESSION_SECRET` and `BOOTSTRAP_SECRET` private. Never put secrets in frontend files or GitHub.
- Use strong unique admin passwords. Remove or rotate the bootstrap secret after the first admin is created.
- Cover images are currently added by image URL. Direct image uploads require an additional Cloudflare R2 bucket and upload endpoint.
- The site stores both Bangla and English fields. If English content is empty, the UI falls back to Bangla.
- D1 is the database. Static HTML/CSS/JS is served by the Worker Assets binding.
