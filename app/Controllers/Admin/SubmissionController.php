<?php
namespace App\Controllers\Admin;

use App\Core\Activity;
use App\Core\Auth;
use App\Core\DataTable;
use App\Core\Database as DB;
use App\Core\NotFoundException;
use App\Core\Request;
use App\Core\Validator;

/**
 * Website form submissions, kept in contact_messages: Demo Requests and Contact Messages.
 * Nothing here sends email. The team reads a submission, replies from their own mailbox,
 * and records progress with a status and private notes.
 */
class SubmissionController extends AdminController
{
    public const STATUSES = ['new' => 'New', 'contacted' => 'Contacted', 'in_progress' => 'In progress', 'completed' => 'Completed'];
    public const STATUS_BADGE = ['new' => 'text-bg-primary', 'contacted' => 'text-bg-info', 'in_progress' => 'text-bg-warning', 'completed' => 'text-bg-success'];

    private const KINDS = [
        'demo-requests' => [
            'title' => 'Demo Requests', 'singular' => 'Demo request', 'icon' => 'bi-calendar-check', 'types' => ['demo'],
            'search' => ['t.reference', 't.name', 't.company', 't.email', 't.phone', 't.country', 't.message'],
        ],
        'contact-messages' => [
            'title' => 'Contact Messages', 'singular' => 'Contact message', 'icon' => 'bi-envelope', 'types' => ['contact', 'quote', 'inquiry'],
            'search' => ['t.reference', 't.name', 't.email', 't.phone', 't.subject', 't.message'],
        ],
    ];

    private function kind(string $slug): array
    {
        return self::KINDS[$slug] ?? throw new NotFoundException();
    }

    private function scope(array $k): array
    {
        $in = implode(',', array_fill(0, count($k['types']), '?'));
        return ["t.deleted_at IS NULL AND t.message_type IN ($in)", $k['types']];
    }

