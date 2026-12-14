<?php
namespace App\Controllers\Site;

use App\Core\BusinessRuleException;
use App\Core\Database as DB;
use App\Core\I18n;
use App\Core\NotFoundException;
use App\Core\Request;
use App\Core\Validator;
use App\Core\View;
use App\Services\Ads;
use App\Services\Features;
use App\Services\Seo;
use App\Services\TranslationService;

class SiteController
{
    /** Pages translated into every language, by URL path. */
    public const TRANSLATED = ['', 'features', 'solutions', 'pricing', 'about', 'faq', 'contact', 'demo', 'tools/translator'];

    private function page(string $view, string $path, string $title, string $description, array $data = []): void
    {
        $seo = [
            'title' => $title, 'description' => $description, 'path' => $path, 'translated' => in_array($path, self::TRANSLATED, true),
            'schema' => $data['schema'] ?? [], 'noindex' => $data['noindex'] ?? false, 'ads' => $data['ads'] ?? false, 'type' => $data['type'] ?? 'website',
            'image' => $data['image'] ?? null,
        ];
        if ($path !== '') {
            $seo['schema'][] = Seo::breadcrumbs(array_merge([[__('Home'), Seo::url('')]], $data['crumbs'] ?? [[$title, Seo::url($path)]]));
        }
        echo View::render("website/$view", [...$data, 'seo' => $seo, 'navPath' => $path], 'layouts/site');
    }

    private function latestPosts(int $n): array
    {
        return DB::all("SELECT p.title, p.slug, p.excerpt, p.image, p.published_at, c.name category_name, c.slug category_slug FROM blog_posts p LEFT JOIN blog_categories c ON c.id=p.category_id WHERE p.status='published' AND p.deleted_at IS NULL ORDER BY p.published_at DESC LIMIT $n");
    }

    private function testimonials(): array
    {
        return setting('show_testimonials', '1') === '1'
            ? DB::all('SELECT * FROM testimonials WHERE is_published=1 AND deleted_at IS NULL ORDER BY sort_order, id DESC LIMIT 3')
            : [];
    }

    public function home(): void
    {
        $this->page('home', '', __('Poultry farm management software'), __('Monitor flock performance, manage feed consumption, track production, control expenses, and make smarter farm management decisions with one powerful platform.'), [
            'posts' => $this->latestPosts(3), 'testimonials' => $this->testimonials(), 'faqs' => self::faqs(6),
            'schema' => [self::tourVideoSchema()],
        ]);
    }

    /** Structured data for the product tour video on the homepage (only real file facts: no invented views or ratings). */
    private static function tourVideoSchema(): array
    {
        $file = BASE_PATH . '/public/assets/video/poultrypro-tour.webm';
        $origin = rtrim(site_origin(), '/');
        return [
            '@type' => 'VideoObject', 'name' => __('PoultryPro product tour'),
            'description' => __('A short walkthrough of real screens with sample farm data: the website, the dashboard in six languages, and the main parts of the software.'),
            'thumbnailUrl' => $origin . url('assets/video/poultrypro-tour.jpg'), 'contentUrl' => $origin . url('assets/video/poultrypro-tour.webm'),
            'uploadDate' => date('c', is_file($file) ? filemtime($file) : time()), 'duration' => 'PT58S', 'inLanguage' => 'en',
        ];
    }

    public function features(): void
    {
        $this->page('features', 'features', __('Features'), __('Flocks, feed, eggs, weights, mortality, health, sales, expenses and reports: every part of PoultryPro explained.'));
    }

    public function solutions(): void
    {
        $this->page('solutions', 'solutions', __('Poultry farming solutions'), __('How broiler farms, egg producers and multi-farm businesses use PoultryPro to run their operations.'));
    }

    public function pricing(): void
    {
        $this->page('pricing', 'pricing', __('Pricing'), __('PoultryPro plans for single farms, growing businesses and larger groups. Request a quote for your farm.'));
    }

    public function about(): void
    {
        $this->page('about', 'about', __('About us'), __('What PoultryPro is, who it is for, and the free poultry farming guides we publish.'));
    }

