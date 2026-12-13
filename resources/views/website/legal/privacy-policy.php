<?php
use App\Core\View;

$operator = config('app.company_legal_name') ?: setting('company_name', 'PoultryPro');
$address = config('app.company_address');
$email = public_email();
$contactLink = '<a href="' . e(lurl('contact')) . '">' . e(__('contact form')) . '</a>';
$ext = fn ($href, $text) => '<a href="' . e($href) . '" target="_blank" rel="noopener">' . e($text) . '</a>';
?>
<?= View::capture('website/partials/legal_head', ['title' => __('Privacy Policy'), 'updated' => $updated]) ?>
<section class="sec"><div class="container-xl narrow prose">
  <p><?= e(__('This policy explains what personal information we collect through this website and the PoultryPro software, why we collect it, who we share it with and the choices you have.')) ?></p>

  <h2><?= e(__('Who we are')) ?></h2>
  <p><?= e(__('This website and the PoultryPro software are operated by :operator ("we", "us").', ['operator' => $operator])) ?><?php if ($address): ?> <?= e(__('Our address is :address.', ['address' => $address])) ?><?php endif; ?></p>
  <p><?= __h('You can reach us through our :contact', ['contact' => $contactLink]) ?><?php if ($email): ?> <?= __h('or by email at :email.', ['email' => '<a href="mailto:' . e($email) . '">' . e($email) . '</a>']) ?><?php else: ?>.<?php endif; ?></p>

  <h2><?= e(__('Information we collect')) ?></h2>
  <h3><?= e(__('When you contact us or request a demo')) ?></h3>
  <p><?= e(__('Your name, email address, and, if you give them, your phone number, business name, country, type and size of farm, and your message. We also record the language you were using, the date and your IP address, which helps us stop spam.')) ?></p>
  <h3><?= e(__('When you subscribe to updates')) ?></h3>
  <p><?= e(__('Your email address.')) ?></p>
  <h3><?= e(__('When you use the translator')) ?></h3>
  <p><?= e(__('The text you enter is sent to Google Cloud Translation to produce the translation. We do not store the text. We keep the number of characters and your IP address so that we can apply fair-use limits.')) ?></p>
  <h3><?= e(__('When you have a PoultryPro account')) ?></h3>
  <p><?= e(__('Your name, email address, phone number if given, role, preferred language, password (stored only as a secure hash), sign-in times, and a log of important actions you take, such as confirming a sale, with the IP address used. If you ask to reset your password, we record the request, your IP address and the time, and store only a hash of the reset link.')) ?></p>
  <p><?= e(__('We also keep a short record of failed sign-in attempts, with the email address and IP address used, to protect accounts from password guessing.')) ?></p>
  <h3><?= e(__('Farm records our customers enter')) ?></h3>
  <p><?= e(__('Businesses that use PoultryPro may record information about their own employees, customers and suppliers, such as names, contact details, salaries and attendance. That business decides what to record and why, and is responsible for it. We process that information only to provide the software to them, and requests about it should go to the business first.')) ?></p>

  <h2><?= e(__('How we use information')) ?></h2>
  <ul>
    <li><?= e(__('To reply to your messages and arrange demonstrations and quotes.')) ?></li>
    <li><?= e(__('To provide, secure and support PoultryPro accounts.')) ?></li>
    <li><?= e(__('To send updates you asked for.')) ?></li>
    <li><?= e(__('To prevent spam, fraud and abuse, and to keep our systems secure.')) ?></li>
    <li><?= e(__('To meet our legal obligations.')) ?></li>
  </ul>
  <p><?= e(__('Where the law requires a legal basis, we rely on: providing a service you asked for or a contract with you; our legitimate interests in running, securing and improving our business, balanced against your rights; your consent, for example for personalised advertising where it is required; and compliance with the law.')) ?></p>

  <h2><?= e(__('Cookies')) ?></h2>
  <p><?= __h('We use a small number of cookies that the website needs to work. Our :link lists them and explains how to control them.', ['link' => '<a href="' . e(url('cookie-policy')) . '">' . e(__('Cookie Policy')) . '</a>']) ?></p>

  <h2><?= e(__('Advertising')) ?></h2>
  <p><?= e(__('We may show advertisements from Google AdSense on our poultry farming guides. Ads are never shown inside the PoultryPro software.')) ?></p>
  <p><?= e(__('When ads are shown: third-party vendors, including Google, use cookies to serve ads based on your previous visits to this website and other websites. Google\'s use of advertising cookies enables it and its partners to serve ads to you based on your visits to this and other sites on the internet.')) ?></p>
  <p><?= __h('You can opt out of personalised advertising in :ads. You can also opt out of some other vendors\' use of cookies for personalised advertising at :choices. Google explains how it uses information from sites that use its services at :how.', [
      'ads' => $ext('https://adssettings.google.com', __('Google Ads Settings')),
      'choices' => $ext('https://www.aboutads.info/choices', 'www.aboutads.info'),
      'how' => $ext('https://policies.google.com/technologies/partner-sites', __('How Google uses information from sites or apps that use its services')),
  ]) ?></p>
  <p><?= e(__('Visitors in the United Kingdom, the European Economic Area and Switzerland are asked for consent through Google\'s consent message before personalised ads are used, and can change their choice at any time through the Cookie settings link at the bottom of every page.')) ?></p>

  <h2><?= e(__('Analytics')) ?></h2>
  <p><?= e(__('We do not currently use analytics or visitor-tracking tools on this website. If we add them, we will update this policy and, where required, ask for your consent first.')) ?></p>

  <h2><?= e(__('Who we share information with')) ?></h2>
  <p><?= e(__('We do not sell personal information. We share it only with service providers that help us run the website and software, under contracts that limit how they use it:')) ?></p>
  <ul>
    <li><?= e(__('our hosting provider, which stores the website, the software and its databases;')) ?></li>
    <li><?= e(__('our email provider, which delivers messages such as password reset links;')) ?></li>
    <li><?= e(__('Google, for the translator (Google Cloud Translation) and, when shown, advertising (Google AdSense).')) ?></li>
  </ul>
  <p><?= e(__('We may also disclose information when the law requires it, or to protect the rights, safety and security of our users and our business.')) ?></p>

  <h2><?= e(__('International transfers')) ?></h2>
  <p><?= e(__('Our service providers, including Google, may process information in countries other than yours. Where the law requires it, we rely on the safeguards those providers offer, such as standard contractual clauses.')) ?></p>

  <h2><?= e(__('How long we keep information')) ?></h2>
  <ul>
    <li><?= e(__('Messages and demo requests: for as long as needed to deal with them and any follow-up, after which our team deletes them.')) ?></li>
    <li><?= e(__('Update subscriptions: until you ask us to remove you.')) ?></li>
    <li><?= e(__('Password reset requests: deleted after one day.')) ?></li>
    <li><?= e(__('Account information and farm records: for as long as the account is active, and afterwards as agreed with the business that holds the account or as the law requires.')) ?></li>
  </ul>

  <h2><?= e(__('Your rights')) ?></h2>
  <p><?= e(__('Depending on where you live, including under UK and EU data protection law, Saudi Arabia\'s Personal Data Protection Law and the UAE\'s data protection law, you may have the right to:')) ?></p>
  <ul>
    <li><?= e(__('ask for a copy of the personal information we hold about you;')) ?></li>
    <li><?= e(__('ask us to correct or delete it;')) ?></li>
    <li><?= e(__('object to, or ask us to restrict, how we use it;')) ?></li>
    <li><?= e(__('receive it in a portable format;')) ?></li>
    <li><?= e(__('withdraw consent at any time, where we rely on consent.')) ?></li>
  </ul>
  <p><?= __h('To use these rights, contact us through our :contact. We may need to confirm your identity first. If you are unhappy with how we handle your information, you can complain to your local data protection authority, for example the Information Commissioner\'s Office in the UK.', ['contact' => $contactLink]) ?></p>

  <h2><?= e(__('Security')) ?></h2>
  <p><?= e(__('We protect information with measures that include hashed passwords, limits on repeated sign-in attempts, protection against forged form submissions, separation of each organisation\'s data, permission checks on every action and secure handling of uploaded files. No system is completely secure, so please keep your password private and tell us straight away if you think your account has been misused.')) ?></p>

  <h2><?= e(__('Children')) ?></h2>
  <p><?= e(__('This website and the software are meant for businesses and are not directed at children.')) ?></p>

  <h2><?= e(__('Changes to this policy')) ?></h2>
  <p><?= e(__('We will update this policy when our practices change. The date at the top shows when it last changed.')) ?></p>
</div></section>
