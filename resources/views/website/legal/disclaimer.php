<?php use App\Core\View; ?>
<?= View::capture('website/partials/legal_head', ['title' => __('Disclaimer'), 'updated' => $updated]) ?>
<section class="sec"><div class="container-xl narrow prose">
  <h2><?= e(__('General information only')) ?></h2>
  <p><?= e(__('The guides and articles on this website are general educational information about poultry farming. They are not professional advice for your farm, and we do not promise that they are complete, current or suitable for your situation.')) ?></p>

  <h2><?= e(__('Farming recommendations')) ?></h2>
  <p><?= e(__('Good practice depends on your breed, climate, housing, equipment and local regulations. Follow the management guide from your bird supplier, the instructions of your equipment and feed suppliers, and the rules where you farm. Figures such as temperatures, stocking densities and feed amounts in our guides are examples, not targets for your flock.')) ?></p>

  <h2><?= e(__('Veterinary and animal health')) ?></h2>
  <p><?= e(__('Nothing on this website replaces a qualified veterinarian. Diagnosis, vaccination programmes, medicines and treatments must be decided with a veterinarian who knows your flock. Use medicines and vaccines only as prescribed and as the label says, and observe withdrawal periods for meat and eggs.')) ?></p>
  <p><?= e(__('Some poultry diseases, including avian influenza and Newcastle disease, must by law be reported to the authorities. If you suspect one, contact your veterinarian and your national animal health authority immediately.')) ?></p>

  <h2><?= e(__('Financial information')) ?></h2>
  <p><?= e(__('Examples about costs, prices and profit are illustrations. They are not financial, tax or investment advice. Speak to a qualified accountant or adviser before making financial decisions. Figures in the PoultryPro software are worked out from the records you enter, so their accuracy depends on those records.')) ?></p>

  <h2><?= e(__('Translations')) ?></h2>
  <p><?= e(__('Pages of this website are available in several languages. If a translation differs from the English version, the English version applies. Our guides are currently published in English only.')) ?></p>

  <h2><?= e(__('External links')) ?></h2>
  <p><?= e(__('We link to other organisations\' websites as sources and for further reading. We do not control them and are not responsible for their content.')) ?></p>
</div></section>
