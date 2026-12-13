-- Form submission management, platform feature toggles, subscription-ready organisations,
-- an isolated demo organisation flag, and the blog category set requested for the AdSense-ready site.

-- 1. Website form submissions: reference IDs, workflow status and internal notes.
ALTER TABLE contact_messages
  ADD COLUMN reference VARCHAR(20) NULL AFTER id,
  ADD COLUMN farm_type VARCHAR(20) NULL AFTER country,
  ADD COLUMN bird_count VARCHAR(40) NULL AFTER farm_type,
  ADD COLUMN status ENUM('new','contacted','in_progress','completed') NOT NULL DEFAULT 'new' AFTER message,
  ADD COLUMN internal_notes TEXT NULL AFTER status,
  ADD COLUMN status_updated_at DATETIME NULL AFTER internal_notes,
  ADD COLUMN handled_by INT UNSIGNED NULL AFTER status_updated_at,
  ADD COLUMN updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP AFTER created_at,
  ADD KEY idx_cm_type_status (message_type, status, created_at),
  ADD CONSTRAINT fk_cm_handler FOREIGN KEY (handled_by) REFERENCES users(id) ON DELETE SET NULL;
UPDATE contact_messages SET reference = CONCAT(IF(message_type='demo','DR','CM'), '-', YEAR(created_at), '-', LPAD(id, 5, '0')) WHERE reference IS NULL;
ALTER TABLE contact_messages MODIFY reference VARCHAR(20) NOT NULL, ADD UNIQUE KEY uq_cm_reference (reference);

-- 2. Global features that only the Super Admin can switch on or off.
CREATE TABLE platform_features (
  feature_key VARCHAR(60) NOT NULL PRIMARY KEY,
  enabled TINYINT(1) NOT NULL DEFAULT 1,
  updated_by INT UNSIGNED NULL,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_pf_user FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Subscription-ready organisations and the demo flag.
ALTER TABLE organisations
  ADD COLUMN plan ENUM('starter','professional','enterprise') NULL AFTER locale,
  ADD COLUMN subscription_status ENUM('trial','active','past_due','cancelled') NOT NULL DEFAULT 'active' AFTER plan,
  ADD COLUMN trial_ends_at DATE NULL AFTER subscription_status,
  ADD COLUMN current_period_end DATE NULL AFTER trial_ends_at,
  ADD COLUMN max_farms INT UNSIGNED NULL AFTER current_period_end,
  ADD COLUMN max_users INT UNSIGNED NULL AFTER max_farms,
  ADD COLUMN is_demo TINYINT(1) NOT NULL DEFAULT 0 AFTER max_users;

-- 4. Blog categories: the ten requested topics. Equipment and technology guides move into Farm Management.
UPDATE blog_categories SET name='Poultry Farming', slug='poultry-farming' WHERE slug='poultry-farming-guides';
UPDATE blog_categories SET name='Broiler Management', slug='broiler-management' WHERE slug='broiler-farming';
UPDATE blog_categories SET name='Poultry Nutrition', slug='poultry-nutrition' WHERE slug='poultry-feed-nutrition';
UPDATE blog_categories SET name='Vaccination', slug='vaccination' WHERE slug='vaccination-guides';
UPDATE blog_categories SET name='Biosecurity', slug='biosecurity' WHERE slug='poultry-biosecurity';
UPDATE blog_categories SET name='Poultry Business', slug='poultry-business' WHERE slug='poultry-business';
UPDATE blog_categories SET name='Farm Management', slug='farm-management' WHERE slug='poultry-farm-management';
UPDATE blog_posts p JOIN blog_categories old ON old.id=p.category_id AND old.slug IN ('poultry-equipment','poultry-technology')
  JOIN blog_categories fm ON fm.slug='farm-management' SET p.category_id=fm.id;
DELETE FROM blog_categories WHERE slug IN ('poultry-equipment','poultry-technology');
UPDATE blog_categories SET description='Records, routines, equipment, ventilation and farm software.' WHERE slug='farm-management';
UPDATE blog_categories SET sort_order=CASE slug WHEN 'poultry-farming' THEN 1 WHEN 'broiler-management' THEN 2 WHEN 'layer-farming' THEN 3 WHEN 'poultry-nutrition' THEN 4
  WHEN 'vaccination' THEN 5 WHEN 'poultry-diseases' THEN 6 WHEN 'biosecurity' THEN 7 WHEN 'egg-production' THEN 8 WHEN 'poultry-business' THEN 9 WHEN 'farm-management' THEN 10 ELSE sort_order END;