    public function faq(): void
    {
        $this->page('faq', 'faq', __('Frequently asked questions'), __('Answers about PoultryPro: farms it suits, languages, currencies, data separation, exports and getting started.'), ['faqs' => self::faqs()]);
    }

    public function contact(): void
    {
        $this->page('contact', 'contact', __('Contact us'), __('Send the PoultryPro team a message about the software, your account or our poultry farming guides.'));
    }

    public function demo(): void
    {
        Features::require('demo_form');
        $intent = Request::query('intent') === 'start' ? 'start' : 'demo';
        $this->page('demo', 'demo', $intent === 'start' ? __('Get started with PoultryPro') : __('Request a demo'), __('Tell us about your poultry farm and we will arrange a demonstration of PoultryPro or set up your account.'), ['intent' => $intent]);
    }

    public function legal(string $which): void
    {
        // Legal documents are published in English only, so there is one binding version.
        $this->englishOnly();
        $pages = [
            'privacy-policy' => [__('Privacy Policy'), __('How PoultryPro collects, uses and protects personal information, including cookies, advertising and your rights.')],
            'terms' => [__('Terms and Conditions'), __('The terms for using the PoultryPro website and software.')],
            'disclaimer' => [__('Disclaimer'), __('The limits of the farming, animal health and financial information on this website.')],
            'cookie-policy' => [__('Cookie Policy'), __('The cookies this website uses, why, and how to manage them.')],
            'editorial-policy' => [__('Editorial policy'), __('How the PoultryPro poultry farming guides are researched, written, sourced and corrected.')],
        ];
        [$title, $desc] = $pages[$which];
        $this->page("legal/$which", $which, $title, $desc, ['updated' => '2026-12-13']);
    }

    public function translator(): void
    {
        Features::require('translator');
        $this->page('translator', 'tools/translator', __('Language translator'), __('Translate text between English, Arabic, Urdu, Hindi, Spanish and French.'), [
            'configured' => TranslationService::configured(), 'noindex' => !TranslationService::configured(),
        ]);
    }

    public function translate(): void
    {
        Features::require('translator');
        try {
            $data = json_decode((string) file_get_contents('php://input'), true) ?: $_POST;
            $out = TranslationService::translate((string) ($data['text'] ?? ''), (string) ($data['source'] ?? 'auto'), (string) ($data['target'] ?? ''), Request::ip());
            json_out(['ok' => true, 'text' => $out['text'], 'detected' => $out['detected']]);
        } catch (BusinessRuleException $e) {
            http_response_code(422);
            json_out(['ok' => false, 'message' => $e->getMessage()]);
        }
    }

    // ------------------------------------------------------------------ Blog (published in English)
    /** Guides are written in English only, so a language-prefixed blog address points to the English page. */
    private function englishOnly(): void
    {
        if (locale() !== I18n::default()) {
            header('Location: ' . url(ltrim(I18n::routePath(), '/')) . ($_SERVER['QUERY_STRING'] ?? '' ? '?' . $_SERVER['QUERY_STRING'] : ''), true, 301);
            exit;
        }
    }

    public function blog(): void
    {
        Features::require('blog');
        $this->englishOnly();
        $page = max(1, Request::int('page', 1));
        $per = 12;
        $total = (int) DB::value("SELECT COUNT(*) FROM blog_posts WHERE status='published' AND deleted_at IS NULL");
        $posts = DB::all("SELECT p.title, p.slug, p.excerpt, p.image, p.published_at, c.name category_name, c.slug category_slug FROM blog_posts p LEFT JOIN blog_categories c ON c.id=p.category_id WHERE p.status='published' AND p.deleted_at IS NULL ORDER BY p.published_at DESC LIMIT $per OFFSET " . (($page - 1) * $per));
        $this->page('blog', 'blog', __('Poultry farming guides'), __('Practical, sourced guides on broiler and layer farming, feed, disease, vaccination, biosecurity, eggs and running a profitable poultry business.'), [
            'posts' => $posts, 'page' => $page, 'pages' => (int) max(1, ceil($total / $per)), 'categories' => $this->categories(), 'ads' => true,
        ]);
    }

