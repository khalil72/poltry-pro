<?php
use App\Core\Auth;
use App\Core\Csrf;
use App\Core\Database;
use App\Core\Session;

function env(string $key, mixed $default = null): mixed
{
    return $_ENV[$key] ?? $default;
}

function config(string $key, mixed $default = null): mixed
{
    static $cache = [];
    [$file, $item] = array_pad(explode('.', $key, 2), 2, null);
    $cache[$file] ??= require BASE_PATH . "/config/$file.php";
    return $item === null ? $cache[$file] : ($cache[$file][$item] ?? $default);
}

function e(mixed $v): string
{
    return htmlspecialchars((string) $v, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

/** URL path of the app root: '' on a dedicated host, '/umar/PoultryPro' in a sub-folder. */
function base_path_url(): string
{
    static $base = null;
    if ($base === null) {
        $script = str_replace('\\', '/', $_SERVER['SCRIPT_NAME'] ?? '');
        $base = rtrim(preg_replace('#(/public)?/index\.php$#', '', $script), '/');
    }
    return $base;
}

function url(string $path = ''): string
{
    return base_path_url() . '/' . ltrim($path, '/');
}

/** scheme://host[:port] of the site. APP_URL wins over the request, whose Host header can be forged. */
function site_origin(): string
{
    $configured = (string) config('app.url');
    if ($configured !== '' && ($p = parse_url($configured)) && !empty($p['host'])) {
        return ($p['scheme'] ?? 'https') . '://' . $p['host'] . (isset($p['port']) ? ':' . $p['port'] : '');
    }
    return (App\Core\Request::isHttps() ? 'https' : 'http') . '://' . ($_SERVER['HTTP_HOST'] ?? 'localhost');
}

function absolute_url(string $path = ''): string
{
    return site_origin() . url($path);
}

/**
 * Public file URL. A version taken from the file's change time is added, so browsers that cached
 * an older copy fetch the new one as soon as it changes.
 */
function asset(string $path): string
{
    $path = ltrim($path, '/');
    $file = BASE_PATH . '/public/assets/' . $path;
    $version = !str_contains($path, '?') && is_file($file) ? '?v=' . filemtime($file) : '';
    return url('assets/' . $path) . $version;
}

/** A stored image path, or a placeholder when none is set. */
function media(?string $path, string $fallback = 'images/site/hen-closeup.jpg'): string
{
    return asset($path ?: $fallback);
}

function redirect(string $path): never
{
    header('Location: ' . url($path));
    exit;
}

function json_out(array $data): never
{
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG);
    exit;
}

function csrf_field(): string
{
    return Csrf::field();
}

function flash(string $type, string $message): void
{
    Session::flash($type, $message);
}

function old(string $key, mixed $default = ''): mixed
{
    return $GLOBALS['_old_input'][$key] ?? $default;
}

function field_error(string $key): ?string
{
    return $GLOBALS['_form_errors'][$key] ?? null;
}

function can(string $perm): bool
{
    return Auth::can($perm);
}

function settings_all(bool $refresh = false): array
{
    static $all = null;
    if ($all === null || $refresh) {
        $all = array_column(Database::all('SELECT setting_key, setting_value FROM website_settings'), 'setting_value', 'setting_key');
    }
    return $all;
}

function setting(string $key, string $default = ''): string
{
    return (string) (settings_all()[$key] ?? $default);
}

/** The accounting currency of the organisation being worked on, or the website's display currency. */
function currency(): string
{
    $org = App\Core\Tenant::org();
    return $org['currency'] ?? setting('price_currency', config('app.currency'));
}

function money(mixed $n, bool $symbol = true): string
{
    return ($symbol ? currency() . ' ' : '') . App\Core\I18n::formatNumber((float) $n, 2);
}

function num(mixed $n, int $decimals = 0): string
{
    return App\Core\I18n::formatNumber((float) $n, $decimals);
}

/** A quantity with up to three decimals, without trailing zeros. */
function qty(mixed $n): string
{
    $f = (float) $n;
    $decimals = $f == (int) $f ? 0 : strlen(rtrim(substr(number_format($f - (int) $f, 3, '.', ''), 2), '0'));
    return App\Core\I18n::formatNumber($f, $decimals);
}

function fdate(?string $d): string
{
    return App\Core\I18n::formatDate($d);
}

/** Translates English text into the current language. Missing translations show the English. */
function __(string $text, array $params = []): string
{
    return App\Core\I18n::translate($text, $params);
}

/** Like __(), but escapes the translation and then inserts the given HTML (already escaped by the caller), such as links. */
function __h(string $text, array $html = []): string
{
    $out = e(App\Core\I18n::translate($text));
    foreach ($html as $k => $v) {
        $out = str_replace(':' . $k, $v, $out);
    }
    return $out;
}

/** A public page URL in the current language. */
/** Lower-cases a word for use inside a sentence; scripts without case are returned unchanged. */
/** The business email shown on the public website (display only; nothing is sent from it). */
function public_email(): string
{
    $e = trim((string) setting('public_email', ''));
    return $e !== '' ? $e : (string) (config('app.contact_email') ?: 'contact@webixcore.com');
}

/** Where "Request a Demo" buttons point: the demo form, or Contact when the Super Admin has switched the form off. */
function demo_url(string $query = ''): string
{
    return App\Services\Features::enabled('demo_form') ? lurl('demo') . $query : lurl('contact');
}

function lc(string $s): string
{
    return mb_strtolower($s, 'UTF-8');
}

function lurl(string $path = '', ?string $locale = null): string
{
    return App\Core\I18n::url($path, $locale);
}

function locale(): string
{
    return App\Core\I18n::locale();
}

function is_rtl(): bool
{
    return App\Core\I18n::isRtl();
}

function slugify(string $text): string
{
    $s = strtolower(trim(preg_replace('/[^A-Za-z0-9]+/', '-', $text), '-'));
    return $s ?: 'item';
}

function label_of(?string $value): string
{
    return __(ucfirst(str_replace('_', ' ', (string) $value)));
}

function status_badge(?string $status): string
{
    $map = [
        'active' => 'success', 'posted' => 'success', 'confirmed' => 'success', 'paid' => 'success', 'published' => 'success',
        'given' => 'success', 'in_stock' => 'success', 'present' => 'success', 'closed' => 'secondary', 'inactive' => 'secondary',
        'voided' => 'secondary', 'resigned' => 'secondary', 'draft' => 'warning', 'partial' => 'warning', 'maintenance' => 'warning',
        'scheduled' => 'info', 'limited' => 'warning', 'on_order' => 'info', 'on_leave' => 'info', 'leave' => 'info', 'half_day' => 'warning',
        'cancelled' => 'danger', 'unpaid' => 'danger', 'missed' => 'danger', 'out_of_stock' => 'danger', 'absent' => 'danger', 'terminated' => 'danger',
    ];
    $c = $map[$status] ?? 'secondary';
    return '<span class="badge rounded-pill text-bg-' . $c . '">' . e(label_of($status)) . '</span>';
}

/** Keeps a safe subset of HTML for CMS articles: scripts, handlers and unknown attributes are removed. */
function sanitize_html(string $html): string
{
    $allowed = ['p', 'br', 'strong', 'b', 'em', 'i', 'u', 'ul', 'ol', 'li', 'h2', 'h3', 'h4', 'blockquote', 'a'];
    $drop = ['script', 'style', 'iframe', 'object', 'embed', 'form', 'svg', 'math'];
    $doc = new DOMDocument();
    libxml_use_internal_errors(true);
    $doc->loadHTML('<?xml encoding="utf-8"?><div id="__root">' . $html . '</div>', LIBXML_HTML_NODEFDTD);
    libxml_clear_errors();
    $root = $doc->getElementById('__root');
    if (!$root) {
        return '';
    }
    $walk = function (DOMNode $node) use (&$walk, $allowed, $drop) {
        foreach (iterator_to_array($node->childNodes) as $child) {
            if ($child->nodeType === XML_COMMENT_NODE || $child->nodeType === XML_PI_NODE) {
                $node->removeChild($child);
            } elseif ($child instanceof DOMElement) {
                $tag = strtolower($child->tagName);
                if (in_array($tag, $drop, true)) {
                    $node->removeChild($child);
                    continue;
                }
                $walk($child);
                if (!in_array($tag, $allowed, true)) {
                    while ($child->firstChild) {
                        $node->insertBefore($child->firstChild, $child);
                    }
                    $node->removeChild($child);
                    continue;
                }
                foreach (iterator_to_array($child->attributes) as $attr) {
                    $keep = $tag === 'a' && $attr->name === 'href' && preg_match('#^(https?://|mailto:|/)#i', $attr->value);
                    if (!$keep) {
                        $child->removeAttribute($attr->name);
                    }
                }
            }
        }
    };
    $walk($root);
    $out = '';
    foreach ($root->childNodes as $n) {
        $out .= $doc->saveHTML($n);
    }
    return $out;
}

function youtube_id(?string $url): ?string
{
    return $url && preg_match('~(?:youtu\.be/|v=|embed/)([A-Za-z0-9_-]{11})~', $url, $m) ? $m[1] : null;
}

require __DIR__ . '/ui.php';
