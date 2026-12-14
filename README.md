# PoultryPro: Poultry Farm Management Software

A multi-organisation poultry farm management system with its own public marketing website, built with PHP 8.2 and MySQL.

- **Farm software:** farms, sheds, batches and flocks, bird stock, feed, eggs, weights, mortality, medicine, treatments and vaccination schedules, purchases, sales, expenses, payments, cash and bank accounts, employees and salaries, and 15 reports with PDF, Excel and print output.
- **SaaS platform:** separate organisations with isolated data, roles and farm-level access, plan limits and subscription fields, platform feature switches, a read-only live demo account, an activity log, and database backups.
- **Public website:** landing page with a product tour video, features, solutions, pricing, about, FAQ, guides (blog), legal pages, a Request a Demo form and a Contact form. Submissions are stored in the admin panel. Nothing is emailed.
- **Languages:** English (UK), English (US), Arabic, Urdu, Hindi, Spanish and French, with right-to-left layouts for Arabic and Urdu. Accounting currencies: GBP, SAR, AED, PKR and USD.

## Requirements

- PHP 8.2 or newer with `pdo_mysql`, `gd`, `mbstring`, `fileinfo`, `dom`
- MySQL 8.0 or MariaDB 10.4 or newer
- Apache with `mod_rewrite` and `AllowOverride All`

`ext-zip` is not needed at runtime. Excel files are written with ZipStream.

## Install on XAMPP

The project folder already includes `vendor/`, so Composer is not required.

1. Copy the folder to `C:\xampp\htdocs\umar\PoultryPro`, or anywhere under `htdocs`. The app works out its own URL.
2. Start Apache and MySQL from the XAMPP control panel.
3. In phpMyAdmin, create a database named `poultrypro` with collation `utf8mb4_unicode_ci`.
4. Import **one** of these from the `database` folder:
   - `poultrypro_full.sql`: schema and five months of sample farm activity, for trying the software
   - `poultrypro_clean.sql`: schema and only what a real installation needs
5. Copy `.env.example` to `.env` if it is not there, and set your database details.
6. Open http://localhost/umar/PoultryPro/ for the website and http://localhost/umar/PoultryPro/admin/login for the admin panel.

## Accounts in the imports

| Role | Email | Password | Included in |
|---|---|---|---|
| Super Admin | admin@poultrypro.test | Admin@12345 | both imports |
| Farm Manager (Riverside only) | manager@poultrypro.test | Demo@12345 | full only |
| Accountant | accountant@poultrypro.test | Demo@12345 | full only |
| Staff (Riverside only) | staff@poultrypro.test | Demo@12345 | full only |
| Viewer | viewer@poultrypro.test | Demo@12345 | full only |

Change the Super Admin password under **My profile** straight after importing. The admin panel shows a warning until you do.

## Deploying and upgrading

See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md). In short:

- New server: import `poultrypro_clean.sql`, set `.env` for production, use HTTPS.
- Existing database: back it up, then run `php database/upgrade.php` after every deployment. It applies new migrations, adds new roles and permissions and is safe to run more than once.
- The live demo account is not in either import. Create it from **Administration > Platform**.

Other guides:

- [docs/QA-REPORT.md](docs/QA-REPORT.md): what was tested, the results, and what was not tested
- [docs/ADSENSE.md](docs/ADSENSE.md): preparing the site for a Google AdSense application

## Super Admin controls

Only the Super Admin role can reach these. Other roles are refused on the server, not just hidden in the menu.

| Page | What it does |
|---|---|
| Administration > Platform > Features | Switch modules (eggs, feed, health, sales, reports and so on) and website features (blog, translator, demo form, contact form, advertising, live demo login) on or off for every organisation. A switched-off feature disappears from menus, its pages and actions are refused, and its public pages return "not found". |
| Administration > Platform > Live demo account | Create, rebuild or delete the read-only demo organisation with sample data. |
| Administration > Platform > Backups | Make, download and delete database backups. |
| Website > Demo Requests, Contact Messages | Read submissions, set status (New, Contacted, In Progress, Completed), add internal notes, filter by date and status, search, export CSV. |
| Administration > Organisations, Users, Roles | Organisations with plan, subscription status and farm and user limits; users; role permissions. |
| Website content | Brand, public contact email, SEO, social links, pricing and advertising settings. |

