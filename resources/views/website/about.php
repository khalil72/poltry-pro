<?php use App\Core\View; ?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('About us'), 'title' => __('Software and guidance for poultry farmers'), 'lead' => __('PoultryPro is two things: management software for poultry farms, and a free library of practical poultry farming guides.')]) ?>
<section class="sec">
  <div class="container-xl prose-grid">
    <div class="prose">
      <h2><?= e(__('What PoultryPro is')) ?></h2>
      <p><?= e(__('PoultryPro is a web-based system for running poultry farms. It brings together what happens in the sheds, such as feed, eggs, weights, mortality and vaccinations, with the business side: purchases, sales, expenses, payments and profit.')) ?></p>
      <p><?= e(__('Every number comes from records. When someone enters feed used or eggs collected, the stock levels, batch costs and reports update from that entry, so the farm team, the managers and the owners all see the same figures.')) ?></p>
      <h2><?= e(__('Who it is for')) ?></h2>
      <p><?= e(__('It is built for broiler farms, layer and egg farms, and businesses that run several farms, including teams that work in different languages. Owners, farm managers, supervisors, veterinarians, accountants and staff each get access to the parts they need.')) ?></p>
      <h2><?= e(__('Why this website exists')) ?></h2>
      <p><?= e(__('This website explains what the software does, so you can decide whether it suits your farm, and lets you request a demonstration or a quote.')) ?></p>
      <p><?= e(__('It also hosts our poultry farming guides. They cover broiler and layer farming, feed and water, diseases, vaccination, biosecurity, egg handling, record keeping and the business of poultry. They are free to read, and each one lists the published sources it draws on.')) ?></p>
      <h2><?= e(__('How we write our guides')) ?></h2>
      <p><?= __h('Our guides give general information, not veterinary advice. We explain how they are researched and corrected in our :link.', ['link' => '<a href="' . e(url('editorial-policy')) . '">' . e(__('editorial policy')) . '</a>']) ?></p>
    </div>
    <aside class="side-card">
      <h2 class="h5"><?= e(__('Get in touch')) ?></h2>
      <p><?= e(__('Questions about the software, your account or a guide?')) ?></p>
      <a class="btn btn-brand w-100 mb-2" href="<?= e(lurl('contact')) ?>"><?= e(__('Contact us')) ?></a>
      <a class="btn btn-outline w-100 mb-2" href="<?= e(demo_url()) ?>"><?= e(__('Request a Demo')) ?></a>
      <a class="btn btn-outline w-100" href="<?= e(url('blog')) ?>"><?= e(__('Read the guides')) ?></a>
    </aside>
  </div>
</section>
