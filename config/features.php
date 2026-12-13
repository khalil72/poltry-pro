<?php
// Global platform features. Only the Super Admin can switch them (Admin > Platform > Features).
// 'modules' lists permission modules the feature gates: when it is off, Auth::can() refuses those
// permissions for everyone except the Super Admin, so routes, menus and buttons all follow.
// Features without modules are checked where they are used (website routes, dashboard, demo login).
return [
    // Farm software modules
    'eggs' => ['group' => 'Farm software modules', 'label' => 'Egg production', 'description' => 'Daily egg collection and egg stock.', 'modules' => ['eggs']],
    'feed' => ['group' => 'Farm software modules', 'label' => 'Feed management', 'description' => 'Feed products, stock and daily consumption.', 'modules' => ['feed', 'feed_consumption']],
    'health' => ['group' => 'Farm software modules', 'label' => 'Health and vaccination', 'description' => 'Medicines, treatments and vaccination schedules.', 'modules' => ['medicines', 'vaccinations']],
    'weights' => ['group' => 'Farm software modules', 'label' => 'Weight tracking', 'description' => 'Sample weighings, uniformity and estimated FCR.', 'modules' => ['weights']],
    'trading' => ['group' => 'Farm software modules', 'label' => 'Sales and purchases', 'description' => 'Invoices, purchase orders, customers, suppliers and payments.', 'modules' => ['sales', 'purchases', 'customers', 'suppliers', 'payments']],
    'expenses' => ['group' => 'Farm software modules', 'label' => 'Expenses', 'description' => 'Running costs by category, farm and batch.', 'modules' => ['expenses']],
    'payroll' => ['group' => 'Farm software modules', 'label' => 'Employees and payroll', 'description' => 'Employees, attendance and salaries.', 'modules' => ['employees', 'salaries']],
    'finance' => ['group' => 'Farm software modules', 'label' => 'Accounts and financial reports', 'description' => 'Cash and bank accounts, profit and loss and financial reports.', 'modules' => ['accounts', 'finance', 'reports_financial']],
    'reports' => ['group' => 'Farm software modules', 'label' => 'Operational reports', 'description' => 'Farm, batch, production and stock reports with PDF and Excel export.', 'modules' => ['reports']],
    // Dashboard configuration
    'dashboard_charts' => ['group' => 'Dashboard', 'label' => 'Dashboard charts', 'description' => 'The seven charts on every organisation dashboard.'],
    'dashboard_alerts' => ['group' => 'Dashboard', 'label' => 'Dashboard alerts', 'description' => 'Mortality, vaccination, feed and medicine alerts on the dashboard.'],
    // Public website
    'blog' => ['group' => 'Public website', 'label' => 'Blog and guides', 'description' => 'The public poultry farming guides.'],
    'translator' => ['group' => 'Public website', 'label' => 'Language translator tool', 'description' => 'The public translation tool (also needs a Google Cloud Translation key).'],
    'demo_form' => ['group' => 'Public website', 'label' => 'Request a Demo form', 'description' => 'Accept demo requests from the website.'],
    'contact_form' => ['group' => 'Public website', 'label' => 'Contact form', 'description' => 'Accept contact messages from the website.'],
    'advertising' => ['group' => 'Public website', 'label' => 'Advertising', 'description' => 'Show AdSense units on eligible public pages (also needs a publisher ID).'],
    'demo_login' => ['group' => 'Public website', 'label' => 'Live demo login', 'description' => 'Let visitors open the read-only demo account from the website.'],
];