    private function categories(): array
    {
        return DB::all("SELECT c.*, (SELECT COUNT(*) FROM blog_posts p WHERE p.category_id=c.id AND p.status='published' AND p.deleted_at IS NULL) post_count FROM blog_categories c WHERE c.deleted_at IS NULL ORDER BY c.sort_order");
    }

    public function category(string $slug): void
    {
        Features::require('blog');
        $this->englishOnly();
        $cat = DB::one('SELECT * FROM blog_categories WHERE slug=? AND deleted_at IS NULL', [$slug]) ?? throw new NotFoundException();
        $posts = DB::all("SELECT p.title, p.slug, p.excerpt, p.image, p.published_at, ? category_name, ? category_slug FROM blog_posts p WHERE p.category_id=? AND p.status='published' AND p.deleted_at IS NULL ORDER BY p.published_at DESC", [$cat['name'], $cat['slug'], $cat['id']]);
        // An empty category would be a thin page, so it is not offered until it has articles.
        if (!$posts) {
            throw new NotFoundException();
        }
        $this->page('category', 'blog/category/' . $slug, __($cat['name']), __($cat['description'] ?? ''), [
            'cat' => $cat, 'posts' => $posts, 'categories' => $this->categories(), 'ads' => true,
            'crumbs' => [[__('Blog'), Seo::url('blog')], [__($cat['name']), Seo::url('blog/category/' . $slug)]],
        ]);
    }

    public function post(string $slug): void
    {
        Features::require('blog');
        $this->englishOnly();
        $post = DB::one("SELECT p.*, c.name category_name, c.slug category_slug FROM blog_posts p LEFT JOIN blog_categories c ON c.id=p.category_id WHERE p.slug=? AND p.status='published' AND p.deleted_at IS NULL", [$slug]) ?? throw new NotFoundException();
        $related = DB::all("SELECT title, slug, image, published_at FROM blog_posts WHERE status='published' AND deleted_at IS NULL AND id<>? ORDER BY category_id=? DESC, published_at DESC LIMIT 3", [$post['id'], $post['category_id']]);
        $editor = setting('editorial_name', 'PoultryPro Editorial Team');
        $image = $post['image'] ? rtrim(site_origin(), '/') . url('assets/' . $post['image']) : null;
        $article = [
            '@type' => 'Article', 'headline' => mb_substr($post['title'], 0, 110), 'description' => $post['meta_description'] ?: $post['excerpt'],
            'datePublished' => date('c', strtotime($post['published_at'])), 'dateModified' => date('c', strtotime($post['content_updated_at'] ?: $post['published_at'])),
            'author' => ['@type' => 'Organization', 'name' => $editor, 'url' => Seo::url('editorial-policy')], 'publisher' => ['@id' => Seo::url('') . '#organization'],
            'mainEntityOfPage' => Seo::url('blog/' . $post['slug']), 'inLanguage' => 'en',
        ];
        if ($image) {
            $article['image'] = [$image];
        }
        $this->page('post', 'blog/' . $post['slug'], $post['meta_title'] ?: $post['title'], $post['meta_description'] ?: (string) $post['excerpt'], [
            'post' => $post, 'related' => $related, 'editor' => $editor, 'faqs' => self::parseFaqs($post['faqs']), 'sources' => self::parseSources($post['sources']),
            'ads' => true, 'type' => 'article', 'image' => $post['image'], 'schema' => [$article],
            'crumbs' => array_values(array_filter([[__('Blog'), Seo::url('blog')], $post['category_slug'] ? [__($post['category_name']), Seo::url('blog/category/' . $post['category_slug'])] : null, [$post['title'], Seo::url('blog/' . $post['slug'])]])),
        ]);
    }

    public static function parseFaqs(?string $raw): array
    {
        $out = [];
        $q = null;
        foreach (preg_split('/\R/u', (string) $raw) as $line) {
            $line = trim($line);
            if (stripos($line, 'Q:') === 0) {
                $q = trim(substr($line, 2));
            } elseif (stripos($line, 'A:') === 0 && $q !== null) {
                $out[] = [$q, trim(substr($line, 2))];
                $q = null;
            }
        }
        return $out;
    }

