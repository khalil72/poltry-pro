-- Multi-organisation support, new roles' data, weight tracking, blog categories, demo requests and translator usage.
-- Existing records all move into organisation 1.

CREATE TABLE organisations (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(160) NOT NULL,
  slug VARCHAR(80) NOT NULL UNIQUE,
  country CHAR(2) NULL,
  currency CHAR(3) NOT NULL DEFAULT 'GBP',
  locale VARCHAR(10) NOT NULL DEFAULT 'en-GB',
  default_tax_rate DECIMAL(6,3) NOT NULL DEFAULT 0,
  mortality_alert_pct DECIMAL(6,2) NOT NULL DEFAULT 5,
  vaccination_reminder_days INT UNSIGNED NOT NULL DEFAULT 7,
  expiry_alert_days INT UNSIGNED NOT NULL DEFAULT 30,
  status ENUM('active','suspended') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  deleted_at DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO organisations (id, name, slug, currency, default_tax_rate, mortality_alert_pct, vaccination_reminder_days, expiry_alert_days)
SELECT 1,
  COALESCE((SELECT setting_value FROM website_settings WHERE setting_key='company_name' AND setting_value<>''), 'My Farm Business'),
  'default',
  COALESCE((SELECT UPPER(setting_value) FROM website_settings WHERE setting_key='currency' AND UPPER(setting_value) IN ('GBP','SAR','AED','PKR','USD')), 'GBP'),
  COALESCE((SELECT setting_value + 0 FROM website_settings WHERE setting_key='default_tax_rate' AND setting_value<>''), 0),
  COALESCE((SELECT setting_value + 0 FROM website_settings WHERE setting_key='mortality_alert_pct' AND setting_value<>''), 5),
  COALESCE((SELECT setting_value + 0 FROM website_settings WHERE setting_key='vaccination_reminder_days' AND setting_value<>''), 7),
  COALESCE((SELECT setting_value + 0 FROM website_settings WHERE setting_key='expiry_alert_days' AND setting_value<>''), 30);

ALTER TABLE users ADD COLUMN organisation_id INT UNSIGNED NULL AFTER role_id, ADD COLUMN locale VARCHAR(10) NULL AFTER phone, ADD CONSTRAINT fk_users_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);
UPDATE users SET organisation_id = 1;

