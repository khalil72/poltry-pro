# Deploying PoultryPro

This guide covers a first installation on a live server, upgrading an existing installation, backups, and the settings that need your own accounts or decisions.

## 1. First installation

1. Create an empty MySQL 8.0+ or MariaDB 10.4+ database with collation `utf8mb4_unicode_ci`.
2. Import `database/poultrypro_clean.sql`. Never import `poultrypro_full.sql` on a live server: it is sample data.
3. Upload the project. Point the domain's document root at `public/` (best). If your host does not allow that, keep the root `.htaccess`, which sends every request to `public/`.
4. Create `.env` from `.env.example`:
   ```
   APP_ENV=production
   APP_DEBUG=false
   APP_URL=https://your-domain.example
   APP_TIMEZONE=Europe/London
   MAIL_DRIVER=mail
   MAIL_FROM=no-reply@your-domain.example
   DB_HOST=...
   DB_DATABASE=...
   DB_USERNAME=...
   DB_PASSWORD=...
   ```
   `.env` holds secrets. Never commit it, and never put real passwords in `.env.example`.
5. Make `storage/` and `public/assets/uploads/` writable by the web server. `storage/` must not be reachable from the web: with the document root on `public/` it is not.
6. Turn on HTTPS. Session cookies are marked secure automatically when it is on.
7. Sign in as `admin@poultrypro.test` with `Admin@12345`, then at once:
   - change the email and password under **My profile**;
   - fill in **Website content** (brand, public contact email, SEO, social links, pricing) with real details only.
8. Optional: create the live demo account under **Administration > Platform** (see section 4).

## 2. Upgrading an existing installation

Run these on every deployment:

1. Back up the database (section 5).
2. Upload the new code.
3. Run:
   ```
   php database/upgrade.php
   ```
   It applies new migrations from `database/migrations`, adds new roles and permissions, fills in organisation defaults, and loads or updates the guides (articles edited in the admin are kept). It is safe to run more than once. Use `--skip-articles` to leave the blog alone.
4. Open the website and the admin panel and check they load.

If a page fails with "Unknown column" after an upload, step 3 was missed.

## 3. Turning features on and off

**Administration > Platform > Features** controls every organisation at once. Only the Super Admin can see it.

- **Module features**, such as Eggs, Feed, Sales or Reports, remove the module from menus and refuse its pages and actions on the server. The Super Admin keeps access so data can still be checked.
- **Website features**, such as the blog, translator, Request a Demo form, contact form, advertising and live demo login, remove the links. Their public pages return "not found". When the demo form is off, every "Request a demo" button leads to the contact page instead.

Every feature is on after installation.

## 4. Live demo account

The **Try the live demo** button on the website signs visitors in to a separate, read-only demo organisation.

- Create it under **Administration > Platform > Live demo account > Create demo account**. This takes about a minute.
- **Rebuild with fresh data** replaces its sample data. Use it if the dates start to look old.
- **Delete demo account** removes the organisation and all its sample records. No other organisation is touched.
- The button only appears on the website when the account exists and **Live demo login** is switched on.

The demo organisation holds generated sample data only. It cannot see other organisations, cannot change anything, and has no access to users, roles, settings, submissions or platform pages.

## 5. Backups and restore

Backups are gzipped SQL files of the whole database, written to `storage/backups/`.

- **From the admin panel:** Administration > Platform > Backups > Back up now. Download the file and keep it somewhere safe, away from the server.
- **From the command line:** `php database/backup.php`
- **Scheduled:** run `php /path/to/database/backup.php` daily from cron. Copy the files off the server regularly. A backup kept only on the same server is lost with the server.

To restore:

```
php database/restore.php storage/backups/<file>.sql.gz --yes
```

Restoring **replaces every table**. It takes a safety backup of the current data first, unless you add `--no-safety-backup`. Restore into a spare database with `--database=name` first if you only want to look at old data.

## 6. Form submissions and email

The Request a Demo and Contact forms save every submission in the database. Nothing is emailed. Read them under **Website > Demo Requests** and **Website > Contact Messages**. The bell icon shows new ones, and each submission's page has a "Reply by email" link that opens your own mail program.

The only email the software sends is a password-reset link, and only when a user asks for one. On a live server this uses PHP's `mail()` (`MAIL_DRIVER=mail`). Test it by requesting a reset for your own account. If it fails, the error is in `storage/logs/php-error.log`, and an administrator can set a new password under **Users**.

## 7. Settings that need your own accounts or decisions

The software works without any of these. Each one stays off, or shows nothing, until you supply a real value.

| Item | Where | Notes |
|---|---|---|
| Domain, HTTPS and `APP_URL` | `.env`, hosting | `APP_URL` is used in password-reset links and in the sitemap, canonical links and structured data. |
| Public contact email | Website content > Brand | Shown on the contact page and footer. Defaults to contact@webixcore.com. |
| Company legal name and address | `.env` (`COMPANY_LEGAL_NAME`, `COMPANY_ADDRESS`) | Used in the privacy policy and terms. Leave blank rather than entering anything that is not real. |
| Google Cloud Translation key | `.env` (`GOOGLE_TRANSLATE_API_KEY`) | Only for the public translator tool. Restrict the key to the Cloud Translation API. Daily limits are set with the `TRANSLATE_*` values. |
| Google Search Console | Website content > SEO | Paste only the content value of the verification tag, then submit `https://your-domain/sitemap.xml`. |
| Google AdSense | Website content > Advertising | See [ADSENSE.md](ADSENSE.md). Nothing loads until a real publisher ID is entered. |
| Pricing | Website content > Pricing | Leave a price blank to show "Price on request". |
| Social links | Website content > Social | Only enter profiles that exist. |
| Legal review | `resources/views/website/legal/` | The privacy policy, terms, disclaimer, cookie and editorial policies are general drafts. Have them checked for the countries you sell in before launch. |
| Guides | Website > Blog posts | The guides were drafted with AI writing tools from published sources, and each one says so. Have someone with poultry expertise review them, and keep them updated. |
| Translations | `resources/lang/` | Interface translations for Arabic, Urdu, Hindi, Spanish and French were drafted without native-speaker review. Have each language checked before marketing in it. |

## 8. Checklist before launch

- [ ] `APP_ENV=production`, `APP_DEBUG=false`, HTTPS on, `APP_URL` set
- [ ] Default admin email and password changed
- [ ] `.env.example` contains no real passwords
- [ ] Website content filled in with real details only
- [ ] Legal pages reviewed
- [ ] `php database/upgrade.php` run
- [ ] A backup made, downloaded and stored off the server, and a daily backup scheduled
- [ ] Password-reset email tested
- [ ] Demo account created, or **Live demo login** switched off
- [ ] Sitemap submitted to Search Console
