<?php
use App\Core\View;

$operator = config('app.company_legal_name') ?: setting('company_name', 'PoultryPro');
$contactLink = '<a href="' . e(lurl('contact')) . '">' . e(__('contact form')) . '</a>';
?>
<?= View::capture('website/partials/legal_head', ['title' => __('Terms and Conditions'), 'updated' => $updated]) ?>
<section class="sec"><div class="container-xl narrow prose">
  <p><?= e(__('These terms apply to your use of this website and the PoultryPro software, which are operated by :operator. By using them, you agree to these terms. If a separate written agreement or quote covers your use of the software, that agreement takes priority where the two differ.', ['operator' => $operator])) ?></p>

  <h2><?= e(__('Using this website')) ?></h2>
  <p><?= e(__('You may browse this website and read, print or share our guides for personal and non-commercial use, as long as you credit PoultryPro and link to the original. You may not copy our content in bulk, republish it as your own, or use automated tools to scrape it.')) ?></p>

  <h2><?= e(__('Accounts')) ?></h2>
  <p><?= e(__('Access to the PoultryPro software is provided to businesses that have agreed a plan with us. If you have an account, you agree to:')) ?></p>
  <ul>
    <li><?= e(__('keep your password private and not share your account;')) ?></li>
    <li><?= e(__('give accurate information and keep it up to date;')) ?></li>
    <li><?= e(__('give access only to people your business has authorised, with the role that fits their work;')) ?></li>
    <li><?= e(__('tell us straight away if you suspect unauthorised use;')) ?></li>
    <li><?= e(__('make sure the information you record, including about employees, customers and suppliers, is collected and used lawfully.')) ?></li>
  </ul>
  <p><?= e(__('The account holder is responsible for activity under its users\' accounts.')) ?></p>

  <h2><?= e(__('Acceptable use')) ?></h2>
  <p><?= e(__('You must not use the website or software to break the law, to try to get into accounts or data that are not yours, to interfere with security features, to overload our systems (including the translator), to upload malicious files, or to copy, reverse-engineer or resell the software.')) ?></p>

  <h2><?= e(__('Your data')) ?></h2>
  <p><?= e(__('Your business owns the farm records it enters. You allow us to store and process them only as needed to provide, secure and support the service. You can export your reports at any time.')) ?></p>

  <h2><?= e(__('Intellectual property')) ?></h2>
  <p><?= e(__('The software, this website, our guides, logos and designs belong to us or our licensors. Photographs are used under their licences. Nothing in these terms transfers ownership of them to you.')) ?></p>

  <h2><?= e(__('Service availability')) ?></h2>
  <p><?= e(__('We work to keep the website and software available and secure, but we cannot promise they will be uninterrupted or error-free. We may need to carry out maintenance, make changes or suspend access to protect the service. We will try to give notice of planned work.')) ?></p>

  <h2><?= e(__('Information and calculations')) ?></h2>
  <p><?= __h('Figures produced by the software, such as stock, costs and profit, depend on the records you enter. Our guides are general information. Please read our :link.', ['link' => '<a href="' . e(url('disclaimer')) . '">' . e(__('Disclaimer')) . '</a>']) ?></p>

  <h2><?= e(__('Third-party services and links')) ?></h2>
  <p><?= e(__('The website links to other websites and uses services from other companies, such as Google. We are not responsible for their content or practices.')) ?></p>

  <h2><?= e(__('Limitation of liability')) ?></h2>
  <p><?= e(__('To the extent the law allows, we are not liable for indirect or consequential losses, or for loss of profit, income, birds, production or data that results from using or being unable to use the website or software. Nothing in these terms limits liability that cannot be limited by law, such as liability for death or personal injury caused by negligence, or for fraud.')) ?></p>

  <h2><?= e(__('Suspension and closure')) ?></h2>
  <p><?= e(__('We may suspend or close access if these terms are seriously broken, if payment is not made under an agreed plan, or if it is needed to protect the service or other users.')) ?></p>

  <h2><?= e(__('Changes to these terms')) ?></h2>
  <p><?= e(__('We may update these terms. The date at the top shows when they last changed. If a change significantly affects account holders, we will tell them in advance.')) ?></p>

  <h2><?= e(__('Governing law')) ?></h2>
  <p><?= e(__('These terms are governed by the law of the country where :operator is established, unless the law of the country where you live requires otherwise.', ['operator' => $operator])) ?></p>

  <h2><?= e(__('Contact')) ?></h2>
  <p><?= __h('Questions about these terms? Use our :contact.', ['contact' => $contactLink]) ?></p>
</div></section>
