# PoultryPro QA and Security Report

Date: 14 December 2026. Covers the international SaaS upgrade: multi-organisation platform, Super Admin controls, live demo, forms, multilingual interface, website and AdSense preparation.

Every result below comes from an automated run or a check made on this date. Anything not run is listed under "Not tested". Nothing in that list should be assumed to work.

## Environment

- Windows, XAMPP: Apache 2.4.58, PHP 8.2.12, MariaDB.
- End-to-end tests ran against a copy of the database (`pp_shots`) served on `http://localhost:8099` by PHP's built-in server, so no real data was written. Checks that depend on Apache (`.htaccess`) ran against the Apache site.
- Browser checks: headless Google Chrome through Puppeteer.

## Automated test suites

| Suite | What it covers | Result |
|---|---|---|
| `tests/run.php` | Business rules on a throwaway database: stock and money ledgers, exactly-once posting, cancellations, payments, medicine expiry order, vaccination, expenses and salaries, farm scoping and permissions, input safety, weights, organisation isolation, platform features, demo account, plan limits, backups, Arabic interface text, and reconciliation of every ledger | **269 passed, 0 failed** |
| `tests/http.php` | Over HTTP: every public page in several languages, old-address redirects, blocked files, form and spam protection, sign-in protection, a crawl of every admin page as five roles, permissions on the server, CRUD through the forms, uploads, receipt privacy, website content, guides, submissions, users, reports | **1293 passed, 0 failed**, 1 skipped (see below) |
| `tests/password_reset.php` | Forgotten-password flow: requests, links, expiry, single use, lockout reset, limits | **29 passed, 0 failed** |
| Form check (Request a Demo, Contact) | JSON and no-JavaScript paths, field validation, references (DR- / CM-), bot traps, replay refused | **11 passed, 0 failed** |
| Live demo check | One-click demo sign-in, read-only enforcement on every write route, no access to the real organisation's farms and batches, sign-out | **35 passed, 0 failed** |

The skipped check, "a PHP file in the uploads folder never runs", needs Apache, because the built-in server ignores `.htaccess`. It was checked by hand against Apache: a PHP file placed in `public/assets/uploads/` returned **403 Forbidden** and did not run.

The HTTP crawl opened 372 pages as Super Admin, 97 as Farm Manager, 231 as Accountant, 22 as Staff and 199 as Viewer, with no PHP errors and no page open to a role that should not see it.

## Feature checks

| Area | Check | Result |
|---|---|---|
| Super Admin only | Platform, submissions, website content and organisation permissions are held by no role except Super Admin, in the live and test databases | Pass |
| Feature switches | A switched-off module is refused to a manager (403) while Super Admin keeps access. Switched-off blog, demo form and contact form return 404, their links disappear, and the sitemap drops them. | Pass (previous session; switches covered again by `tests/run.php`) |
| Demo account | Create, rebuild and delete. After deleting, every table's row count matched a backup taken before the demo existed, apart from the activity log. | Pass (previous session) |
| Plan limits | With a farm limit of 3, the third farm was allowed and the fourth refused. The same rule applies to users. | Pass |
| Backups | Backup, then restore into a separate database: table checksums identical | Pass |
| Submissions | Search, date and status filters, internal notes, status updates, CSV export with spreadsheet-formula escaping, pagination, counts; a manager is refused (403) | Pass |
| Import files | `poultrypro_clean.sql` and `poultrypro_full.sql` regenerated from fresh builds. Each imported into an empty database with identical row counts. The clean import's admin password and migration records were checked. | Pass |

## Languages and layout

- Interface catalogues for Arabic, Urdu, Hindi, Spanish and French cover every interface string found in the code: 1,416 entries each. Every `:placeholder` was checked to be present in each translation.
- Admin pages were screenshotted in Arabic, Urdu and Hindi: dashboard, batches, invoice, reports, financial overview, submissions, platform and settings. Arabic and Urdu render right-to-left. No page overflowed, and there were no script errors. The only Latin text left was names, amounts, brand names (PDF, Excel) and sample records.
- Public site: 24 pages (all seven languages, including a guide article) at 320, 375, 768, 1024, 1366 and 1920 px wide. That is 144 page views, all HTTP 200, with no horizontal overflow and no script errors.

Problems found and fixed during these checks:

- Report titles, report columns, the profit and loss lines, dashboard chart titles, the page heading in the top bar and role names were showing in English. They now translate.
- Negative amounts in right-to-left tables showed the minus sign on the wrong side. Numbers are now kept left-to-right.
- "To" in date filters was translated as "in" in Hindi and Urdu. It is now "तक" and "تک".
- Phone numbers on printed invoices were scrambled in right-to-left layouts. Fixed.

## Known limitations

- **PDF downloads in Arabic, Urdu and Hindi are in English.** The PDF library (Dompdf) joins Arabic letters but cannot order right-to-left phrases and has no Devanagari support. A test Arabic invoice came out with words in reverse order. The **Print** view is fully translated in every language, and the browser's "Save as PDF" turns it into a correct PDF.
- **Guides and legal pages are in English only.** Each says so in other languages.
- **Country names** in the forms are in English.
- **Translations were not reviewed by native speakers.** Have each language checked before marketing in it.
- **The product tour video** is silent, has English captions, and was recorded from sample data.

## Security review

Protections checked:

- **Data isolation.** Each organisation sees only its own records (`tests/run.php`). Farm-level limits apply to lists, records, form choices and postings (`tests/http.php`).
- **Live demo cannot change anything.** Only view permissions apply inside the demo organisation, and the router refuses every non-GET request except sign-out and language. Demo users cannot request password resets. 35 checks pass.
- **Server-side permissions.** Every admin route requires a permission. Hidden menu items are also refused on the server.
- **Forms.** A CSRF token and a one-time token on every form; a hidden-field trap and a signed form-age stamp against bots; at most 8 submissions per IP address per hour; validation on the server.
- **Sign-in.** Lockout after repeated failures, counted by email and by IP address. Password hashes are never sent to the browser.
- **Output.** Submitted text is escaped (a script in a message is shown as text). Blog HTML is filtered to a safe list of tags. CSV exports escape values that a spreadsheet would treat as formulas.
- **Files.** `.env`, config, database, storage, vendor and test files are not reachable over the web. Uploads are type-checked and renamed, and PHP never runs in the uploads folder under Apache. Backup downloads accept only backup file names, so other paths cannot be read.
- **Links.** Password-reset links are built from `APP_URL`, never from the request's Host header.
- **Email.** No automatic email except the password-reset link a user asks for. Form submissions are only stored.

Findings that need action before going live:

1. **`.env.example` contains what appears to be a real admin password** in a comment at the end of the file. `.env.example` is normally committed and shared. Remove the line, and change that password if the file has been committed, pushed or shared.
2. **Both import files contain the default Super Admin account** (`admin@poultrypro.test` / `Admin@12345`). Change it straight after installing. The admin panel warns until you do.
3. Run with `APP_ENV=production` and `APP_DEBUG=false`, over HTTPS (see [DEPLOYMENT.md](DEPLOYMENT.md)).

## Not tested

- Lighthouse or other performance and accessibility scoring tools.
- An independent penetration test.
- Browsers other than Chrome, and real phones and tablets (mobile widths were checked in Chrome's mobile emulation).
- Screen readers.
- Sending password-reset email through a real mail server (locally, mail is written to a log file).
- AdSense with a real publisher ID, and Google's consent message (no ID exists yet).
- The public translator with a real Google Cloud Translation key (none is configured).
- A deployment on a production host, cron backups, and HTTPS.
