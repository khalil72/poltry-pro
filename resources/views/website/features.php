<?php
use App\Core\View;

$groups = [
    [__('Farm structure'), 'bi-buildings', [
        [__('Farms and sheds'), __('Add each farm with its location, manager and capacity, and each shed with its type and maximum birds. Capacity is checked every time birds are placed or moved.')],
        [__('Batches'), __('Record breed, type, placement date, starting age, quantity, supplier and price. Age in days and live bird numbers are always up to date.')],
        [__('Bird stock'), __('Current birds = opening + purchases + transfers in − transfers out − mortality − sales ± approved adjustments. Every figure links back to the entry that changed it.')],
    ]],
    [__('Daily operations'), 'bi-clipboard-check', [
        [__('Feed consumption'), __('Enter feed used per flock in kilograms or bags, plus any wastage. Stock falls and the cost is charged to the batch at the average price paid.')],
        [__('Egg production'), __('Record good, damaged and broken eggs per flock each day. Only good eggs go into saleable stock, and the same flock cannot be entered twice for one day.')],
        [__('Mortality'), __('Log dead birds with a cause. The dashboard and alerts show the mortality rate of every active batch.')],
        [__('Weights'), __('Weigh a sample, then record the average, lightest and heaviest birds and the uniformity. Broiler batches show an estimated feed conversion ratio.')],
    ]],
    [__('Health'), 'bi-heart-pulse', [
        [__('Vaccination programme'), __('Set the vaccinations you give by bird age, once. Every new batch is scheduled automatically and repeat doses are booked when one is given.')],
        [__('Medicine stock'), __('Medicine is received in lots with expiry dates and used from the lot that expires first. Expired stock is never used and you are warned before it expires.')],
        [__('Treatment history'), __('Each treatment records the batch, medicine, quantity, diagnosis, veterinarian and cost.')],
    ]],
    [__('Business'), 'bi-briefcase', [
        [__('Purchases'), __('Purchase orders for chicks, feed, medicine, equipment and other items. Confirming one adds the stock and records what you owe the supplier.')],
        [__('Sales'), __('Invoices for live birds, eggs, feed and other products, with discounts and tax. Confirming one takes the stock out, and you can print or download it as a PDF.')],
        [__('Expenses and salaries'), __('Running costs by category, farm and batch, with receipts attached. Salary payments become expenses automatically, once per employee per month.')],
        [__('Customers, suppliers and employees'), __('Contact details, statements of account with running balances, attendance and salary history.')],
    ]],
    [__('Money'), 'bi-cash-coin', [
        [__('Cash and bank accounts'), __('Every payment in or out is tied to an account, so balances are always current. Money can be moved between accounts.')],
        [__('Profit and loss'), __('Revenue, direct costs, gross profit, operating expenses and net profit, worked out from transactions. Stock bought is counted only when it is used or sold, so nothing is counted twice.')],
        [__('Safe cancelling'), __('A cancelled sale or purchase reverses its stock, money and payments, and the history stays visible.')],
    ]],
    [__('Reports and insight'), 'bi-bar-chart', [
        [__('Dashboard'), __('Birds, batches, feed, eggs today, mortality rate, sales, expenses and net profit, with seven charts and filters by date and farm.')],
        [__('15 reports'), __('Farm, shed, batch, bird stock, mortality, feed, eggs, medicine, employees, purchases, sales, expenses, customer and supplier statements, and profit and loss.')],
        [__('Exports'), __('Download any report as PDF or Excel, or print it.')],
    ]],
    [__('Team and security'), 'bi-shield-check', [
        [__('Organisations'), __('Each business has its own organisation, and no organisation can see another\'s data.')],
        [__('Roles'), __('Organisation Owner, Farm Manager, Supervisor, Veterinarian, Accountant, Staff and Viewer roles, with permissions checked on the server for every action.')],
        [__('Languages and currencies'), __('Seven languages, including right-to-left Arabic and Urdu, with local date and number formats. Accounts in GBP, SAR, AED, PKR or USD.')],
        [__('Security'), __('Hashed passwords, sign-in lockout after repeated failures, secure password reset, protection against forged forms, and an activity log of important actions.')],
    ]],
];
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Features'), 'title' => __('Everything you need to run your poultry farms'), 'lead' => __('PoultryPro covers the daily work in your sheds and the business that depends on it. Here is what each part does.')]) ?>
<nav class="sub-nav" aria-label="<?= e(__('Feature groups')) ?>"><div class="container-xl"><?php foreach ($groups as $i => [$g]): ?><a href="#g<?= $i ?>"><?= e($g) ?></a><?php endforeach; ?></div></nav>
<?php foreach ($groups as $i => [$g, $icon, $items]): ?>
<section class="sec feature-group <?= $i % 2 ? 'sec-tint' : '' ?>" id="g<?= $i ?>">
  <div class="container-xl">
    <h2 class="sec-title"><i class="bi <?= e($icon) ?> sec-icon" aria-hidden="true"></i><?= e($g) ?></h2>
    <div class="detail-grid">
      <?php foreach ($items as [$t, $d]): ?><div class="detail"><h3><?= e($t) ?></h3><p><?= e($d) ?></p></div><?php endforeach; ?>
    </div>
  </div>
</section>
<?php endforeach; ?>
<?= View::capture('website/partials/cta') ?>
