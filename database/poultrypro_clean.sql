-- PoultryPro database: clean import. Compatible with MySQL 8.0+ and MariaDB 10.4+.
-- Schema plus only what a real installation needs: roles, permissions, one organisation, the Super Admin account, website pages and the guides. No sample farm records.
-- Generated 2026-12-14 by: php database/seed.php --database=<name>, then mysqldump.
-- Import into a new, empty database. After importing, sign in as admin@poultrypro.test / Admin@12345 and change the password at once.

-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: pp_build_clean
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `account_transfers`
--

DROP TABLE IF EXISTS `account_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `account_transfers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `from_account_id` int(10) unsigned NOT NULL,
  `to_account_id` int(10) unsigned NOT NULL,
  `transfer_date` date NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_at_from` (`from_account_id`),
  KEY `fk_at_to` (`to_account_id`),
  KEY `idx_at_org` (`organisation_id`),
  CONSTRAINT `fk_at_from` FOREIGN KEY (`from_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_at_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_at_to` FOREIGN KEY (`to_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `chk_at_amt` CHECK (`amount` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `account_transfers`
--

LOCK TABLES `account_transfers` WRITE;
/*!40000 ALTER TABLE `account_transfers` DISABLE KEYS */;
/*!40000 ALTER TABLE `account_transfers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts`
--

DROP TABLE IF EXISTS `accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `account_type` enum('cash','bank') NOT NULL,
  `account_number` varchar(60) DEFAULT NULL,
  `opening_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_accounts_org` (`organisation_id`),
  CONSTRAINT `fk_accounts_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts`
--

LOCK TABLES `accounts` WRITE;
/*!40000 ALTER TABLE `accounts` DISABLE KEYS */;
/*!40000 ALTER TABLE `accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `activity_logs`
--

DROP TABLE IF EXISTS `activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `activity_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned DEFAULT NULL,
  `user_id` int(10) unsigned DEFAULT NULL,
  `action` varchar(40) NOT NULL,
  `entity_type` varchar(60) DEFAULT NULL,
  `entity_id` bigint(20) unsigned DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_activity_user` (`user_id`,`created_at`),
  KEY `idx_activity_entity` (`entity_type`,`entity_id`),
  KEY `idx_activity_created` (`created_at`),
  KEY `idx_activity_org` (`organisation_id`,`created_at`),
  CONSTRAINT `fk_activity_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_activity_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_logs`
--

LOCK TABLES `activity_logs` WRITE;
/*!40000 ALTER TABLE `activity_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `activity_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance`
--

DROP TABLE IF EXISTS `attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `attendance` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `employee_id` int(10) unsigned NOT NULL,
  `attendance_date` date NOT NULL,
  `status` enum('present','absent','leave','half_day') NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_attendance` (`employee_id`,`attendance_date`),
  KEY `idx_att_date` (`attendance_date`),
  CONSTRAINT `fk_att_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance`
--

LOCK TABLES `attendance` WRITE;
/*!40000 ALTER TABLE `attendance` DISABLE KEYS */;
/*!40000 ALTER TABLE `attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `batches`
--

DROP TABLE IF EXISTS `batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `batches` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_code` varchar(40) NOT NULL,
  `name` varchar(120) NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL COMMENT 'Shed the batch was first placed in',
  `breed` varchar(80) DEFAULT NULL,
  `batch_type` enum('broiler','layer','breeder') NOT NULL,
  `purchase_date` date NOT NULL,
  `age_at_purchase_days` int(10) unsigned NOT NULL DEFAULT 0,
  `initial_quantity` int(10) unsigned NOT NULL,
  `supplier_id` int(10) unsigned DEFAULT NULL,
  `purchase_price` decimal(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Per bird',
  `avg_bird_cost` decimal(14,4) NOT NULL DEFAULT 0.0000 COMMENT 'Moving average, used for cost of birds sold or lost',
  `expected_production_date` date DEFAULT NULL,
  `status` enum('active','closed','cancelled') NOT NULL DEFAULT 'active',
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `batch_code` (`batch_code`),
  KEY `idx_batch_farm` (`farm_id`,`status`),
  KEY `idx_batch_shed` (`shed_id`),
  KEY `fk_batch_supplier` (`supplier_id`),
  CONSTRAINT `fk_batch_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_batch_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `fk_batch_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `batches`
--

LOCK TABLES `batches` WRITE;
/*!40000 ALTER TABLE `batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bird_adjustments`
--

DROP TABLE IF EXISTS `bird_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bird_adjustments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `direction` enum('increase','reduction') NOT NULL,
  `quantity` int(10) unsigned NOT NULL,
  `adjustment_date` date NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `approved_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_adj_batch` (`batch_id`,`adjustment_date`),
  KEY `fk_adj_shed` (`shed_id`),
  CONSTRAINT `fk_adj_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_adj_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bird_adjustments`
--

LOCK TABLES `bird_adjustments` WRITE;
/*!40000 ALTER TABLE `bird_adjustments` DISABLE KEYS */;
/*!40000 ALTER TABLE `bird_adjustments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bird_inventory`
--

DROP TABLE IF EXISTS `bird_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bird_inventory` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_bird_inv` (`batch_id`,`shed_id`),
  KEY `idx_bird_inv_farm` (`farm_id`),
  KEY `fk_binv_shed` (`shed_id`),
  CONSTRAINT `fk_binv_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_binv_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_binv_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `chk_binv_nonneg` CHECK (`quantity` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bird_inventory`
--

LOCK TABLES `bird_inventory` WRITE;
/*!40000 ALTER TABLE `bird_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `bird_inventory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bird_transactions`
--

DROP TABLE IF EXISTS `bird_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bird_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `txn_type` enum('opening','purchase','transfer_in','transfer_out','mortality','sale','adjustment_in','adjustment_out') NOT NULL,
  `quantity` int(11) NOT NULL COMMENT 'Signed: positive adds birds. Reversals carry the opposite sign and the same type.',
  `balance_after` int(11) NOT NULL,
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_btx_batch` (`batch_id`,`txn_date`),
  KEY `idx_btx_farm` (`farm_id`,`txn_date`),
  KEY `idx_btx_ref` (`reference_type`,`reference_id`),
  KEY `fk_btx_shed` (`shed_id`),
  KEY `fk_btx_user` (`created_by`),
  CONSTRAINT `fk_btx_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_btx_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_btx_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `fk_btx_user` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bird_transactions`
--

LOCK TABLES `bird_transactions` WRITE;
/*!40000 ALTER TABLE `bird_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `bird_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bird_transfers`
--

DROP TABLE IF EXISTS `bird_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bird_transfers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` int(10) unsigned NOT NULL,
  `from_shed_id` int(10) unsigned NOT NULL,
  `to_shed_id` int(10) unsigned NOT NULL,
  `quantity` int(10) unsigned NOT NULL,
  `transfer_date` date NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_transfer_batch` (`batch_id`,`transfer_date`),
  KEY `fk_tr_from` (`from_shed_id`),
  KEY `fk_tr_to` (`to_shed_id`),
  CONSTRAINT `fk_tr_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_tr_from` FOREIGN KEY (`from_shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `fk_tr_to` FOREIGN KEY (`to_shed_id`) REFERENCES `sheds` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bird_transfers`
--

LOCK TABLES `bird_transfers` WRITE;
/*!40000 ALTER TABLE `bird_transfers` DISABLE KEYS */;
/*!40000 ALTER TABLE `bird_transfers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `blog_categories`
--

DROP TABLE IF EXISTS `blog_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `blog_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `slug` varchar(140) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `blog_categories`
--

LOCK TABLES `blog_categories` WRITE;
/*!40000 ALTER TABLE `blog_categories` DISABLE KEYS */;
INSERT INTO `blog_categories` VALUES (1,'Poultry Farming','poultry-farming','Planning, starting and running a poultry farm, step by step.',1,'2026-12-13 19:06:32',NULL),(2,'Broiler Management','broiler-management','Raising meat chickens from placement to market weight.',2,'2026-12-13 19:06:32',NULL),(3,'Layer Farming','layer-farming','Rearing pullets and managing laying hens.',3,'2026-12-13 19:06:32',NULL),(4,'Poultry Nutrition','poultry-nutrition','Feed types, water, nutrition and reducing waste.',4,'2026-12-13 19:06:32',NULL),(5,'Poultry Diseases','poultry-diseases','Recognising common diseases and when to call a veterinarian.',6,'2026-12-13 19:06:32',NULL),(6,'Vaccination','vaccination','Planning vaccination with your veterinarian and giving vaccines correctly.',5,'2026-12-13 19:06:32',NULL),(7,'Biosecurity','biosecurity','Keeping disease off the farm: people, vehicles, pests and wild birds.',7,'2026-12-13 19:06:32',NULL),(8,'Egg Production','egg-production','Egg quality, collection, handling and storage.',8,'2026-12-13 19:06:32',NULL),(9,'Farm Management','farm-management','Records, routines, equipment, ventilation and farm software.',10,'2026-12-13 19:06:32',NULL),(10,'Poultry Business','poultry-business','Costs, pricing, selling and planning for profit.',9,'2026-12-13 19:06:32',NULL);
/*!40000 ALTER TABLE `blog_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `blog_posts`
--

DROP TABLE IF EXISTS `blog_posts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `blog_posts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `slug` varchar(220) NOT NULL,
  `category_id` int(10) unsigned DEFAULT NULL,
  `excerpt` varchar(500) DEFAULT NULL,
  `body` mediumtext NOT NULL,
  `faqs` text DEFAULT NULL,
  `sources` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `author_id` int(10) unsigned DEFAULT NULL,
  `meta_title` varchar(200) DEFAULT NULL,
  `meta_description` varchar(320) DEFAULT NULL,
  `status` enum('draft','published') NOT NULL DEFAULT 'draft',
  `published_at` datetime DEFAULT NULL,
  `content_updated_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`),
  KEY `idx_blog_pub` (`status`,`published_at`),
  KEY `fk_blog_author` (`author_id`),
  KEY `fk_blog_cat` (`category_id`),
  CONSTRAINT `fk_blog_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_blog_cat` FOREIGN KEY (`category_id`) REFERENCES `blog_categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `blog_posts`
--

LOCK TABLES `blog_posts` WRITE;
/*!40000 ALTER TABLE `blog_posts` DISABLE KEYS */;
INSERT INTO `blog_posts` VALUES (1,'Starting a small poultry farm: a practical planning checklist','starting-a-small-poultry-farm',1,'Before you buy a single bird, settle your market, your housing, your water and feed supply, your legal duties and your records. A step-by-step planning checklist for new poultry farmers.','<p>Most poultry businesses that struggle in their first year do not fail because of a dramatic disease outbreak. They struggle because something basic was left unplanned: there was no reliable buyer for the birds, the water supply could not keep up in hot weather, feed was bought at retail prices, or nobody kept records good enough to show where the money went. This checklist walks through the decisions to make <em>before</em> the first chicks or pullets arrive.</p>\n\n<h2>1. Start with the market, not the birds</h2>\n<p>The first question is not \"broilers or layers?\" but \"who will buy what I produce, at what price, and how often?\" A farm that sells eggs to three local shops needs a steady weekly supply. A farm selling live broilers to a trader needs birds of a predictable weight on an agreed date. Talk to potential buyers before you build anything, and write down what they actually want: product, size or weight, packaging, quantity, delivery day and payment terms.</p>\n<p>Once you know the market, the choice of enterprise usually follows. Our guide to <a href=\"/blog/broilers-vs-layers-choosing-your-enterprise\">broilers versus layers</a> compares the two in more detail.</p>\n\n<h2>2. Check your legal duties early</h2>\n<p>Almost every country has rules for keeping poultry, and they often apply from the very first bird. Typical requirements include registering the premises with the animal health authority, keeping movement and mortality records, following rules on disposing of dead birds and manure, and meeting planning or environmental permits for larger units. In Great Britain, for example, government guidance explains that keepers must register their birds with the Animal and Plant Health Agency, and the threshold that used to exempt smaller flocks has been removed.</p>\n<p>Rules differ between countries and regions, so contact your local veterinary or agriculture office before you commit to a site. Selling eggs or meat to the public can bring additional food-safety and labelling rules.</p>\n\n<h2>3. Choose a site you can protect</h2>\n<p>A good poultry site is easy to keep clean and hard for disease to reach. Look for:</p>\n<ul>\n<li><strong>Distance</strong> from other poultry farms, live-bird markets and water bodies that attract wild waterfowl.</li>\n<li><strong>Drainage</strong>, so the shed floor and surroundings stay dry.</li>\n<li><strong>All-weather access</strong> for feed lorries and buyers, ideally without passing close to the bird houses.</li>\n<li><strong>A clear boundary</strong> where you can control who and what comes onto the farm. See our guide to <a href=\"/blog/biosecurity-zones-and-visitor-control\">biosecurity zones and visitor control</a>.</li>\n</ul>\n\n<h2>4. Plan housing around the birds\' needs</h2>\n<p>Whatever the size of the house, birds need protection from weather and predators, enough floor or cage space, fresh air without draughts, and the right temperature for their age. Young chicks cannot regulate their own body temperature at first, so brooding equipment matters as much as the building. Breed companies publish management guides with stocking density, temperature and ventilation targets for their birds; use the guide for the strain you buy as your starting point.</p>\n<p>Ventilation is often under-planned. Our article on <a href=\"/blog/poultry-house-ventilation-basics\">poultry house ventilation</a> explains why moisture removal matters even in cold weather.</p>\n\n<h2>5. Secure water and feed before anything else</h2>\n<p>Birds drink more water than they eat feed, and intake rises sharply in hot weather. Test your water source for bacteria and minerals before you stock the farm; university extension services publish guidance on what to test and why (see our <a href=\"/blog/water-quality-for-poultry\">water quality guide</a>).</p>\n<p>Feed is normally the largest single cost of production. Get written quotes from at least two feed suppliers, ask what each diet is formulated for, and plan storage that keeps feed dry and away from rodents.</p>\n\n<h2>6. Build biosecurity into the routine from day one</h2>\n<p>It is much easier to set rules on an empty farm than to change habits later. Before birds arrive, decide:</p>\n<ul>\n<li>who may enter bird houses, and what they must do first (boots, clothing, hand washing);</li>\n<li>how dead birds will be collected and disposed of;</li>\n<li>how you will keep wild birds and rodents away from feed and water;</li>\n<li>which vet you will call if birds become ill, and how quickly.</li>\n</ul>\n<p>The US Department of Agriculture\'s <em>Defend the Flock</em> checklists are a useful, free template for these rules, whichever country you farm in.</p>\n\n<h2>7. Find a veterinarian before you need one</h2>\n<p>Register with a veterinarian who works with poultry before the first flock arrives. They can advise on a vaccination programme suited to the diseases present in your area (see <a href=\"/blog/why-vaccination-timing-matters\">building a vaccination programme with your vet</a>), help you meet legal requirements, and investigate problems quickly. Do not rely on internet advice for treatments: medicines, doses and withdrawal periods are regulated and differ between countries.</p>\n\n<h2>8. Decide what records you will keep</h2>\n<p>From the first day, record at least: birds placed, daily mortality and culls, feed delivered and used, water use, body weights, vaccinations and medicines, eggs collected (for layers), sales and every expense. These records are needed for legal compliance in many places, but they also tell you whether the farm is making money. Our guide to <a href=\"/blog/poultry-farm-record-keeping\">poultry farm record keeping</a> explains what each record is for.</p>\n\n<h2>9. Work out cash flow, not just profit</h2>\n<p>A flock may be profitable over its whole life and still leave you short of cash in the middle. Broilers need weeks of feed before any income arrives; layer pullets need months. List every cost you will pay before the first sale, add a margin for losses and price changes, and make sure you can fund it. Our article on <a href=\"/blog/calculating-cost-of-production\">calculating cost of production</a> shows a simple method.</p>\n\n<h2>10. Start smaller than you think</h2>\n<p>A first flock is a learning exercise. Starting with a size you can manage well, and growing once you have a reliable buyer and a working routine, is usually safer than building for a large flock immediately. The Food and Agriculture Organization\'s guidance on small-scale poultry production makes a similar point: management skill, not flock size, drives results in small enterprises.</p>\n\n<h2>A short pre-placement checklist</h2>\n<ul>\n<li>Buyer confirmed, with product specification and price in writing.</li>\n<li>Premises registered and local rules checked.</li>\n<li>House cleaned, disinfected and dry; equipment tested.</li>\n<li>Water tested; drinkers and feeders set to the correct height.</li>\n<li>Feed ordered for the first phase; storage rodent-proof.</li>\n<li>Veterinarian identified; vaccination plan agreed.</li>\n<li>Biosecurity rules written and posted at the entrance.</li>\n<li>Record sheets or software ready.</li>\n</ul>','Q: How many birds should I start with?\nA: Start with a number you can manage well while you learn, and that matches a buyer you have already found. It is easier to grow a working routine than to rescue an oversized first flock.\nQ: Do I need to register a small flock?\nA: In many countries, yes. In Great Britain all poultry keepers must now register with the Animal and Plant Health Agency regardless of flock size. Check with your local animal health authority.\nQ: What is the biggest cost on a poultry farm?\nA: Feed is normally the largest single cost of production, which is why feed price, feed wastage and feed conversion have such a large effect on profit.','FAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm\nGOV.UK – Poultry registration | https://www.gov.uk/guidance/poultry-registration\nGOV.UK – Register as a keeper of less than 50 poultry or other captive birds | https://www.gov.uk/guidance/register-as-a-keeper-of-less-than-50-poultry-or-other-captive-birds\nUSDA APHIS – Defend the Flock resources | https://www.aphis.usda.gov/livestock-poultry-disease/avian/defend-the-flock/resources\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/hero-shed.jpg',1,'Starting a Small Poultry Farm: Planning Checklist','A practical checklist for starting a small poultry farm: choosing a market, housing, water, feed, registration, biosecurity, records and cash flow before the first flock arrives.','published','2026-12-14 00:06:35','2026-12-14 00:06:35','2026-12-13 19:06:35',NULL,NULL),(2,'Broilers or layers? How to choose the right poultry enterprise','broilers-vs-layers-choosing-your-enterprise',1,'Broilers turn feed into meat in weeks; layers produce eggs for well over a year. The two enterprises differ in cash flow, labour, housing and risk. Here is how to compare them for your farm.','<p>New poultry farmers usually ask which is \"more profitable\": broilers or layers. The honest answer is that either can be profitable or loss-making, depending on the market, the price of feed and the quality of management. What differs is the <em>shape</em> of the business: how long money is tied up, how often you sell, how much daily labour is needed and what can go wrong. This guide compares the two so you can choose the one that suits your situation.</p>\n\n<h2>What each enterprise produces</h2>\n<p><strong>Broilers</strong> are meat chickens selected for fast growth and efficient feed conversion. Modern commercial strains reach market weight in a matter of weeks, and the house is then emptied, cleaned and restocked. A broiler farm runs in cycles, or \"crops\", with a short break between each.</p>\n<p><strong>Layers</strong> are hens kept for table eggs. Commercial layer strains are reared as pullets for several months before they start laying, then produce eggs for a long laying period, often well over a year, before the flock is replaced. Breed companies such as Hy-Line publish production curves showing the expected rate of lay by age for each strain.</p>\n\n<h2>Cash flow: weeks versus months</h2>\n<p>This is often the deciding factor for a new farm.</p>\n<ul>\n<li><strong>Broilers</strong> need a full cycle of chicks, feed, heating and labour before any income arrives, but that cycle is short. Money comes back in large amounts a few times a year.</li>\n<li><strong>Layers</strong> need a long, unpaid rearing period (the pullet phase) and a larger investment in birds and equipment. Once in lay, though, the flock earns money every day or week from egg sales, which gives a steadier income.</li>\n</ul>\n<p>If you have limited capital, the long rearing period of layers can be the hardest part. Some farms buy point-of-lay pullets from a specialist rearer to shorten it, at a higher price per bird.</p>\n\n<h2>Daily work</h2>\n<p>Both enterprises need daily checks of birds, water, feed, temperature and mortality. Layers add egg collection, grading, cleaning rules and packing, every day, for the whole laying period. Broilers have intense periods (placement, brooding and catching) and a cleaning period between crops. Think about who will do the work every day, including weekends and holidays.</p>\n\n<h2>Housing and equipment</h2>\n<p>Broilers are usually kept on litter in open-floor houses. The key equipment is for brooding, feeding, drinking and ventilation, since fast-growing birds produce a lot of heat and moisture. See our guide to <a href=\"/blog/preparing-a-shed-before-new-chicks-arrive\">broiler brooding</a>.</p>\n<p>Layers may be kept in cages, colony systems, barns or free-range units, depending on local law and the market you sell to. They also need nest boxes (in non-cage systems), lighting control, egg collection equipment and egg storage. <a href=\"/blog/lighting-programmes-for-laying-hens\">Lighting programmes</a> are central to layer management in a way they are not for broilers.</p>\n\n<h2>Markets</h2>\n<p>Broiler meat is often sold live to traders or processors, or under contract to an integrator who supplies chicks and feed. Contract growing reduces market risk but limits independence. Selling direct means finding buyers who will take a whole crop on a given date.</p>\n<p>Eggs can be sold through many channels: wholesalers, shops, restaurants, direct to households. That flexibility is helpful, but eggs must be collected, stored and handled correctly, and many countries have grading and labelling rules for eggs sold to the public. Our guide to <a href=\"/blog/egg-collection-cleaning-and-storage\">egg collection and storage</a> covers the basics.</p>\n\n<h2>Measures of performance</h2>\n<p>The numbers you track differ between the two:</p>\n<ul>\n<li><strong>Broilers:</strong> daily liveability, body weight against the breed target, feed conversion ratio (FCR) and cost per kilogram of live weight. See <a href=\"/blog/broiler-growth-targets-and-fcr\">broiler growth targets and FCR</a>.</li>\n<li><strong>Layers:</strong> hen-day production (eggs per hen present per day), egg weight, feed per dozen eggs, shell quality and mortality.</li>\n</ul>\n\n<h2>Risks to plan for</h2>\n<p>Both are exposed to disease, feed price rises and falling sale prices. Broilers are especially sensitive to heat stress and poor ventilation near market weight. Layers are exposed for longer: a disease problem or price fall during a long laying period can affect many months of income. Notifiable diseases such as avian influenza and Newcastle disease can affect either; see <a href=\"/blog/avian-influenza-guide-for-farmers\">avian influenza</a> and <a href=\"/blog/newcastle-disease-what-farmers-should-know\">Newcastle disease</a>.</p>\n\n<h2>A quick comparison</h2>\n<ul>\n<li><strong>Time to first income:</strong> broilers, weeks; layers, months.</li>\n<li><strong>Income pattern:</strong> broilers, lump sums per crop; layers, steady through the laying period.</li>\n<li><strong>Capital per bird:</strong> generally higher for layers, which are kept far longer.</li>\n<li><strong>Daily labour:</strong> higher and more constant for layers (egg handling).</li>\n<li><strong>Key skills:</strong> broilers, brooding and ventilation; layers, pullet rearing, lighting and egg quality.</li>\n</ul>\n\n<h2>Starting small with either enterprise</h2>\n<p>If you are unsure, a small first flock teaches more than any comparison table. For broilers, a single crop shows you how well you can brood chicks, how your ventilation copes as birds grow, and whether your buyer takes the birds on the agreed day at the agreed price. For layers, a small flock shows how much daily work egg handling really takes, how reliably you can supply customers through the week, and what shell quality and egg size your birds produce as they age.</p>\n<p>Whichever you choose, set clear targets before the flock arrives: expected mortality, body weight or rate of lay by age, feed use and cost per unit. Compare the results with the targets at the end of the flock, and decide whether to grow, change or stop based on evidence rather than impressions. Farmers who review each flock honestly tend to improve quickly, regardless of which enterprise they started with.</p>\n\n<h2>Questions to answer before deciding</h2>\n<ol>\n<li>Which product do buyers near you actually want, and at what volume?</li>\n<li>How long can you fund the farm before the first sale?</li>\n<li>Who will do daily work, and can they handle eggs every day?</li>\n<li>Do local rules restrict the housing system you can use?</li>\n<li>Is there a reliable supply of chicks or pullets and suitable feed?</li>\n</ol>\n<p>Whichever enterprise you choose, keep complete records from the first day. They will show you, cycle by cycle, whether your decision is paying off. Our <a href=\"/blog/starting-a-small-poultry-farm\">farm planning checklist</a> is a good next step.</p>','Q: Which is more profitable, broilers or layers?\nA: Neither is automatically more profitable. Results depend on local prices, feed costs and management. Broilers return money faster; layers give steadier income once in lay but need more capital up front.\nQ: Can I keep broilers and layers on the same farm?\nA: It is possible, but mixing ages and types of bird makes biosecurity and management harder. Many farms keep each enterprise in separate houses with separate routines, or specialise in one.\nQ: What does \"point of lay\" mean?\nA: A point-of-lay pullet is a young hen that has been reared and is close to laying her first egg. Buying them shortens the unproductive rearing period but costs more per bird.','Penn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf\nFAO – Family poultry development: issues, opportunities and constraints | https://www.fao.org/3/i3595e/i3595e00.htm','images/site/hens-field.jpg',1,'Broilers vs Layers: Choosing a Poultry Enterprise','Compare broiler and layer farming: production cycle, cash flow, labour, housing, markets and risks, with a checklist to help you choose the right enterprise for your farm.','published','2026-12-14 00:05:35','2026-12-14 00:05:35','2026-12-13 19:06:35',NULL,NULL),(3,'Broiler brooding: preparing the shed and managing the first 14 days','preparing-a-shed-before-new-chicks-arrive',2,'The first two weeks shape the whole broiler crop. How to prepare the house, what temperatures breed guides recommend, and the checks that tell you whether chicks are comfortable.','<p>A day-old chick cannot fully control its own body temperature. For the first days of life it depends on the house to keep it warm, and on easy access to water and feed to start its digestive system working. Mistakes in this period are hard to recover later: chicks that start slowly rarely reach their full weight. Breed companies describe the first 7 to 14 days as the foundation of the whole crop, and this guide summarises what their management guides ask farmers to do.</p>\n\n<h2>Before the chicks arrive</h2>\n<h3>Clean, disinfect and dry</h3>\n<p>Remove old litter, wash and disinfect the house and equipment, and allow everything to dry completely before new litter goes down. A wet house is hard to heat and encourages disease. Check that the cleaning has been effective in corners, drinker lines and feed pans, not just on open floor.</p>\n<h3>Lay dry, even litter</h3>\n<p>Spread clean, dry litter evenly. Uneven litter creates cold spots and makes feeders and drinkers sit at the wrong height.</p>\n<h3>Pre-heat in time</h3>\n<p>Air warms quickly, but the floor and litter take much longer. Aviagen\'s Ross pocket guide asks for the house to be pre-heated so that when chicks arrive the litter is at about 28 to 30°C, with an air temperature of around 30°C for whole-house brooding, or about 32°C at the edge of the brooder when spot brooding. Start pre-heating early enough to reach these temperatures, often a day or more in cold weather.</p>\n<h3>Test water and feed systems</h3>\n<p>Flush drinker lines so the first water chicks drink is fresh and clean. Set drinkers at the height recommended for day-old chicks and check every nipple or bell drinker works. Place extra feed on paper or trays near the drinkers so chicks find feed immediately.</p>\n\n<h2>Arrival day</h2>\n<ul>\n<li>Unload chicks quickly and place them gently near water and feed.</li>\n<li>Count chicks and record the number placed, the hatchery, the strain and the time of arrival.</li>\n<li>Check a sample of chicks for quality: bright eyes, healed navels, active behaviour.</li>\n<li>Note any dead on arrival; these belong in your records separately from later mortality.</li>\n</ul>\n\n<h2>Reading the chicks</h2>\n<p>Thermometers measure the house; chicks tell you how it feels. Watch how they are spread:</p>\n<ul>\n<li><strong>Evenly spread, active, eating and drinking:</strong> comfortable.</li>\n<li><strong>Huddled together, noisy:</strong> too cold, or draughts.</li>\n<li><strong>Panting, wings held away from the body, crowding at the edges:</strong> too hot.</li>\n<li><strong>Crowding to one side:</strong> draught, light or noise from one direction.</li>\n</ul>\n<p>The Ross guide also suggests checking chick body temperature with an ear thermometer; it gives a normal range of about 39.4 to 40.8°C. Feeling the feet of a few chicks against your neck or cheek is a simpler check: cold feet suggest cold litter.</p>\n\n<h2>Crop fill: are they eating?</h2>\n<p>A practical check is to gently feel the crop (the pouch at the base of the neck) of a sample of chicks some hours after placement and again the next morning. A soft, full crop shows the chick has found both feed and water. If many crops are empty or hard, look at access to feed and water, light intensity and temperature. Breed guides publish target percentages for crop fill at set times after placement.</p>\n\n<h2>Lighting in the first week</h2>\n<p>Bright, even light in the first days helps chicks find feed and water. The Ross pocket guide recommends long day lengths (around 23 hours of light) in the first days, before introducing a dark period. Follow the programme in the guide for the strain you keep and any legal minimum dark period in your country.</p>\n\n<h2>Days 3 to 14</h2>\n<ul>\n<li><strong>Reduce temperature gradually</strong> as chicks grow and feather, following the breed guide\'s table, and keep watching behaviour.</li>\n<li><strong>Raise drinkers and feeders</strong> as birds grow so they drink and eat comfortably without spilling.</li>\n<li><strong>Bring in ventilation</strong>. Even cold weather needs minimum ventilation to remove moisture and gases; see <a href=\"/blog/poultry-house-ventilation-basics\">ventilation basics</a>.</li>\n<li><strong>Weigh a sample</strong> of birds on day 7 and compare with the breed target. Day-7 weight is widely used as an early indicator of how the crop will perform; see <a href=\"/blog/broiler-growth-targets-and-fcr\">growth targets and FCR</a>.</li>\n<li><strong>Record mortality daily</strong> and remove dead birds promptly. A sudden rise is a reason to call your vet.</li>\n</ul>\n\n<h2>Common brooding mistakes</h2>\n<ul>\n<li>Heating the air but not the floor, so chicks sit on cold litter.</li>\n<li>Drinkers too high or water pressure wrong for small chicks.</li>\n<li>Feed placed too far from the heat source.</li>\n<li>Closing the house completely, allowing moisture and ammonia to build up.</li>\n<li>Relying on thermostat readings without watching the birds.</li>\n</ul>\n\n<h2>Planning the house layout for brooding</h2>\n<p>Many farms brood chicks in part of the house only (partial-house brooding) to save heating energy, then give birds more space as they grow. If you do this, plan the release dates in advance and prepare the new area before birds move into it: litter spread, heated and dry, with feeders and drinkers in place and working. Opening up a cold, damp section is a common cause of setbacks in the second week.</p>\n<p>Place supplementary feed and drinkers so that no chick has far to go to reach them, and keep the brooding area free of draughts at chick height. Check the house at night, too: temperatures often fall after dark, and chick behaviour at night tells you whether heating and ventilation settings are right.</p>\n\n<h2>Keep the records that matter</h2>\n<p>Record house and litter temperatures, chicks placed, daily mortality, day-7 weight, feed delivered and any vaccinations given at the hatchery or on farm. These records help you compare crops and find the cause when one performs worse than another. PoultryPro\'s <a href=\"/features\">batch records</a> are designed for exactly this kind of daily entry.</p>\n<p class=\"small\">Temperatures above are drawn from Aviagen\'s published Ross guidance as a reference point. Always follow the current management guide for the strain you keep and your vet\'s advice for local conditions.</p>','Q: How long before arrival should I start heating the house?\nA: Long enough for the litter, not just the air, to reach the temperature in your breed guide. In cold weather this often means starting a day or more before chicks arrive.\nQ: How do I know if chicks are too cold?\nA: Chicks that huddle together, call loudly and have cold feet are usually too cold. Evenly spread, active chicks that are eating and drinking are comfortable.\nQ: Why weigh chicks at seven days?\nA: Day-7 body weight is a simple early check on how well chicks started. Comparing it with the breed target helps you spot brooding problems while there is still time to act.','Aviagen – Ross Broiler Pocket Guide | https://aa-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross-Broiler-Pocket-Guide-2020-EN.pdf\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/chicks-brooder.jpg',1,'Broiler Brooding Guide: The First 14 Days','How to prepare a broiler house before chicks arrive and manage the first 14 days: pre-heating, litter temperature, water and feed access, lighting and chick behaviour checks.','published','2026-12-14 00:04:35','2026-12-14 00:04:35','2026-12-13 19:06:35',NULL,NULL),(4,'Broiler growth targets and feed conversion ratio (FCR) explained','broiler-growth-targets-and-fcr',2,'Feed conversion ratio is the single number most broiler farmers watch. What it means, how to calculate it correctly, why it rises as birds grow, and what pulls it in the wrong direction.','<p>Feed is normally the largest cost in broiler production, so the efficiency with which birds turn feed into body weight has a direct effect on profit. That efficiency is measured by the <strong>feed conversion ratio</strong>, or FCR. This guide explains how to calculate it, how to use it alongside body weight, and what tends to push it up or down.</p>\n\n<h2>What FCR means</h2>\n<p>FCR is the amount of feed used divided by the live weight produced:</p>\n<p><strong>FCR = total feed used (kg) ÷ total live weight produced (kg)</strong></p>\n<p>An FCR of 1.6 means the flock ate 1.6 kg of feed for every 1 kg of live weight. Lower is better. Because feed is so expensive, even a small change matters: on a large crop, a difference of a few hundredths in FCR can equal a significant sum of money.</p>\n\n<h2>Calculating it correctly</h2>\n<p>Two common mistakes make FCR look better or worse than it really is.</p>\n<h3>1. Use feed actually consumed</h3>\n<p>Count feed delivered, then subtract any feed left in bins and pans at the end of the crop. Feed spilled or spoiled still counts as used; it is part of the real cost. Our guide to <a href=\"/blog/cutting-feed-waste-without-cutting-growth\">reducing feed waste</a> covers this in detail.</p>\n<h3>2. Decide how to treat dead birds</h3>\n<p>Birds that die during the crop ate feed but produced no saleable weight. Some farms calculate FCR on sold weight only; others add the weight of dead birds back in to measure the biological efficiency of the living birds. Both are useful, but they answer different questions. Use one method consistently so crops can be compared, and label which one you are using.</p>\n\n<h2>Why FCR rises with age</h2>\n<p>As birds grow, more of each day\'s feed goes to maintaining a larger body rather than to new growth, so the FCR of the crop rises with age. That is why FCR is only meaningful when compared at the same age or the same body weight. Breed companies such as Aviagen publish performance objectives showing expected body weight, daily gain and cumulative FCR by day of age for each strain, and these are the fairest benchmark for your own results.</p>\n<p>Some integrators and advisers also use an \"adjusted\" FCR, corrected to a standard body weight, to compare crops sold at different weights.</p>\n\n<h2>Body weight: the other half of the picture</h2>\n<p>FCR alone can mislead. A flock with a good FCR but poor weight may have been underfed or affected by disease. Track body weight weekly:</p>\n<ul>\n<li>Weigh a sample of birds from several areas of the house, not just near the door.</li>\n<li>Weigh at the same time of day each week.</li>\n<li>Compare the average with the breed target for that age.</li>\n<li>Look at uniformity, too: how spread out the weights are. A very uneven flock is harder to sell and often signals uneven access to feed, water or heat.</li>\n</ul>\n<p>Day-7 weight is a particularly useful early check. Our <a href=\"/blog/preparing-a-shed-before-new-chicks-arrive\">brooding guide</a> explains why the first week matters so much.</p>\n\n<h2>What pushes FCR the wrong way</h2>\n<ul>\n<li><strong>Temperature.</strong> Cold birds burn feed for heat; hot birds eat less and grow poorly. See <a href=\"/blog/heat-stress-in-poultry\">heat stress</a>.</li>\n<li><strong>Feed wastage.</strong> Feeders set too low or overfilled lose feed into the litter.</li>\n<li><strong>Feed quality and form.</strong> Poor pellet quality, wrong diet for the age, or mouldy feed all affect results. See <a href=\"/blog/poultry-feed-types-and-phases\">feed types and phases</a>.</li>\n<li><strong>Water.</strong> Birds that cannot drink enough cannot eat enough. See <a href=\"/blog/water-quality-for-poultry\">water quality</a>.</li>\n<li><strong>Disease.</strong> Intestinal challenges such as <a href=\"/blog/coccidiosis-in-poultry\">coccidiosis</a> reduce nutrient absorption, often before birds look obviously ill.</li>\n<li><strong>Air quality.</strong> High ammonia and moisture affect health and performance.</li>\n<li><strong>Stocking density and equipment.</strong> Too few feeders or drinkers per bird increases competition.</li>\n</ul>\n\n<h2>Other measures worth tracking</h2>\n<ul>\n<li><strong>Liveability (%):</strong> birds sold ÷ birds placed × 100.</li>\n<li><strong>Average daily gain:</strong> live weight ÷ days of age.</li>\n<li><strong>Cost per kg live weight:</strong> total cost of the crop ÷ kg sold. This is what decides profit.</li>\n<li><strong>European Production Efficiency Factor (EPEF):</strong> a combined score used by many integrators that brings liveability, weight, age and FCR together into one number.</li>\n</ul>\n\n<h2>A worked FCR example</h2>\n<p>Suppose a farm places 5,000 chicks. During the crop, 20 tonnes (20,000 kg) of feed are delivered, and 600 kg are left in the bins at the end. Feed used is therefore 19,400 kg. The farm sells 4,800 birds with a total live weight of 12,000 kg.</p>\n<ul>\n<li>FCR on sold weight: 19,400 ÷ 12,000 = <strong>1.62</strong>.</li>\n<li>If 200 dead birds had an estimated total weight of 300 kg, FCR including dead-bird weight is 19,400 ÷ 12,300 = <strong>1.58</strong>.</li>\n<li>Liveability: 4,800 ÷ 5,000 × 100 = <strong>96%</strong>.</li>\n<li>Average weight of birds sold: 12,000 ÷ 4,800 = <strong>2.5 kg</strong>.</li>\n</ul>\n<p>These figures are illustrative only. The point is the method: subtract the feed left over, state which FCR you are quoting, and compare with the breed objective at the same age and weight rather than with a figure from another farm.</p>\n\n<h2>Turning numbers into decisions</h2>\n<p>The point of tracking FCR is not to produce a number but to find causes. Compare crops side by side. If FCR worsened, check what changed: chick source, feed batch, weather, ventilation, disease or staff. Over several crops, patterns appear that no single crop reveals.</p>\n<p>PoultryPro calculates an estimated FCR and average weight for each batch from the feed and weight records you enter; see our <a href=\"/features\">features page</a>. Whatever tool you use, the quality of the result depends on recording feed and weights accurately every week.</p>','Q: What is a good FCR for broilers?\nA: It depends on the strain, the age and weight at sale, and conditions. Compare your results with the performance objectives published by your breed company for the same age or weight, rather than with a single universal figure.\nQ: Should dead birds be included in FCR?\nA: Either method can be used, but be consistent. FCR on sold weight shows the economic result; FCR with dead-bird weight added back shows the biological efficiency of the birds.\nQ: How often should I weigh broilers?\nA: Weekly is common, using a sample from several areas of the house, at the same time of day, compared against the breed target for that age.','Aviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nAviagen – Ross Broiler Pocket Guide | https://aa-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross-Broiler-Pocket-Guide-2020-EN.pdf\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics\nMerck Veterinary Manual – Overview of coccidiosis in poultry | https://www.merckvetmanual.com/poultry/coccidiosis/overview-of-coccidiosis-in-poultry','images/site/broiler-flock.jpg',1,'Broiler FCR Explained: Growth Targets and Calculation','What feed conversion ratio (FCR) means for broilers, how to calculate it correctly, how to compare body weight with breed targets, and the management factors that affect FCR.','published','2026-12-14 00:03:35','2026-12-14 00:03:35','2026-12-13 19:06:35',NULL,NULL),(5,'Raising layer pullets: why the rearing period decides egg production','raising-layer-pullets',3,'A laying hen’s performance is largely set before she lays her first egg. Body weight, uniformity, lighting and vaccination during rearing all matter. A guide to managing pullets well.','<p>It is tempting to see the rearing period as the \"unproductive\" part of a layer\'s life: months of feed and labour with no eggs. In practice, the rearing period largely decides how well the hen will lay. Breed companies such as Hy-Line put great emphasis on it in their management guides, because a pullet that arrives at the laying house underweight, uneven or poorly protected against disease rarely catches up.</p>\n\n<h2>What a good pullet looks like</h2>\n<p>At the end of rearing, the goal is a flock that is:</p>\n<ul>\n<li><strong>On target body weight</strong> for its age, according to the breed guide;</li>\n<li><strong>Uniform</strong>, with most birds close to the average weight;</li>\n<li><strong>Well developed</strong> in frame (skeleton) and digestive capacity, so it can eat enough once laying starts;</li>\n<li><strong>Protected</strong> by a completed vaccination programme;</li>\n<li><strong>Healthy and calm</strong>, used to the equipment it will meet in the laying house.</li>\n</ul>\n\n<h2>Body weight and uniformity</h2>\n<p>Hy-Line\'s pullet management guidance stresses meeting body-weight targets at every stage, not only at the end. Early weeks are especially important because frame and organ development happen early. A pullet that falls behind early may reach the right weight later by putting on fat rather than frame.</p>\n<p><strong>Uniformity</strong> is the percentage of birds whose weight falls within a set range of the flock average (commonly ±10%). A uniform flock comes into lay together and responds predictably to lighting changes. Uneven flocks have some birds laying early and small eggs, and others late.</p>\n<h3>A simple weighing routine</h3>\n<ol>\n<li>Weigh weekly from the first weeks, at the same time of day.</li>\n<li>Catch birds from several places in the house, and weigh every bird you catch in that pen, not only the easy ones.</li>\n<li>Record individual weights, then calculate average and uniformity.</li>\n<li>Compare with the breed target and act early if the flock falls behind.</li>\n</ol>\n<p>Common causes of poor weight or uniformity are overcrowding, too little feeder or drinker space, disease, and poor feed quality.</p>\n\n<h2>Lighting during rearing</h2>\n<p>Pullets respond to changes in day length. An increasing day length during rearing can bring birds into lay before they are physically ready, which can lead to smaller eggs and a shorter production peak. For this reason, rearing programmes for pullets usually hold or reduce day length during rearing and only increase it (a \"light stimulation\") once the flock reaches the right body weight. Hy-Line\'s lighting guidance sets out programmes for closed houses and for open-sided houses where natural daylight must be taken into account.</p>\n<p>Our article on <a href=\"/blog/lighting-programmes-for-laying-hens\">lighting programmes for laying hens</a> explains how this continues into lay.</p>\n\n<h2>Feeding phases</h2>\n<p>Pullets move through several diets as they grow, typically starter, grower, developer and a pre-lay diet before production begins. Each is designed for a stage of development; switching too early or too late affects body composition. The pre-lay period is also when the hen starts building calcium reserves for shell formation. See <a href=\"/blog/poultry-feed-types-and-phases\">feed types and phases</a> for more.</p>\n\n<h2>Vaccination planning</h2>\n<p>Most of a layer\'s vaccination programme is completed during rearing, because the hen must be protected before she starts laying and will stay on the farm for a long time. The diseases and vaccines involved depend on your country and region. Agree the programme with your poultry veterinarian, record every vaccination, and check that vaccines are stored and given correctly. Read <a href=\"/blog/why-vaccination-timing-matters\">building a vaccination programme with your vet</a>.</p>\n\n<h2>Preparing for the move</h2>\n<p>The transfer from rearing to laying house is stressful. It helps to:</p>\n<ul>\n<li>rear pullets with the same type of drinkers and feeders they will use in lay;</li>\n<li>move them before they start laying, as recommended by the breed guide;</li>\n<li>check water access carefully on the first days in the new house;</li>\n<li>avoid making many changes (feed, lighting, house) on the same day.</li>\n</ul>\n\n<h2>Buying in pullets</h2>\n<p>If you buy reared pullets, ask the rearer for records: body weights and uniformity by week, the lighting programme used, the full vaccination record and the feed used. Weigh a sample on arrival. Good rearers will share this information readily.</p>\n\n<h2>Beak care, perching and behaviour</h2>\n<p>Rearing is also when birds learn behaviour they will keep in the laying house. In non-cage systems, pullets that are reared with access to perches or raised structures learn to use the space in three dimensions and are more likely to use nests and perches later. Rearing with similar equipment to the laying house, for example the same type of drinkers, helps birds adapt after transfer.</p>\n<p>Feather pecking can begin during rearing and is easier to prevent than to stop. Contributing factors include high stocking density, bright or uneven light, poor feather cover, nutritional imbalances and lack of material for foraging and pecking. Some countries regulate or restrict beak treatment; rules vary, so check what applies to your farm and discuss prevention with your vet and the pullet supplier.</p>\n<p>Calm handling during rearing pays off later. Birds that are used to people walking through the house are less likely to panic, pile up or injure themselves when disturbed.</p>\n\n<h2>Records to keep</h2>\n<p>Keep weekly body weights and uniformity, feed used, mortality, vaccinations, lighting changes and any health events. These records are the baseline you will use to judge the flock once it is in lay, and they help your vet if problems appear later. See our guide to <a href=\"/blog/poultry-farm-record-keeping\">record keeping</a>.</p>','Q: What is flock uniformity?\nA: Uniformity is the share of birds whose weight is close to the flock average, commonly within plus or minus 10%. A higher percentage means a more even flock that comes into lay together.\nQ: Why not increase light during rearing?\nA: Increasing day length can bring pullets into lay before they are physically ready. Most rearing programmes hold day length steady and stimulate with light only when the flock reaches its target weight.\nQ: When should pullets move to the laying house?\nA: Before they start laying, at the age recommended in the breed management guide, so they settle before production begins.','Hy-Line – Technical update: pullet management | https://www.hyline.com/Upload/Resources/TU%20PULLET%20MGMT%20ENG.pdf\nHy-Line – Technical update: understanding poultry lighting | https://www.hyline.com/Upload/Resources/TU%20LIGHT%20ENG.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf','images/site/chick-grass.jpg',1,'Raising Layer Pullets: Rearing Guide','How to rear layer pullets: body weight and uniformity targets, weighing routines, lighting during rearing, vaccination planning and the move to the laying house.','published','2026-12-14 00:02:35','2026-12-14 00:02:35','2026-12-13 19:06:35',NULL,NULL),(6,'Lighting programmes for laying hens: how day length drives egg production','lighting-programmes-for-laying-hens',3,'Hens respond to changes in day length, not just to light itself. How lighting programmes bring pullets into lay, sustain production, and what to watch in open-sided houses.','<p>Light is one of the most powerful management tools on a layer farm, and one of the cheapest. Hens are \"long-day\" breeders: their reproductive system responds to the length of the day. Increasing day length stimulates the hormones that bring a pullet into lay; decreasing it during lay can reduce production. Breed companies such as Hy-Line publish detailed lighting programmes for this reason. This guide explains the principles behind them.</p>\n\n<h2>How light affects hens</h2>\n<p>Light reaching the bird\'s brain triggers hormone release that controls sexual maturity and egg production. What matters most is the <strong>change in day length</strong>, the photoperiod, rather than the exact number of hours. That is why lighting programmes are written as a sequence: hold or reduce during rearing, then increase in steps to bring birds into lay, then hold steady (never reduce) during production.</p>\n\n<h2>During rearing</h2>\n<p>Pullets are normally kept on a constant or decreasing day length during rearing so they do not come into lay before their body is ready. Bringing birds into lay too early tends to produce small eggs and can shorten the period of peak production. Our guide to <a href=\"/blog/raising-layer-pullets\">raising layer pullets</a> explains why body weight should decide when light stimulation starts.</p>\n\n<h2>Light stimulation</h2>\n<p>When the flock reaches its target body weight and age, day length is increased, typically in steps, until it reaches the level used in production. The breed guide gives the starting point and the rate of increase for each strain. Changing too fast can lead to problems such as prolapse or a flock coming into lay unevenly; too slow can delay production.</p>\n\n<h2>During lay: never reduce day length</h2>\n<p>The core rule of layer lighting is that day length should not decrease while the flock is in production. A reduction, even an accidental one caused by a faulty timer or a power cut, can reduce the rate of lay. Check timers regularly, especially after power interruptions or daylight-saving changes, and record any fault in the flock diary.</p>\n\n<h2>Light intensity and distribution</h2>\n<p>Day length is not the only factor. Light must also be bright enough and even enough:</p>\n<ul>\n<li><strong>Intensity</strong> must be sufficient at bird level for the stimulation to work and for birds to find feed and water. Breed guides give target intensities in lux.</li>\n<li><strong>Even distribution</strong> avoids dark areas where birds crowd or lay floor eggs, and bright spots that may increase pecking.</li>\n<li><strong>Clean bulbs and fittings</strong>, because dust can reduce light output significantly over time.</li>\n</ul>\n<p>Measure light with a lux meter at bird height in several places, including between cage tiers if you use cages.</p>\n\n<h2>Open-sided houses and natural daylight</h2>\n<p>In houses where natural light enters, the farmer does not fully control day length. Natural day length changes with the season and latitude, so the programme must take the longest natural day the flock will experience into account. Hy-Line\'s lighting guidance includes programmes for open houses that use artificial light to \"fill in\" around natural daylight and avoid decreasing day length during lay. Flocks reared during a period of increasing natural day length need particular care so they do not come into lay too early.</p>\n\n<h2>Midnight feeding and extra light periods</h2>\n<p>Some programmes add a short period of light during the night, sometimes called \"midnight feeding\", to allow hens to eat and drink more, which can support shell quality and help in hot weather. Whether this is appropriate depends on the strain, climate and local welfare rules. Discuss it with your adviser before introducing it.</p>\n\n<h2>Welfare and legal requirements</h2>\n<p>Many countries set legal requirements for lighting in poultry houses, such as a minimum uninterrupted dark period each day for rest and minimum light levels for inspection. Check the rules that apply to your farm before designing a programme.</p>\n\n<h2>Troubleshooting production drops linked to light</h2>\n<p>When egg production falls unexpectedly, work through the lighting system methodically:</p>\n<ol>\n<li>Check the timer settings against the written programme. Has anyone changed them?</li>\n<li>Check the clock time on the timer, particularly after power cuts or seasonal clock changes.</li>\n<li>Walk the house during the lit period and look for failed bulbs or dark sections.</li>\n<li>Measure light intensity at bird level and compare with your earlier readings.</li>\n<li>In open-sided houses, compare the current natural day length with the artificial programme.</li>\n</ol>\n<p>If the lighting is correct, look at the other common causes: water supply, feed changes or feed quality, heat stress, disease and stress events such as handling or predators. Record what you checked and found, so that if production does not recover your vet can see what has been ruled out.</p>\n\n<h2>Practical checklist</h2>\n<ul>\n<li>Write down the lighting programme for each flock, with dates for each change.</li>\n<li>Check timers weekly and after every power cut.</li>\n<li>Measure light intensity at bird level every few months.</li>\n<li>Keep bulbs and fittings clean.</li>\n<li>Record the daily light hours alongside egg production so you can see the effect of changes.</li>\n</ul>\n<p>If production drops unexpectedly, the lighting system is one of the first things to check, along with water supply, feed, temperature and health. Our guide to <a href=\"/blog/what-buyers-look-for-in-table-eggs\">egg quality</a> covers other factors that affect shells and production.</p>','Q: How many hours of light do laying hens need?\nA: It depends on the strain and the stage of production. Follow the programme in your breed company\'s management guide, and do not reduce day length once the flock is in lay.\nQ: Can a power cut affect egg production?\nA: Yes. An accidental reduction in day length can lower the rate of lay. Check timers after every power interruption.\nQ: Do hens need darkness?\nA: Yes. Birds need a rest period, and many countries set a legal minimum dark period. Check local welfare rules.','Hy-Line – Technical update: understanding poultry lighting | https://www.hyline.com/Upload/Resources/TU%20LIGHT%20ENG.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf\nHy-Line – Technical update: pullet management | https://www.hyline.com/Upload/Resources/TU%20PULLET%20MGMT%20ENG.pdf\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/layer-house.jpg',1,'Lighting Programmes for Laying Hens','How lighting affects laying hens: day length, light stimulation, the rule of never decreasing light in lay, light intensity, open-sided houses and practical record keeping.','published','2026-12-14 00:01:35','2026-12-14 00:01:35','2026-12-13 19:06:35',NULL,NULL),(7,'Poultry feed types and feeding phases: a plain-language guide','poultry-feed-types-and-phases',4,'Starter, grower, finisher, pre-lay, layer: what each diet is for, why feed form matters, how to store feed, and what to ask your feed supplier.','<p>Feed is usually the biggest cost on a poultry farm, so it pays to understand what you are buying. Commercial poultry are fed a sequence of diets, each formulated for a stage of growth or production. Using the right diet at the right time is one of the simplest ways to protect performance. This guide explains the common phases in plain language; it is not a substitute for advice from a qualified nutritionist.</p>\n\n<h2>Why diets change as birds grow</h2>\n<p>A young chick needs a diet dense in protein and amino acids to build muscle, bone and organs quickly, and it eats small amounts. An older bird eats much more, and a larger share of what it eats goes to maintaining its body. Laying hens need large amounts of calcium for eggshells. Feeding one diet throughout would either waste expensive nutrients later or starve young birds of what they need early.</p>\n\n<h2>Broiler feeding phases</h2>\n<ul>\n<li><strong>Starter:</strong> fed for the first days of life. Usually crumbled or as small pellets so chicks can eat it easily. High in protein and nutrients.</li>\n<li><strong>Grower:</strong> fed through the middle of the crop, as birds grow rapidly.</li>\n<li><strong>Finisher:</strong> fed in the final period before sale. Some programmes use more than one finisher diet.</li>\n<li><strong>Withdrawal feed:</strong> where medicated feed or certain additives are used, a feed without them may be required for a period before slaughter. Your supplier and vet will tell you when this applies.</li>\n</ul>\n<p>Breed companies such as Aviagen publish nutrition specifications that feed mills use when formulating diets for their strains. The age at which each diet changes is usually expressed as a quantity of feed per bird or a number of days.</p>\n\n<h2>Layer feeding phases</h2>\n<ul>\n<li><strong>Chick starter and grower:</strong> to build frame and organs during early rearing.</li>\n<li><strong>Developer:</strong> to support steady growth without excess fat before lay.</li>\n<li><strong>Pre-lay:</strong> a short transition diet with more calcium, fed as the flock approaches first egg, to start building calcium reserves.</li>\n<li><strong>Layer diets:</strong> often in phases, adjusted to the flock\'s age, egg output and feed intake.</li>\n</ul>\n<p>Hy-Line\'s management guides set out nutrient recommendations by phase for their strains. Our article on <a href=\"/blog/raising-layer-pullets\">raising pullets</a> explains why the rearing diets matter for later production.</p>\n\n<h2>Calcium and shells</h2>\n<p>Laying hens use a great deal of calcium to form shells, much of it during the night when shells are being formed. Many layer programmes supply part of the calcium as coarse particles (such as limestone grit or shell grit) that stay in the gizzard longer and release calcium overnight. Poor shell quality is often linked to calcium supply, but also to age, heat stress, disease and water quality. See our guide to <a href=\"/blog/what-buyers-look-for-in-table-eggs\">egg quality</a>.</p>\n\n<h2>Feed form: mash, crumble and pellet</h2>\n<ul>\n<li><strong>Mash</strong> is ground ingredients mixed together. It is cheaper to produce but birds can pick out larger particles, and fine dust can be wasted.</li>\n<li><strong>Crumbles</strong> are pellets broken into smaller pieces, usual for young chicks.</li>\n<li><strong>Pellets</strong> reduce selective eating and wastage, and are standard for broilers after the starter phase. Poor-quality pellets that break into dust lose much of this benefit.</li>\n</ul>\n\n<h2>Storing feed well</h2>\n<p>Good feed can be spoiled on the farm. Keep feed:</p>\n<ul>\n<li><strong>Dry:</strong> damp feed can grow moulds, some of which produce toxins harmful to birds.</li>\n<li><strong>Rodent-proof and bird-proof:</strong> rodents and wild birds eat feed, contaminate it and carry disease. See <a href=\"/blog/rodent-and-wild-bird-control\">rodent and wild bird control</a>.</li>\n<li><strong>Fresh:</strong> use deliveries in order (first in, first out), and do not let old feed build up in the corners of bins.</li>\n<li><strong>Labelled:</strong> record the diet, delivery date and batch number so you can trace problems.</li>\n</ul>\n\n<h2>Small-scale and home-mixed feed</h2>\n<p>The Food and Agriculture Organization\'s guide to small-scale poultry production discusses local feed resources and scavenging systems used by family farms. Home mixing can reduce costs, but balancing protein, energy, vitamins and minerals correctly is difficult without analysis of ingredients. If you mix your own feed, get advice from a nutritionist and test ingredients for quality.</p>\n\n<h2>Questions to ask your feed supplier</h2>\n<ol>\n<li>Which strain and phase is this diet formulated for?</li>\n<li>Does it contain any medicines or additives with a withdrawal period?</li>\n<li>What is the recommended changeover point to the next diet?</li>\n<li>How should I store it, and how long will it keep?</li>\n<li>Can I see the nutrient specification and batch information?</li>\n</ol>\n\n<h2>Changing between diets</h2>\n<p>Diet changes are a common time for small setbacks. Birds may eat less for a day if the new feed has a different texture or particle size. To reduce the effect, avoid changing diets on the same day as other stressful events such as vaccination, moving birds or a lighting change. Note the date of every diet change in the flock record so you can link any change in feed intake, water use or droppings to it.</p>\n<p>When a new delivery arrives, check the delivery note against your order: the correct diet for the age of the birds, the quantity, and the batch number. Mistakes at the mill or in delivery happen, and feeding the wrong diet, for example layer feed to young pullets, can cause real problems. If feed looks or smells different from usual, keep a sample and contact the supplier before feeding it.</p>\n\n<h2>Record what you feed</h2>\n<p>Record each delivery (diet, quantity, price, batch) and the date each diet starts. Without these records you cannot calculate <a href=\"/blog/broiler-growth-targets-and-fcr\">FCR</a> or cost of production accurately, or trace a problem back to a feed batch. PoultryPro tracks feed stock and issues per batch; see <a href=\"/features\">features</a>.</p>','Q: Can I feed layer feed to broilers or chicks?\nA: It is not recommended. Layer feed contains high calcium levels for shell formation, which are not suitable for growing birds, and it is not formulated for fast growth.\nQ: Why does my feed smell musty?\nA: A musty smell can indicate mould. Do not feed visibly mouldy feed; check storage for damp and speak to your supplier.\nQ: Is pelleted feed better than mash?\nA: Good-quality pellets reduce selective eating and wastage and are standard for broilers. Mash is cheaper but more easily wasted. The right choice depends on the bird type and system.','Aviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf\nFAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/chicks-box.jpg',1,'Poultry Feed Types and Feeding Phases Explained','A plain-language guide to poultry feed: starter, grower and finisher diets for broilers, rearing and layer diets for hens, feed form, storage and questions to ask your feed supplier.','published','2026-12-14 00:00:35','2026-12-14 00:00:35','2026-12-13 19:06:35',NULL,NULL),(8,'Water quality for poultry: what to test and why it matters','water-quality-for-poultry',4,'Birds drink more than they eat, yet water is often the least-checked input on a poultry farm. What to test, how to keep drinker lines clean, and how to use water records as an early warning.','<p>Water is the most important nutrient a bird takes in, and birds normally drink considerably more water than they eat feed. When birds drink less, they eat less and grow or lay less. Yet water is often the least-checked input on a farm. Mississippi State University Extension calls water quality \"critical\" to broiler performance, and Penn State Extension notes that birds need water that is both clean and delivered in sufficient quantity. This guide covers both.</p>\n\n<h2>Quantity first: can birds drink enough?</h2>\n<p>Before thinking about chemistry, make sure the water supply can keep up at peak demand. Consumption rises as birds grow and rises sharply in hot weather. Check:</p>\n<ul>\n<li>that the source (well, tank or mains) can supply peak demand on the hottest day;</li>\n<li>that pressure and flow at the end of each drinker line are adequate;</li>\n<li>that drinkers are at the right height for the age of the birds;</li>\n<li>that there are enough drinkers for the number of birds.</li>\n</ul>\n<p>Penn State\'s guidance on water delivery recommends measuring the actual flow rate at the drinkers rather than assuming the system works as designed.</p>\n\n<h2>What to test</h2>\n<p>A laboratory water test is worth doing before a new farm is stocked, after any change of source, and periodically afterwards. Common measurements include:</p>\n<ul>\n<li><strong>Bacteria</strong> (total bacteria and coliforms): indicate contamination of the source or the lines.</li>\n<li><strong>pH:</strong> very high or low pH can affect water intake, the effectiveness of sanitisers and the performance of some vaccines and medicines.</li>\n<li><strong>Hardness</strong> (calcium and magnesium): high hardness can form scale that blocks nipples and pipes.</li>\n<li><strong>Iron and manganese:</strong> can stain equipment, encourage bacterial growth and block drinkers.</li>\n<li><strong>Nitrates and sulphates:</strong> high levels may affect performance.</li>\n<li><strong>Total dissolved solids:</strong> a general measure of mineral content.</li>\n</ul>\n<p>Extension services publish acceptable ranges for these measurements. If a result is out of range, ask your vet or a water treatment specialist for advice before adding chemicals.</p>\n<h3>Sample at the drinker, too</h3>\n<p>Water can be clean at the source and contaminated by the time it reaches the bird. Take samples both at the source and at the far end of a drinker line to see how much the lines themselves contribute.</p>\n\n<h2>Keeping drinker lines clean</h2>\n<p>Water lines are warm, dark and slow-moving, especially when birds are young: ideal for biofilm (a slimy layer of bacteria) to grow. Biofilm protects bacteria from sanitisers, can block nipples and can reduce the effectiveness of products given in water.</p>\n<ul>\n<li>Clean and sanitise lines thoroughly between flocks, following the product label.</li>\n<li>Flush lines with fresh water before chicks arrive and regularly during the flock.</li>\n<li>Be aware that some vitamins and additives given in water can feed bacterial growth; flush afterwards.</li>\n<li>Stop any sanitiser before giving live vaccines in the water. Read <a href=\"/blog/vaccinating-through-drinking-water\">vaccinating through drinking water</a>.</li>\n</ul>\n\n<h2>Water as an early warning system</h2>\n<p>A water meter for each house is one of the most useful tools on a farm. Water intake often drops before birds show other signs of illness, heat stress or feed problems. Record the meter reading at the same time every day and compare it with the previous days and with feed consumption. A sudden fall, or an unexplained rise (which could also mean a leak), deserves an immediate look.</p>\n<p>The ratio of water to feed consumed is also worth watching. It rises in hot weather; an unusual change in cool weather can indicate a health or feed issue.</p>\n\n<h2>Water in hot weather</h2>\n<p>In heat, birds rely on water to cool themselves. Make sure water stays cool: insulate or shade tanks and pipes, and flush lines on hot afternoons to bring cooler water through. See our guide to <a href=\"/blog/heat-stress-in-poultry\">heat stress</a>.</p>\n\n<h2>Biosecurity and water sources</h2>\n<p>Open water sources such as ponds can be contaminated by wild birds, which may carry diseases including avian influenza. Use a protected supply such as a covered well or mains water, and keep storage tanks covered. Our article on <a href=\"/blog/rodent-and-wild-bird-control\">wild bird and rodent control</a> covers this further.</p>\n\n<h2>Choosing a water sanitation approach</h2>\n<p>Many farms sanitise drinking water continuously to control bacteria in lines. Common approaches include chlorine-based products, chlorine dioxide, hydrogen peroxide-based products and acidifiers. Each has advantages and limits: the effectiveness of chlorine, for example, depends on water pH. Products must be suitable for drinking water for animals and used at label rates.</p>\n<p>Before starting a programme, test the water so you know what you are treating. Discuss the choice with your vet or a water treatment specialist, and remember that sanitisers must be stopped before giving live vaccines in water (see <a href=\"/blog/vaccinating-through-drinking-water\">vaccinating through drinking water</a>). Record the product and rate used, so changes in water intake or bird health can be compared with any change in treatment.</p>\n\n<h2>Checklist</h2>\n<ul>\n<li>Test water before stocking, after any change and periodically.</li>\n<li>Sample at the source and at the end of the line.</li>\n<li>Clean and sanitise lines between flocks; flush regularly.</li>\n<li>Check pressure, flow and drinker height weekly.</li>\n<li>Record water use daily and investigate sudden changes.</li>\n</ul>\n<p>PoultryPro lets you log daily water use for each batch alongside feed and mortality, so changes are visible on one screen. See <a href=\"/features\">features</a>.</p>','Q: How often should I test my farm\'s water?\nA: Test before stocking a new farm, after any change of source, and periodically afterwards (many farms test at least once a year). Test more often if you have had problems.\nQ: Why test water at the drinker as well as the source?\nA: Bacteria can grow in drinker lines, so water that is clean at the source can be contaminated by the time birds drink it.\nQ: Why does water use matter so much?\nA: A drop in water intake is often one of the first signs of illness, heat stress or an equipment fault, frequently before other signs appear.','Mississippi State University Extension – Water quality critical to broiler performance | https://extension.msstate.edu/publications/water-quality-critical-broiler-performance\nPenn State Extension – Making water delivery count | https://extension.psu.edu/making-water-delivery-count\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nUSDA APHIS – Defend the Flock: wild birds checklist | https://www.aphis.usda.gov/publications/animal_health/fs-c-birds-checklist-wildbirds.pdf','images/site/chick-field.jpg',1,'Water Quality for Poultry: Testing and Management','Why water quality matters for poultry, what to test (bacteria, minerals, pH), how to keep drinker lines clean and how daily water records give early warning of problems.','published','2026-12-13 23:59:35','2026-12-13 23:59:35','2026-12-13 19:06:35',NULL,NULL),(9,'Reducing feed waste on a poultry farm without cutting growth','cutting-feed-waste-without-cutting-growth',4,'Feed spilled, spoiled or eaten by pests is still paid for. Where feed is lost on a typical farm, how to find it in your records, and practical fixes for feeders, storage and diets.','<p>Because feed is usually the largest cost on a poultry farm, every kilogram lost has a direct effect on profit. The aim is not to give birds less, but to make sure the feed you pay for actually goes into the birds. Feed waste is often invisible: it disappears into litter, is eaten by rodents and wild birds, or goes mouldy in a bin. This guide explains where to look.</p>\n\n<h2>How to tell whether you are wasting feed</h2>\n<p>Records are the starting point. Compare feed delivered with feed eaten, and compare your <a href=\"/blog/broiler-growth-targets-and-fcr\">feed conversion ratio</a> with the breed target for the same age. If FCR is consistently worse than expected and birds appear healthy and on target weight, wastage is a likely cause.</p>\n<p>Other signs include feed visible in the litter under feeders, birds flicking feed with their beaks, feed in drinker troughs, rodent droppings near feed, and wild birds in or around the house.</p>\n\n<h2>Feeder height and adjustment</h2>\n<p>Feeders that are too low allow birds to scratch and flick feed out. Feeders that are too high stop smaller birds from eating. A common rule in breed guides is to keep the lip of the feeder at about the height of the birds\' backs, adjusting as they grow. Make sure lines are level along their whole length, because a feeder sitting in a dip will be too low for that section.</p>\n\n<h2>Fill level</h2>\n<p>Overfilled pans and troughs are a major source of waste: birds pull feed over the edge as they eat. Setting feeders so they are not filled to the brim reduces spillage. The right setting depends on the feeder design and the age of the birds; follow the equipment manufacturer\'s guidance and watch the birds eat.</p>\n\n<h2>Enough feeder space</h2>\n<p>Too little feeder space causes competition, uneven growth and more spillage as birds push to reach feed. Check feeder space per bird against the breed or equipment guide, particularly as birds grow.</p>\n\n<h2>Feed form and quality</h2>\n<ul>\n<li>Pellets that break down into dust (\"fines\") are less attractive to birds and more easily wasted. If you find a lot of fines at the bottom of feeders, talk to your supplier about pellet quality.</li>\n<li>Birds can select larger particles from mash and leave the rest. Mash diets need careful management.</li>\n<li>Using the wrong diet for the bird\'s age wastes expensive nutrients. See <a href=\"/blog/poultry-feed-types-and-phases\">feed types and phases</a>.</li>\n</ul>\n\n<h2>Storage losses</h2>\n<p>Feed can be lost before it even reaches the house:</p>\n<ul>\n<li><strong>Damp</strong> causes mould and caking. Check bins and bags for leaks, and keep bags off the floor.</li>\n<li><strong>Rodents</strong> eat and contaminate feed. A rodent population can consume a surprising amount over a year, as well as spreading disease. See <a href=\"/blog/rodent-and-wild-bird-control\">rodent and wild bird control</a>.</li>\n<li><strong>Wild birds</strong> eat feed from open bins, spilt feed near the house and from feeders if they can get into the house.</li>\n<li><strong>Old feed</strong> left at the bottom of bins can become stale or mouldy. Empty and clean bins between flocks.</li>\n</ul>\n\n<h2>Spills at delivery and handling</h2>\n<p>Check the area around bins and augers after each delivery. Spilt feed is waste and also attracts pests. Fix leaking augers and connections promptly.</p>\n\n<h2>Health and environment</h2>\n<p>Birds that are cold use more feed to keep warm, and birds with gut problems such as <a href=\"/blog/coccidiosis-in-poultry\">coccidiosis</a> absorb less of what they eat. These are not \"waste\" in the sense of spilled feed, but they have the same effect on cost. Good brooding, ventilation and health management are part of feed efficiency.</p>\n\n<h2>Measuring the effect of changes</h2>\n<p>When you make a change, such as raising feeders or changing the fill setting, record it and compare feed use and FCR for the next flock with previous flocks. Change one thing at a time where you can, so you know what worked.</p>\n\n<h2>Estimating how much feed you are losing</h2>\n<p>You can estimate wastage with a simple reconciliation for each flock. Start with the feed in bins at the beginning, add every delivery, and subtract the feed left at the end. This gives the feed that left the bins. Compare it with what you would expect the birds to eat, using the breed guide\'s feed intake figures for the number of birds and their age. A large, persistent gap between \"left the bins\" and \"expected intake\" suggests losses through spillage, pests or spoilage, although differences in bird performance also play a part.</p>\n<p>For a more direct check, place a small tray or sheet under a section of feeder line for a day and weigh the feed collected. Repeating the check after adjusting feeder height or fill level shows whether the change made a difference.</p>\n\n<h2>Quick checklist</h2>\n<ul>\n<li>Feeder lip at about back height; lines level.</li>\n<li>Pans and troughs not overfilled.</li>\n<li>Enough feeder space for the number and size of birds.</li>\n<li>Pellet quality checked; fines reported to supplier.</li>\n<li>Bins dry, sealed and emptied between flocks.</li>\n<li>Rodent and wild bird control in place.</li>\n<li>Spills cleaned up after deliveries.</li>\n<li>Feed delivered and used recorded for every flock.</li>\n</ul>\n<p>PoultryPro records feed purchases and the feed issued to each batch, so you can compare consumption between flocks and houses. See <a href=\"/features\">features</a>.</p>','Q: How high should poultry feeders be?\nA: A common guideline is to keep the feeder lip at roughly the height of the birds\' backs, adjusting as they grow. Check your breed and equipment guides.\nQ: How can I tell if rodents are eating feed?\nA: Look for droppings, gnawed bags, burrows near the house and feed spilled around bins. Unexplained differences between feed delivered and feed used can also point to losses.\nQ: Will reducing feed waste slow growth?\nA: Not if done correctly. The aim is to stop feed being lost, not to restrict what the birds eat.','Aviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics\nUSDA APHIS – Defend the Flock biosecurity checklist | https://www.aphis.usda.gov/sites/default/files/fsc-birds-checklist-english.pdf\nFAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm','images/site/hen-cage.jpg',1,'Reducing Feed Waste on a Poultry Farm','Where poultry farms lose feed (feeder height, overfilling, storage, pests, wrong diets) and how to find and reduce feed waste without restricting the birds.','published','2026-12-13 23:58:35','2026-12-13 23:58:35','2026-12-13 19:06:35',NULL,NULL),(10,'Newcastle disease: what poultry farmers should know','newcastle-disease-what-farmers-should-know',5,'Newcastle disease is a serious, notifiable viral disease of poultry with no treatment. How it spreads, the signs to watch for, why reporting matters and how farms reduce the risk.','<p class=\"callout\"><strong>If you suspect Newcastle disease:</strong> it is a notifiable disease in many countries. Contact your veterinarian and your national animal health authority immediately. Do not move birds, eggs or equipment off the farm until you have been advised.</p>\n<p>Newcastle disease is one of the most important viral diseases of poultry worldwide. Severe forms can kill a large proportion of a flock in a short time, and outbreaks can lead to movement restrictions and trade bans. This article explains what farmers need to know. It is general information, not a diagnostic or treatment guide.</p>\n\n<h2>What causes it</h2>\n<p>Newcastle disease is caused by virulent strains of avian paramyxovirus type 1 (also called avian orthoavulavirus 1). The Merck Veterinary Manual explains that strains vary widely in how much disease they cause, from mild strains (some used in vaccines) to highly virulent strains that cause severe disease and high mortality. Chickens are highly susceptible; many other bird species can be infected.</p>\n\n<h2>How it spreads</h2>\n<p>The virus is shed in droppings and respiratory secretions of infected birds. It can spread through:</p>\n<ul>\n<li>direct contact with infected birds;</li>\n<li>contaminated equipment, vehicles, crates and egg trays;</li>\n<li>people\'s clothing, footwear and hands;</li>\n<li>contaminated feed and water;</li>\n<li>introduction of infected birds, including from live-bird markets.</li>\n</ul>\n<p>Because people and equipment can carry the virus between farms, <a href=\"/blog/biosecurity-zones-and-visitor-control\">biosecurity</a> is the first line of defence.</p>\n\n<h2>Signs to watch for</h2>\n<p>According to the Merck Veterinary Manual, signs usually appear a few days after infection (the incubation period is commonly given as 2 to 15 days) and vary greatly with the strain of virus and the immunity of the flock. They may include:</p>\n<ul>\n<li>sudden deaths, sometimes with few other signs;</li>\n<li>respiratory signs: gasping, coughing, nasal discharge;</li>\n<li>nervous signs: twisting of the neck, paralysis, circling or tremors;</li>\n<li>green, watery diarrhoea;</li>\n<li>swelling around the eyes and head;</li>\n<li>a sharp drop in egg production, and thin-shelled or misshapen eggs;</li>\n<li>reduced feed and water intake.</li>\n</ul>\n<p>Many of these signs also occur with other diseases, including <a href=\"/blog/avian-influenza-guide-for-farmers\">avian influenza</a>. Only laboratory testing can confirm the cause, which is one reason prompt reporting is essential.</p>\n\n<h2>Why there is no treatment</h2>\n<p>There is no specific treatment for Newcastle disease. In many countries, confirmed outbreaks are controlled by official measures such as culling affected flocks, cleaning and disinfection, and movement restrictions around the infected premises. These measures are decided by the authorities, not the farmer.</p>\n\n<h2>Reporting</h2>\n<p>Newcastle disease is listed by the World Organisation for Animal Health (WOAH) and is notifiable in many countries. That means you are legally required to report a suspicion to the authorities. Reporting early protects neighbouring farms and the wider industry, and may affect compensation arrangements. Keep your vet\'s and the authority\'s contact numbers somewhere everyone on the farm can find them.</p>\n\n<h2>Prevention: biosecurity</h2>\n<ul>\n<li>Control who enters the farm and the bird houses, and require clean clothing and boots.</li>\n<li>Clean and disinfect vehicles, crates and equipment before they enter.</li>\n<li>Do not bring in birds of unknown health status; isolate new birds before mixing.</li>\n<li>Keep wild birds and rodents away from birds, feed and water.</li>\n<li>Avoid contact with other poultry, including backyard flocks and live-bird markets, before entering your own houses.</li>\n</ul>\n<p>The USDA\'s Defend the Flock checklist is a practical template for these rules.</p>\n\n<h2>Prevention: vaccination</h2>\n<p>In many regions where Newcastle disease is present, vaccination is a standard part of poultry health programmes. Vaccines, schedules and methods of administration differ between countries and production systems, and vaccination policy may be set by national authorities. Agree a programme with your poultry vet. Our guide to <a href=\"/blog/why-vaccination-timing-matters\">building a vaccination programme</a> explains how to work with your vet on this, and <a href=\"/blog/vaccinating-through-drinking-water\">vaccinating through drinking water</a> covers one common method.</p>\n<p>Vaccination reduces disease and losses but does not replace biosecurity: vaccinated birds may still become infected and shed virus.</p>\n\n<h2>Backyard flocks, markets and neighbours</h2>\n<p>Newcastle disease often circulates in village and backyard flocks, and in live-bird markets, in regions where it is endemic. Commercial farms near such flocks face a higher risk. Staff who keep their own birds at home can carry the virus on their clothes and hands. Many commercial farms therefore ask staff not to keep poultry at home, or to follow strict changing and washing rules before work.</p>\n<p>Visits to live-bird markets, other farms or slaughterhouses are a significant risk. Anyone who has been to such places should shower and change clothes before entering your bird houses, and many farms require a waiting period. Vehicles and crates returning from markets should never enter the farm without cleaning and disinfection.</p>\n<p>Talking to neighbouring farmers about disease reporting and vaccination can help the whole area. Disease does not respect farm boundaries, and an outbreak on one farm affects movement and trade for others nearby.</p>\n\n<h2>Records that help</h2>\n<p>Daily records of mortality, feed and water intake, and egg production help you notice a problem early. A sudden rise in deaths or a sharp fall in water intake or egg production should trigger a call to your vet. Vaccination records also help investigators understand what has happened. See <a href=\"/blog/poultry-farm-record-keeping\">record keeping</a>.</p>','Q: Can Newcastle disease be treated?\nA: No. There is no specific treatment. Control relies on biosecurity, vaccination where used, and official measures when outbreaks occur.\nQ: Do I have to report Newcastle disease?\nA: In many countries, yes. It is a notifiable disease, so a suspicion must be reported to the national animal health authority. Contact your vet immediately.\nQ: Does vaccination prevent all infection?\nA: No. Vaccination reduces disease and losses, but vaccinated birds can still be infected. Biosecurity is still essential.','Merck Veterinary Manual – Newcastle disease in poultry | https://www.merckvetmanual.com/poultry/newcastle-disease-and-other-paramyxovirus-infections/newcastle-disease-in-poultry\nUSDA APHIS – Defend the Flock biosecurity checklist | https://www.aphis.usda.gov/sites/default/files/fsc-birds-checklist-english.pdf\nUSDA APHIS – Defend the Flock resources | https://www.aphis.usda.gov/livestock-poultry-disease/avian/defend-the-flock/resources','images/site/hen-closeup.jpg',1,'Newcastle Disease in Poultry: A Farmer’s Guide','An overview of Newcastle disease in poultry for farmers: how it spreads, signs to watch for, why it must be reported, and how biosecurity and vaccination reduce risk.','published','2026-12-13 23:57:35','2026-12-13 23:57:35','2026-12-13 19:06:35',NULL,NULL),(11,'Coccidiosis in poultry: causes, signs and prevention','coccidiosis-in-poultry',5,'Coccidiosis is one of the most common intestinal diseases of poultry. Why litter moisture matters, the signs to look for, and how farms work with their vet to prevent it.','<p>Coccidiosis is one of the most widespread diseases in poultry production. It is caused by microscopic parasites that damage the lining of the intestine, reducing the bird\'s ability to absorb nutrients. Severe outbreaks can kill birds, but even mild infections that go unnoticed can reduce growth and worsen feed conversion. This guide explains the disease in general terms; diagnosis and control programmes should always be agreed with your veterinarian.</p>\n\n<h2>What causes coccidiosis</h2>\n<p>The disease is caused by protozoan parasites of the genus <em>Eimeria</em>. The Merck Veterinary Manual describes several species that infect chickens, each affecting a different part of the intestine and varying in how much damage it causes. The parasites are host-specific: the species that infect chickens do not infect turkeys, and vice versa.</p>\n\n<h2>How it spreads</h2>\n<p>Infected birds pass the parasite in their droppings in a form called an oocyst. In the litter, oocysts mature (\"sporulate\") and become infective, a process that is favoured by warmth and moisture. Birds then pick them up by pecking at litter. Oocysts are tough and can survive for long periods in the environment, and they are spread on boots, equipment and by insects and rodents.</p>\n<p>Because almost every poultry house contains some oocysts, the aim of control is not usually complete elimination but keeping infection at a level where birds develop immunity without suffering disease.</p>\n\n<h2>Why litter moisture matters</h2>\n<p>Wet litter provides ideal conditions for oocysts to sporulate. Leaking drinkers, poor ventilation, high stocking density and digestive upsets that cause wet droppings all increase the risk. Good litter management is one of the most effective ways to reduce coccidiosis pressure:</p>\n<ul>\n<li>Fix leaking drinkers quickly and keep drinker height and pressure correct.</li>\n<li>Ventilate to remove moisture, including in cold weather. See <a href=\"/blog/poultry-house-ventilation-basics\">ventilation basics</a>.</li>\n<li>Remove or replace wet, caked litter.</li>\n<li>Avoid overcrowding.</li>\n</ul>\n\n<h2>Signs to look for</h2>\n<p>Signs depend on the species of parasite and the severity of infection. They may include:</p>\n<ul>\n<li>reduced growth and poor feed conversion, sometimes with no other visible signs;</li>\n<li>birds that are hunched, with ruffled feathers, and reluctant to move;</li>\n<li>diarrhoea, which may be watery, mucoid or contain blood;</li>\n<li>reduced feed and water intake;</li>\n<li>increased mortality in severe cases;</li>\n<li>poor pigmentation in birds where skin colour matters.</li>\n</ul>\n<p>Mild, \"subclinical\" coccidiosis is economically important because it is easy to miss. Rising <a href=\"/blog/broiler-growth-targets-and-fcr\">FCR</a> without an obvious cause is a reason to ask your vet to check.</p>\n\n<h2>Diagnosis</h2>\n<p>Your vet can diagnose coccidiosis by examining the intestines of affected birds for characteristic lesions and by looking at intestinal scrapings or droppings under a microscope. Lesion scoring on a sample of birds is used on many farms to monitor control programmes over time. Coccidiosis can also predispose birds to other intestinal problems, such as necrotic enteritis, which your vet will consider.</p>\n\n<h2>Prevention</h2>\n<p>Control programmes in commercial poultry generally use one or more of the following, decided with the farm\'s veterinarian and nutritionist:</p>\n<ul>\n<li><strong>Anticoccidial feed additives</strong>, used according to local regulations, often in rotation or \"shuttle\" programmes to slow the development of resistance.</li>\n<li><strong>Vaccination</strong> with live coccidiosis vaccines, which expose young birds to controlled numbers of parasites so they develop immunity.</li>\n<li><strong>Management</strong>: litter quality, ventilation, stocking density and hygiene.</li>\n</ul>\n<p>The choice depends on the type of bird, the production system, market requirements (for example, some markets restrict certain additives) and the law in your country. Because some feed additives and vaccines must not be used together, it is important that your vet and feed supplier know your full programme.</p>\n<p>Do not use treatments without veterinary advice. Medicines for poultry are regulated, doses and withdrawal periods differ by product and country, and incorrect use can lead to residues in meat or eggs and to resistance.</p>\n\n<h2>Between flocks</h2>\n<p>Thorough cleaning between flocks reduces the number of oocysts waiting for the next flock, but oocysts are resistant to many common disinfectants. Removing litter and organic matter is essential; ask your vet about effective cleaning products and methods.</p>\n\n<h2>Coccidiosis vaccines and management</h2>\n<p>Where live coccidiosis vaccines are used, they work by giving young birds a controlled, low dose of parasites so immunity develops early. The vaccine parasites go through their life cycle in the bird and are shed into the litter, where they are picked up again. This \"recycling\" is part of how immunity builds, which means litter conditions matter: litter that is too dry or too wet can affect how well the programme works. Vaccine manufacturers give guidance on brooding and litter management for vaccinated flocks.</p>\n<p>Some feed additives are not compatible with coccidiosis vaccines, so the feed mill must know when vaccinated chicks are placed. Clear communication between the hatchery, the vet, the feed supplier and the farm is part of a successful programme. Record the vaccine or programme used for each flock, so that results can be compared over time.</p>\n\n<h2>Recording and monitoring</h2>\n<p>Keep records of mortality, weights, FCR, litter condition, the anticoccidial programme or vaccine used and any veterinary findings. Over several flocks these records show whether your programme is working. See <a href=\"/blog/poultry-farm-record-keeping\">record keeping</a>.</p>','Q: Can coccidiosis be eliminated from a farm?\nA: Usually not completely, because oocysts are very hardy and widespread. Control aims to keep infection low enough for birds to build immunity without disease.\nQ: Why is wet litter a risk?\nA: Warmth and moisture help oocysts in the litter become infective, so wet litter increases the number of infective parasites birds are exposed to.\nQ: Should I treat birds myself if I see bloody droppings?\nA: Contact your vet. Bloody droppings can have several causes, and poultry medicines are regulated, with withdrawal periods that differ by product and country.','Merck Veterinary Manual – Overview of coccidiosis in poultry | https://www.merckvetmanual.com/poultry/coccidiosis/overview-of-coccidiosis-in-poultry\nMississippi State University Extension – Minimum ventilation can challenge broilers | https://extension.msstate.edu/publications/minimum-ventilation-can-challenge-broilers\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/broiler-flock.jpg',1,'Coccidiosis in Poultry: Causes, Signs and Prevention','An overview of coccidiosis in chickens: the Eimeria parasite, how it spreads through litter, signs to watch for, the cost of mild cases and prevention through litter management and vet-led programmes.','published','2026-12-13 23:56:35','2026-12-13 23:56:35','2026-12-13 19:06:35',NULL,NULL),(12,'Avian influenza (bird flu): a guide for poultry farmers','avian-influenza-guide-for-farmers',5,'Avian influenza is a notifiable disease that can devastate flocks and trigger movement restrictions. What it is, how it reaches farms, the signs to report, and the biosecurity measures that reduce risk.','<p class=\"callout\"><strong>If you suspect avian influenza:</strong> it is notifiable in many countries, including the UK and USA. Report it immediately to your national animal health authority and contact your vet. Do not move birds, eggs, manure or equipment off the farm.</p>\n<p>Avian influenza, often called bird flu, is a viral disease that affects poultry and wild birds. Highly pathogenic strains can kill most of a flock within days and lead to culling, movement restrictions and loss of export markets. This guide explains what farmers need to know, drawing on guidance from the World Organisation for Animal Health (WOAH), the UK government and the US Department of Agriculture.</p>\n\n<h2>What avian influenza is</h2>\n<p>Avian influenza is caused by influenza A viruses. WOAH describes two broad categories based on the severity of disease in chickens:</p>\n<ul>\n<li><strong>Highly pathogenic avian influenza (HPAI)</strong> causes severe disease and high mortality.</li>\n<li><strong>Low pathogenicity avian influenza (LPAI)</strong> often causes mild or no signs, but some strains can mutate into highly pathogenic forms.</li>\n</ul>\n<p>Both may be notifiable depending on the strain and the country.</p>\n\n<h2>How it reaches farms</h2>\n<p>Wild birds, particularly waterfowl such as ducks, geese and gulls, are a major source of the virus. They may carry it without showing signs and shed it in their droppings. The virus then reaches poultry through:</p>\n<ul>\n<li>direct contact with wild birds, for example on outdoor ranges;</li>\n<li>contaminated water, feed or bedding;</li>\n<li>people, vehicles and equipment that have been in contact with contaminated material;</li>\n<li>movement of infected birds or products.</li>\n</ul>\n<p>Outbreak risk often rises in seasons when migratory birds are present. National authorities may introduce housing orders or additional biosecurity requirements during high-risk periods; check your government\'s current guidance regularly.</p>\n\n<h2>Signs to look for</h2>\n<p>The UK government\'s guidance on clinical signs lists signs that may include:</p>\n<ul>\n<li>sudden and rapid increase in deaths;</li>\n<li>swollen head, and blue discolouration of the comb, wattles and legs;</li>\n<li>lack of energy and appetite;</li>\n<li>a sharp drop in egg production, or soft-shelled and misshapen eggs;</li>\n<li>diarrhoea;</li>\n<li>breathing difficulty, coughing and sneezing;</li>\n<li>nervous signs such as tremors or lack of coordination.</li>\n</ul>\n<p>Signs can vary between species: ducks and geese may show few signs. Many signs overlap with other diseases such as <a href=\"/blog/newcastle-disease-what-farmers-should-know\">Newcastle disease</a>, which is why reporting and laboratory testing matter.</p>\n\n<h2>Reporting</h2>\n<p>In the UK, government guidance states that you must report suspicion of avian influenza in poultry or other captive birds immediately. Similar duties exist in many countries. Once reported, officials will investigate and decide on next steps. Do not wait to \"see if it gets better\". Fast reporting limits spread to neighbouring farms.</p>\n\n<h2>Biosecurity measures</h2>\n<p>The USDA\'s Defend the Flock programme and the UK government\'s guidance focus on keeping the virus away from birds. Key measures include:</p>\n<h3>Keep wild birds away</h3>\n<ul>\n<li>Prevent wild birds from accessing poultry, feed and water.</li>\n<li>Cover feed and water, clean up spilt feed and repair holes in buildings.</li>\n<li>Avoid ponds and standing water on or near ranges where possible.</li>\n</ul>\n<p>See <a href=\"/blog/rodent-and-wild-bird-control\">rodent and wild bird control</a>.</p>\n<h3>Control people and vehicles</h3>\n<ul>\n<li>Limit visitors to essential people, and keep a visitor log.</li>\n<li>Provide clean boots and clothing, or disposable covers, for each house.</li>\n<li>Clean and disinfect vehicles and equipment entering the farm.</li>\n</ul>\n<p>See <a href=\"/blog/biosecurity-zones-and-visitor-control\">biosecurity zones and visitor control</a>.</p>\n<h3>Watch and record</h3>\n<p>Check birds at least daily and record mortality, feed and water intake, and egg production. A sudden rise in deaths or fall in water intake or production should trigger a call to your vet.</p>\n\n<h2>Human health</h2>\n<p>Some avian influenza viruses can infect people, usually after close contact with infected birds or contaminated environments. Public health agencies advise wearing appropriate protective equipment when handling sick or dead birds and following official guidance during outbreaks. If you feel unwell after contact with sick birds, contact a health professional and mention the exposure.</p>\n\n<h2>Vaccination</h2>\n<p>Vaccination against avian influenza is used in some countries and not permitted or not routinely used in others, often because of trade and surveillance considerations. Policy is set by national authorities. Do not assume vaccination is available or appropriate on your farm; ask your vet and the authorities.</p>\n\n<h2>Free-range and outdoor flocks</h2>\n<p>Birds with outdoor access are more exposed to wild birds. Practical steps include fencing ponds or draining standing water on ranges, feeding and watering birds indoors, and keeping the area around house entrances clean and free of wild bird droppings. During periods of high risk, authorities in some countries require all poultry to be housed or kept separate from wild birds; these rules apply to small flocks as well as commercial farms.</p>\n<p>Plan in advance how you would house your birds if required: is there enough space, ventilation and enrichment to keep them indoors for weeks? Many farmers find it helpful to prepare a housing plan before the risk season starts, rather than reacting when an order is announced.</p>\n\n<h2>Being prepared</h2>\n<ul>\n<li>Keep emergency contact numbers on display.</li>\n<li>Know where your birds are, how many there are and where they came from (registration and movement records).</li>\n<li>Have a written biosecurity plan and make sure everyone on the farm follows it.</li>\n<li>Follow official updates about risk levels and housing orders.</li>\n</ul>','Q: Is avian influenza notifiable?\nA: In many countries, including the UK and USA, yes. Report any suspicion immediately to the national animal health authority.\nQ: How do wild birds spread bird flu to farms?\nA: Wild waterfowl can carry the virus without showing signs and shed it in droppings, which can contaminate ranges, water, feed, boots and equipment.\nQ: Can people catch avian influenza from chickens?\nA: Some strains can infect people, usually after close contact with infected birds. Use protective equipment when handling sick or dead birds and follow public health advice.','WOAH – Avian influenza | https://www.woah.org/en/disease/avian-influenza/\nGOV.UK – Avian influenza (bird flu): how to spot and report the disease | https://www.gov.uk/guidance/avian-influenza-bird-flu\nGOV.UK – Avian influenza clinical signs (leaflet) | https://assets.publishing.service.gov.uk/media/67ed16b8199d1cd55b48c64c/avian-influenza-clinical-signs.pdf\nUSDA APHIS – Defend the Flock resources | https://www.aphis.usda.gov/livestock-poultry-disease/avian/defend-the-flock/resources\nUSDA APHIS – Defend the Flock: wild birds checklist | https://www.aphis.usda.gov/publications/animal_health/fs-c-birds-checklist-wildbirds.pdf','images/site/hens-fence.jpg',1,'Avian Influenza (Bird Flu): A Guide for Poultry Farmers','What poultry farmers need to know about avian influenza: high and low pathogenicity, how wild birds spread it, clinical signs, reporting duties and practical biosecurity.','published','2026-12-13 23:55:35','2026-12-13 23:55:35','2026-12-13 19:06:35',NULL,NULL),(13,'Building a poultry vaccination programme with your vet: why timing matters','why-vaccination-timing-matters',6,'A vaccination programme is not a list copied from the internet. How vets design programmes around local disease, why timing and maternal antibodies matter, and how farms handle and record vaccines.','<p>Vaccination is one of the main tools for preventing disease in poultry, but a vaccination programme only works if it is designed for the diseases present in your area, given at the right time, and handled correctly from the fridge to the bird. This guide explains the principles so you can work effectively with your veterinarian. It does not recommend specific vaccines or schedules: those depend on your country, your birds and local disease, and must come from a qualified vet.</p>\n\n<h2>Why programmes differ between farms</h2>\n<p>Two farms in different countries, or even in different districts, may need very different programmes. A vet considers:</p>\n<ul>\n<li><strong>Which diseases are present</strong> locally and how much pressure there is, including diseases such as <a href=\"/blog/newcastle-disease-what-farmers-should-know\">Newcastle disease</a>, infectious bronchitis, Gumboro (infectious bursal disease) and Marek\'s disease.</li>\n<li><strong>The type of bird</strong>: short-lived broilers need different protection from layers or breeders that live for a year or more.</li>\n<li><strong>What the hatchery has already given</strong>, as many vaccines are given at the hatchery.</li>\n<li><strong>National rules</strong>: some vaccines are restricted or require official approval; for some diseases vaccination is mandatory, for others prohibited.</li>\n<li><strong>The farm\'s history</strong> and laboratory results.</li>\n</ul>\n\n<h2>Why timing matters</h2>\n<h3>Maternal antibodies</h3>\n<p>Chicks receive antibodies from the hen through the egg yolk. These maternal antibodies protect chicks for their first days or weeks, but they can also neutralise some live vaccines given too early, so the vaccine \"takes\" poorly. As maternal antibodies decline, there is a window when chicks are less protected. Vets time vaccinations around this window, sometimes using blood tests on chicks to estimate the best timing.</p>\n<h3>Building and boosting immunity</h3>\n<p>Some programmes use a first live vaccine to prime the immune system, followed later by further doses or by inactivated (killed) vaccines to build longer-lasting protection. This is particularly important for laying and breeding birds, which must be protected before they come into lay. Our guide to <a href=\"/blog/raising-layer-pullets\">raising pullets</a> explains why most of a layer\'s programme is completed during rearing.</p>\n<h3>Interactions between vaccines</h3>\n<p>Some vaccines should not be given at the same time, or need a gap between them. Your vet will take this into account.</p>\n\n<h2>Routes of administration</h2>\n<p>Vaccines are given in different ways depending on the product:</p>\n<ul>\n<li><strong>In ovo</strong> or at day old in the hatchery;</li>\n<li><strong>Spray</strong>, often at the hatchery or on arrival;</li>\n<li><strong>Drinking water</strong>, common for mass vaccination on farm (see <a href=\"/blog/vaccinating-through-drinking-water\">vaccinating through drinking water</a>);</li>\n<li><strong>Eye drop</strong> or nasal drop, for individual birds;</li>\n<li><strong>Injection</strong>, for inactivated vaccines and some others;</li>\n<li><strong>Wing web</strong>, for certain vaccines such as fowl pox.</li>\n</ul>\n<p>Always follow the route on the product label. Giving a vaccine by the wrong route can make it ineffective or harmful.</p>\n\n<h2>Handling vaccines correctly</h2>\n<p>Many vaccine failures are caused by handling rather than the vaccine itself:</p>\n<ul>\n<li>Store vaccines at the temperature on the label and check the fridge thermometer daily.</li>\n<li>Transport vaccines in a cool box; do not leave them in a hot vehicle or in sunlight.</li>\n<li>Check the expiry date and the batch number before use.</li>\n<li>Prepare live vaccines just before use and use them within the time on the label.</li>\n<li>Dispose of empty vials and leftover vaccine as instructed.</li>\n</ul>\n\n<h2>Checking that it worked</h2>\n<p>Your vet may recommend blood tests (serology) after vaccination to check that birds responded. Results help adjust timing and methods in future flocks. Poor or uneven results may indicate a handling or administration problem.</p>\n\n<h2>Record keeping</h2>\n<p>Record for every vaccination: date, flock or house, bird age, vaccine name, batch number, expiry, route, number of birds, who gave it and any observations. These records are often required by law or by buyers, and they are essential if problems appear later. PoultryPro has a vaccination schedule with due-date alerts per batch; see <a href=\"/features\">features</a>.</p>\n\n<h2>Why vaccination sometimes appears to \"fail\"</h2>\n<p>When disease occurs in a vaccinated flock, the cause is often not the vaccine itself. Common reasons include:</p>\n<ul>\n<li>vaccine damaged by heat, light or freezing during storage or transport;</li>\n<li>live vaccine inactivated by chlorine or disinfectant in water or equipment;</li>\n<li>uneven administration, so some birds received little or no vaccine;</li>\n<li>vaccination too early, when maternal antibodies neutralised it;</li>\n<li>immunosuppression from other diseases, poor nutrition or stress;</li>\n<li>a disease strain not covered by the vaccine;</li>\n<li>overwhelming challenge because of poor biosecurity.</li>\n</ul>\n<p>Your vet can help investigate, using records of vaccine handling and administration, blood tests and laboratory diagnosis. Detailed records make this investigation far easier.</p>\n\n<h2>Questions to ask your vet</h2>\n<ul>\n<li>Which diseases are the main risks for my type of bird in this area, and why?</li>\n<li>Which vaccinations has the hatchery or rearer already given?</li>\n<li>What is the reason for each timing in the programme?</li>\n<li>How should each vaccine be stored, prepared and given on my farm?</li>\n<li>How will we check that vaccination worked, and when?</li>\n<li>What should I do if a vaccination is missed or delayed?</li>\n</ul>\n<p>Asking these questions helps you understand the programme rather than simply follow it, which makes it much easier to spot when something has gone wrong.</p>\n\n<h2>Vaccination is not a substitute for biosecurity</h2>\n<p>Vaccines reduce disease but rarely prevent all infection, and they cannot protect against every disease. Good <a href=\"/blog/biosecurity-zones-and-visitor-control\">biosecurity</a>, clean water and good management remain essential.</p>','Q: Can I copy a vaccination schedule from another farm?\nA: It is not recommended. Programmes depend on local diseases, bird type, hatchery vaccinations and national rules. Ask a poultry vet to design one for your farm.\nQ: What are maternal antibodies?\nA: Antibodies passed from the hen to the chick through the egg. They protect young chicks but can interfere with some vaccines given too early.\nQ: What should I record when vaccinating?\nA: Date, flock, age, vaccine name, batch number, expiry date, route, number of birds, who vaccinated and any observations.','Merck Veterinary Manual – Newcastle disease in poultry | https://www.merckvetmanual.com/poultry/newcastle-disease-and-other-paramyxovirus-infections/newcastle-disease-in-poultry\nMerck Veterinary Manual – Overview of coccidiosis in poultry | https://www.merckvetmanual.com/poultry/coccidiosis/overview-of-coccidiosis-in-poultry\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf','images/site/chicks-box.jpg',1,'Poultry Vaccination Programmes: Working With Your Vet','How poultry vaccination programmes are designed with a vet: local disease risk, timing and maternal antibodies, vaccine storage and handling, administration routes and record keeping.','published','2026-12-13 23:54:35','2026-12-13 23:54:35','2026-12-13 19:06:35',NULL,NULL),(14,'Vaccinating poultry through drinking water: getting the basics right','vaccinating-through-drinking-water',6,'Water vaccination can protect a whole flock quickly, but only if every bird drinks enough live vaccine. The preparation, water quality and timing points manufacturers stress.','<p>Drinking water is one of the most common ways to vaccinate large flocks. It needs little handling of birds and can reach thousands of birds in a short time. But live vaccines are fragile: chlorine, dirty lines, warm water or slow drinking can destroy much of the vaccine before birds receive it. This guide summarises the principles that vaccine manufacturers and veterinarians stress. Always follow the product label and your vet\'s instructions, which take priority over general advice.</p>\n\n<h2>The goal: every bird drinks enough, quickly</h2>\n<p>A water vaccination is successful when nearly all birds drink an adequate amount of live vaccine within the time recommended on the label, typically a relatively short period. Uneven intake leaves some birds unprotected, and a partly vaccinated flock can be a weakness in disease control.</p>\n\n<h2>Before vaccination day</h2>\n<ul>\n<li><strong>Plan with your vet</strong>: which vaccine, at what age, and whether any other treatments in the water need to stop beforehand. Elanco\'s guidance notes that farms which have recently used antibiotics or other treatments in the water should flush lines thoroughly before vaccinating.</li>\n<li><strong>Clean the lines</strong>: biofilm and residues in drinker lines can inactivate vaccine. See our <a href=\"/blog/water-quality-for-poultry\">water quality guide</a>.</li>\n<li><strong>Check the equipment</strong>: medicator or proportioner working and calibrated, or a clean tank or barrel ready for the vaccine solution.</li>\n<li><strong>Know your water use</strong>: water meter records tell you how much the flock drinks in a given time, which is needed to calculate how much vaccine solution to prepare.</li>\n</ul>\n\n<h2>Remove sanitisers</h2>\n<p>Chlorine and other sanitisers kill live vaccine viruses. Manufacturer protocols, such as those published by Zoetis, instruct that sanitisers be turned off and the lines flushed before vaccination. Many protocols also use a vaccine stabiliser, often a skimmed milk powder product or a commercial stabiliser, to neutralise residual chlorine and protect the vaccine. Use the stabiliser recommended by your vet or the vaccine manufacturer.</p>\n\n<h2>Water quality</h2>\n<p>Water used to prepare the vaccine should be clean, cool and of suitable pH. Very high or very low pH, high mineral content or metal contamination can reduce vaccine activity. Use non-metallic containers to prepare the solution.</p>\n\n<h2>Withholding water</h2>\n<p>To make sure birds drink the vaccine promptly, water is usually withheld for a short period before vaccination so birds are thirsty. The length depends on bird age and temperature; manufacturer protocols give guidance. Withholding water too long, particularly in hot weather, causes stress, so follow the recommended time.</p>\n\n<h2>Priming the lines</h2>\n<p>Before letting birds drink, the vaccine solution should reach every drinker in the line. Otherwise birds at the far end drink plain water left in the pipes first. Protocols describe \"priming\" the lines by running the solution through until it appears at the end of each line. Many vaccine stabilisers include a blue dye, which makes it easy to see when the solution has reached the drinkers.</p>\n\n<h2>During vaccination</h2>\n<ul>\n<li>Lower or raise lines to the correct height so all birds can drink comfortably.</li>\n<li>Walk through the house gently to encourage birds to move to the drinkers.</li>\n<li>Avoid vaccinating during the hottest part of the day.</li>\n<li>Do not add any other products to the water during vaccination unless your vet instructs it.</li>\n</ul>\n\n<h2>Checking intake</h2>\n<p>Where a dye is used, check the tongues and crops of a sample of birds from different parts of the house after vaccination. Stained tongues indicate birds that drank the solution. Manufacturer guidance often suggests a target percentage of stained birds; a low percentage suggests problems with water withholding, line priming or drinker access.</p>\n\n<h2>After vaccination</h2>\n<ul>\n<li>Do not restart sanitisers until the time recommended in the protocol has passed.</li>\n<li>Restore normal water supply as soon as the vaccine is consumed.</li>\n<li>Record the vaccination (see below).</li>\n<li>Watch birds for any reaction and report concerns to your vet.</li>\n</ul>\n\n<h2>Calculating the vaccine solution</h2>\n<p>The volume of vaccine solution should be roughly what the flock will drink within the time recommended on the label. Using your water meter records, look at how much the flock drank over a comparable period on previous days, at the same time of day. Too much solution and the vaccine sits in the lines losing potency; too little and some birds miss out.</p>\n<p>Prepare the stabiliser in the water first, according to the product instructions, and only then add the vaccine. Open vials under water to avoid losing vaccine, and rinse each vial in the solution. Keep the prepared solution out of direct sunlight and use it promptly.</p>\n<p>Write down the calculation and the actual volumes used. If the flock drinks the solution much faster or slower than expected, note it; this information helps refine future vaccinations.</p>\n\n<h2>Records</h2>\n<p>Record the date, flock, age, vaccine name, batch, expiry, quantity of water used, time taken for consumption, percentage of stained birds and the person responsible. These details help your vet interpret any later disease or blood-test results. See <a href=\"/blog/why-vaccination-timing-matters\">building a vaccination programme with your vet</a>.</p>','Q: Why must chlorine be turned off before water vaccination?\nA: Chlorine and other sanitisers kill live vaccine viruses. They should be stopped and lines flushed before vaccination, as described in manufacturer protocols.\nQ: What is the blue dye used for?\nA: Dyes in some stabilisers show when the vaccine solution has reached all drinkers and, by staining tongues, which birds drank it.\nQ: How long should water be withheld before vaccination?\nA: It depends on bird age and weather. Follow the manufacturer\'s protocol and your vet\'s advice, and avoid long withholding in hot weather.','Zoetis – Protocol for live vaccination via drinking water | https://www.zoetisus.com/content/_assets/docs/Poultry/Vaccine-Administration/Protocol-for-Live-Vaccination-via-Drinking-Water.pdf\nElanco – Best practices: water vaccination | https://farmanimal.elanco.com/us/poultry/article/best-practices-water-vaccination\nVet Times – Commercial chicken vaccination part 2: drinking water administration | https://www.vettimes.co.uk/app/uploads/wp-post-to-pdf-enhanced-cache/1/commercial-chicken-vaccination-part-2-drinking-water-administration.pdf\nMississippi State University Extension – Water quality critical to broiler performance | https://extension.msstate.edu/publications/water-quality-critical-broiler-performance','images/site/chicks-brooder.jpg',1,'Drinking Water Vaccination for Poultry: Best Practice','Principles of drinking water vaccination in poultry: preparing lines, removing sanitisers, water quality, withholding water, stabilisers and dyes, and checking that birds drank.','published','2026-12-13 23:53:35','2026-12-13 23:53:35','2026-12-13 19:06:35',NULL,NULL),(15,'Poultry farm biosecurity: zones, visitors and daily routines','biosecurity-zones-and-visitor-control',7,'Biosecurity is a set of habits that keep disease off the farm and stop it spreading between houses. How to set up clean and dirty zones, manage visitors and vehicles, and make the rules stick.','<p>Biosecurity means the measures that stop disease getting onto a farm and stop it spreading once there. For serious diseases such as <a href=\"/blog/avian-influenza-guide-for-farmers\">avian influenza</a> and <a href=\"/blog/newcastle-disease-what-farmers-should-know\">Newcastle disease</a>, it is the most important line of defence. It does not have to be expensive; it depends mostly on clear rules and consistent habits. This guide draws on the US Department of Agriculture\'s Defend the Flock materials and UK government guidance.</p>\n\n<h2>Think in zones</h2>\n<p>A simple way to organise biosecurity is to divide the farm into zones:</p>\n<ul>\n<li><strong>Public or outer zone</strong>: roads, parking and the farm office. Visitors and vehicles may reach this area.</li>\n<li><strong>Controlled zone</strong>: the area inside the farm boundary around the bird houses. Access is restricted.</li>\n<li><strong>Bird zone (clean zone)</strong>: inside the houses, where birds live. Only essential people enter, and only after following entry procedures.</li>\n</ul>\n<p>The boundary into the bird zone is sometimes called the \"line of separation\". Defend the Flock materials describe this line as the point where people must change footwear and clothing or put on protective covers before entering. Mark it clearly, for example with a painted line, a bench or a door.</p>\n\n<h2>Entering the bird zone</h2>\n<p>At every house entrance:</p>\n<ul>\n<li>Change into house-specific boots, or use disposable boot covers, at the line of separation.</li>\n<li>Wear clean clothing or coveralls kept for that house.</li>\n<li>Wash or sanitise hands.</li>\n<li>Use a boot dip only as an addition, not a substitute: dips work only if boots are first cleaned of manure and the disinfectant is kept fresh.</li>\n</ul>\n<p>Visit young birds before older birds, and healthy houses before houses with sick birds, so disease is not carried from higher-risk to lower-risk birds.</p>\n\n<h2>Visitors</h2>\n<ul>\n<li>Allow only essential visitors into the controlled and bird zones.</li>\n<li>Keep a visitor log: name, date, company, purpose and when they last had contact with other poultry.</li>\n<li>Ask visitors whether they have been on another poultry farm recently; many farms ask for a period without poultry contact before entry.</li>\n<li>Provide protective clothing and boots, and make sure visitors follow the same entry procedures as staff.</li>\n<li>Put a sign at the farm entrance explaining the rules and who to contact.</li>\n</ul>\n\n<h2>Vehicles and equipment</h2>\n<p>Vehicles that visit many farms, such as feed lorries, bird catchers and dead-bird collectors, are a known risk. Where possible:</p>\n<ul>\n<li>keep vehicles outside the controlled zone, or route them away from houses;</li>\n<li>clean and disinfect wheels and wheel arches on entry;</li>\n<li>place feed bins so they can be filled from outside the controlled zone;</li>\n<li>avoid sharing equipment such as crates, egg trays or tools with other farms; if unavoidable, clean and disinfect before entry.</li>\n</ul>\n\n<h2>Dead birds and waste</h2>\n<p>Collect dead birds at least daily and store them in a covered container away from the houses until disposal by an approved method. Disposal rules vary by country. Place the collection point at the edge of the farm so collection vehicles do not need to enter the controlled zone. Record the number of dead birds daily; this is also an early warning of disease.</p>\n\n<h2>Wild birds, rodents and insects</h2>\n<p>Pests carry disease between farms and between houses. Keep them out of houses and away from feed and water. Our guide to <a href=\"/blog/rodent-and-wild-bird-control\">rodent and wild bird control</a> covers this in detail.</p>\n\n<h2>New birds</h2>\n<p>Buy birds from reputable sources with known health status. For farms that add birds to existing flocks (more common on small farms), isolate new birds for a period before mixing them. \"All-in, all-out\" management, where each house is filled with birds of one age and emptied completely before cleaning, makes biosecurity much easier.</p>\n\n<h2>Cleaning between flocks</h2>\n<ol>\n<li>Remove all birds, litter and manure.</li>\n<li>Dry clean: remove dust and organic matter from all surfaces.</li>\n<li>Wash with detergent.</li>\n<li>Disinfect with a product suitable for the diseases of concern, following the label.</li>\n<li>Allow to dry, and leave the house empty for a period before restocking.</li>\n</ol>\n\n<h2>Biosecurity on small farms</h2>\n<p>Small farms often cannot afford changing rooms and wheel washes, but the principles still apply and many measures cost little:</p>\n<ul>\n<li>a dedicated pair of boots and a coat kept at the shed door, used only inside;</li>\n<li>a bucket and brush to clean boots, and a hand sanitiser at the entrance;</li>\n<li>a simple sign asking visitors not to enter bird areas without permission;</li>\n<li>a notebook for visitors and deliveries;</li>\n<li>a closed container for dead birds, away from the shed.</li>\n</ul>\n<p>The biggest risk on many small farms is contact with other birds: neighbours\' flocks, markets, or birds bought without knowing their health status. Simple rules on these contacts often achieve more than expensive equipment.</p>\n\n<h2>Reviewing your biosecurity</h2>\n<p>Review your biosecurity plan at least once a year and whenever risk changes, for example when a disease is reported in your region or when the farm layout, staff or suppliers change. Walk the farm as if you were the disease: how could it arrive, and where would it be stopped? Note any weak points and fix the most important first.</p>\n\n<h2>Making the rules stick</h2>\n<p>Biosecurity fails when people take shortcuts. Write down the rules, train every worker, explain <em>why</em> each rule exists, make it easy to comply (boots and clothing at every door), and check regularly. The Defend the Flock checklist is a useful self-assessment tool.</p>','Q: What is a line of separation?\nA: A clearly marked boundary at the entry to the bird area, where people change into dedicated boots and clothing before entering.\nQ: Are footbaths enough?\nA: No. Footbaths only work if boots are cleaned of manure first and the disinfectant is kept fresh. Changing to house-specific boots is more reliable.\nQ: In what order should I visit houses?\nA: Visit younger birds before older birds, and healthy flocks before any flock that is sick.','USDA APHIS – Defend the Flock biosecurity checklist | https://www.aphis.usda.gov/sites/default/files/fsc-birds-checklist-english.pdf\nUSDA APHIS – Defend the Flock resources | https://www.aphis.usda.gov/livestock-poultry-disease/avian/defend-the-flock/resources\nGOV.UK – Avian influenza (bird flu): how to spot and report the disease | https://www.gov.uk/guidance/avian-influenza-bird-flu\nFAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm','images/site/hero-shed.jpg',1,'Poultry Farm Biosecurity: Zones and Visitor Control','Practical poultry biosecurity: setting up a line of separation, managing visitors and vehicles, footwear and clothing, equipment, dead bird disposal and training staff.','published','2026-12-13 23:52:35','2026-12-13 23:52:35','2026-12-13 19:06:35',NULL,NULL),(16,'Rodent and wild bird control on poultry farms','rodent-and-wild-bird-control',7,'Rats, mice and wild birds eat feed, damage buildings and carry disease between farms. How to make houses and feed stores less attractive, monitor activity and keep wild birds away from flocks.','<p>Rodents and wild birds are among the most common ways disease reaches poultry. Rats and mice can carry bacteria such as <em>Salmonella</em> and move contamination between houses; wild waterfowl are a major source of <a href=\"/blog/avian-influenza-guide-for-farmers\">avian influenza</a>. Pests also eat and spoil feed, damage insulation and wiring, and stress birds. The USDA\'s Defend the Flock programme lists pest control as a core part of biosecurity. This guide covers the practical steps.</p>\n\n<h2>Why pests are attracted to poultry farms</h2>\n<p>Poultry farms offer everything pests need: food (feed and spilt feed), water, warmth and shelter. Control starts by removing as many of these as possible, then preventing entry, then reducing the population that remains.</p>\n\n<h2>Remove food and water</h2>\n<ul>\n<li>Clean up spilt feed around bins, augers and house entrances promptly.</li>\n<li>Store bagged feed in sealed, rodent-proof containers or rooms, off the floor.</li>\n<li>Repair leaking feed bins and drinker lines.</li>\n<li>Remove standing water near houses and avoid open water troughs that wild birds can reach.</li>\n<li>Keep dead birds in covered containers until disposal.</li>\n</ul>\n<p>Our guide to <a href=\"/blog/cutting-feed-waste-without-cutting-growth\">reducing feed waste</a> explains how much feed can be lost to pests.</p>\n\n<h2>Remove shelter</h2>\n<ul>\n<li>Keep a strip of short grass or gravel around each house. Rodents avoid crossing open ground where predators can see them.</li>\n<li>Remove rubbish, unused equipment and piles of material near houses.</li>\n<li>Trim vegetation away from walls.</li>\n</ul>\n\n<h2>Proof the buildings</h2>\n<ul>\n<li>Seal holes and gaps in walls, roofs and around pipes. Mice can enter through very small gaps.</li>\n<li>Fit tight-closing doors and check them regularly.</li>\n<li>Use mesh on air inlets and openings where possible to keep wild birds out, while maintaining ventilation.</li>\n<li>Repair damaged insulation, which rodents use for nesting.</li>\n</ul>\n\n<h2>Monitor activity</h2>\n<p>Check regularly for signs of rodents: droppings, gnawing, burrows, runs along walls, and damaged feed bags. Monitoring stations (bait or tracking stations that show whether rodents are feeding) help show where activity is highest and whether control is working. Record what you find, by house and date, so you can see trends.</p>\n\n<h2>Reducing rodent populations</h2>\n<p>Where rodents are present, traps and rodenticides are commonly used. Rodenticides are toxic and regulated in many countries, and must be used only according to the label and local law. They can harm children, pets, wildlife and the poultry themselves if misused. Many farms use a professional pest control company, which brings expertise and keeps documented records, often required by egg and meat buyers.</p>\n<ul>\n<li>Use tamper-resistant bait stations, placed where birds cannot reach them.</li>\n<li>Follow label instructions on placement and checking.</li>\n<li>Record bait station locations and checks.</li>\n<li>Remove dead rodents promptly.</li>\n</ul>\n\n<h2>Wild birds</h2>\n<p>Defend the Flock\'s wild bird checklist focuses on keeping wild birds away from poultry, feed and water:</p>\n<ul>\n<li>Keep wild birds out of houses with netting and by closing gaps.</li>\n<li>Do not feed or attract wild birds near the farm.</li>\n<li>Cover feed and clean up spills, which draw wild birds as well as rodents.</li>\n<li>On free-range farms, avoid ponds and standing water on ranges, as these attract waterfowl. During high-risk periods, authorities may require birds to be housed.</li>\n<li>Prevent wild bird droppings from contaminating bedding stored outside.</li>\n</ul>\n\n<h2>Insects</h2>\n<p>Flies and litter beetles can also carry disease and, in the case of beetles, damage insulation. Good litter management, manure handling and cleaning between flocks keep insect numbers down; your vet or pest control provider can advise on further control.</p>\n\n<h2>Timing pest control around the flock cycle</h2>\n<p>The period when a house is empty between flocks is a valuable opportunity. When birds and feed are removed, rodents living in the house lose their food supply and are more likely to take bait or enter traps. Many pest control programmes increase effort at depopulation, before cleaning starts, so rodents do not simply move into neighbouring houses or feed stores.</p>\n<p>The empty period is also the best time to repair holes, replace damaged insulation, seal gaps around pipes and doors, and check mesh on inlets. Note repairs in your records so you can see whether pest activity falls in the next flock.</p>\n<p>Throughout the flock, keep monitoring. A sudden increase in activity may follow a nearby harvest, a change in the weather, or a new source of food such as a feed spill, and responding quickly stops a small problem growing.</p>\n\n<h2>Keeping pest control records</h2>\n<p>Record the location of every bait station or trap on a simple farm map, the date of each check, what was found, and any product used. Many buyers and assurance schemes ask to see these records, and they show whether activity is rising or falling over time. If you use a contractor, keep copies of their visit reports alongside your own checks.</p>\n<p>Include wild bird observations, too: species seen near houses, nesting in buildings, or gatherings on nearby water. These notes are useful when authorities raise risk levels for avian influenza.</p>\n\n<h2>Make it a routine</h2>\n<p>Pest control works best as a weekly routine rather than a reaction to a problem. Assign responsibility, use a checklist, and record checks. Combine it with the wider biosecurity rules in our guide to <a href=\"/blog/biosecurity-zones-and-visitor-control\">biosecurity zones and visitor control</a>.</p>','Q: Why are rodents a disease risk for poultry?\nA: Rodents can carry bacteria such as Salmonella and move contamination between houses and farms, as well as eating and spoiling feed.\nQ: Is it safe to use rat poison near poultry?\nA: Rodenticides are toxic and regulated. Use them only according to the label and local law, in tamper-resistant stations that birds and other animals cannot reach, or use a professional pest controller.\nQ: How do I keep wild birds out of poultry houses?\nA: Close gaps, use mesh on openings, keep doors closed, cover feed and water, and remove spilt feed that attracts them.','USDA APHIS – Defend the Flock: wild birds checklist | https://www.aphis.usda.gov/publications/animal_health/fs-c-birds-checklist-wildbirds.pdf\nUSDA APHIS – Defend the Flock biosecurity checklist | https://www.aphis.usda.gov/sites/default/files/fsc-birds-checklist-english.pdf\nGOV.UK – Avian influenza (bird flu): how to spot and report the disease | https://www.gov.uk/guidance/avian-influenza-bird-flu','images/site/hen-yard.jpg',1,'Rodent and Wild Bird Control for Poultry Farms','How poultry farms control rodents and wild birds: removing food and shelter, proofing buildings, monitoring activity, managing water and ranges, and using professional pest control safely.','published','2026-12-13 23:51:35','2026-12-13 23:51:35','2026-12-13 19:06:35',NULL,NULL),(17,'Egg quality: what affects shells, whites and yolks','what-buyers-look-for-in-table-eggs',8,'Buyers judge eggs on shell, size, cleanliness and freshness. What “egg quality” means, how it is measured, and the farm factors that affect shells, albumen and yolks.','<p>For a layer farm, the eggs a buyer rejects are lost income, even though the hen ate the feed and the farm paid for the labour. Understanding what \"egg quality\" means, and what affects it, helps reduce downgrades. Egg quality is usually divided into <strong>exterior quality</strong> (the shell) and <strong>interior quality</strong> (the white and yolk). Grading systems such as the US Department of Agriculture\'s egg grading standards assess both.</p>\n\n<h2>Exterior quality: the shell</h2>\n<p>Buyers look for shells that are clean, sound (not cracked), of normal shape and texture, and with an even colour for the type of hen. Common shell defects include:</p>\n<ul>\n<li><strong>Cracks and hairline cracks</strong>: may be invisible without candling and allow bacteria to enter.</li>\n<li><strong>Thin or soft shells</strong>: break easily in handling.</li>\n<li><strong>Misshapen eggs and wrinkled shells</strong>: the University of Georgia Extension notes that under USDA standards a wrinkled egg is downgraded.</li>\n<li><strong>Calcium deposits (\"pimples\")</strong>: small spots of extra calcium; large ones affect the grade.</li>\n<li><strong>Dirty or stained shells</strong>: droppings, blood or yolk on the shell.</li>\n</ul>\n<h3>What affects shell quality</h3>\n<ul>\n<li><strong>Hen age:</strong> as hens age, eggs get larger but the amount of shell does not keep pace, so shells become thinner.</li>\n<li><strong>Calcium and nutrition:</strong> calcium, phosphorus and vitamin D supply matter; see <a href=\"/blog/poultry-feed-types-and-phases\">feed types and phases</a>.</li>\n<li><strong>Heat stress:</strong> hot birds pant, which changes blood chemistry and can reduce shell quality. See <a href=\"/blog/heat-stress-in-poultry\">heat stress</a>.</li>\n<li><strong>Disease:</strong> some infections, such as infectious bronchitis and <a href=\"/blog/newcastle-disease-what-farmers-should-know\">Newcastle disease</a>, cause thin, misshapen or wrinkled shells.</li>\n<li><strong>Water quality:</strong> high salt levels in water have been linked to shell problems. See <a href=\"/blog/water-quality-for-poultry\">water quality</a>.</li>\n<li><strong>Handling:</strong> rough collection, overfilled trays and poorly adjusted equipment crack eggs.</li>\n</ul>\n\n<h2>Interior quality: the white (albumen)</h2>\n<p>In a fresh, high-quality egg, the thick white stands up firmly around the yolk. As the egg ages, the white thins and spreads. Interior quality is often measured in <strong>Haugh units</strong>, an index that combines the height of the thick white with the weight of the egg. A higher Haugh unit value indicates a fresher, higher-quality egg. The Australian Eggs quality reference manual describes Haugh units and other measurements in detail.</p>\n<h3>What affects albumen quality</h3>\n<ul>\n<li><strong>Storage time and temperature:</strong> albumen quality declines faster at higher temperatures. Prompt cooling slows the decline. See <a href=\"/blog/egg-collection-cleaning-and-storage\">egg collection and storage</a>.</li>\n<li><strong>Hen age:</strong> older hens tend to produce eggs with lower albumen quality.</li>\n<li><strong>Disease:</strong> some infections affect albumen quality.</li>\n</ul>\n\n<h2>Interior quality: the yolk</h2>\n<p>Buyers notice yolk colour, which is mainly determined by pigments in the feed. Preferences vary between markets. Other yolk defects include a flattened yolk (a sign of age), and meat or blood spots, which are usually detected by candling and removed before sale.</p>\n\n<h2>Egg size</h2>\n<p>Egg size increases with the age of the hen. Body weight at the start of lay, the lighting programme and nutrition all affect egg size through the laying period. Many markets pay different prices for different weight grades, so it is worth knowing which sizes your buyers want. Our guide to <a href=\"/blog/lighting-programmes-for-laying-hens\">lighting programmes</a> explains how the start of lay affects early egg size.</p>\n\n<h2>Measuring quality on the farm</h2>\n<ul>\n<li><strong>Candling:</strong> shining a light through the egg reveals cracks, blood spots and air cell size.</li>\n<li><strong>Weighing:</strong> regular sampling of egg weight by flock and age.</li>\n<li><strong>Recording rejects:</strong> count cracked, dirty and misshapen eggs daily as a percentage of total production.</li>\n<li><strong>Breaking out samples:</strong> periodic checks of albumen height and yolk colour.</li>\n</ul>\n\n<h2>Reducing cracked eggs</h2>\n<p>Cracked eggs are often the largest category of rejects. Common causes, apart from thin shells, include eggs rolling too fast on cage floors or belts, hard drops at transfer points, overfilled trays, rough handling during collection and packing, and eggs left in the nest long enough to be stepped on by other hens.</p>\n<p>A practical approach is to follow the eggs. Walk the route from nest or cage to the storage room, and look at every point where eggs change direction, drop or collide. Check for worn belts, missing padding and badly adjusted rollers. Counting cracks at different points (at the nest, at the end of the belt, after packing) shows where most damage happens. Record your counts before and after each fix, so you know what made the difference.</p>\n\n<h2>Talking to buyers about quality</h2>\n<p>Ask your buyers which defects matter most to them, and what they reject. Some care most about size grading, others about shell colour, cleanliness or yolk colour. Agreeing a written specification avoids disputes, and sharing your reject records with a buyer when quality changes shows that you are managing the problem. Many buyers value a supplier who reports problems early more than one who never mentions them.</p>\n\n<h2>Use records to find causes</h2>\n<p>A sudden rise in cracked or thin-shelled eggs is a signal to check water, feed, temperature and health, and to call your vet if birds show other signs. A gradual rise with age is expected. Keeping daily records of production, rejects and grade lets you tell the difference. PoultryPro records daily egg collection, including damaged eggs, for each flock; see <a href=\"/features\">features</a>.</p>','Q: What is a Haugh unit?\nA: An index of interior egg quality combining the height of the thick white with egg weight. Higher values indicate fresher, better-quality eggs.\nQ: Why do older hens lay thinner-shelled eggs?\nA: Eggs get larger as hens age, but the amount of shell material does not increase at the same rate, so the shell becomes thinner.\nQ: What decides yolk colour?\nA: Mainly pigments in the hen\'s diet. Preferred colours vary between markets.','University of Georgia Extension – Eggshell quality (Circular 1255) | https://fieldreport.caes.uga.edu/publications/C1255/\nAustralian Eggs – Egg quality reference manual | https://www.australianeggs.org.au/assets/dms-documents/EGG-QUALITY-MANUAL-WEB.pdf\nUSDA AMS – Egg grading manual | https://www.ams.usda.gov/sites/default/files/media/Egg%20Grading%20Manual.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf','images/site/eggs-tray.jpg',1,'Egg Quality Explained: Shells, Whites and Yolks','What egg quality means for table eggs: exterior shell quality, interior albumen and yolk quality, Haugh units, grading, and the farm factors that affect each.','published','2026-12-13 23:50:35','2026-12-13 23:50:35','2026-12-13 19:06:35',NULL,NULL),(18,'Egg collection, handling and storage on the farm','egg-collection-cleaning-and-storage',8,'How often to collect, how to handle dirty eggs, why temperature control matters and what records to keep. A practical guide to keeping eggs safe and saleable from nest to buyer.','<p>Eggs start losing quality from the moment they are laid. Good collection and storage practices keep them clean, intact and fresh, and help protect consumers from food-borne illness. Food safety rules for eggs vary considerably between countries, so this guide sets out general principles and points you to official guidance. Check the regulations that apply where you sell.</p>\n\n<h2>Collect often</h2>\n<p>The longer eggs stay in the nest or on the belt, the more likely they are to be cracked, soiled or warmed. Many farms collect at least twice a day, and more often in hot weather. Frequent collection also discourages broodiness and egg eating in non-cage systems.</p>\n\n<h2>Keep eggs clean from the start</h2>\n<p>The easiest egg to sell is one that never got dirty. Clean eggs depend on:</p>\n<ul>\n<li>clean, dry nest boxes with fresh nesting material, in non-cage systems;</li>\n<li>keeping hens laying in nests rather than on the floor;</li>\n<li>well-maintained egg belts and collection equipment;</li>\n<li>good litter and manure management so hens\' feet stay clean.</li>\n</ul>\n\n<h2>Dirty and cracked eggs</h2>\n<p>Cracked and dirty eggs carry a higher risk of bacterial contamination. The UK Food Standards Agency\'s guidance for caterers advises against using eggs that are cracked or dirty. Rules on whether and how eggs may be cleaned differ greatly between countries: in some places washing table eggs is required, in others it is prohibited for certain grades because washing can damage the protective cuticle on the shell if done incorrectly. Find out the rules that apply to your market before cleaning eggs for sale.</p>\n<p>Separate cracked and dirty eggs at collection and record how many there are. A rising percentage points to a problem with nests, equipment, hen health or shell quality (see <a href=\"/blog/what-buyers-look-for-in-table-eggs\">egg quality</a>).</p>\n\n<h2>Handle gently</h2>\n<ul>\n<li>Place eggs in trays with the pointed end down and the air cell upward.</li>\n<li>Avoid overfilling trays and stacking them unevenly.</li>\n<li>Check conveyors and collection points for drops and hard edges that crack shells.</li>\n<li>Wash or sanitise hands before handling eggs.</li>\n</ul>\n\n<h2>Cool and store correctly</h2>\n<p>Interior quality declines faster at higher temperatures, so eggs should be moved to cool storage promptly after collection. Temperature rules differ by country:</p>\n<ul>\n<li>In the United States, federal rules require shell eggs packed for consumers to be stored and transported under refrigeration at an ambient temperature of no more than 45°F (about 7°C), and the FDA regulates egg safety.</li>\n<li>In the UK and EU, eggs are generally stored at a cool, constant temperature rather than refrigerated before retail, and the FSA\'s advice focuses on keeping eggs in a cool, dry place and avoiding temperature fluctuations.</li>\n</ul>\n<p>Whichever system applies, the common principle is to avoid temperature changes that cause condensation (\"sweating\") on the shell, which can help bacteria move through it.</p>\n<h3>Storage room basics</h3>\n<ul>\n<li>Clean, dry and dedicated to eggs.</li>\n<li>Protected from pests (see <a href=\"/blog/rodent-and-wild-bird-control\">rodent control</a>).</li>\n<li>Away from strong odours, which eggs can absorb.</li>\n<li>Thermometer checked and recorded daily.</li>\n<li>Stock rotated so older eggs are sold first.</li>\n</ul>\n\n<h2>Traceability and labelling</h2>\n<p>Many countries require eggs sold to shops or the public to be graded, labelled and traceable to the farm. Requirements may include a producer code, best-before date, grade and farming method. Even where not required, keeping records of production date, flock and buyer allows you to trace a problem quickly.</p>\n\n<h2>Floor eggs and nest management</h2>\n<p>In barn and free-range systems, eggs laid on the floor or range are more likely to be dirty, cracked or contaminated, and they take time to collect. Floor eggs often start when pullets first come into lay, so the period around the start of lay is critical.</p>\n<p>Encourage hens to use nests by making sure there are enough nest boxes, that they are easy to reach, that they are attractive (dim, enclosed and clean), and that there are no dark corners on the floor that hens prefer. Walk the house frequently at the start of lay, gently picking up floor eggs and moving hens that are trying to nest in corners. Collecting floor eggs promptly discourages other hens from laying in the same place.</p>\n<p>Record floor eggs separately from nest eggs. A rising number signals a problem with nests, lighting or layout that is worth addressing quickly.</p>\n\n<h2>Training staff to handle eggs</h2>\n<p>Egg handling is repetitive work, and small habits make a big difference. Show staff how to pick up and place eggs gently, how to separate cracked and dirty eggs, how to fill trays correctly and how to record counts. Explain why each step matters for food safety and income. Check periodically by counting cracks before and after collection, and share the results with the team so improvements are noticed.</p>\n\n<h2>Records to keep</h2>\n<ul>\n<li>Eggs collected per flock per day, with cracked and dirty eggs counted separately.</li>\n<li>Storage temperature checks.</li>\n<li>Eggs dispatched: date, buyer, quantity and grade.</li>\n<li>Any complaints and what was done.</li>\n</ul>\n<p>PoultryPro records daily egg collection with damaged eggs per flock and connects egg sales to customers and invoices; see <a href=\"/features\">features</a>. Our guide to <a href=\"/blog/selling-poultry-products-finding-buyers\">selling poultry products</a> covers finding and keeping buyers.</p>','Q: How often should eggs be collected?\nA: At least twice a day is common, and more often in hot weather, to reduce cracks, soiling and warming.\nQ: Should I wash dirty eggs?\nA: It depends on local rules. Some countries require washing, others restrict it for certain grades because incorrect washing can damage the shell\'s protective cuticle. Check the rules for your market.\nQ: Should eggs be refrigerated?\nA: It depends on the country. US rules require refrigeration for eggs packed for consumers, while UK and EU practice generally uses cool, constant storage. Avoid temperature changes that cause condensation.','GOV.UK (Food Standards Agency) – Advice on safe storage, handling and use of eggs for catering | https://www.gov.uk/guidance/advice-on-safe-storage-handling-and-use-of-eggs-for-catering\nUS Food and Drug Administration – Egg guidance, regulation and other information | https://www.fda.gov/eggs\nClemson Cooperative Extension – Safe handling of eggs | https://hgic.clemson.edu/factsheet/safe-handling-of-eggs/\nUSDA AMS – Egg grading manual | https://www.ams.usda.gov/sites/default/files/media/Egg%20Grading%20Manual.pdf','images/site/eggs-nest.jpg',1,'Egg Collection, Handling and Storage on the Farm','Practical guidance on collecting, handling and storing table eggs on the farm: collection frequency, dirty and cracked eggs, cooling, storage conditions, traceability and local rules.','published','2026-12-13 23:49:35','2026-12-13 23:49:35','2026-12-13 19:06:35',NULL,NULL),(19,'Poultry farm record keeping: what to record and why','poultry-farm-record-keeping',9,'Good records turn daily observations into decisions. Which records a poultry farm needs for legal compliance, flock health and profit, and how to keep them accurate without extra work.','<p>Records are the memory of a poultry farm. They show whether a flock is on track, warn of problems early, prove compliance with the law and with buyers\' requirements, and reveal whether the farm is making money. Farms that keep good records can compare flocks and learn from each one; farms that do not are left guessing. This guide explains which records matter and why.</p>\n\n<h2>Records required by law</h2>\n<p>Many countries require poultry keepers to keep certain records. Typical requirements include registration of the premises, records of bird movements on and off the farm, mortality, medicines used (with withdrawal periods), and in some cases egg production and sales. In Great Britain, for example, keepers must register their birds with the Animal and Plant Health Agency; government guidance explains how. Check with your local authority which records you must keep and for how long.</p>\n\n<h2>Flock records</h2>\n<ul>\n<li><strong>Placement:</strong> date, number of birds, source (hatchery or rearer), strain and age.</li>\n<li><strong>Daily mortality and culls:</strong> by house, with a note of the cause if known.</li>\n<li><strong>Movements:</strong> birds moved between houses, sold or sent for slaughter.</li>\n</ul>\n<p>Daily mortality is one of the most important records on the farm. A sudden rise is often the first sign of disease, and many notifiable disease alerts start with an unexplained increase in deaths.</p>\n\n<h2>Feed and water</h2>\n<ul>\n<li>Feed deliveries: date, diet, quantity, price, supplier and batch.</li>\n<li>Feed used or issued per house.</li>\n<li>Daily water meter readings per house.</li>\n</ul>\n<p>Feed and water records are needed to calculate <a href=\"/blog/broiler-growth-targets-and-fcr\">FCR</a> and cost of production. A drop in water intake is an early warning of problems (see <a href=\"/blog/water-quality-for-poultry\">water quality</a>).</p>\n\n<h2>Growth and production</h2>\n<ul>\n<li><strong>Body weights:</strong> weekly sample weights, average and uniformity, compared with breed targets.</li>\n<li><strong>Eggs:</strong> daily eggs collected per flock, with cracked, dirty and rejected eggs separately.</li>\n<li><strong>Egg weight</strong> samples for layers.</li>\n</ul>\n<p>Breed management guides, such as those from Aviagen and Hy-Line, provide targets to compare against.</p>\n\n<h2>Health and veterinary records</h2>\n<ul>\n<li>Vaccinations: date, vaccine, batch, route, number of birds, who gave it.</li>\n<li>Medicines: product, reason, dose as prescribed, dates, withdrawal period and the date birds or eggs can be sold.</li>\n<li>Vet visits, post-mortem findings and laboratory results.</li>\n<li>Observations: unusual behaviour, signs of illness.</li>\n</ul>\n<p>See <a href=\"/blog/why-vaccination-timing-matters\">building a vaccination programme</a>.</p>\n\n<h2>Environment</h2>\n<ul>\n<li>House temperature (minimum and maximum) and humidity.</li>\n<li>Lighting programme and any changes.</li>\n<li>Ventilation settings and faults.</li>\n</ul>\n\n<h2>Biosecurity</h2>\n<ul>\n<li>Visitor log.</li>\n<li>Cleaning and disinfection between flocks.</li>\n<li>Pest control checks.</li>\n</ul>\n\n<h2>Financial records</h2>\n<ul>\n<li>Every purchase: birds, feed, medicines, energy, labour, repairs.</li>\n<li>Every sale: date, customer, quantity, price, payment received.</li>\n<li>Money owed to you and money you owe.</li>\n</ul>\n<p>Without these you cannot calculate <a href=\"/blog/calculating-cost-of-production\">cost of production</a> or know which flocks made money.</p>\n\n<h2>Keeping records accurate</h2>\n<ul>\n<li><strong>Record at the time</strong>, not from memory at the end of the week.</li>\n<li><strong>Use the same method every time</strong>, for example weighing at the same time of day.</li>\n<li><strong>Make it easy:</strong> forms or apps at the point of work, not in the office.</li>\n<li><strong>Assign responsibility</strong> for each record.</li>\n<li><strong>Review weekly:</strong> a record nobody reads is not doing its job.</li>\n</ul>\n\n<h2>Turning records into weekly reviews</h2>\n<p>Records only earn their keep when someone looks at them. A short weekly review, perhaps half an hour, can cover:</p>\n<ul>\n<li>mortality for the week compared with the previous week and the breed standard;</li>\n<li>feed and water intake trends;</li>\n<li>body weight or egg production against target;</li>\n<li>upcoming tasks: vaccinations, diet changes, sales;</li>\n<li>money owed to and by the farm;</li>\n<li>any incidents, faults or concerns from staff.</li>\n</ul>\n<p>Write down the actions agreed and who is responsible, then check them at the next review. Over time this habit catches problems earlier and builds a history that makes each flock easier to manage than the last. It also gives your vet and adviser good information to work with when you ask for help.</p>\n\n<h2>Backing up and protecting records</h2>\n<p>Records are only useful if they survive. Paper records can be lost to water, fire or pests; keep them in a dry, safe place and consider photographing key pages regularly. Digital records should be backed up, ideally automatically and to a different location from the main copy. Control who can change records, and keep a log of edits, so that you can trust the data when it matters: in a disease investigation, an audit or a dispute with a buyer.</p>\n<p>Agree how long each record will be kept, in line with legal requirements, and do not destroy records that may be needed for tax or regulatory purposes.</p>\n\n<h2>Paper or software?</h2>\n<p>Paper records work, especially on small farms, but they are hard to summarise and compare. Spreadsheets help with calculations but can be error-prone when shared. Farm management software can calculate mortality rates, FCR and costs automatically and show trends across flocks. PoultryPro is one such system; see our <a href=\"/features\">features page</a> and <a href=\"/blog/using-farm-management-software\">guide to choosing farm software</a>. Whatever you choose, the value comes from recording consistently.</p>','Q: What is the most important daily record?\nA: Daily mortality by house, together with feed and water intake. Sudden changes in any of these are often the first sign of a problem.\nQ: How long should I keep poultry records?\nA: Legal requirements vary by country and record type. Check with your local animal health and tax authorities.\nQ: Do small farms need records?\nA: Yes. Registration and medicine records are often legal requirements, and even simple production and cost records show whether the farm is profitable.','GOV.UK – Poultry registration | https://www.gov.uk/guidance/poultry-registration\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf\nFAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm','images/site/hen-white.jpg',1,'Poultry Farm Record Keeping: What to Record and Why','A guide to poultry farm records: flock, mortality, feed, water, weights, eggs, health and vaccination, movements, sales and costs, with tips for keeping records accurate.','published','2026-12-13 23:48:35','2026-12-13 23:48:35','2026-12-13 19:06:35',NULL,NULL),(20,'Heat stress in poultry: signs, risks and practical prevention','heat-stress-in-poultry',9,'Birds cannot sweat, so hot weather can quickly reduce growth, egg production and survival. How to recognise heat stress, why humidity matters, and the house, water and management steps that help.','<p>Chickens do not sweat. They lose heat mainly by panting and by holding their wings away from their bodies, and both become less effective as air temperature and humidity rise. Heat stress reduces feed intake, growth and egg production, worsens shell quality and, in severe cases, kills birds. University extension services in hot-climate regions publish detailed guidance on it; this article summarises the main points.</p>\n\n<h2>When does heat become a problem?</h2>\n<p>Penn State Extension notes that heat stress can begin at around 80°F (about 27°C), with the risk rising steeply as temperatures climb. But temperature alone does not tell the whole story. Humidity matters because panting relies on evaporating moisture from the respiratory tract; in humid air, this cooling works less well. The University of Minnesota Extension stresses measuring conditions inside the house, at bird level, rather than relying on the outside forecast.</p>\n<p>Heavier birds, such as broilers close to market weight and birds in full lay, produce more heat and are more at risk. Densely stocked houses are hotter.</p>\n\n<h2>Signs of heat stress</h2>\n<ul>\n<li>Panting with an open beak.</li>\n<li>Wings held away from the body.</li>\n<li>Birds lying down, inactive, or moving away from others and towards walls or air inlets.</li>\n<li>Reduced feed intake and increased water intake.</li>\n<li>Drop in egg production and thinner shells in layers.</li>\n<li>In severe cases, collapse and death.</li>\n</ul>\n<p>Check birds more frequently during hot periods, especially in the afternoon and early evening when the house is hottest.</p>\n\n<h2>Ventilation and air movement</h2>\n<p>Moving air across birds removes heat from their bodies, a wind-chill effect. Tunnel-ventilated houses use high air speeds to achieve this. In naturally ventilated houses, open curtains and use fans to move air. Make sure:</p>\n<ul>\n<li>fans are clean and belts are tight, as dirty fans move much less air;</li>\n<li>inlets and curtains are adjusted for hot-weather mode;</li>\n<li>there are no dead spots where air does not move;</li>\n<li>backup power is available, as a ventilation failure in hot weather can be catastrophic.</li>\n</ul>\n<p>Evaporative cooling (cooling pads or fogging) can lower air temperature but adds humidity, so it must be managed carefully. See <a href=\"/blog/poultry-house-ventilation-basics\">ventilation basics</a>.</p>\n\n<h2>Water</h2>\n<p>Water is the most important tool against heat. Birds drink much more in hot weather.</p>\n<ul>\n<li>Make sure there is enough drinker space and that pressure and flow can meet peak demand.</li>\n<li>Keep water cool: shade and insulate tanks and pipes, and flush lines to bring cooler water through.</li>\n<li>Check drinker lines are working before the heat arrives.</li>\n</ul>\n<p>The University of Maryland Extension\'s checklist for broiler growers emphasises water supply. See <a href=\"/blog/water-quality-for-poultry\">water quality</a>.</p>\n\n<h2>Feeding and management</h2>\n<ul>\n<li><strong>Feeding times:</strong> digesting feed produces heat. Some farms avoid feeding during the hottest hours so birds digest feed during cooler parts of the day; ask your adviser whether this suits your system.</li>\n<li><strong>Avoid disturbance</strong> in the heat of the day: postpone handling, moving or vaccinating birds to cooler times. University of Minnesota guidance recommends delaying barn activity during hot periods.</li>\n<li><strong>Stocking density:</strong> consider placing fewer birds in houses during the hot season.</li>\n<li><strong>Catching and transport:</strong> schedule for cool times and avoid overloading crates.</li>\n<li><strong>Shade</strong> for free-range birds.</li>\n</ul>\n<p>Electrolytes or vitamin products are sometimes used in hot weather. Use them only on the advice of your vet or nutritionist, and check they are compatible with your water system.</p>\n\n<h2>Plan before the heat arrives</h2>\n<ul>\n<li>Service fans, cooling pads and generators before summer.</li>\n<li>Check alarms for temperature and power failure.</li>\n<li>Have a plan for what to do when a heatwave is forecast.</li>\n<li>Train staff to recognise heat stress signs.</li>\n</ul>\n\n<h2>Night-time recovery and heat waves</h2>\n<p>Birds recover from daytime heat during cooler nights. During a heat wave, when nights stay warm, birds have less chance to recover and the effects build up over several days. That is why mortality sometimes rises on the second or third day of a heat wave rather than the first. Keep ventilation running at full capacity in the evening and night while the house is still warm, and continue to check birds late in the day.</p>\n<p>Have a written heat-wave plan: who checks the birds and when, what equipment settings to use, where the backup generator fuel is, and when to call the vet. Brief all staff before the hot season. After each heat wave, review what happened, using the records of temperature, water, feed intake and mortality, and update the plan.</p>\n\n<h2>Equipment checks before summer</h2>\n<ul>\n<li>Clean fans, shutters and cooling pads, and check fan belts.</li>\n<li>Test the generator under load and check fuel supply.</li>\n<li>Check that temperature alarms reach a person who can respond at night.</li>\n<li>Confirm water supply and pressure at peak demand.</li>\n<li>Check curtains and inlets open fully and close properly.</li>\n</ul>\n\n<h2>Record and learn</h2>\n<p>Record house temperatures and humidity, water use, feed intake and mortality during hot periods. Comparing these with performance helps you set the right response for next season. PoultryPro lets you record daily water, feed and mortality for each batch; see <a href=\"/features\">features</a>.</p>','Q: At what temperature do chickens get heat stress?\nA: Penn State Extension notes that heat stress can begin at around 80°F (about 27°C), but humidity, bird size, stocking density and air movement all affect the risk.\nQ: Why does humidity matter?\nA: Birds cool themselves by panting, which relies on evaporation. In humid air, this works less effectively.\nQ: What is the most important thing to do in a heatwave?\nA: Make sure birds have plenty of cool water and good air movement, and avoid disturbing them during the hottest part of the day.','Penn State Extension – Hot weather management of poultry | https://extension.psu.edu/hot-weather-management-of-poultry\nUniversity of Minnesota Extension – Preventing heat stress in poultry | https://extension.umn.edu/poultry-care-and-management/preventing-heat-stress-poultry\nUniversity of Maryland Extension – Summer heat stress management for Delmarva broiler chicken growers | https://extension.umd.edu/resource/summer-heat-stress-management-delmarva-broiler-chicken-growers/\nUniversity of Tennessee Extension – Summer heat stress is detrimental to broiler chickens (D260) | https://utia.tennessee.edu/publications/wp-content/uploads/sites/269/2025/07/D260.pdf','images/site/hens-field.jpg',1,'Heat Stress in Poultry: Signs and Prevention','How heat stress affects broilers and layers, the signs to watch for, why humidity matters, and practical prevention through ventilation, water, feeding times, stocking density and planning.','published','2026-12-13 23:47:35','2026-12-13 23:47:35','2026-12-13 19:06:35',NULL,NULL),(21,'How to calculate the cost of production on a poultry farm','calculating-cost-of-production',10,'Knowing your cost per kilogram or per dozen is the only reliable way to set prices and judge whether a flock made money. A step-by-step method with a worked example you can adapt.','<p>Many poultry farmers know their selling price but not their cost of production. Without that figure, it is impossible to say whether a flock made money, to negotiate prices with confidence, or to know which changes on the farm actually pay. The Food and Agriculture Organization\'s guide to small-scale poultry production includes production economics for exactly this reason. This article shows a simple method you can adapt to your farm.</p>\n\n<h2>Step 1: List all costs for the flock</h2>\n<p>Split costs into two groups.</p>\n<h3>Variable costs (change with the number of birds)</h3>\n<ul>\n<li>Chicks or pullets</li>\n<li>Feed (usually the largest cost)</li>\n<li>Vaccines, medicines and veterinary fees</li>\n<li>Litter</li>\n<li>Heating fuel and electricity</li>\n<li>Casual labour, catching and transport</li>\n<li>Packaging (egg trays, cartons)</li>\n</ul>\n<h3>Fixed costs (paid regardless of output)</h3>\n<ul>\n<li>Permanent wages (including your own time, if you want a true picture)</li>\n<li>Rent or a share of land costs</li>\n<li>Depreciation of buildings and equipment</li>\n<li>Insurance, licences and registration</li>\n<li>Loan interest</li>\n<li>Repairs and maintenance</li>\n</ul>\n<p>Fixed costs are usually annual. Divide them between flocks according to how long each flock occupies the house.</p>\n\n<h2>Step 2: Measure the output</h2>\n<ul>\n<li><strong>Broilers:</strong> total kilograms of live weight sold (or carcass weight, if sold processed).</li>\n<li><strong>Layers:</strong> total eggs or dozens sold, plus income from spent hens at the end of lay.</li>\n</ul>\n<p>Use what was actually sold, not what was placed. Mortality, culls and rejected eggs are part of the cost.</p>\n\n<h2>Step 3: Divide cost by output</h2>\n<p><strong>Cost per kg = total cost ÷ kg sold</strong><br><strong>Cost per dozen = (total cost − income from spent hens) ÷ dozens sold</strong></p>\n\n<h2>A worked example (illustrative figures only)</h2>\n<p>Imagine a broiler crop with these costs, in any currency:</p>\n<ul>\n<li>Chicks: 1,000 × 0.50 = 500</li>\n<li>Feed: 3,200 kg × 0.40 = 1,280</li>\n<li>Vaccines and vet: 60</li>\n<li>Litter, heating and electricity: 150</li>\n<li>Labour and catching: 200</li>\n<li>Share of fixed costs for this crop: 210</li>\n<li><strong>Total: 2,400</strong></li>\n</ul>\n<p>The farm sold 950 birds at an average of 2.1 kg = 1,995 kg live weight.</p>\n<p>Cost per kg = 2,400 ÷ 1,995 = <strong>1.20 per kg</strong>.</p>\n<p>If the selling price is 1.35 per kg, the margin is 0.15 per kg, or about 300 for the crop. If the price falls to 1.15, the same crop loses money. These numbers are invented to illustrate the method; use your own figures.</p>\n\n<h2>What the result tells you</h2>\n<p>In this example feed is more than half the total cost, which is typical. That is why <a href=\"/blog/broiler-growth-targets-and-fcr\">FCR</a> and <a href=\"/blog/cutting-feed-waste-without-cutting-growth\">feed waste</a> matter so much. It also shows the effect of mortality: every bird that dies has consumed chick, feed and other costs but produced no income.</p>\n<p>Useful \"what if\" questions:</p>\n<ul>\n<li>What happens to cost per kg if FCR improves by a small amount?</li>\n<li>What if mortality falls by 1%?</li>\n<li>What if the feed price rises by 10%?</li>\n<li>At what selling price does the farm break even?</li>\n</ul>\n\n<h2>Break-even price</h2>\n<p>The break-even price is simply the cost per unit. Selling below it loses money on every unit, though in the short term a farm may accept a price that covers variable costs but not fixed costs. Knowing the figure lets you negotiate from evidence.</p>\n\n<h2>Cash flow is different from profit</h2>\n<p>A profitable flock can still create a cash shortage if costs are paid long before income arrives, or if buyers pay late. Track what customers owe you and what you owe suppliers. See <a href=\"/blog/selling-poultry-products-finding-buyers\">selling poultry products</a> for advice on payment terms.</p>\n\n<h2>Cost of production for layers</h2>\n<p>For layers the calculation covers the whole life of the flock. Include the cost of rearing (or buying) the pullets, all feed and other costs during lay, and then subtract the income from spent hens at the end. Divide by the total eggs or dozens sold over the laying period. Because the flock is kept for a long time, many farms also calculate cost per dozen each month, using that month\'s feed and other costs, to spot changes early.</p>\n<p>Feed per dozen eggs is a useful companion figure: total feed used in a period divided by dozens produced. It changes with hen age, rate of lay, feed waste and temperature, and it is often the first number to move when something goes wrong. Track it alongside hen-day production and egg weight.</p>\n<p>Remember to account for eggs that cannot be sold at full price, such as cracked, dirty or small eggs. They reduce income per hen even though their cost of production is the same.</p>\n\n<h2>Common mistakes</h2>\n<ul>\n<li>Counting feed delivered instead of feed actually used.</li>\n<li>Forgetting small costs such as litter, electricity or transport, which add up.</li>\n<li>Leaving out fixed costs and depreciation, which makes the farm look more profitable than it is.</li>\n<li>Using birds placed instead of birds or eggs sold as the output.</li>\n<li>Comparing flocks calculated in different ways.</li>\n</ul>\n<p>Write down your method once and use it every time.</p>\n\n<h2>Make it routine</h2>\n<p>Calculate cost of production for every flock, in the same way, and compare. Trends across flocks reveal more than any single figure. PoultryPro links purchases, expenses and sales to batches and produces profit and loss reports; see <a href=\"/features\">features</a>.</p>','Q: Should I include my own labour in the cost of production?\nA: For a true picture, yes. Valuing your own time shows whether the farm pays you a fair return compared with other work.\nQ: What is a break-even price?\nA: The selling price at which income exactly covers costs, which equals the cost per unit of production.\nQ: Why does mortality increase cost of production?\nA: Birds that die have already consumed chick, feed and other costs but produce nothing to sell, so the cost is spread over fewer units.','FAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm\nFAO – Decision tools for family poultry development | https://openknowledge.fao.org/items/ad038caa-8fa4-40b6-a745-1cc45c3860b7/full\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/eggs-carton.jpg',1,'Calculating Poultry Cost of Production','A step-by-step method for calculating poultry cost of production: variable and fixed costs, cost per kg of live weight and per dozen eggs, a worked example, and how to use the result.','published','2026-12-13 23:46:35','2026-12-13 23:46:35','2026-12-13 19:06:35',NULL,NULL),(22,'Selling poultry products: finding buyers and getting paid','selling-poultry-products-finding-buyers',10,'A reliable buyer is worth more than a high one-off price. Sales channels for eggs and birds, what buyers expect, how to set payment terms and the records that protect you.','<p>Producing eggs or birds is only half the business. A farm also needs buyers who will take its production reliably, at a price above cost, and pay on time. Many small farms struggle not because they cannot produce but because sales are irregular or payments are late. This guide covers the main channels and the practices that make selling more dependable.</p>\n\n<h2>Know your numbers first</h2>\n<p>Before negotiating, know your <a href=\"/blog/calculating-cost-of-production\">cost of production</a> per kilogram or per dozen. It tells you the lowest price you can accept and gives you evidence in negotiations.</p>\n\n<h2>Sales channels</h2>\n<h3>Traders and wholesalers</h3>\n<p>They buy in volume and may collect from the farm. Prices are often lower, but one buyer can take a whole flock or a regular egg volume. Agree in advance on weight, grade, price basis and payment.</p>\n<h3>Contract production</h3>\n<p>In some broiler systems, an integrator supplies chicks and feed and pays a growing fee. This reduces market and price risk but limits independence. Read contracts carefully, ideally with advice, and understand how payment is calculated.</p>\n<h3>Shops, restaurants and caterers</h3>\n<p>These buyers want consistent supply, quality and presentation. They may require graded, labelled eggs and evidence of food safety practices. The UK Food Standards Agency\'s guidance for caterers, for example, covers how caterers should store and use eggs, which shapes what they expect from suppliers.</p>\n<h3>Direct to consumers</h3>\n<p>Farm-gate sales, markets, delivery rounds and online orders can earn higher prices but take more time for packing, delivery and customer contact. Rules for selling direct to the public vary between countries; check registration, grading and labelling requirements before you start.</p>\n<h3>By-products</h3>\n<p>Spent hens, manure and litter can provide additional income where there is a market and where local rules allow.</p>\n\n<h2>What buyers expect</h2>\n<ul>\n<li><strong>Consistency:</strong> the same quality and quantity, on the agreed day.</li>\n<li><strong>Quality:</strong> clean, intact eggs of the agreed size; birds of the agreed weight and condition. See <a href=\"/blog/what-buyers-look-for-in-table-eggs\">egg quality</a>.</li>\n<li><strong>Compliance:</strong> registration, labelling and food safety appropriate for the channel.</li>\n<li><strong>Communication:</strong> early notice if supply will change.</li>\n</ul>\n<p>Planning production around buyers\' needs is easier for layers, which produce continuously, than for broilers, which are sold in batches. Staggering flocks can help supply regular customers.</p>\n\n<h2>Agree terms in writing</h2>\n<p>Even a short written agreement or an order confirmation reduces disputes. Include:</p>\n<ul>\n<li>product, grade or weight range;</li>\n<li>quantity and delivery schedule;</li>\n<li>price and how it is calculated (per kg, per bird, per tray, per dozen);</li>\n<li>who pays for transport;</li>\n<li>payment terms: when payment is due and how.</li>\n</ul>\n\n<h2>Getting paid</h2>\n<ul>\n<li>Issue an invoice for every sale, with a clear due date.</li>\n<li>For new buyers, consider payment on delivery or a deposit until trust is established.</li>\n<li>Set a credit limit for each customer and stop supplying if it is exceeded.</li>\n<li>Follow up overdue payments promptly and politely; the longer a debt ages, the harder it is to collect.</li>\n<li>Track what each customer owes in one place.</li>\n</ul>\n<p>Late payments can create a cash shortage even when the farm is profitable. Knowing who owes what, and for how long, is essential.</p>\n\n<h2>Build relationships</h2>\n<p>Buyers who trust you will often stay through periods of low prices. Deliver reliably, deal with complaints quickly, and keep records so you can answer questions about any batch.</p>\n\n<h2>Managing price changes</h2>\n<p>Prices for eggs and poultry meat can change quickly with season, feed costs and supply. Agreements with regular buyers can include a way of reviewing prices, for example monthly, or linking part of the price to feed cost. Clear rules about price changes avoid disputes and help both sides plan.</p>\n<p>When feed prices rise, recalculate your cost of production promptly and share the evidence with buyers if you need to ask for a higher price. Buyers are more likely to accept an increase explained with figures than one announced without notice. Conversely, a reliable supplier who holds prices steady through short-term swings may earn loyalty that is worth more than an occasional higher price elsewhere.</p>\n<p>Avoid becoming dependent on a single buyer if you can. Having two or three channels reduces the risk if one buyer stops ordering or pays late.</p>\n\n<h2>Handling complaints</h2>\n<p>Complaints are inevitable, and how you handle them affects whether a buyer stays. Listen, record the details (date, product, batch, problem), and investigate using your records. If the complaint is justified, offer a fair remedy quickly and explain what you have changed to prevent it happening again. Keep a complaints log: patterns in complaints often reveal problems in collection, storage or transport that are worth fixing for all customers.</p>\n\n<h2>Records</h2>\n<p>Keep a record of each sale: date, customer, product, quantity, price, invoice number and payment received. These records support tax returns, traceability and decision-making. PoultryPro records sales with invoices and receipts, tracks customer balances and shows who owes what; see <a href=\"/features\">features</a>.</p>','Q: How do I set a price for my eggs or birds?\nA: Start from your cost of production per unit, then consider market prices and what different buyers pay for quality and consistency.\nQ: Should I offer credit to new buyers?\nA: Many farms ask for payment on delivery or a deposit until a buyer has a record of paying on time, then set a credit limit.\nQ: Do I need a licence to sell eggs?\nA: It depends on the country and the channel. Selling to shops or the public often brings registration, grading and labelling rules. Check with your local food authority.','GOV.UK (Food Standards Agency) – Advice on safe storage, handling and use of eggs for catering | https://www.gov.uk/guidance/advice-on-safe-storage-handling-and-use-of-eggs-for-catering\nUS Food and Drug Administration – Egg guidance, regulation and other information | https://www.fda.gov/eggs\nFAO – Family poultry development: issues, opportunities and constraints | https://www.fao.org/3/i3595e/i3595e00.htm\nGOV.UK – Poultry registration | https://www.gov.uk/guidance/poultry-registration','images/site/eggs-mixed.jpg',1,'Selling Poultry Products: Finding and Keeping Buyers','How poultry farms sell eggs, birds and by-products: sales channels, what buyers expect, pricing from cost of production, payment terms, food safety rules and record keeping.','published','2026-12-13 23:45:35','2026-12-13 23:45:35','2026-12-13 19:06:35',NULL,NULL),(23,'Choosing and managing poultry feeders and drinkers','choosing-feeders-and-drinkers',9,'Feeders and drinkers decide how easily birds can eat and drink, and how much feed and water is wasted. Types of equipment, how much space birds need, and the daily adjustments that matter.','<p>Birds can only perform as well as their access to feed and water allows. Feeders and drinkers that are too few, set at the wrong height or poorly maintained reduce intake, increase competition and waste feed and water. This guide covers the main types of equipment and the management that makes them work. For exact space and height figures, use the management guide for your strain and the equipment manufacturer\'s instructions.</p>\n\n<h2>Feeders</h2>\n<h3>Chick feeders</h3>\n<p>Day-old chicks need feed they can find immediately. Breed guides recommend supplementary feed on paper or trays near drinkers in the first days, in addition to the main feeding system. See <a href=\"/blog/preparing-a-shed-before-new-chicks-arrive\">brooding</a>.</p>\n<h3>Pan feeders</h3>\n<p>Common in broiler houses. Feed is delivered automatically by an auger into pans spaced along a line. Pans are raised as birds grow. Many designs allow the feed level in the pan to be adjusted.</p>\n<h3>Trough and chain feeders</h3>\n<p>Used in some broiler and many layer systems, especially cage systems. A chain or auger moves feed along a trough.</p>\n<h3>Tube or hanging feeders</h3>\n<p>Common on small farms. A hopper feeds into a pan at the bottom. They are cheap and simple but must be filled by hand and adjusted for height.</p>\n\n<h2>Drinkers</h2>\n<h3>Nipple drinkers</h3>\n<p>Birds peck a valve to release water. Nipples keep water cleaner and reduce spillage, which helps keep litter dry. Pressure and height must be adjusted as birds grow: too high or too low pressure affects how much water birds get and how much is spilt. Penn State Extension\'s guidance on water delivery recommends checking actual flow at the nipples.</p>\n<h3>Bell drinkers</h3>\n<p>Open, bell-shaped drinkers that refill automatically. Birds drink easily, but the open water is more easily contaminated and can spill onto litter. They need daily cleaning.</p>\n<h3>Manual drinkers</h3>\n<p>Fountain-type drinkers filled by hand are common on small farms. They must be cleaned and refilled at least daily.</p>\n\n<h2>Space per bird</h2>\n<p>Breed management guides, such as Aviagen\'s Ross handbook and Hy-Line\'s layer guides, give recommended numbers of birds per pan, per nipple or per length of trough. Too little space leads to competition, uneven growth and poor uniformity. When stocking density changes, recheck equipment numbers.</p>\n\n<h2>Height and adjustment</h2>\n<ul>\n<li><strong>Feeders:</strong> a common guideline is to keep the feeder lip level with the birds\' backs. Too low wastes feed; too high prevents smaller birds from eating. See <a href=\"/blog/cutting-feed-waste-without-cutting-growth\">reducing feed waste</a>.</li>\n<li><strong>Nipple drinkers:</strong> young chicks drink with heads level or slightly raised; older birds reach up to the nipple. Breed guides illustrate the correct position by age.</li>\n<li><strong>Lines level:</strong> uneven floors make sections of a line too high or too low. Check along the whole length.</li>\n</ul>\n<p>Adjust equipment as birds grow, often several times a week in fast-growing broilers.</p>\n\n<h2>Cleaning and maintenance</h2>\n<ul>\n<li>Clean open drinkers daily.</li>\n<li>Flush and sanitise water lines between flocks and regularly during the flock (see <a href=\"/blog/water-quality-for-poultry\">water quality</a>).</li>\n<li>Check for leaking nipples, which wet the litter and increase disease risk.</li>\n<li>Check feed lines for blockages, worn augers and empty pans at the end of lines.</li>\n<li>Clean and repair equipment between flocks.</li>\n</ul>\n\n<h2>Signs something is wrong</h2>\n<ul>\n<li>Wet patches of litter under drinkers: leaks or pressure too high.</li>\n<li>Feed in the litter: feeders too low or overfilled.</li>\n<li>Crowding at some feeders while others are empty of birds: distribution or access problem.</li>\n<li>Falling water use: blocked lines, low pressure or a health problem.</li>\n<li>Uneven bird weights: competition for feeders or drinkers.</li>\n</ul>\n\n<h2>Equipment and litter quality</h2>\n<p>Drinkers have a strong influence on litter condition. Even a small leak, repeated across many nipples, adds a large amount of water to the litter each day. Wet litter raises ammonia, causes foot-pad problems and favours diseases such as <a href=\"/blog/coccidiosis-in-poultry\">coccidiosis</a>. Walking the drinker lines daily and checking the litter beneath them is one of the simplest and most effective checks on a farm.</p>\n<p>Feeders affect litter too: spilt feed in damp litter can mould, attract pests and encourage birds to forage in the litter rather than eat from feeders. Keeping feeders correctly set protects both feed costs and litter quality.</p>\n<p>Before each flock, test every drinker and feeder line, replace damaged parts, and check that automatic systems deliver evenly to the end of the line. Record maintenance, so that recurring problems on the same line are easy to spot.</p>\n\n<h2>Small-farm options</h2>\n<p>On small farms, manual tube feeders and fountain drinkers are common because they are cheap and need no power. They work well if they are cleaned, filled and adjusted daily. Raising them on blocks or hanging them at back height reduces contamination and waste. Placing them away from the walls and corners lets birds reach them from all sides, and spreading them evenly avoids crowding. As the flock grows, add more units before birds start competing for space.</p>\n\n<h2>Choosing equipment</h2>\n<p>Consider bird type and number, labour available, water quality (hard water can block nipples), budget, local availability of spare parts, and ease of cleaning. Ask other farmers about their experience and choose suppliers who can provide service and parts.</p>','Q: Are nipple drinkers better than bell drinkers?\nA: Nipple drinkers usually keep water cleaner and litter drier, but they need correct height and pressure. Bell drinkers are easy for birds to use but need daily cleaning.\nQ: How many birds per feeder or drinker?\nA: It depends on the equipment and bird type. Use the figures in your breed management guide and the equipment manufacturer\'s instructions.\nQ: Why is my litter wet under the drinkers?\nA: Common causes are leaking nipples, water pressure set too high or drinkers set at the wrong height.','Aviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nPenn State Extension – Making water delivery count | https://extension.psu.edu/making-water-delivery-count\nHy-Line – W-36 Commercial Layers Management Guide | https://www.hyline.com/filesimages/Hy-Line-Products/Hy-Line-Product-PDFs/W-36/36%20COM%20ENG.pdf','images/site/chicks-brooder.jpg',1,'Poultry Feeders and Drinkers: Types and Management','A guide to poultry feeders and drinkers: pan, trough and tube feeders, nipple and bell drinkers, space per bird, height and pressure adjustment, cleaning and common problems.','published','2026-12-13 23:44:35','2026-12-13 23:44:35','2026-12-13 19:06:35',NULL,NULL),(24,'Poultry house ventilation basics: moisture, ammonia and air movement','poultry-house-ventilation-basics',9,'Ventilation removes moisture, heat and gases and brings in fresh air, even in winter. Minimum ventilation, ammonia targets, humidity and the signs your system needs attention.','<p>Ventilation is often thought of as a summer problem: moving air to keep birds cool. But it matters all year. Birds produce heat, moisture and carbon dioxide, and their droppings release ammonia. Without enough fresh air, the litter becomes wet, ammonia builds up and bird health and performance suffer. Extension specialists at Mississippi State University and the University of Maryland have published detailed guidance on this, summarised below.</p>\n\n<h2>What ventilation does</h2>\n<ul>\n<li><strong>Removes moisture</strong> from bird breathing and droppings.</li>\n<li><strong>Removes gases</strong>: ammonia, carbon dioxide and carbon monoxide from heaters.</li>\n<li><strong>Supplies oxygen.</strong></li>\n<li><strong>Controls temperature</strong>: removing heat in warm weather, while conserving it in cold.</li>\n</ul>\n\n<h2>Minimum ventilation in cold weather</h2>\n<p>In cold weather it is tempting to close the house to save heating fuel. But some air exchange is always needed. Mississippi State Extension explains that the main role of minimum ventilation is <strong>moisture removal</strong>. A flock produces a large amount of moisture every day; if it is not removed, litter becomes wet and caked, and wet litter increases ammonia, foot problems and diseases such as <a href=\"/blog/coccidiosis-in-poultry\">coccidiosis</a>.</p>\n<p>Minimum ventilation is usually provided by fans running on a timer, bringing in cold air through inlets designed to direct it along the ceiling, where it mixes with warm air before reaching the birds. Cold air dropping directly onto birds causes chilling.</p>\n\n<h2>Ammonia</h2>\n<p>Ammonia comes from the breakdown of droppings in litter, and increases with moisture and temperature. It irritates the eyes and respiratory tract of birds and people. Mississippi State guidance refers to keeping ammonia at or below about 20 ppm, and the University of Maryland notes that 50 ppm and above is a serious welfare concern and damaging to young birds.</p>\n<p>People quickly get used to ammonia and stop noticing it, so smell is not a reliable measure. Mississippi State notes that some growers carry ammonia meters for this reason. Measure at bird height.</p>\n<p>Minimum ventilation rates set for moisture removal may not control ammonia on their own. Mississippi State suggests that litter treatments to lower litter pH can be a cost-effective alternative to heavy over-ventilation early in the flock. Discuss options with your adviser.</p>\n\n<h2>Humidity</h2>\n<p>The University of Maryland\'s guidance suggests keeping relative humidity between 50 and 70 percent and increasing minimum ventilation as humidity approaches 65 percent. A simple hygrometer helps you track this. Very dry air can increase dust; very wet air leads to wet litter.</p>\n\n<h2>Warm weather: air speed</h2>\n<p>As temperatures rise, ventilation shifts from removing moisture to removing heat. Increasing air speed across birds cools them through a wind-chill effect. Tunnel ventilation, which draws air along the length of the house at high speed, is common in hot climates. Evaporative cooling pads can reduce air temperature but add humidity. See <a href=\"/blog/heat-stress-in-poultry\">heat stress</a>.</p>\n\n<h2>House tightness</h2>\n<p>In a mechanically ventilated house, fans create a slight negative pressure that draws air in through controlled inlets. If the house has many cracks and gaps, air leaks in through them instead, often at floor level onto birds, and inlets do not work as designed. Mississippi State Extension notes that leaky houses waste fuel. Sealing gaps improves control and saves energy.</p>\n\n<h2>Natural ventilation</h2>\n<p>Many smaller and open-sided houses rely on natural ventilation through curtains, windows and ridge openings. These need frequent manual adjustment to suit weather and bird age, and they offer less control. Orientation of the house, curtain management and avoiding draughts at bird level are key.</p>\n\n<h2>Maintenance checklist</h2>\n<ul>\n<li>Clean fan blades, shutters and guards; dirt greatly reduces airflow.</li>\n<li>Check fan belts and motors.</li>\n<li>Check inlets open evenly and close properly.</li>\n<li>Seal cracks and gaps in walls and around doors.</li>\n<li>Calibrate temperature and humidity sensors.</li>\n<li>Test alarms and backup power regularly.</li>\n</ul>\n\n<h2>Ventilation and heating together</h2>\n<p>In cold weather, ventilation and heating work together. Bringing in cold air removes moisture, and heating that air allows it to absorb more moisture before it leaves the house. Cutting ventilation to save fuel usually backfires: litter becomes wet, ammonia rises, and birds perform worse. The aim is to ventilate enough for moisture and air quality, and heat efficiently enough to keep the house at the right temperature.</p>\n<p>Unvented heaters produce moisture and carbon dioxide as they burn fuel, and faulty heaters can produce carbon monoxide, which is dangerous to people and birds. Service heaters before the cold season, and consider carbon monoxide detectors where people work. Make sure the ventilation system is set to remove combustion gases as well as moisture.</p>\n\n<h2>When to get expert help</h2>\n<p>If litter stays wet despite adjustments, ammonia remains high, or birds crowd in parts of the house, ask an equipment supplier, extension adviser or experienced consultant to assess the system. Measurements of air speed, static pressure and fan performance can reveal problems that are not visible from a walk-through.</p>\n\n<h2>Signs of poor ventilation</h2>\n<ul>\n<li>Wet, caked litter.</li>\n<li>Strong smell of ammonia, or eye irritation.</li>\n<li>Condensation on walls and ceiling.</li>\n<li>Birds avoiding areas of the house, or crowding near inlets.</li>\n<li>Respiratory problems in birds.</li>\n</ul>\n<p>Record house temperature, humidity and ammonia readings with your daily flock checks; see <a href=\"/blog/poultry-farm-record-keeping\">record keeping</a>.</p>','Q: Why ventilate in winter?\nA: To remove moisture and gases. Without minimum ventilation, litter becomes wet and ammonia builds up, harming bird health even when the house is warm.\nQ: What ammonia level is too high?\nA: Mississippi State Extension guidance refers to keeping ammonia at or below about 20 ppm; University of Maryland notes that 50 ppm and above is a serious welfare concern.\nQ: Can I rely on smell to check ammonia?\nA: No. People quickly become used to ammonia. Use an ammonia meter or test tubes at bird height.','Mississippi State University Extension – Minimum ventilation can challenge broilers | https://extension.msstate.edu/publications/minimum-ventilation-can-challenge-broilers\nMississippi State University Extension – Broiler house ventilation during cold weather | https://extension.msstate.edu/publications/broiler-house-ventilation-during-cold-weather\nUniversity of Maryland Extension – Broiler house ventilation during cold weather | https://extension.umd.edu/resource/broiler-house-ventilation-during-cold-weather\nMississippi State University Extension – Publication P2804 | https://extension.msstate.edu/sites/default/files/publications/P2804_web.pdf\nPenn State Extension – Hot weather management of poultry | https://extension.psu.edu/hot-weather-management-of-poultry','images/site/layer-house.jpg',1,'Poultry House Ventilation Basics','The basics of poultry house ventilation: why minimum ventilation is needed in cold weather, controlling moisture and ammonia, humidity targets, air speed in hot weather and maintenance.','published','2026-12-13 23:43:35','2026-12-13 23:43:35','2026-12-13 19:06:35',NULL,NULL),(25,'Using farm management software on a poultry farm: what to look for','using-farm-management-software',9,'Software does not manage a farm, but it can make records easier to keep and harder to ignore. What poultry management software should do, questions to ask before choosing, and how to introduce it.','<p>Most poultry farms already keep records of some kind: notebooks, wall charts or spreadsheets. Farm management software aims to make those records faster to enter, harder to lose, and easier to turn into decisions. It is not a substitute for good stockmanship, and a system nobody uses is worth nothing. This guide explains what to look for and how to introduce software in a way that works. (PoultryPro is a farm management system, so we have an interest here; we have tried to keep this guide useful whichever system you choose.)</p>\n\n<h2>Start with the records you need</h2>\n<p>Before looking at software, list the records your farm needs: flock placement and mortality, feed and water, weights, eggs, vaccinations and medicines, sales, purchases and expenses. Our guide to <a href=\"/blog/poultry-farm-record-keeping\">record keeping</a> covers these. The right system is one that handles your essential records well, not one with the longest feature list.</p>\n\n<h2>What good poultry software should do</h2>\n<h3>Make daily entry quick</h3>\n<p>Daily records (mortality, feed, water, eggs) are entered most often, usually by farm staff. Entry should take a minute or two and work on a phone in the shed. If it is slow or complicated, people will stop doing it.</p>\n<h3>Calculate the key figures automatically</h3>\n<p>Mortality percentage, <a href=\"/blog/broiler-growth-targets-and-fcr\">FCR</a>, average weight, hen-day production and cost per unit should be calculated from the records, not worked out by hand.</p>\n<h3>Show problems early</h3>\n<p>Alerts for unusual mortality, overdue vaccinations, low feed stock or overdue customer payments help turn data into action.</p>\n<h3>Connect production and money</h3>\n<p>Linking feed purchases, expenses and sales to each flock makes it possible to see which flocks made money and calculate <a href=\"/blog/calculating-cost-of-production\">cost of production</a>.</p>\n<h3>Support several people with different roles</h3>\n<p>The owner, a farm manager, a supervisor, a vet and an accountant need different access. Role-based permissions let each person see and do what their job requires, and keep sensitive financial data restricted.</p>\n<h3>Produce reports you can share</h3>\n<p>Printable or exportable reports for your vet, buyers, auditors, lenders or accountant save time.</p>\n\n<h2>Questions to ask before choosing</h2>\n<ol>\n<li><strong>Who owns the data?</strong> Can you export all your records in a standard format if you stop using the system?</li>\n<li><strong>Where is the data stored</strong>, and how is it backed up and protected?</li>\n<li><strong>Does it work with poor connectivity?</strong> Many farms have weak mobile signals.</li>\n<li><strong>Does it support your language, currency and units?</strong></li>\n<li><strong>Can you try it</strong> with your own data before committing?</li>\n<li><strong>What does it cost</strong> in total, including setup, training and support?</li>\n<li><strong>What support is available</strong>, and in what hours and language?</li>\n</ol>\n\n<h2>Security basics</h2>\n<p>Farm records include financial and sometimes personal data. Look for individual user accounts (not shared passwords), role-based access, an activity log showing who changed what, secure connections (HTTPS), and regular backups. Remove access promptly when staff leave.</p>\n\n<h2>Introducing software on the farm</h2>\n<ul>\n<li><strong>Start small:</strong> begin with daily flock records for one house, then add more.</li>\n<li><strong>Run in parallel</strong> with your old system for a short period to build confidence.</li>\n<li><strong>Train the people who enter data</strong>, and explain why each record matters.</li>\n<li><strong>Review the reports weekly</strong> with staff, so they see their entries being used.</li>\n<li><strong>Fix problems quickly</strong>: if something is confusing, simplify it.</li>\n</ul>\n\n<h2>Software and advice</h2>\n<p>Software can show that mortality is rising or FCR is worse than last flock; it cannot tell you why with certainty. Use the figures to start a conversation with your vet, nutritionist or adviser. Good records make those conversations much more productive.</p>\n\n<h2>Common reasons software projects fail</h2>\n<p>Farms that abandon a system usually do so for predictable reasons: entry takes too long, the people entering data do not see any benefit, the system does not match how the farm actually works, or nobody reviews the reports. Avoid these by involving the staff who will use the system in choosing it, setting up only the records you need at first, and showing staff the reports their entries produce.</p>\n<p>Another common problem is incomplete setup: farms, houses, products and opening balances entered inaccurately at the start, which makes every later report wrong. Take time to set up master data carefully, and check the first weeks\' reports against your paper records.</p>\n\n<h2>Measuring whether it is working</h2>\n<p>After a few months, ask simple questions. Are records complete every day? Do you find problems sooner than before? Do you know the cost of production for each flock? Are invoices and customer balances up to date? If the answers are yes, the system is earning its place. If not, find out why: more training, simpler forms or a different workflow may help more than changing software.</p>\n\n<h2>About PoultryPro</h2>\n<p>PoultryPro covers flock batches, daily records, weights, feed and medicine stock, vaccination schedules, egg production, sales, purchases, payments, expenses, payroll and reports, with role-based access for farm teams and support for several languages and currencies. See the <a href=\"/features\">features page</a> or <a href=\"/demo\">request a demo</a>. Whichever system you choose, judge it by whether your team uses it every day.</p>','Q: Do small farms need management software?\nA: Not necessarily. Paper records work if they are kept consistently. Software becomes more valuable as the number of flocks, staff and transactions grows, because it calculates figures and shows trends automatically.\nQ: What happens to my data if I stop using a system?\nA: Ask before choosing. A good system lets you export all your records in a standard format.\nQ: Will software improve my farm\'s performance?\nA: Only if records are entered accurately and someone acts on them. Software makes problems visible sooner; people still have to solve them.','FAO – Small-scale poultry production (Animal Production and Health Manual 1) | https://www.fao.org/4/Y5169e/y5169e00.htm\nAviagen – Ross Broiler Management Handbook | https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-Handbook-EN.pdf\nPenn State Extension – Poultry production: back to the basics | https://extension.psu.edu/poultry-production-back-to-the-basics','images/site/hen-cage.jpg',1,'Choosing Poultry Farm Management Software','What poultry farm management software should do, how to choose a system, questions about data ownership and security, and practical tips for introducing software on a farm.','published','2026-12-13 23:42:35','2026-12-13 23:42:35','2026-12-13 19:06:35',NULL,NULL);
/*!40000 ALTER TABLE `blog_posts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contact_messages`
--

DROP TABLE IF EXISTS `contact_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `contact_messages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `reference` varchar(20) NOT NULL,
  `message_type` enum('contact','quote','inquiry','demo') NOT NULL DEFAULT 'contact',
  `product_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(120) NOT NULL,
  `email` varchar(160) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `company` varchar(160) DEFAULT NULL,
  `country` varchar(80) DEFAULT NULL,
  `farm_type` varchar(20) DEFAULT NULL,
  `bird_count` varchar(40) DEFAULT NULL,
  `locale` varchar(10) DEFAULT NULL,
  `subject` varchar(200) DEFAULT NULL,
  `message` text NOT NULL,
  `status` enum('new','contacted','in_progress','completed') NOT NULL DEFAULT 'new',
  `internal_notes` text DEFAULT NULL,
  `status_updated_at` datetime DEFAULT NULL,
  `handled_by` int(10) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_cm_reference` (`reference`),
  KEY `idx_msg_read` (`is_read`,`created_at`),
  KEY `idx_msg_ip` (`ip_address`,`created_at`),
  KEY `fk_msg_prod` (`product_id`),
  KEY `idx_cm_type_status` (`message_type`,`status`,`created_at`),
  KEY `fk_cm_handler` (`handled_by`),
  CONSTRAINT `fk_cm_handler` FOREIGN KEY (`handled_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_msg_prod` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contact_messages`
--

LOCK TABLES `contact_messages` WRITE;
/*!40000 ALTER TABLE `contact_messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `contact_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `content_blocks`
--

DROP TABLE IF EXISTS `content_blocks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `content_blocks` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `block_type` enum('service','facility','why','process') NOT NULL,
  `title` varchar(160) NOT NULL,
  `summary` varchar(500) DEFAULT NULL,
  `icon` varchar(60) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_block_type` (`block_type`,`is_published`,`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `content_blocks`
--

LOCK TABLES `content_blocks` WRITE;
/*!40000 ALTER TABLE `content_blocks` DISABLE KEYS */;
/*!40000 ALTER TABLE `content_blocks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `business_name` varchar(160) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `email` varchar(160) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_customer_name` (`name`),
  KEY `idx_customers_org` (`organisation_id`),
  CONSTRAINT `fk_customers_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `egg_adjustments`
--

DROP TABLE IF EXISTS `egg_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `egg_adjustments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `adjustment_date` date NOT NULL,
  `quantity` int(10) unsigned NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_eadj_farm` (`farm_id`),
  CONSTRAINT `fk_eadj_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `egg_adjustments`
--

LOCK TABLES `egg_adjustments` WRITE;
/*!40000 ALTER TABLE `egg_adjustments` DISABLE KEYS */;
/*!40000 ALTER TABLE `egg_adjustments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `egg_inventory`
--

DROP TABLE IF EXISTS `egg_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `egg_inventory` (
  `farm_id` int(10) unsigned NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0 COMMENT 'Saleable good eggs',
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`farm_id`),
  CONSTRAINT `fk_einv_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `chk_einv_nonneg` CHECK (`quantity` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `egg_inventory`
--

LOCK TABLES `egg_inventory` WRITE;
/*!40000 ALTER TABLE `egg_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `egg_inventory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `egg_production`
--

DROP TABLE IF EXISTS `egg_production`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `egg_production` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `record_date` date NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `batch_id` int(10) unsigned NOT NULL,
  `total_eggs` int(10) unsigned NOT NULL,
  `good_eggs` int(10) unsigned NOT NULL,
  `damaged_eggs` int(10) unsigned NOT NULL DEFAULT 0,
  `broken_eggs` int(10) unsigned NOT NULL DEFAULT 0,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_egg_farm` (`farm_id`,`record_date`),
  KEY `idx_egg_batch` (`batch_id`,`record_date`),
  KEY `idx_egg_shed` (`shed_id`,`record_date`),
  CONSTRAINT `fk_egg_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_egg_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_egg_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `chk_egg_total` CHECK (`total_eggs` = `good_eggs` + `damaged_eggs` + `broken_eggs`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `egg_production`
--

LOCK TABLES `egg_production` WRITE;
/*!40000 ALTER TABLE `egg_production` DISABLE KEYS */;
/*!40000 ALTER TABLE `egg_production` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `egg_transactions`
--

DROP TABLE IF EXISTS `egg_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `egg_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `txn_type` enum('production','sale','damage_adjustment','adjustment') NOT NULL,
  `quantity` int(11) NOT NULL COMMENT 'Signed',
  `balance_after` int(11) NOT NULL,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_etx_farm` (`farm_id`,`txn_date`),
  KEY `idx_etx_ref` (`reference_type`,`reference_id`),
  CONSTRAINT `fk_etx_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `egg_transactions`
--

LOCK TABLES `egg_transactions` WRITE;
/*!40000 ALTER TABLE `egg_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `egg_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employees` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `employee_code` varchar(30) NOT NULL,
  `farm_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(120) NOT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `email` varchar(160) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `designation` varchar(120) DEFAULT NULL,
  `salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `joining_date` date DEFAULT NULL,
  `status` enum('active','on_leave','resigned','terminated') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_emp_code` (`organisation_id`,`employee_code`),
  KEY `idx_emp_farm` (`farm_id`),
  CONSTRAINT `fk_emp_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_emp_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employees`
--

LOCK TABLES `employees` WRITE;
/*!40000 ALTER TABLE `employees` DISABLE KEYS */;
/*!40000 ALTER TABLE `employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense_categories`
--

DROP TABLE IF EXISTS `expense_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expense_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `expense_type` enum('operational','capital') NOT NULL DEFAULT 'operational',
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_expcat_name` (`organisation_id`,`name`),
  CONSTRAINT `fk_expcat_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense_categories`
--

LOCK TABLES `expense_categories` WRITE;
/*!40000 ALTER TABLE `expense_categories` DISABLE KEYS */;
INSERT INTO `expense_categories` VALUES (1,1,'Feed','operational','Feed costs not held in stock, such as delivery. Stocked feed belongs in Purchases.','2026-12-13 19:06:35',NULL),(2,1,'Medicine','operational','Medicine costs not held in stock. Stocked medicine belongs in Purchases.','2026-12-13 19:06:35',NULL),(3,1,'Electricity','operational',NULL,'2026-12-13 19:06:35',NULL),(4,1,'Water','operational',NULL,'2026-12-13 19:06:35',NULL),(5,1,'Employee Salaries','operational','Filled automatically when a salary is paid.','2026-12-13 19:06:35',NULL),(6,1,'Transportation','operational',NULL,'2026-12-13 19:06:35',NULL),(7,1,'Maintenance','operational',NULL,'2026-12-13 19:06:35',NULL),(8,1,'Equipment','capital','Long-lasting equipment. Recorded as capital, not in profit.','2026-12-13 19:06:35',NULL),(9,1,'Veterinary','operational','Vet visits and services.','2026-12-13 19:06:35',NULL),(10,1,'Other Expenses','operational',NULL,'2026-12-13 19:06:35',NULL);
/*!40000 ALTER TABLE `expense_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expenses` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `expense_date` date NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned DEFAULT NULL,
  `batch_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `paid_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `payment_status` enum('unpaid','partial','paid') NOT NULL DEFAULT 'unpaid',
  `receipt` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `cancel_reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_exp_date` (`expense_date`),
  KEY `idx_exp_farm` (`farm_id`,`expense_date`),
  KEY `idx_exp_batch` (`batch_id`),
  KEY `idx_exp_cat` (`category_id`,`expense_date`),
  KEY `idx_expenses_org` (`organisation_id`,`expense_date`),
  CONSTRAINT `fk_exp_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_exp_cat` FOREIGN KEY (`category_id`) REFERENCES `expense_categories` (`id`),
  CONSTRAINT `fk_exp_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_expenses_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `chk_exp_paid` CHECK (`paid_amount` >= 0 and `paid_amount` <= `amount`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `farms`
--

DROP TABLE IF EXISTS `farms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `farms` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `code` varchar(30) NOT NULL,
  `location` varchar(255) DEFAULT NULL,
  `manager_name` varchar(120) DEFAULT NULL,
  `contact_phone` varchar(40) DEFAULT NULL,
  `contact_email` varchar(160) DEFAULT NULL,
  `capacity` int(10) unsigned NOT NULL DEFAULT 0,
  `description` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL DEFAULT 1,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_farm_code` (`organisation_id`,`code`),
  CONSTRAINT `fk_farms_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `farms`
--

LOCK TABLES `farms` WRITE;
/*!40000 ALTER TABLE `farms` DISABLE KEYS */;
/*!40000 ALTER TABLE `farms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feed_categories`
--

DROP TABLE IF EXISTS `feed_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feed_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_feedcat_name` (`organisation_id`,`name`),
  CONSTRAINT `fk_feedcat_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feed_categories`
--

LOCK TABLES `feed_categories` WRITE;
/*!40000 ALTER TABLE `feed_categories` DISABLE KEYS */;
/*!40000 ALTER TABLE `feed_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feed_consumption`
--

DROP TABLE IF EXISTS `feed_consumption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feed_consumption` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `record_date` date NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `batch_id` int(10) unsigned NOT NULL,
  `feed_product_id` int(10) unsigned NOT NULL,
  `unit_id` int(10) unsigned NOT NULL,
  `quantity` decimal(14,3) NOT NULL COMMENT 'In the entered unit',
  `quantity_kg` decimal(14,3) NOT NULL,
  `wastage_kg` decimal(14,3) NOT NULL DEFAULT 0.000,
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `total_cost` decimal(14,2) NOT NULL DEFAULT 0.00,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_fc_farm` (`farm_id`,`record_date`),
  KEY `idx_fc_batch` (`batch_id`,`record_date`),
  KEY `idx_fc_shed` (`shed_id`,`record_date`),
  KEY `fk_fc_prod` (`feed_product_id`),
  KEY `fk_fc_unit` (`unit_id`),
  CONSTRAINT `fk_fc_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_fc_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_fc_prod` FOREIGN KEY (`feed_product_id`) REFERENCES `feed_products` (`id`),
  CONSTRAINT `fk_fc_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `fk_fc_unit` FOREIGN KEY (`unit_id`) REFERENCES `units` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feed_consumption`
--

LOCK TABLES `feed_consumption` WRITE;
/*!40000 ALTER TABLE `feed_consumption` DISABLE KEYS */;
/*!40000 ALTER TABLE `feed_consumption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feed_inventory`
--

DROP TABLE IF EXISTS `feed_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feed_inventory` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `feed_product_id` int(10) unsigned NOT NULL,
  `quantity_kg` decimal(14,3) NOT NULL DEFAULT 0.000,
  `avg_cost_kg` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_feed_inv` (`farm_id`,`feed_product_id`),
  KEY `fk_finv_prod` (`feed_product_id`),
  CONSTRAINT `fk_finv_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_finv_prod` FOREIGN KEY (`feed_product_id`) REFERENCES `feed_products` (`id`),
  CONSTRAINT `chk_finv_nonneg` CHECK (`quantity_kg` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feed_inventory`
--

LOCK TABLES `feed_inventory` WRITE;
/*!40000 ALTER TABLE `feed_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `feed_inventory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feed_products`
--

DROP TABLE IF EXISTS `feed_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feed_products` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `supplier_id` int(10) unsigned DEFAULT NULL,
  `default_unit_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `sku` varchar(40) DEFAULT NULL,
  `low_stock_kg` decimal(14,3) NOT NULL DEFAULT 0.000,
  `sale_price_kg` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_feed_sku` (`organisation_id`,`sku`),
  KEY `fk_fp_cat` (`category_id`),
  KEY `fk_fp_sup` (`supplier_id`),
  KEY `fk_fp_unit` (`default_unit_id`),
  CONSTRAINT `fk_feedprod_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_fp_cat` FOREIGN KEY (`category_id`) REFERENCES `feed_categories` (`id`),
  CONSTRAINT `fk_fp_sup` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `fk_fp_unit` FOREIGN KEY (`default_unit_id`) REFERENCES `units` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feed_products`
--

LOCK TABLES `feed_products` WRITE;
/*!40000 ALTER TABLE `feed_products` DISABLE KEYS */;
/*!40000 ALTER TABLE `feed_products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feed_transactions`
--

DROP TABLE IF EXISTS `feed_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `feed_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `feed_product_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `txn_type` enum('purchase','consumption','wastage','sale','adjustment') NOT NULL,
  `quantity_kg` decimal(14,3) NOT NULL COMMENT 'Signed',
  `balance_after_kg` decimal(14,3) NOT NULL,
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_ftx_farm` (`farm_id`,`feed_product_id`,`txn_date`),
  KEY `idx_ftx_ref` (`reference_type`,`reference_id`),
  KEY `fk_ftx_prod` (`feed_product_id`),
  CONSTRAINT `fk_ftx_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_ftx_prod` FOREIGN KEY (`feed_product_id`) REFERENCES `feed_products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feed_transactions`
--

LOCK TABLES `feed_transactions` WRITE;
/*!40000 ALTER TABLE `feed_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `feed_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `financial_transactions`
--

DROP TABLE IF EXISTS `financial_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `financial_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `entry_type` enum('revenue','tax_collected','cogs','opex','capex','inventory_purchase','receipt','disbursement','transfer_in','transfer_out') NOT NULL,
  `sub_type` varchar(40) DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `farm_id` int(10) unsigned DEFAULT NULL,
  `batch_id` int(10) unsigned DEFAULT NULL,
  `expense_category_id` int(10) unsigned DEFAULT NULL,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_ft_date` (`txn_date`,`entry_type`),
  KEY `idx_ft_farm` (`farm_id`,`txn_date`),
  KEY `idx_ft_batch` (`batch_id`,`entry_type`),
  KEY `idx_ft_acc` (`account_id`,`txn_date`),
  KEY `idx_ft_ref` (`reference_type`,`reference_id`),
  KEY `fk_ft_cat` (`expense_category_id`),
  KEY `idx_ft_org` (`organisation_id`,`txn_date`,`entry_type`),
  CONSTRAINT `fk_ft_acc` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_ft_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_ft_cat` FOREIGN KEY (`expense_category_id`) REFERENCES `expense_categories` (`id`),
  CONSTRAINT `fk_ft_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_ft_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `financial_transactions`
--

LOCK TABLES `financial_transactions` WRITE;
/*!40000 ALTER TABLE `financial_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `financial_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `gallery`
--

DROP TABLE IF EXISTS `gallery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gallery` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(160) NOT NULL,
  `category` enum('farm','sheds','chickens','eggs','activities') NOT NULL DEFAULT 'farm',
  `media_type` enum('image','video') NOT NULL DEFAULT 'image',
  `image` varchar(255) DEFAULT NULL,
  `video_url` varchar(255) DEFAULT NULL,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gallery_pub` (`is_published`,`category`,`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `gallery`
--

LOCK TABLES `gallery` WRITE;
/*!40000 ALTER TABLE `gallery` DISABLE KEYS */;
/*!40000 ALTER TABLE `gallery` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `login_attempts`
--

DROP TABLE IF EXISTS `login_attempts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_attempts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(160) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `attempted_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_login_email` (`email`,`attempted_at`),
  KEY `idx_login_ip` (`ip_address`,`attempted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `login_attempts`
--

LOCK TABLES `login_attempts` WRITE;
/*!40000 ALTER TABLE `login_attempts` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_attempts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_categories`
--

DROP TABLE IF EXISTS `medicine_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_medcat_name` (`organisation_id`,`name`),
  CONSTRAINT `fk_medcat_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_categories`
--

LOCK TABLES `medicine_categories` WRITE;
/*!40000 ALTER TABLE `medicine_categories` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicine_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_lots`
--

DROP TABLE IF EXISTS `medicine_lots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine_lots` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `medicine_id` int(10) unsigned NOT NULL,
  `lot_no` varchar(60) DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `quantity` decimal(14,3) NOT NULL DEFAULT 0.000,
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_lot_med` (`farm_id`,`medicine_id`,`expiry_date`),
  KEY `idx_lot_expiry` (`expiry_date`),
  KEY `fk_lot_med` (`medicine_id`),
  CONSTRAINT `fk_lot_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_lot_med` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`),
  CONSTRAINT `chk_lot_nonneg` CHECK (`quantity` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_lots`
--

LOCK TABLES `medicine_lots` WRITE;
/*!40000 ALTER TABLE `medicine_lots` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicine_lots` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_transactions`
--

DROP TABLE IF EXISTS `medicine_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `lot_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `medicine_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `txn_type` enum('purchase','usage','adjustment') NOT NULL,
  `quantity` decimal(14,3) NOT NULL COMMENT 'Signed',
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_mtx_farm` (`farm_id`,`medicine_id`,`txn_date`),
  KEY `idx_mtx_ref` (`reference_type`,`reference_id`),
  KEY `fk_mtx_lot` (`lot_id`),
  KEY `fk_mtx_med` (`medicine_id`),
  CONSTRAINT `fk_mtx_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_mtx_lot` FOREIGN KEY (`lot_id`) REFERENCES `medicine_lots` (`id`),
  CONSTRAINT `fk_mtx_med` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_transactions`
--

LOCK TABLES `medicine_transactions` WRITE;
/*!40000 ALTER TABLE `medicine_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicine_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_usage`
--

DROP TABLE IF EXISTS `medicine_usage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine_usage` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `record_date` date NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `batch_id` int(10) unsigned NOT NULL,
  `medicine_id` int(10) unsigned NOT NULL,
  `quantity` decimal(14,3) NOT NULL,
  `total_cost` decimal(14,2) NOT NULL DEFAULT 0.00,
  `veterinarian` varchar(120) DEFAULT NULL,
  `diagnosis` varchar(255) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_mu_batch` (`batch_id`,`record_date`),
  KEY `idx_mu_farm` (`farm_id`,`record_date`),
  KEY `fk_mu_med` (`medicine_id`),
  CONSTRAINT `fk_mu_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_mu_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_mu_med` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_usage`
--

LOCK TABLES `medicine_usage` WRITE;
/*!40000 ALTER TABLE `medicine_usage` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicine_usage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicines`
--

DROP TABLE IF EXISTS `medicines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicines` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `supplier_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(160) NOT NULL,
  `unit` varchar(30) NOT NULL DEFAULT 'dose',
  `low_stock_qty` decimal(14,3) NOT NULL DEFAULT 0.000,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_med_cat` (`category_id`),
  KEY `fk_med_sup` (`supplier_id`),
  KEY `idx_med_org` (`organisation_id`),
  CONSTRAINT `fk_med_cat` FOREIGN KEY (`category_id`) REFERENCES `medicine_categories` (`id`),
  CONSTRAINT `fk_med_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_med_sup` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicines`
--

LOCK TABLES `medicines` WRITE;
/*!40000 ALTER TABLE `medicines` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mortality_reasons`
--

DROP TABLE IF EXISTS `mortality_reasons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mortality_reasons` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_reason_name` (`organisation_id`,`name`),
  CONSTRAINT `fk_reason_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mortality_reasons`
--

LOCK TABLES `mortality_reasons` WRITE;
/*!40000 ALTER TABLE `mortality_reasons` DISABLE KEYS */;
INSERT INTO `mortality_reasons` VALUES (1,1,'Disease','2026-12-13 19:06:35',NULL),(2,1,'Heat stress','2026-12-13 19:06:35',NULL),(3,1,'Injury','2026-12-13 19:06:35',NULL),(4,1,'Predator','2026-12-13 19:06:35',NULL),(5,1,'Culled','2026-12-13 19:06:35',NULL),(6,1,'Unknown','2026-12-13 19:06:35',NULL);
/*!40000 ALTER TABLE `mortality_reasons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mortality_records`
--

DROP TABLE IF EXISTS `mortality_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mortality_records` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `record_date` date NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `batch_id` int(10) unsigned NOT NULL,
  `reason_id` int(10) unsigned DEFAULT NULL,
  `quantity` int(10) unsigned NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_mort_date` (`record_date`),
  KEY `idx_mort_farm` (`farm_id`,`record_date`),
  KEY `idx_mort_batch` (`batch_id`,`record_date`),
  KEY `fk_mort_shed` (`shed_id`),
  KEY `fk_mort_reason` (`reason_id`),
  CONSTRAINT `fk_mort_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_mort_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_mort_reason` FOREIGN KEY (`reason_id`) REFERENCES `mortality_reasons` (`id`),
  CONSTRAINT `fk_mort_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mortality_records`
--

LOCK TABLES `mortality_records` WRITE;
/*!40000 ALTER TABLE `mortality_records` DISABLE KEYS */;
/*!40000 ALTER TABLE `mortality_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `newsletter_subscribers`
--

DROP TABLE IF EXISTS `newsletter_subscribers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `newsletter_subscribers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(160) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `newsletter_subscribers`
--

LOCK TABLES `newsletter_subscribers` WRITE;
/*!40000 ALTER TABLE `newsletter_subscribers` DISABLE KEYS */;
/*!40000 ALTER TABLE `newsletter_subscribers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organisations`
--

DROP TABLE IF EXISTS `organisations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `organisations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `slug` varchar(80) NOT NULL,
  `country` char(2) DEFAULT NULL,
  `currency` char(3) NOT NULL DEFAULT 'GBP',
  `locale` varchar(10) NOT NULL DEFAULT 'en-GB',
  `plan` enum('starter','professional','enterprise') DEFAULT NULL,
  `subscription_status` enum('trial','active','past_due','cancelled') NOT NULL DEFAULT 'active',
  `trial_ends_at` date DEFAULT NULL,
  `current_period_end` date DEFAULT NULL,
  `max_farms` int(10) unsigned DEFAULT NULL,
  `max_users` int(10) unsigned DEFAULT NULL,
  `is_demo` tinyint(1) NOT NULL DEFAULT 0,
  `default_tax_rate` decimal(6,3) NOT NULL DEFAULT 0.000,
  `mortality_alert_pct` decimal(6,2) NOT NULL DEFAULT 5.00,
  `vaccination_reminder_days` int(10) unsigned NOT NULL DEFAULT 7,
  `expiry_alert_days` int(10) unsigned NOT NULL DEFAULT 30,
  `status` enum('active','suspended') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organisations`
--

LOCK TABLES `organisations` WRITE;
/*!40000 ALTER TABLE `organisations` DISABLE KEYS */;
INSERT INTO `organisations` VALUES (1,'My Farm Business','default',NULL,'GBP','en-GB',NULL,'active',NULL,NULL,NULL,NULL,0,0.000,5.00,7,30,'active','2026-12-13 19:06:25',NULL,NULL);
/*!40000 ALTER TABLE `organisations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_resets`
--

DROP TABLE IF EXISTS `password_resets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `password_resets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned DEFAULT NULL,
  `email` varchar(160) NOT NULL,
  `token_hash` char(64) DEFAULT NULL COMMENT 'SHA-256 of the emailed token. NULL when the email matched no account.',
  `ip_address` varchar(45) NOT NULL,
  `requested_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `token_hash` (`token_hash`),
  KEY `idx_reset_email` (`email`,`requested_at`),
  KEY `idx_reset_ip` (`ip_address`,`requested_at`),
  KEY `fk_reset_user` (`user_id`),
  CONSTRAINT `fk_reset_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_resets`
--

LOCK TABLES `password_resets` WRITE;
/*!40000 ALTER TABLE `password_resets` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_resets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `payment_no` varchar(30) NOT NULL,
  `direction` enum('in','out') NOT NULL,
  `party_type` enum('customer','supplier','other') NOT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `supplier_id` int(10) unsigned DEFAULT NULL,
  `sale_id` int(10) unsigned DEFAULT NULL,
  `purchase_id` int(10) unsigned DEFAULT NULL,
  `expense_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned DEFAULT NULL,
  `payment_date` date NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `method` enum('cash','bank_transfer','cheque','card','mobile_wallet') NOT NULL DEFAULT 'cash',
  `reference_no` varchar(80) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','voided') NOT NULL DEFAULT 'posted',
  `voided_at` datetime DEFAULT NULL,
  `void_reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `idx_pay_date` (`payment_date`),
  KEY `idx_pay_customer` (`customer_id`,`payment_date`),
  KEY `idx_pay_supplier` (`supplier_id`,`payment_date`),
  KEY `idx_pay_sale` (`sale_id`),
  KEY `idx_pay_purchase` (`purchase_id`),
  KEY `idx_pay_expense` (`expense_id`),
  KEY `fk_pay_acc` (`account_id`),
  KEY `fk_pay_farm` (`farm_id`),
  KEY `idx_pay_org` (`organisation_id`,`payment_date`),
  CONSTRAINT `fk_pay_acc` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_pay_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_pay_exp` FOREIGN KEY (`expense_id`) REFERENCES `expenses` (`id`),
  CONSTRAINT `fk_pay_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_pay_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_pay_pur` FOREIGN KEY (`purchase_id`) REFERENCES `purchases` (`id`),
  CONSTRAINT `fk_pay_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`),
  CONSTRAINT `fk_pay_sup` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `chk_pay_amt` CHECK (`amount` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `permissions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(80) NOT NULL,
  `module` varchar(60) NOT NULL,
  `label` varchar(120) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES (1,'dashboard.view','dashboard','View dashboard','2026-12-13 19:06:33'),(2,'farms.view','farms','View farms','2026-12-13 19:06:33'),(3,'farms.manage','farms','Manage farms','2026-12-13 19:06:33'),(4,'sheds.view','sheds','View sheds','2026-12-13 19:06:33'),(5,'sheds.manage','sheds','Manage sheds','2026-12-13 19:06:33'),(6,'batches.view','batches','View batches','2026-12-13 19:06:33'),(7,'batches.manage','batches','Manage batches','2026-12-13 19:06:33'),(8,'birds.view','birds','View bird inventory','2026-12-13 19:06:33'),(9,'birds.manage','birds','Manage bird inventory','2026-12-13 19:06:33'),(10,'feed.view','feed','View feed stock and products','2026-12-13 19:06:33'),(11,'feed.manage','feed','Manage feed stock and products','2026-12-13 19:06:33'),(12,'feed_consumption.view','feed_consumption','View feed consumption','2026-12-13 19:06:33'),(13,'feed_consumption.manage','feed_consumption','Manage feed consumption','2026-12-13 19:06:33'),(14,'eggs.view','eggs','View egg production','2026-12-13 19:06:33'),(15,'eggs.manage','eggs','Manage egg production','2026-12-13 19:06:33'),(16,'mortality.view','mortality','View mortality','2026-12-13 19:06:33'),(17,'mortality.manage','mortality','Manage mortality','2026-12-13 19:06:33'),(18,'weights.view','weights','View weight tracking','2026-12-13 19:06:33'),(19,'weights.manage','weights','Manage weight tracking','2026-12-13 19:06:33'),(20,'medicines.view','medicines','View medicines and treatments','2026-12-13 19:06:33'),(21,'medicines.manage','medicines','Manage medicines and treatments','2026-12-13 19:06:33'),(22,'vaccinations.view','vaccinations','View vaccinations','2026-12-13 19:06:33'),(23,'vaccinations.manage','vaccinations','Manage vaccinations','2026-12-13 19:06:33'),(24,'purchases.view','purchases','View purchases','2026-12-13 19:06:33'),(25,'purchases.manage','purchases','Manage purchases','2026-12-13 19:06:33'),(26,'sales.view','sales','View sales and products','2026-12-13 19:06:33'),(27,'sales.manage','sales','Manage sales and products','2026-12-13 19:06:33'),(28,'expenses.view','expenses','View expenses','2026-12-13 19:06:33'),(29,'expenses.manage','expenses','Manage expenses','2026-12-13 19:06:33'),(30,'customers.view','customers','View customers','2026-12-13 19:06:33'),(31,'customers.manage','customers','Manage customers','2026-12-13 19:06:33'),(32,'suppliers.view','suppliers','View suppliers','2026-12-13 19:06:33'),(33,'suppliers.manage','suppliers','Manage suppliers','2026-12-13 19:06:33'),(34,'employees.view','employees','View employees and attendance','2026-12-13 19:06:33'),(35,'employees.manage','employees','Manage employees and attendance','2026-12-13 19:06:33'),(36,'salaries.view','salaries','View salaries','2026-12-13 19:06:33'),(37,'salaries.manage','salaries','Manage salaries','2026-12-13 19:06:33'),(38,'payments.view','payments','View payments','2026-12-13 19:06:33'),(39,'payments.manage','payments','Manage payments','2026-12-13 19:06:33'),(40,'accounts.view','accounts','View cash and bank accounts','2026-12-13 19:06:33'),(41,'accounts.manage','accounts','Manage cash and bank accounts','2026-12-13 19:06:33'),(42,'finance.view','finance','View financial figures','2026-12-13 19:06:33'),(43,'reports.view','reports','View operational reports','2026-12-13 19:06:33'),(44,'reports_financial.view','reports_financial','View financial reports','2026-12-13 19:06:33'),(45,'users.view','users','View users','2026-12-13 19:06:33'),(46,'users.manage','users','Manage users','2026-12-13 19:06:33'),(47,'roles.view','roles','View roles and permissions','2026-12-13 19:06:33'),(48,'roles.manage','roles','Manage roles and permissions','2026-12-13 19:06:33'),(49,'settings.view','settings','View organisation settings','2026-12-13 19:06:33'),(50,'settings.manage','settings','Manage organisation settings','2026-12-13 19:06:33'),(51,'activity_logs.view','activity_logs','View activity log','2026-12-13 19:06:33'),(52,'cms.view','cms','View public website','2026-12-13 19:06:33'),(53,'cms.manage','cms','Manage public website','2026-12-13 19:06:33'),(54,'organisations.view','organisations','View all organisations (platform)','2026-12-13 19:06:33'),(55,'organisations.manage','organisations','Manage all organisations (platform)','2026-12-13 19:06:33'),(56,'submissions.view','submissions','View website form submissions','2026-12-13 19:06:33'),(57,'submissions.manage','submissions','Manage website form submissions','2026-12-13 19:06:33'),(58,'platform.manage','platform','Manage platform features, demo and backups','2026-12-13 19:06:33');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platform_features`
--

DROP TABLE IF EXISTS `platform_features`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `platform_features` (
  `feature_key` varchar(60) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `updated_by` int(10) unsigned DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`feature_key`),
  KEY `fk_pf_user` (`updated_by`),
  CONSTRAINT `fk_pf_user` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platform_features`
--

LOCK TABLES `platform_features` WRITE;
/*!40000 ALTER TABLE `platform_features` DISABLE KEYS */;
/*!40000 ALTER TABLE `platform_features` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_categories`
--

DROP TABLE IF EXISTS `product_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `slug` varchar(140) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_prodcat_name` (`organisation_id`,`name`),
  UNIQUE KEY `uq_prodcat_slug` (`organisation_id`,`slug`),
  CONSTRAINT `fk_prodcat_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_categories`
--

LOCK TABLES `product_categories` WRITE;
/*!40000 ALTER TABLE `product_categories` DISABLE KEYS */;
/*!40000 ALTER TABLE `product_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_transactions`
--

DROP TABLE IF EXISTS `product_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `product_id` int(10) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `txn_type` enum('purchase','sale','adjustment') NOT NULL,
  `quantity` decimal(14,3) NOT NULL COMMENT 'Signed',
  `balance_after` decimal(14,3) NOT NULL,
  `unit_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `reference_type` varchar(40) NOT NULL,
  `reference_id` bigint(20) unsigned NOT NULL,
  `source_key` varchar(100) NOT NULL,
  `reversal_of` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `source_key` (`source_key`),
  KEY `idx_ptx_ref` (`reference_type`,`reference_id`),
  KEY `fk_ptx_prod` (`product_id`),
  CONSTRAINT `fk_ptx_prod` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_transactions`
--

LOCK TABLES `product_transactions` WRITE;
/*!40000 ALTER TABLE `product_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `product_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `products` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `slug` varchar(180) NOT NULL,
  `summary` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `price` decimal(12,2) DEFAULT NULL,
  `price_unit` varchar(40) DEFAULT NULL,
  `availability` enum('in_stock','limited','out_of_stock','on_order') NOT NULL DEFAULT 'in_stock',
  `track_stock` tinyint(1) NOT NULL DEFAULT 0,
  `stock_quantity` decimal(14,3) NOT NULL DEFAULT 0.000,
  `avg_cost` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_product_slug` (`organisation_id`,`slug`),
  KEY `idx_product_pub` (`is_published`,`sort_order`),
  KEY `fk_prod_cat` (`category_id`),
  CONSTRAINT `fk_prod_cat` FOREIGN KEY (`category_id`) REFERENCES `product_categories` (`id`),
  CONSTRAINT `fk_products_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `chk_prod_stock` CHECK (`stock_quantity` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_items`
--

DROP TABLE IF EXISTS `purchase_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `purchase_id` int(10) unsigned NOT NULL,
  `item_type` enum('chick','feed','medicine','product','equipment','other') NOT NULL,
  `batch_id` int(10) unsigned DEFAULT NULL,
  `feed_product_id` int(10) unsigned DEFAULT NULL,
  `unit_id` int(10) unsigned DEFAULT NULL,
  `medicine_id` int(10) unsigned DEFAULT NULL,
  `product_id` int(10) unsigned DEFAULT NULL,
  `lot_no` varchar(60) DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `description` varchar(255) NOT NULL,
  `quantity` decimal(14,3) NOT NULL,
  `unit_price` decimal(14,4) NOT NULL,
  `line_total` decimal(14,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pi_purchase` (`purchase_id`),
  KEY `fk_pi_batch` (`batch_id`),
  KEY `fk_pi_feed` (`feed_product_id`),
  KEY `fk_pi_unit` (`unit_id`),
  KEY `fk_pi_med` (`medicine_id`),
  KEY `fk_pi_prod` (`product_id`),
  CONSTRAINT `fk_pi_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_pi_feed` FOREIGN KEY (`feed_product_id`) REFERENCES `feed_products` (`id`),
  CONSTRAINT `fk_pi_med` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`),
  CONSTRAINT `fk_pi_prod` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `fk_pi_pur` FOREIGN KEY (`purchase_id`) REFERENCES `purchases` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pi_unit` FOREIGN KEY (`unit_id`) REFERENCES `units` (`id`),
  CONSTRAINT `chk_pi_qty` CHECK (`quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_items`
--

LOCK TABLES `purchase_items` WRITE;
/*!40000 ALTER TABLE `purchase_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchases`
--

DROP TABLE IF EXISTS `purchases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchases` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `purchase_no` varchar(30) NOT NULL,
  `supplier_invoice_no` varchar(60) DEFAULT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `purchase_date` date NOT NULL,
  `total_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `paid_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','confirmed','cancelled') NOT NULL DEFAULT 'draft' COMMENT 'draft is an open purchase order',
  `payment_status` enum('unpaid','partial','paid') NOT NULL DEFAULT 'unpaid',
  `notes` varchar(500) DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancel_reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `purchase_no` (`purchase_no`),
  KEY `idx_pur_date` (`purchase_date`),
  KEY `idx_pur_supplier` (`supplier_id`,`purchase_date`),
  KEY `idx_pur_farm` (`farm_id`,`purchase_date`),
  KEY `idx_pur_status` (`status`,`payment_status`),
  KEY `idx_pur_org` (`organisation_id`,`purchase_date`),
  CONSTRAINT `fk_pur_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_pur_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_pur_sup` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `chk_pur_paid` CHECK (`paid_amount` >= 0 and `paid_amount` <= `total_amount`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchases`
--

LOCK TABLES `purchases` WRITE;
/*!40000 ALTER TABLE `purchases` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchases` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `role_permissions` (
  `role_id` int(10) unsigned NOT NULL,
  `permission_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `fk_rp_perm` (`permission_id`),
  CONSTRAINT `fk_rp_perm` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES (2,1),(2,2),(2,3),(2,4),(2,5),(2,6),(2,7),(2,8),(2,9),(2,10),(2,11),(2,12),(2,13),(2,14),(2,15),(2,16),(2,17),(2,18),(2,19),(2,20),(2,21),(2,22),(2,23),(2,24),(2,25),(2,26),(2,27),(2,28),(2,29),(2,30),(2,31),(2,32),(2,33),(2,34),(2,35),(2,36),(2,37),(2,38),(2,39),(2,40),(2,41),(2,42),(2,43),(2,44),(2,45),(2,46),(2,47),(2,49),(2,50),(2,51),(3,1),(3,2),(3,4),(3,5),(3,6),(3,7),(3,8),(3,9),(3,10),(3,11),(3,12),(3,13),(3,14),(3,15),(3,16),(3,17),(3,18),(3,19),(3,20),(3,21),(3,22),(3,23),(3,34),(3,43),(4,1),(4,2),(4,4),(4,6),(4,8),(4,10),(4,12),(4,13),(4,14),(4,15),(4,16),(4,17),(4,18),(4,19),(4,20),(4,22),(4,34),(4,43),(5,1),(5,2),(5,6),(5,8),(5,10),(5,14),(5,16),(5,18),(5,19),(5,20),(5,21),(5,22),(5,23),(5,43),(6,1),(6,2),(6,6),(6,8),(6,10),(6,14),(6,20),(6,24),(6,25),(6,26),(6,27),(6,28),(6,29),(6,30),(6,31),(6,32),(6,33),(6,34),(6,36),(6,37),(6,38),(6,39),(6,40),(6,41),(6,42),(6,43),(6,44),(7,1),(7,12),(7,13),(7,14),(7,15),(7,16),(7,17),(7,18),(7,19),(8,1),(8,2),(8,4),(8,6),(8,8),(8,10),(8,12),(8,14),(8,16),(8,18),(8,20),(8,22),(8,24),(8,26),(8,28),(8,30),(8,32),(8,34),(8,36),(8,38),(8,40),(8,42),(8,43),(8,44);
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `roles` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `slug` varchar(60) NOT NULL,
  `all_farms` tinyint(1) NOT NULL DEFAULT 0,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'Super Admin','super_admin',1,'Runs the platform: every organisation, the public website and roles.','2026-12-13 19:06:33',NULL),(2,'Organisation Owner','organisation_owner',1,'Full control of one organisation: all its farms, users, money and settings.','2026-12-13 19:06:33',NULL),(3,'Farm Manager','farm_manager',0,'Runs the assigned farms: sheds, batches, stock, production, health and mortality.','2026-12-13 19:06:34',NULL),(4,'Supervisor','supervisor',0,'Leads daily work at the assigned farms: feed, eggs, weights and mortality.','2026-12-13 19:06:34',NULL),(5,'Veterinarian','veterinarian',0,'Flock health at the assigned farms: treatments, vaccinations, mortality and weights.','2026-12-13 19:06:34',NULL),(6,'Accountant','accountant',1,'Purchases, sales, expenses, payments and financial reports.','2026-12-13 19:06:34',NULL),(7,'Staff','farm_staff',0,'Daily entries at the assigned farms: feed, eggs, weights and mortality.','2026-12-13 19:06:34',NULL),(8,'Viewer','viewer',1,'Read-only access to one organisation.','2026-12-13 19:06:34',NULL);
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `salaries`
--

DROP TABLE IF EXISTS `salaries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `salaries` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `employee_id` int(10) unsigned NOT NULL,
  `period` char(7) NOT NULL COMMENT 'YYYY-MM',
  `basic_amount` decimal(12,2) NOT NULL,
  `allowances` decimal(12,2) NOT NULL DEFAULT 0.00,
  `deductions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_amount` decimal(12,2) NOT NULL,
  `pay_date` date NOT NULL,
  `expense_id` int(10) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `active_key` varchar(30) DEFAULT NULL COMMENT 'employee:period while posted; NULL once cancelled, so a period can be re-paid',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `active_key` (`active_key`),
  KEY `idx_sal_emp` (`employee_id`,`period`),
  KEY `fk_sal_exp` (`expense_id`),
  KEY `idx_sal_org` (`organisation_id`),
  CONSTRAINT `fk_sal_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`),
  CONSTRAINT `fk_sal_exp` FOREIGN KEY (`expense_id`) REFERENCES `expenses` (`id`),
  CONSTRAINT `fk_sal_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salaries`
--

LOCK TABLES `salaries` WRITE;
/*!40000 ALTER TABLE `salaries` DISABLE KEYS */;
/*!40000 ALTER TABLE `salaries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sale_items`
--

DROP TABLE IF EXISTS `sale_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sale_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` int(10) unsigned NOT NULL,
  `item_type` enum('bird','egg','feed','product') NOT NULL,
  `batch_id` int(10) unsigned DEFAULT NULL COMMENT 'Required for birds; optional attribution for eggs',
  `shed_id` int(10) unsigned DEFAULT NULL,
  `feed_product_id` int(10) unsigned DEFAULT NULL,
  `product_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) NOT NULL,
  `quantity` decimal(14,3) NOT NULL,
  `unit_price` decimal(14,4) NOT NULL,
  `line_total` decimal(14,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_si_sale` (`sale_id`),
  KEY `idx_si_batch` (`batch_id`),
  KEY `fk_si_shed` (`shed_id`),
  KEY `fk_si_feed` (`feed_product_id`),
  KEY `fk_si_prod` (`product_id`),
  CONSTRAINT `fk_si_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_si_feed` FOREIGN KEY (`feed_product_id`) REFERENCES `feed_products` (`id`),
  CONSTRAINT `fk_si_prod` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `fk_si_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_si_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `chk_si_qty` CHECK (`quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sale_items`
--

LOCK TABLES `sale_items` WRITE;
/*!40000 ALTER TABLE `sale_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sale_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales`
--

DROP TABLE IF EXISTS `sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `invoice_no` varchar(30) NOT NULL,
  `customer_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `sale_date` date NOT NULL,
  `subtotal` decimal(14,2) NOT NULL DEFAULT 0.00,
  `discount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `tax_rate` decimal(6,3) NOT NULL DEFAULT 0.000,
  `tax_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `grand_total` decimal(14,2) NOT NULL DEFAULT 0.00,
  `paid_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','confirmed','cancelled') NOT NULL DEFAULT 'draft',
  `payment_status` enum('unpaid','partial','paid') NOT NULL DEFAULT 'unpaid',
  `notes` varchar(500) DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancel_reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_no` (`invoice_no`),
  KEY `idx_sale_date` (`sale_date`),
  KEY `idx_sale_customer` (`customer_id`,`sale_date`),
  KEY `idx_sale_farm` (`farm_id`,`sale_date`),
  KEY `idx_sale_status` (`status`,`payment_status`),
  KEY `idx_sale_org` (`organisation_id`,`sale_date`),
  CONSTRAINT `fk_sale_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_sale_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_sale_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `chk_sale_paid` CHECK (`paid_amount` >= 0 and `paid_amount` <= `grand_total`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales`
--

LOCK TABLES `sales` WRITE;
/*!40000 ALTER TABLE `sales` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `schema_migrations`
--

DROP TABLE IF EXISTS `schema_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `schema_migrations` (
  `name` varchar(120) NOT NULL,
  `applied_at` datetime NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schema_migrations`
--

LOCK TABLES `schema_migrations` WRITE;
/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
INSERT INTO `schema_migrations` VALUES ('2026_11_02_password_resets','2026-12-14 00:06:24'),('2026_12_13_saas','2026-12-14 00:06:32'),('2026_12_14_platform','2026-12-14 00:06:33');
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sheds`
--

DROP TABLE IF EXISTS `sheds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sheds` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `shed_number` varchar(30) NOT NULL,
  `shed_type` enum('broiler','layer') NOT NULL,
  `max_capacity` int(10) unsigned NOT NULL,
  `current_bird_count` int(10) unsigned NOT NULL DEFAULT 0,
  `status` enum('active','maintenance','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_shed_number` (`farm_id`,`shed_number`),
  CONSTRAINT `fk_sheds_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `chk_shed_capacity` CHECK (`current_bird_count` <= `max_capacity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sheds`
--

LOCK TABLES `sheds` WRITE;
/*!40000 ALTER TABLE `sheds` DISABLE KEYS */;
/*!40000 ALTER TABLE `sheds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `suppliers`
--

DROP TABLE IF EXISTS `suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `suppliers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `contact_number` varchar(40) DEFAULT NULL,
  `email` varchar(160) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `supplied_products` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_supplier_name` (`name`),
  KEY `idx_suppliers_org` (`organisation_id`),
  CONSTRAINT `fk_suppliers_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `suppliers`
--

LOCK TABLES `suppliers` WRITE;
/*!40000 ALTER TABLE `suppliers` DISABLE KEYS */;
/*!40000 ALTER TABLE `suppliers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `testimonials`
--

DROP TABLE IF EXISTS `testimonials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `testimonials` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `customer_name` varchar(120) NOT NULL,
  `customer_title` varchar(120) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `feedback` text NOT NULL,
  `rating` tinyint(3) unsigned NOT NULL DEFAULT 5,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_rating` CHECK (`rating` between 1 and 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `testimonials`
--

LOCK TABLES `testimonials` WRITE;
/*!40000 ALTER TABLE `testimonials` DISABLE KEYS */;
/*!40000 ALTER TABLE `testimonials` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `translation_usage`
--

DROP TABLE IF EXISTS `translation_usage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `translation_usage` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ip_address` varchar(45) NOT NULL,
  `characters` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tu_ip` (`ip_address`,`created_at`),
  KEY `idx_tu_time` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `translation_usage`
--

LOCK TABLES `translation_usage` WRITE;
/*!40000 ALTER TABLE `translation_usage` DISABLE KEYS */;
/*!40000 ALTER TABLE `translation_usage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `units`
--

DROP TABLE IF EXISTS `units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `units` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(60) NOT NULL,
  `symbol` varchar(20) NOT NULL,
  `kg_factor` decimal(12,4) NOT NULL COMMENT 'Kilograms in one unit',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_unit_symbol` (`organisation_id`,`symbol`),
  CONSTRAINT `fk_units_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `chk_unit_factor` CHECK (`kg_factor` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `units`
--

LOCK TABLES `units` WRITE;
/*!40000 ALTER TABLE `units` DISABLE KEYS */;
INSERT INTO `units` VALUES (1,1,'Kilogram','kg',1.0000,'2026-12-13 19:06:34',NULL),(2,1,'Bag (50 kg)','bag50',50.0000,'2026-12-13 19:06:35',NULL),(3,1,'Bag (25 kg)','bag25',25.0000,'2026-12-13 19:06:35',NULL),(4,1,'Tonne','t',1000.0000,'2026-12-13 19:06:35',NULL);
/*!40000 ALTER TABLE `units` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_farms`
--

DROP TABLE IF EXISTS `user_farms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_farms` (
  `user_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`farm_id`),
  KEY `fk_uf_farm` (`farm_id`),
  CONSTRAINT `fk_uf_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_uf_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_farms`
--

LOCK TABLES `user_farms` WRITE;
/*!40000 ALTER TABLE `user_farms` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_farms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `role_id` int(10) unsigned NOT NULL,
  `organisation_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(120) NOT NULL,
  `email` varchar(160) NOT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `locale` varchar(10) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `avatar` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `must_change_password` tinyint(1) NOT NULL DEFAULT 0,
  `password_changed_at` datetime DEFAULT NULL,
  `last_login_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_role` (`role_id`),
  KEY `fk_users_org` (`organisation_id`),
  CONSTRAINT `fk_users_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,1,1,'System Administrator','admin@poultrypro.test',NULL,NULL,'$2y$10$MdshQEWCF1vbb5/lKhAwJ.xo1Vvc6yjvhddXC.RHVPoxjD7zIPgTK',NULL,'active',1,NULL,NULL,'2026-12-13 19:06:35',NULL,NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vaccination_records`
--

DROP TABLE IF EXISTS `vaccination_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vaccination_records` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` int(10) unsigned NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `vaccination_id` int(10) unsigned NOT NULL,
  `scheduled_date` date NOT NULL,
  `given_date` date DEFAULT NULL,
  `next_date` date DEFAULT NULL,
  `doses` decimal(14,3) DEFAULT NULL,
  `veterinarian` varchar(120) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('scheduled','given','missed','cancelled') NOT NULL DEFAULT 'scheduled',
  `usage_id` int(10) unsigned DEFAULT NULL COMMENT 'Stock consumed when given',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_vr_sched` (`status`,`scheduled_date`),
  KEY `idx_vr_batch` (`batch_id`),
  KEY `fk_vr_farm` (`farm_id`),
  KEY `fk_vr_vac` (`vaccination_id`),
  KEY `fk_vr_usage` (`usage_id`),
  CONSTRAINT `fk_vr_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_vr_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_vr_usage` FOREIGN KEY (`usage_id`) REFERENCES `medicine_usage` (`id`),
  CONSTRAINT `fk_vr_vac` FOREIGN KEY (`vaccination_id`) REFERENCES `vaccinations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vaccination_records`
--

LOCK TABLES `vaccination_records` WRITE;
/*!40000 ALTER TABLE `vaccination_records` DISABLE KEYS */;
/*!40000 ALTER TABLE `vaccination_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vaccinations`
--

DROP TABLE IF EXISTS `vaccinations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vaccinations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` int(10) unsigned NOT NULL,
  `name` varchar(160) NOT NULL,
  `disease` varchar(160) DEFAULT NULL,
  `medicine_id` int(10) unsigned DEFAULT NULL,
  `batch_type` enum('all','broiler','layer','breeder') NOT NULL DEFAULT 'all',
  `age_days` int(10) unsigned NOT NULL DEFAULT 0,
  `repeat_days` int(10) unsigned DEFAULT NULL,
  `route` varchar(60) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_vac_med` (`medicine_id`),
  KEY `idx_vac_org` (`organisation_id`),
  CONSTRAINT `fk_vac_med` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`),
  CONSTRAINT `fk_vac_org` FOREIGN KEY (`organisation_id`) REFERENCES `organisations` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vaccinations`
--

LOCK TABLES `vaccinations` WRITE;
/*!40000 ALTER TABLE `vaccinations` DISABLE KEYS */;
/*!40000 ALTER TABLE `vaccinations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `website_settings`
--

DROP TABLE IF EXISTS `website_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `website_settings` (
  `setting_key` varchar(80) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `website_settings`
--

LOCK TABLES `website_settings` WRITE;
/*!40000 ALTER TABLE `website_settings` DISABLE KEYS */;
INSERT INTO `website_settings` VALUES ('ads_txt_extra','',NULL),('adsense_client','',NULL),('adsense_enabled','0',NULL),('adsense_slot_article','',NULL),('adsense_slot_article_end','',NULL),('adsense_slot_listing','',NULL),('company_name','PoultryPro',NULL),('company_tagline','Poultry farm management software',NULL),('editorial_name','PoultryPro Editorial Team',NULL),('favicon','',NULL),('google_site_verification','',NULL),('logo','',NULL),('price_currency','GBP',NULL),('price_enterprise','',NULL),('price_professional','',NULL),('price_starter','',NULL),('public_email','contact@webixcore.com',NULL),('seo_description','',NULL),('seo_title','',NULL),('show_testimonials','1',NULL),('social_facebook','',NULL),('social_instagram','',NULL),('social_linkedin','',NULL),('social_x','',NULL),('social_youtube','',NULL);
/*!40000 ALTER TABLE `website_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `weight_records`
--

DROP TABLE IF EXISTS `weight_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `weight_records` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `record_date` date NOT NULL,
  `farm_id` int(10) unsigned NOT NULL,
  `shed_id` int(10) unsigned NOT NULL,
  `batch_id` int(10) unsigned NOT NULL,
  `sample_size` int(10) unsigned NOT NULL,
  `avg_weight_g` decimal(9,1) NOT NULL,
  `min_weight_g` decimal(9,1) DEFAULT NULL,
  `max_weight_g` decimal(9,1) DEFAULT NULL,
  `uniformity_pct` decimal(5,2) DEFAULT NULL COMMENT 'Share of the sample within 10% of the average',
  `notes` varchar(255) DEFAULT NULL,
  `status` enum('posted','cancelled') NOT NULL DEFAULT 'posted',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_wt_batch` (`batch_id`,`record_date`),
  KEY `idx_wt_farm` (`farm_id`,`record_date`),
  KEY `fk_wt_shed` (`shed_id`),
  CONSTRAINT `fk_wt_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`),
  CONSTRAINT `fk_wt_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_wt_shed` FOREIGN KEY (`shed_id`) REFERENCES `sheds` (`id`),
  CONSTRAINT `chk_wt_positive` CHECK (`avg_weight_g` > 0 and `sample_size` > 0),
  CONSTRAINT `chk_wt_uniformity` CHECK (`uniformity_pct` is null or `uniformity_pct` >= 0 and `uniformity_pct` <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `weight_records`
--

LOCK TABLES `weight_records` WRITE;
/*!40000 ALTER TABLE `weight_records` DISABLE KEYS */;
/*!40000 ALTER TABLE `weight_records` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed
