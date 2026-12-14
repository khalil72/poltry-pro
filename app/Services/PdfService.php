<?php
namespace App\Services;

use App\Core\I18n;
use Dompdf\Dompdf;
use Dompdf\Options;

class PdfService
{
    /**
     * Dompdf has no bidirectional text support (Arabic and Urdu phrases come out in reverse word order)
     * and no Devanagari font or Indic shaping, so PDFs for ar, ur and hi are produced in English.
     * The browser Print view, which can also save as PDF, stays fully translated in every language.
     */
    public static function useSupportedLocale(): void
    {
        if (in_array(I18n::locale(), ['ar', 'ur', 'hi'], true)) {
            I18n::set('en-GB');
        }
    }

    public static function stream(string $html, string $filename, string $orientation = 'portrait'): never
    {
        $options = new Options();
        $options->set('isRemoteEnabled', false);
        $options->set('defaultFont', 'DejaVu Sans');
        $options->set('tempDir', BASE_PATH . '/storage/cache');
        $options->set('chroot', BASE_PATH . '/public');
        $pdf = new Dompdf($options);
        $pdf->loadHtml($html, 'UTF-8');
        $pdf->setPaper('A4', $orientation);
        $pdf->render();
        $pdf->stream($filename, ['Attachment' => true]);
        exit;
    }
}
