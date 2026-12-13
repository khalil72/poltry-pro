<?php
// Supported languages. 'prefix' is the first URL segment for public pages ('' for the default language).
// Numbers use Western digits in every language, as most business software in these markets does.
return [
    'default' => 'en-GB',
    'locales' => [
        'en-GB' => ['prefix' => '', 'native' => 'English (UK)', 'html' => 'en-GB', 'og' => 'en_GB', 'dir' => 'ltr', 'dec' => '.', 'thou' => ',', 'group' => 'western', 'date' => 'j M Y',
            'months' => ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']],
        'en-US' => ['prefix' => 'en-us', 'native' => 'English (US)', 'html' => 'en-US', 'og' => 'en_US', 'dir' => 'ltr', 'dec' => '.', 'thou' => ',', 'group' => 'western', 'date' => 'M j, Y',
            'months' => ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']],
        'ar' => ['prefix' => 'ar', 'native' => 'العربية', 'html' => 'ar', 'og' => 'ar_SA', 'dir' => 'rtl', 'dec' => '.', 'thou' => ',', 'group' => 'western', 'date' => 'j M Y',
            'months' => ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر']],
        'ur' => ['prefix' => 'ur', 'native' => 'اردو', 'html' => 'ur', 'og' => 'ur_PK', 'dir' => 'rtl', 'dec' => '.', 'thou' => ',', 'group' => 'western', 'date' => 'j M Y',
            'months' => ['جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر']],
        'hi' => ['prefix' => 'hi', 'native' => 'हिन्दी', 'html' => 'hi', 'og' => 'hi_IN', 'dir' => 'ltr', 'dec' => '.', 'thou' => ',', 'group' => 'indian', 'date' => 'j M Y',
            'months' => ['जन॰', 'फ़र॰', 'मार्च', 'अप्रैल', 'मई', 'जून', 'जुल॰', 'अग॰', 'सित॰', 'अक्तू॰', 'नव॰', 'दिस॰']],
        'es' => ['prefix' => 'es', 'native' => 'Español', 'html' => 'es', 'og' => 'es_ES', 'dir' => 'ltr', 'dec' => ',', 'thou' => '.', 'group' => 'western', 'date' => 'j M Y',
            'months' => ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sept', 'oct', 'nov', 'dic']],
        'fr' => ['prefix' => 'fr', 'native' => 'Français', 'html' => 'fr', 'og' => 'fr_FR', 'dir' => 'ltr', 'dec' => ',', 'thou' => "\u{202F}", 'group' => 'western', 'date' => 'j M Y',
            'months' => ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.']],
    ],
];