    public static function parseSources(?string $raw): array
    {
        $out = [];
        foreach (preg_split('/\R/u', (string) $raw) as $line) {
            $parts = array_map('trim', explode('|', $line, 2));
            if (count($parts) === 2 && preg_match('#^https://#i', $parts[1])) {
                $out[] = $parts;
            }
        }
        return $out;
    }

    /** Questions shown on the home and FAQ pages. Each answer describes what the software actually does. */
    public static function faqs(?int $limit = null): array
    {
        $all = [
            [__('What is PoultryPro?'), __('PoultryPro is web-based software for running poultry farms. It records flocks, feed, eggs, weights, mortality, vaccinations, purchases, sales and expenses, and works out stock levels and profit from those records.')],
            [__('Which kinds of farm is it for?'), __('Broiler farms, layer and egg farms, and businesses that run several farms. Each farm can have many sheds, and each shed can hold several batches.')],
            [__('Can my team use it in their own language?'), __('Yes. Each person can choose English (UK or US), Arabic, Urdu, Hindi, Spanish or French. Arabic and Urdu display right to left.')],
            [__('Which currencies does it support?'), __('Each organisation keeps its accounts in one currency: GBP, SAR, AED, PKR or USD. Amounts are not converted between currencies.')],
            [__('Is our farm data kept separate from other customers?'), __('Yes. Every organisation only sees its own farms, records and users. Within an organisation, roles such as Farm Manager, Veterinarian or Accountant limit what each person can see and change.')],
            [__('Does it work on a phone?'), __('Yes. PoultryPro runs in a web browser and adapts to phones, tablets and computers, so staff can enter daily records from the shed. There is no separate app to install.')],
            [__('Can I export reports?'), __('Yes. The 15 built-in reports, covering production, mortality, feed, sales, expenses and profit and loss, can be downloaded as PDF or Excel files or printed.')],
            [__('How much does it cost?'), __('Pricing depends on the number of farms and users you need. Request a quote and we will reply with a price for your business.')],
            [__('How do I get started?'), __('Request a demo or tell us about your farm on the Get started page. We will arrange a walkthrough and help set up your organisation, farms and users.')],
            [__('Is the advice on your blog a substitute for a veterinarian?'), __('No. Our guides are general information. Always ask a qualified veterinarian about the health, vaccination or treatment of your birds.')],
        ];
        return $limit ? array_slice($all, 0, $limit) : $all;
    }

    // ------------------------------------------------------------------ Forms
    public const FARM_TYPES = ['broiler' => 'Broiler', 'layer' => 'Layer / eggs', 'mixed' => 'Broiler and layer', 'breeder' => 'Breeder / hatchery', 'other' => 'Other'];

