<?php
use App\Controllers\Site\SiteController;

$router->get('/', [SiteController::class, 'home']);
$router->get('/features', [SiteController::class, 'features']);
$router->get('/solutions', [SiteController::class, 'solutions']);
$router->get('/pricing', [SiteController::class, 'pricing']);
$router->get('/about', [SiteController::class, 'about']);
$router->get('/faq', [SiteController::class, 'faq']);
$router->get('/contact', [SiteController::class, 'contact']);
$router->get('/demo', [SiteController::class, 'demo']);
$router->get('/privacy-policy', fn () => (new SiteController())->legal('privacy-policy'));
$router->get('/terms', fn () => (new SiteController())->legal('terms'));
$router->get('/disclaimer', fn () => (new SiteController())->legal('disclaimer'));
$router->get('/cookie-policy', fn () => (new SiteController())->legal('cookie-policy'));
$router->get('/editorial-policy', fn () => (new SiteController())->legal('editorial-policy'));
$router->get('/tools/translator', [SiteController::class, 'translator']);
$router->post('/tools/translate', [SiteController::class, 'translate']);
$router->get('/blog', [SiteController::class, 'blog']);
$router->get('/blog/category/{slug}', [SiteController::class, 'category']);
$router->get('/blog/{slug}', [SiteController::class, 'post']);
$router->post('/contact', [SiteController::class, 'sendMessage']);
$router->post('/demo/live', [SiteController::class, 'demoLogin']);
$router->post('/newsletter', [SiteController::class, 'subscribe']);
$router->get('/sitemap.xml', [SiteController::class, 'sitemap']);
$router->get('/robots.txt', [SiteController::class, 'robots']);
$router->get('/ads.txt', [SiteController::class, 'adsTxt']);

// Addresses from the earlier farm-shop website keep working.
foreach (['/products' => 'features', '/services' => 'solutions', '/facilities' => 'features', '/gallery' => 'about', '/farms' => 'about', '/quote' => 'demo'] as $old => $new) {
    $router->get($old, fn () => (new SiteController())->legacy($new));
}
$router->get('/products/{slug}', fn ($slug) => (new SiteController())->legacy('features'));