ALTER TABLE farms ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE farms SET organisation_id = 1;
ALTER TABLE farms MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX code, ADD UNIQUE KEY uq_farm_code (organisation_id, code), ADD CONSTRAINT fk_farms_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE suppliers ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE suppliers SET organisation_id = 1;
ALTER TABLE suppliers MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_suppliers_org (organisation_id), ADD CONSTRAINT fk_suppliers_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE customers ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE customers SET organisation_id = 1;
ALTER TABLE customers MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_customers_org (organisation_id), ADD CONSTRAINT fk_customers_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE accounts ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE accounts SET organisation_id = 1;
ALTER TABLE accounts MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_accounts_org (organisation_id), ADD CONSTRAINT fk_accounts_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE account_transfers ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE account_transfers SET organisation_id = 1;
ALTER TABLE account_transfers MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_at_org (organisation_id), ADD CONSTRAINT fk_at_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE expense_categories ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE expense_categories SET organisation_id = 1;
ALTER TABLE expense_categories MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX name, ADD UNIQUE KEY uq_expcat_name (organisation_id, name), ADD CONSTRAINT fk_expcat_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE expenses ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE expenses SET organisation_id = 1;
ALTER TABLE expenses MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_expenses_org (organisation_id, expense_date), ADD CONSTRAINT fk_expenses_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE employees ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE employees SET organisation_id = 1;
ALTER TABLE employees MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX employee_code, ADD UNIQUE KEY uq_emp_code (organisation_id, employee_code), ADD CONSTRAINT fk_emp_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE payments ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE payments SET organisation_id = 1;
ALTER TABLE payments MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_pay_org (organisation_id, payment_date), ADD CONSTRAINT fk_pay_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE financial_transactions ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE financial_transactions SET organisation_id = 1;
ALTER TABLE financial_transactions MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_ft_org (organisation_id, txn_date, entry_type), ADD CONSTRAINT fk_ft_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE feed_categories ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE feed_categories SET organisation_id = 1;
ALTER TABLE feed_categories MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX name, ADD UNIQUE KEY uq_feedcat_name (organisation_id, name), ADD CONSTRAINT fk_feedcat_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE feed_products ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE feed_products SET organisation_id = 1;
ALTER TABLE feed_products MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX sku, ADD UNIQUE KEY uq_feed_sku (organisation_id, sku), ADD CONSTRAINT fk_feedprod_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE units ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE units SET organisation_id = 1;
ALTER TABLE units MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX symbol, ADD UNIQUE KEY uq_unit_symbol (organisation_id, symbol), ADD CONSTRAINT fk_units_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE medicine_categories ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE medicine_categories SET organisation_id = 1;
ALTER TABLE medicine_categories MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX name, ADD UNIQUE KEY uq_medcat_name (organisation_id, name), ADD CONSTRAINT fk_medcat_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE medicines ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE medicines SET organisation_id = 1;
ALTER TABLE medicines MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_med_org (organisation_id), ADD CONSTRAINT fk_med_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE vaccinations ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE vaccinations SET organisation_id = 1;
ALTER TABLE vaccinations MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_vac_org (organisation_id), ADD CONSTRAINT fk_vac_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE mortality_reasons ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE mortality_reasons SET organisation_id = 1;
ALTER TABLE mortality_reasons MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX name, ADD UNIQUE KEY uq_reason_name (organisation_id, name), ADD CONSTRAINT fk_reason_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE product_categories ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE product_categories SET organisation_id = 1;
ALTER TABLE product_categories MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX name, DROP INDEX slug, ADD UNIQUE KEY uq_prodcat_name (organisation_id, name), ADD UNIQUE KEY uq_prodcat_slug (organisation_id, slug), ADD CONSTRAINT fk_prodcat_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE products ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE products SET organisation_id = 1;
ALTER TABLE products MODIFY organisation_id INT UNSIGNED NOT NULL, DROP INDEX slug, ADD UNIQUE KEY uq_product_slug (organisation_id, slug), ADD CONSTRAINT fk_products_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE purchases ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE purchases SET organisation_id = 1;
ALTER TABLE purchases MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_pur_org (organisation_id, purchase_date), ADD CONSTRAINT fk_pur_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE sales ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE sales SET organisation_id = 1;
ALTER TABLE sales MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_sale_org (organisation_id, sale_date), ADD CONSTRAINT fk_sale_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE salaries ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id;
UPDATE salaries SET organisation_id = 1;
ALTER TABLE salaries MODIFY organisation_id INT UNSIGNED NOT NULL, ADD KEY idx_sal_org (organisation_id), ADD CONSTRAINT fk_sal_org FOREIGN KEY (organisation_id) REFERENCES organisations(id);

ALTER TABLE activity_logs ADD COLUMN organisation_id INT UNSIGNED NULL AFTER id, ADD KEY idx_activity_org (organisation_id, created_at), ADD CONSTRAINT fk_activity_org FOREIGN KEY (organisation_id) REFERENCES organisations(id) ON DELETE SET NULL;
UPDATE activity_logs SET organisation_id = 1;