## Live demo

The website's **Try the live demo** button signs visitors in to a separate demo organisation filled with sample data. Real customer data can never appear there:

- The demo organisation can only see its own records, like every organisation.
- Every permission except viewing is refused inside it, and the router refuses any change (any non-GET request) apart from signing out and changing language.
- It has no access to users, roles, settings, form submissions or platform pages.
- Its sign-in user cannot request a password reset.

## Multilingual

Interface text is translated through `__('English text')`. Catalogues are in `resources/lang/{code}.php` (`en-US.php` only holds US spellings). Each user picks a language, and organisations have a default.

Not translated: the guides (blog articles) and the legal pages are published in English, and say so. Records you type in, such as farm names or expense categories, stay as entered.

PDF downloads in Arabic, Urdu and Hindi are produced in English, because the PDF library cannot lay out right-to-left text or Devanagari correctly. The **Print** view of every document and report is fully translated, and the browser's "Save as PDF" makes a correct PDF from it.

## How the numbers work

Nothing on the dashboard or in the reports is typed in. Everything is summed from these ledgers:

| Ledger | Holds |
|---|---|
| `bird_transactions` | every bird added or removed, per batch and shed |
| `feed_transactions` | every kg of feed in or out, per farm |
| `egg_transactions` | every good egg in or out, per farm |
| `medicine_transactions` | every dose in or out, per lot |
| `product_transactions` | catalogue products with stock tracking on |
| `financial_transactions` | every money effect, typed by `entry_type` |

**Exactly once.** Each ledger row has a unique `source_key`, such as `sale_item:42`. A second attempt to post the same line is rejected by the database itself. Documents are also locked and status-checked when confirmed, and forms carry a one-time token.

**Cancelling.** Nothing is deleted. A cancel writes opposite rows that point back to the originals with `reversal_of`, voids any payments, and is refused if the stock has already been used elsewhere.

**Entries are not edited.** Daily entries and confirmed documents are cancelled and re-entered, so the history stays complete. Drafts can be edited freely and affect nothing.

**Avoiding double counting.**

| Money event | Recorded as | In profit? |
|---|---|---|
| Buying feed, medicine, birds or stock products | `inventory_purchase` | No, not until used |
| Feed or medicine used, birds or products sold or lost | `cogs` at average cost | Yes |
| Electricity, wages, repairs and other running costs | `opex` | Yes |
| Equipment, or a category marked capital | `capex` | No |
| Sales | `revenue`, excluding tax | Yes |
| Sales tax | `tax_collected` | No |
| Payments | `receipt` or `disbursement` | No, they only move cash |

Do not enter stocked feed or medicine in **Expenses**. Use **Purchases**. The Feed and Medicine expense categories are for costs that never go into stock, such as delivery.

**Batch profit** is revenue less what was paid for the birds, feed and medicine used, and expenses charged to the batch. Birds still in stock are not valued in that figure, so it is low until they are sold. The company P&L works differently: it charges a bird's cost when the bird is sold or dies.

**Eggs carry no cost.** Feed for layers is charged as it is eaten, so eggs have no separate production cost in stock.

Known simplifications: there is no double-entry general ledger or balance sheet, customers and suppliers have no opening balance field (enter old balances as a document), and payments must be recorded against a specific document.

## Roles

| Role | Farms | Can do |
|---|---|---|
| Super Admin | all, in every organisation | everything, including the platform pages |
| Organisation Owner | all in their organisation | everything inside one organisation: farms, users, money and settings |
| Farm Manager | assigned | sheds, batches, stock, production, health and mortality |
| Supervisor | assigned | daily feed, eggs, weights and mortality |
| Veterinarian | assigned | treatments, vaccinations, mortality and weights |
| Accountant | all in their organisation | purchases, sales, expenses, payments and financial reports |
| Staff | assigned | daily entries: feed, eggs, weights and mortality |
| Viewer | all in their organisation | read only |