    /** Validated list filters from the query string (date range, status). */
    private function filters(): array
    {
        $date = fn ($v) => is_string($v) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $v) ? $v : '';
        $status = (string) Request::query('status', '');
        return [
            'from' => $date(Request::query('from')),
            'to' => $date(Request::query('to')),
            'status' => isset(self::STATUSES[$status]) ? $status : '',
        ];
    }

    private function filterSql(array $f): array
    {
        $w = '';
        $p = [];
        if ($f['from'] !== '') { $w .= ' AND t.created_at >= ?'; $p[] = $f['from'] . ' 00:00:00'; }
        if ($f['to'] !== '') { $w .= ' AND t.created_at <= ?'; $p[] = $f['to'] . ' 23:59:59'; }
        if ($f['status'] !== '') { $w .= ' AND t.status = ?'; $p[] = $f['status']; }
        return [$w, $p];
    }

    public function index(string $slug): void
    {
        $k = $this->kind($slug);
        [$where, $params] = $this->scope($k);
        $f = $this->filters();
        [$fw, $fp] = $this->filterSql($f);
        $table = new DataTable([
            'select' => 't.*', 'from' => 'contact_messages t', 'where' => $where . $fw, 'params' => [...$params, ...$fp],
            'search' => $k['search'], 'order' => 't.created_at DESC, t.id DESC', 'per_page' => 25,
        ]);
        $counts = array_fill_keys(array_keys(self::STATUSES), 0);
        foreach (DB::all("SELECT t.status, COUNT(*) n FROM contact_messages t WHERE $where GROUP BY t.status", $params) as $c) {
            $counts[$c['status']] = (int) $c['n'];
        }
        $this->view('admin/submissions/index', [
            'slug' => $slug, 'k' => $k, 'table' => $table, 'filters' => $f, 'counts' => $counts,
            'all' => array_sum($counts), 'title' => __($k['title']),
        ]);
    }

    public function show(string $slug, string $id): void
    {
        $k = $this->kind($slug);
        $row = $this->find($k, (int) $id);
        if (!$row['is_read']) {
            DB::query('UPDATE contact_messages SET is_read=1 WHERE id=?', [$row['id']]);
        }
        $handler = $row['handled_by'] ? DB::value('SELECT name FROM users WHERE id=?', [$row['handled_by']]) : null;
        $product = $row['product_id'] ? DB::value('SELECT name FROM products WHERE id=?', [$row['product_id']]) : null;
        $this->view('admin/submissions/show', ['slug' => $slug, 'k' => $k, 'row' => $row, 'handler' => $handler, 'product' => $product, 'title' => $row['reference']]);
    }

    public function update(string $slug, string $id): void
    {
        $k = $this->kind($slug);
        $row = $this->find($k, (int) $id);
        $d = Validator::check($_POST, ['status' => 'required|in:' . implode(',', array_keys(self::STATUSES)), 'internal_notes' => 'max:10000'],
            ['status' => __('Status'), 'internal_notes' => __('Internal notes')]);
        $data = ['internal_notes' => (string) $d['internal_notes'], 'handled_by' => Auth::id()];
        if ($d['status'] !== $row['status']) {
            $data['status'] = $d['status'];
            $data['status_updated_at'] = date('Y-m-d H:i:s');
        }
        DB::update('contact_messages', $data, (int) $row['id']);
        Activity::log('updated', 'contact_messages', (int) $row['id'], $row['reference'] . ': ' . $d['status']);
        flash('success', __('Saved: :item.', ['item' => $row['reference']]));
        redirect("admin/$slug/{$row['id']}");
    }

    public function destroy(string $slug, string $id): void
    {
        $k = $this->kind($slug);
        $row = $this->find($k, (int) $id);
        DB::query('UPDATE contact_messages SET deleted_at=NOW() WHERE id=?', [$row['id']]);
        Activity::log('deleted', 'contact_messages', (int) $row['id'], $row['reference']);
        flash('success', __('Deleted: :item.', ['item' => $row['reference']]));
        redirect("admin/$slug");
    }

    /** Every row that matches the current search and filters, as a spreadsheet-friendly CSV file. */
    public function export(string $slug): void
    {
        $k = $this->kind($slug);
        [$where, $params] = $this->scope($k);
        [$fw, $fp] = $this->filterSql($this->filters());
        $where .= $fw;
        $params = [...$params, ...$fp];
        $q = trim((string) Request::query('q', ''));
        if ($q !== '') {
            $like = '%' . addcslashes($q, '%_\\') . '%';
            $where .= ' AND (' . implode(' OR ', array_map(fn ($c) => "$c LIKE ?", $k['search'])) . ')';
            array_push($params, ...array_fill(0, count($k['search']), $like));
        }
        $demo = $k['types'] === ['demo'];
        $cols = $demo
            ? ['reference' => 'Reference', 'created_at' => 'Received', 'status' => 'Status', 'name' => 'Full name', 'company' => 'Business or farm name', 'email' => 'Email address', 'phone' => 'Phone number', 'country' => 'Country', 'farm_type' => 'Farm type', 'bird_count' => 'Number of birds', 'message' => 'Message', 'internal_notes' => 'Internal notes', 'locale' => 'Language']
            : ['reference' => 'Reference', 'created_at' => 'Received', 'status' => 'Status', 'message_type' => 'Type', 'name' => 'Full name', 'email' => 'Email address', 'phone' => 'Phone number', 'subject' => 'Subject', 'message' => 'Message', 'internal_notes' => 'Internal notes', 'locale' => 'Language'];
        $rows = DB::all('SELECT t.* FROM contact_messages t WHERE ' . $where . ' ORDER BY t.created_at DESC, t.id DESC', $params);
        Activity::log('exported', 'contact_messages', null, $k['title'] . ' (' . count($rows) . ')');

        header('Content-Type: text/csv; charset=utf-8');
        header('Content-Disposition: attachment; filename="' . $slug . '-' . date('Y-m-d') . '.csv"');
        header('Cache-Control: no-store');
        $out = fopen('php://output', 'w');
        fwrite($out, "\xEF\xBB\xBF"); // so Excel reads UTF-8 (Arabic, Urdu, Hindi) correctly
        fputcsv($out, array_map(fn ($l) => __($l), array_values($cols)));
        foreach ($rows as $r) {
            $line = [];
            foreach (array_keys($cols) as $c) {
                $v = (string) ($r[$c] ?? '');
                if ($c === 'status') { $v = __(self::STATUSES[$v] ?? $v); }
                // Stops a spreadsheet treating text a visitor typed as a formula.
                if ($v !== '' && in_array($v[0], ['=', '+', '-', '@', "\t", "\r"], true)) { $v = "'" . $v; }
                $line[] = $v;
            }
            fputcsv($out, $line);
        }
        fclose($out);
        exit;
    }

    private function find(array $k, int $id): array
    {
        [$where, $params] = $this->scope($k);
        $row = DB::one("SELECT t.* FROM contact_messages t WHERE $where AND t.id=?", [...$params, $id]);
        return $row ?: throw new NotFoundException();
    }
}