CREATE TABLE weight_records (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  record_date DATE NOT NULL,
  farm_id INT UNSIGNED NOT NULL,
  shed_id INT UNSIGNED NOT NULL,
  batch_id INT UNSIGNED NOT NULL,
  sample_size INT UNSIGNED NOT NULL,
  avg_weight_g DECIMAL(9,1) NOT NULL,
  min_weight_g DECIMAL(9,1) NULL,
  max_weight_g DECIMAL(9,1) NULL,
  uniformity_pct DECIMAL(5,2) NULL COMMENT 'Share of the sample within 10% of the average',
  notes VARCHAR(255) NULL,
  status ENUM('posted','cancelled') NOT NULL DEFAULT 'posted',
  created_by INT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_wt_batch (batch_id, record_date),
  KEY idx_wt_farm (farm_id, record_date),
  CONSTRAINT fk_wt_farm FOREIGN KEY (farm_id) REFERENCES farms(id),
  CONSTRAINT fk_wt_shed FOREIGN KEY (shed_id) REFERENCES sheds(id),
  CONSTRAINT fk_wt_batch FOREIGN KEY (batch_id) REFERENCES batches(id),
  CONSTRAINT chk_wt_positive CHECK (avg_weight_g > 0 AND sample_size > 0),
  CONSTRAINT chk_wt_uniformity CHECK (uniformity_pct IS NULL OR (uniformity_pct >= 0 AND uniformity_pct <= 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE blog_categories (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  slug VARCHAR(140) NOT NULL UNIQUE,
  description VARCHAR(500) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO blog_categories (name, slug, description, sort_order) VALUES
('Poultry Farming Guides', 'poultry-farming-guides', 'Planning, starting and running a poultry farm, step by step.', 1),
('Broiler Farming', 'broiler-farming', 'Raising meat chickens from placement to market weight.', 2),
('Layer Farming', 'layer-farming', 'Rearing pullets and managing laying hens.', 3),
('Poultry Feed and Nutrition', 'poultry-feed-nutrition', 'Feed types, water, nutrition and reducing waste.', 4),
('Poultry Diseases', 'poultry-diseases', 'Recognising common diseases and when to call a veterinarian.', 5),
('Vaccination Guides', 'vaccination-guides', 'Planning vaccination with your veterinarian and giving vaccines correctly.', 6),
('Poultry Farm Biosecurity', 'poultry-biosecurity', 'Keeping disease off the farm: people, vehicles, pests and wild birds.', 7),
('Egg Production', 'egg-production', 'Egg quality, collection, handling and storage.', 8),
('Poultry Farm Management', 'poultry-farm-management', 'Records, routines and managing flocks through the seasons.', 9),
('Poultry Business and Profitability', 'poultry-business', 'Costs, pricing, selling and planning for profit.', 10),
('Poultry Equipment', 'poultry-equipment', 'Feeders, drinkers, ventilation, heating and housing equipment.', 11),
('Poultry Technology', 'poultry-technology', 'Software, sensors and data for better farm decisions.', 12);

ALTER TABLE blog_posts ADD COLUMN category_id INT UNSIGNED NULL AFTER slug, ADD COLUMN faqs TEXT NULL AFTER body, ADD COLUMN sources TEXT NULL AFTER faqs, ADD COLUMN content_updated_at DATETIME NULL AFTER published_at, ADD CONSTRAINT fk_blog_cat FOREIGN KEY (category_id) REFERENCES blog_categories(id);
UPDATE blog_posts p JOIN blog_categories c ON c.slug = CASE p.category WHEN 'farming_tips' THEN 'poultry-farming-guides' WHEN 'bird_health' THEN 'poultry-diseases' WHEN 'vaccination' THEN 'vaccination-guides' WHEN 'feed_nutrition' THEN 'poultry-feed-nutrition' ELSE 'poultry-business' END SET p.category_id = c.id;
ALTER TABLE blog_posts DROP COLUMN category;

ALTER TABLE contact_messages MODIFY message_type ENUM('contact','quote','inquiry','demo') NOT NULL DEFAULT 'contact', ADD COLUMN company VARCHAR(160) NULL AFTER phone, ADD COLUMN country VARCHAR(80) NULL AFTER company, ADD COLUMN locale VARCHAR(10) NULL AFTER country;

CREATE TABLE translation_usage (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  ip_address VARCHAR(45) NOT NULL,
  characters INT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL,
  KEY idx_tu_ip (ip_address, created_at),
  KEY idx_tu_time (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sample testimonials were invented for the demo. Only genuine customer feedback may be published.
UPDATE testimonials SET is_published = 0 WHERE customer_name IN ('Ahmed Raza', 'Nadia Malik', 'Kamran Shah') AND customer_title IN ('Raza Poultry Traders', 'Fresh Mart Stores', 'Shah Live Birds');