    /**
     * Saves a Request a Demo or Contact Us submission. Nothing is emailed: the team reads submissions
     * in Admin > Website forms. Replies with JSON to the website's script, or redirects without it.
     */
    public function sendMessage(): void
    {
        $type = ($_POST['message_type'] ?? '') === 'demo' ? 'demo' : 'contact';
        Features::require($type === 'demo' ? 'demo_form' : 'contact_form');
        $back = $type === 'demo' ? 'demo' : 'contact';
        $thanks = $type === 'demo'
            ? __('Thank you. We have your request and will contact you to arrange the next step.')
            : __('Thank you. Your message has reached our team and we will reply soon.');
        // Two traps for bots: a hidden field people never see, and a form sent faster than a person can type.
        // Bots get the normal reply so they learn nothing, but nothing is stored.
        if (!empty($_POST['website']) || !self::formAgeOk((string) ($_POST['_t'] ?? ''))) {
            $this->formDone($back, $thanks, null);
        }
        $ip = Request::ip();
        if ((int) DB::value('SELECT COUNT(*) FROM contact_messages WHERE ip_address=? AND created_at>DATE_SUB(NOW(), INTERVAL 1 HOUR)', [$ip]) >= 8) {
            throw new BusinessRuleException(__('You have sent several messages recently. Please wait a while before sending another.'));
        }
        $countries = config('countries');
        if ($type === 'demo') {
            $d = Validator::check($_POST, [
                'name' => 'required|max:120', 'company' => 'required|max:160', 'email' => 'required|email|max:160',
                'dial' => 'required|in:' . implode(',', array_keys($countries)), 'phone' => 'required|phone|max:30',
                'country' => 'required|in:' . implode(',', array_keys($countries)), 'farm_type' => 'required|in:' . implode(',', array_keys(self::FARM_TYPES)),
                'bird_count' => 'required|int|min:1', 'message' => 'max:5000',
            ], ['name' => __('Full name'), 'company' => __('Business or farm name'), 'email' => __('Email address'), 'dial' => __('Country code'), 'phone' => __('Phone number'),
                'country' => __('Country'), 'farm_type' => __('Farm type'), 'bird_count' => __('Number of birds'), 'message' => __('Message')]);
            if ((int) $d['bird_count'] > 100000000) {
                throw new \App\Core\ValidationException(['bird_count' => __('Enter a realistic number of birds.')]);
            }
            $row = [
                'name' => $d['name'], 'company' => $d['company'], 'email' => $d['email'],
                'phone' => '+' . $countries[$d['dial']][1] . ' ' . ltrim(preg_replace('/[^\d ]/', '', $d['phone']), '0 '),
                'country' => $countries[$d['country']][0], 'farm_type' => $d['farm_type'], 'bird_count' => (string) (int) $d['bird_count'],
                'subject' => (($_POST['intent'] ?? '') === 'start' ? 'Get started' : 'Demo request') . ': ' . $d['company'],
                'message' => (string) $d['message'],
            ];
        } else {
            $d = Validator::check($_POST, ['name' => 'required|max:120', 'email' => 'required|email|max:160', 'subject' => 'required|max:200', 'message' => 'required|max:5000'],
                ['name' => __('Full name'), 'email' => __('Email address'), 'subject' => __('Subject'), 'message' => __('Message')]);
            $row = ['name' => $d['name'], 'email' => $d['email'], 'subject' => $d['subject'], 'message' => $d['message']];
        }
        $ref = DB::transaction(function () use ($type, $row, $ip) {
            $id = DB::insert('contact_messages', $row + ['message_type' => $type, 'locale' => I18n::locale(), 'ip_address' => $ip, 'reference' => 'tmp-' . bin2hex(random_bytes(6))]);
            $ref = ($type === 'demo' ? 'DR' : 'CM') . '-' . date('Y') . '-' . str_pad((string) $id, 5, '0', STR_PAD_LEFT);
            DB::update('contact_messages', ['reference' => $ref], $id);
            return $ref;
        });
        $this->formDone($back, $thanks, $ref);
    }

    /** "Try the live demo": signs the visitor in to the read-only demo organisation. */
    public function demoLogin(): void
    {
        Features::require('demo_login');
        $user = \App\Services\DemoAccount::user() ?? throw new \App\Core\NotFoundException();
        if (\App\Core\Auth::check()) {
            \App\Core\Auth::logout();
            \App\Core\Session::start();
        }
        \App\Core\Auth::login((int) $user['id']);
        $_SESSION['active_org'] = (int) $user['organisation_id'];
        $_SESSION['locale'] = I18n::locale();
        \App\Core\Activity::log('demo_login', 'user', (int) $user['id']);
        redirect('admin/dashboard');
    }

    /** True when the website should offer the live demo button. */
    public static function demoAvailable(): bool
    {
        try {
            return Features::enabled('demo_login') && \App\Services\DemoAccount::user() !== null;
        } catch (\Throwable) {
            return false;
        }
    }

    private function formDone(string $back, string $thanks, ?string $ref): never
    {
        // Bots that tripped a trap get a plausible reference-free reply.
        $msg = $ref ? $thanks . ' ' . __('Your reference is :ref.', ['ref' => $ref]) : $thanks;
        if (Request::wantsJson()) {
            json_out(['ok' => true, 'message' => $thanks, 'reference' => $ref]);
        }
        flash('success', $msg);
        $this->backTo($back);
    }

    /** A signed timestamp added to forms when they are shown. */
    public static function formStamp(): string
    {
        $t = (string) time();
        return $t . '.' . hash_hmac('sha256', $t, \App\Core\Csrf::token());
    }

