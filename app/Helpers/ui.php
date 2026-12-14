<?php
/** Rendering helpers for admin screens. */

function list_url(array $changes): string
{
    $q = array_merge($_GET, $changes);
    $q = array_filter($q, fn ($v) => $v !== null && $v !== '');
    return '?' . http_build_query($q);
}

function fill_placeholders(string $tpl, array $row): string
{
    return preg_replace_callback('/\{(\w+)\}/', fn ($m) => rawurlencode((string) ($row[$m[1]] ?? '')), $tpl);
}

function render_cell(array $c, array $row): string
{
    $v = $row[$c['key']] ?? null;
    $type = $c['type'] ?? 'text';
    $html = match ($type) {
        'money' => $v === null ? '—' : '<span dir="ltr">' . e(money($v, false)) . '</span>',
        'number' => $v === null ? '—' : '<span dir="ltr">' . e(num($v)) . '</span>',
        'decimal' => $v === null ? '—' : '<span dir="ltr">' . e(num($v, 2)) . '</span>',
        'signed' => '<span dir="ltr" class="' . ((float) $v < 0 ? 'text-danger' : 'text-success') . '">' . ((float) $v > 0 ? '+' : '') . e(num($v, $c['decimals'] ?? 0)) . '</span>',
        'date' => e(fdate($v)),
        'datetime' => $v ? e(fdate($v) . ' ' . date('H:i', strtotime($v))) : '—',
        'badge' => status_badge($v),
        'label' => e(label_of($v)),
        'bool' => $v ? '<i class="bi bi-check-circle-fill text-success" title="' . e(__('Yes')) . '"></i><span class="visually-hidden">' . e(__('Yes')) . '</span>' : '<i class="bi bi-dash-circle text-body-tertiary" title="' . e(__('No')) . '"></i><span class="visually-hidden">' . e(__('No')) . '</span>',
        'image' => $v ? '<img class="tbl-thumb" src="' . e(asset($v)) . '" alt="" loading="lazy">' : '<span class="tbl-thumb tbl-thumb-empty"><i class="bi bi-image"></i></span>',
        'progress' => '<div class="d-flex align-items-center gap-2"><div class="progress flex-grow-1" style="height:6px;min-width:48px"><div class="progress-bar ' . ((int) $v >= 95 ? 'bg-danger' : '') . '" style="width:' . min(100, (int) $v) . '%"></div></div><small>' . (int) $v . '%</small></div>',
        'alert' => $v ? '<span class="badge text-bg-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i>' . e($v) . '</span>' : '',
        default => $v === null || $v === '' ? '' : e($v),
    };
    if (!empty($c['strong'])) {
        $html = '<strong>' . $html . '</strong>';
    }
    if (!empty($c['link'])) {
        $html = '<a href="' . e(url(fill_placeholders($c['link'], $row))) . '" class="fw-semibold">' . $html . '</a>';
    }
    return $html;
}

function is_numeric_column(array $c): bool
{
    return in_array($c['type'] ?? 'text', ['money', 'number', 'decimal', 'signed'], true);
}

function nav_allowed(string $perm): bool
{
    if (str_starts_with($perm, 'any:')) {
        foreach (explode(',', substr($perm, 4)) as $p) {
            if (can($p)) {
                return true;
            }
        }
        return false;
    }
    return can($perm);
}

/**
 * The brand mark as an <img>. An uploaded logo (Website content > Brand) replaces the built-in one.
 * $reverse picks the version drawn for dark backgrounds.
 */
function brand_mark(bool $reverse = false, string $class = 'brand-mark'): string
{
    $custom = setting('logo');
    $src = $custom ? asset($custom) : asset('images/brand/' . ($reverse ? 'mark-reverse.svg' : 'mark.svg'));
    // The size attributes keep it small even before the stylesheet has loaded.
    return '<img class="' . e($class) . '" src="' . e($src) . '" width="32" height="40" alt="" aria-hidden="true">';
}

/** Browser and phone icons. An uploaded favicon replaces the built-in set. */
function favicon_links(): string
{
    if ($custom = setting('favicon')) {
        return '<link rel="icon" href="' . e(asset($custom)) . '">';
    }
    return '<link rel="icon" href="' . e(asset('images/brand/mark.svg')) . '" type="image/svg+xml">'
        . '<link rel="icon" href="' . e(asset('images/brand/favicon-32.png')) . '" sizes="32x32" type="image/png">'
        . '<link rel="apple-touch-icon" href="' . e(asset('images/brand/apple-touch-icon.png')) . '">';
}

/** The logo embedded in printed and PDF documents, so it works without a web request. */
function brand_print_mark(): string
{
    $custom = setting('logo');
    $file = BASE_PATH . '/public/assets/' . ($custom ?: 'images/brand/mark.png');
    if (!is_file($file) || str_contains((string) $custom, '..')) {
        return '';
    }
    $mime = (new finfo(FILEINFO_MIME_TYPE))->file($file);
    if (!in_array($mime, ['image/png', 'image/jpeg', 'image/webp'], true)) {
        return '';
    }
    return '<img class="doc-mark" src="data:' . $mime . ';base64,' . base64_encode(file_get_contents($file)) . '" alt="">';
}