Permissions are checked on the server for every route, and routes in the admin group cannot be registered without one. Farm limits apply to lists, single records, form choices and postings. Role permissions can be changed under **Administration > Roles**.

## Project layout

```
app/Core          router, database, auth, tenant scoping, i18n, CSRF, validation, uploads, data tables
app/Controllers   Admin/CrudController runs most modules from config/resources.php
app/Services      stock and money logic, plus Features, DemoAccount, BackupService, Ads, Seo
config/           app, database, resources (modules), navigation, features, locales, countries
public/           web root: index.php, assets, uploads
resources/lang    translation catalogues
resources/views   layouts, components, website, admin
routes/           web.php, admin.php
storage/          logs, backups, private receipts, cache (not web accessible)
database/         schema.sql, migrations, seeders, imports, upgrade, backup and restore scripts
tests/            run.php, http.php, password_reset.php
```

To add a simple module, add an entry to `config/resources.php` and a line to `config/navigation.php`. It gets search, filters, pagination, forms, validation, permissions and activity logging automatically.

## Command line

On XAMPP, use `C:\xampp\php\php.exe` in place of `php`.

```
php database/upgrade.php                       # bring an existing database up to date (back it up first)
php database/backup.php                        # gzipped SQL backup to storage/backups
php database/restore.php <file.sql.gz> --yes   # REPLACES every table; takes a safety backup first
php database/seed.php --demo                   # rebuild the database with sample data (ERASES it; refused in production)
php database/seed.php                          # rebuild with base data only (ERASES it)
```

All of them accept `--database=name` to work on a database other than the one in `.env`.

## Tests

```
php tests/run.php                              # business rules, on a throwaway poultrypro_test database
php tests/http.php [base-url]                  # end to end over HTTP: needs the sample data, and writes test records
php tests/password_reset.php [base-url]        # forgotten passwords over HTTP, using a temporary user
```

`http.php` and `password_reset.php` write to the database the site under test uses. Run them against a copy, never against real data: serve the copy, set `PP_TEST_DB` to its name and pass its address, for example `PP_TEST_DB=pp_copy php tests/http.php http://localhost:8099`.

## Updating dependencies

`composer.json` declares `ext-zip` as a platform package because PhpSpreadsheet asks for it but the Excel writer used here does not need it. If `ext-zip` is off, run Composer with `php -d extension=zip composer.phar install`.

## Logo

The logo files are in `public/assets/images/brand`. The mark is a yolk sun rising over farm fields, inside an egg.

| File | Use |
|---|---|
| `logo.svg`, `logo.png` | Full logo on white or light backgrounds |
| `logo-reverse.svg`, `logo-reverse.png` | Full logo on dark green or dark photos |
| `mark.svg`, `mark.png` | The symbol alone, for small spaces and documents |
| `mark-reverse.svg` | The symbol on dark backgrounds |
| `favicon-32.png`, `apple-touch-icon.png`, `icon-192.png`, `icon-512.png` | Browser tab and phone home-screen icons |

The SVG files are best for print and signs because they scale to any size. The lettering is drawn as shapes, so no font needs to be installed.

Uploading a logo or browser icon under **Website content > Brand** replaces these on the website, admin panel and printed documents.

## Media credits

The product tour video and the software screenshots on the website were recorded from the sample data, not from a real farm.

Photos in `public/assets/images/site` come from [Pexels](https://www.pexels.com) and are used under the [Pexels License](https://www.pexels.com/license/). Pexels photo numbers:

| File | Pexels ID | File | Pexels ID |
|---|---|---|---|
| hero-shed | 27083552 | chicks-brooder | 4530413 |
| broiler-flock | 2253583 | chicks-box | 30327614 |
| layer-house | 29863325 | chick-grass | 7440694 |
| hens-field | 2255459 | chick-field | 8136326 |
| hen-closeup | 2446695 | eggs-mixed | 30805250 |
| hens-fence | 4270954 | eggs-tray | 8556246 |
| hen-white | 58902 | eggs-nest | 20779606 |
| hen-yard | 2104056 | eggs-white | 7034135 |
| hen-cage | 6472465 | eggs-carton | 6287569 |
