<?php
use App\Core\Database as DB;

/**
 * Loads the editorial guides in database/seeders/articles/*.php into blog_posts.
 * Safe to run on a live database: posts are matched by slug and updated in place, nothing is deleted.
 * Posts edited in the admin after seeding are left alone unless $force is true.
 */
class ArticleSeeder
{
    /** Short demo posts from earlier versions that have no replacement guide; they are unpublished, not deleted. */
    private const RETIRED = ['reading-daily-mortality-without-panic'];

    public static function articles(): array
    {
        $all = [];
        foreach (glob(__DIR__ . '/articles/*.php') as $file) {
            foreach (require $file as $a) {
                $all[] = $a;
            }
        }
        return $all;
    }

    /** @return array{0:int,1:int,2:int} inserted, updated, skipped */
    public static function run(?int $authorId = null, bool $force = false): array
    {
        $cats = [];
        foreach (DB::all('SELECT id, slug FROM blog_categories') as $c) {
            $cats[$c['slug']] = (int) $c['id'];
        }
        $now = new DateTimeImmutable();
        $ins = $upd = $skip = 0;
        foreach (self::articles() as $i => $a) {
            if (!isset($cats[$a['category']])) {
                throw new RuntimeException("Unknown blog category {$a['category']} for {$a['slug']}");
            }
            $row = [
                'title' => $a['title'], 'category_id' => $cats[$a['category']], 'excerpt' => $a['excerpt'],
                'body' => trim($a['body']), 'faqs' => trim($a['faqs']), 'sources' => trim($a['sources']), 'image' => $a['image'],
                'meta_title' => $a['meta_title'], 'meta_description' => $a['meta_description'], 'status' => 'published',
            ];
            $existing = DB::one('SELECT id, sources, updated_at, content_updated_at FROM blog_posts WHERE slug=?', [$a['slug']]);
            // Minutes apart so the newest-first listing keeps a stable, sensible order.
            $stamp = $now->modify('-' . $i . ' minutes')->format('Y-m-d H:i:s');
            if (!$existing) {
                DB::insert('blog_posts', $row + ['slug' => $a['slug'], 'author_id' => $authorId, 'published_at' => $stamp, 'content_updated_at' => $stamp]);
                $ins++;
                continue;
            }
            // A post that already has sources was seeded by this class; if someone edited it since, keep their edit.
            $editedSince = $existing['sources'] && $existing['updated_at'] && $existing['content_updated_at']
                && strtotime($existing['updated_at']) > strtotime($existing['content_updated_at']) + 5;
            if ($editedSince && !$force) {
                $skip++;
                continue;
            }
            $current = DB::one('SELECT * FROM blog_posts WHERE id=?', [$existing['id']]);
            if (!array_diff_assoc(array_map('strval', $row), array_map('strval', array_intersect_key($current, $row))) && $current['deleted_at'] === null) {
                $skip++;
                continue;
            }
            $extra = ['content_updated_at' => $now->format('Y-m-d H:i:s'), 'deleted_at' => null];
            if (!$existing['sources']) {
                // A legacy short post replaced by a new guide: it is new content, so it gets a new publication date.
                $extra += ['published_at' => $stamp, 'author_id' => $authorId];
                $extra['content_updated_at'] = $stamp;
            }
            DB::update('blog_posts', $row + $extra, (int) $existing['id']);
            $upd++;
        }
        DB::query("UPDATE blog_posts SET status='draft' WHERE slug IN ('" . implode("','", self::RETIRED) . "') AND status='published'");
        return [$ins, $upd, $skip];
    }
}