    private static function formAgeOk(string $stamp): bool
    {
        [$t, $sig] = array_pad(explode('.', $stamp, 2), 2, '');
        if (!ctype_digit($t) || !hash_equals(hash_hmac('sha256', $t, \App\Core\Csrf::token()), $sig)) {
            return false;
        }
        $age = time() - (int) $t;
        return $age >= 3 && $age < 86400;
    }

    private function backTo(string $path): never
    {
        header('Location: ' . lurl($path) . '#form');
        exit;
    }

    public function subscribe(): void
    {
        $d = Validator::check($_POST, ['email' => 'required|email|max:160'], ['email' => __('Email')]);
        DB::query('INSERT INTO newsletter_subscribers (email) VALUES (?) ON DUPLICATE KEY UPDATE deleted_at=NULL', [strtolower($d['email'])]);
        flash('success', __('Thank you for subscribing.'));
        $back = $_SERVER['HTTP_REFERER'] ?? '';
        $same = $back && parse_url($back, PHP_URL_HOST) === parse_url('//' . ($_SERVER['HTTP_HOST'] ?? ''), PHP_URL_HOST);
        header('Location: ' . ($same ? $back : lurl('')));
        exit;
    }

    // ------------------------------------------------------------------ Machine-readable files
    public function sitemap(): void
    {
        header('Content-Type: application/xml; charset=utf-8');
        $out = '<?xml version="1.0" encoding="UTF-8"?>' . "\n" . '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">';
        foreach (self::TRANSLATED as $path) {
            if (($path === 'tools/translator' && (!TranslationService::configured() || !Features::enabled('translator'))) || ($path === 'demo' && !Features::enabled('demo_form'))) {
                continue;
            }
            foreach (I18n::locales() as $code => $l) {
                $out .= '<url><loc>' . e(Seo::url($path, $code)) . '</loc>';
                foreach (Seo::alternates($path) as $lang => $href) {
                    $out .= '<xhtml:link rel="alternate" hreflang="' . e($lang) . '" href="' . e($href) . '"/>';
                }
                $out .= '</url>';
            }
        }
        foreach (['privacy-policy', 'terms', 'disclaimer', 'cookie-policy', 'editorial-policy'] as $path) {
            $out .= '<url><loc>' . e(Seo::url($path)) . '</loc></url>';
        }
        if (!Features::enabled('blog')) {
            echo $out . '</urlset>';
            return;
        }
        $out .= '<url><loc>' . e(Seo::url('blog')) . '</loc></url>';
        foreach ($this->categories() as $c) {
            if ($c['post_count'] > 0) {
                $out .= '<url><loc>' . e(Seo::url('blog/category/' . $c['slug'])) . '</loc></url>';
            }
        }
        foreach (DB::all("SELECT slug, COALESCE(content_updated_at, published_at) m FROM blog_posts WHERE status='published' AND deleted_at IS NULL") as $p) {
            $out .= '<url><loc>' . e(Seo::url('blog/' . $p['slug'])) . '</loc><lastmod>' . date('Y-m-d', strtotime($p['m'])) . '</lastmod></url>';
        }
        echo $out . '</urlset>';
    }

    public function robots(): void
    {
        header('Content-Type: text/plain; charset=utf-8');
        echo "User-agent: *\nDisallow: " . url('admin') . "\nDisallow: " . url('tools/translate') . "\n\nSitemap: " . rtrim(site_origin(), '/') . url('sitemap.xml') . "\n";
    }

    /** Declares the authorised ad sellers. Stays empty (404) until a real AdSense publisher ID is configured. */
    public function adsTxt(): void
    {
        $line = Ads::adsTxtLine();
        $extra = trim(setting('ads_txt_extra'));
        if (!$line && $extra === '') {
            throw new NotFoundException();
        }
        header('Content-Type: text/plain; charset=utf-8');
        echo trim(($line ?? '') . "\n" . $extra) . "\n";
    }

    /** Old addresses from the farm-shop website, sent to their nearest page. */
    public function legacy(string $to): never
    {
        header('Location: ' . lurl($to), true, 301);
        exit;
    }
}
