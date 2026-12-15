/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.20-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: omeka_export
-- ------------------------------------------------------
-- Server version	10.11.20-MariaDB-ubu2204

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
-- Table structure for table `api_key`
--

DROP TABLE IF EXISTS `api_key`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `api_key` (
  `id` varchar(32) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `label` varchar(255) NOT NULL,
  `credential_hash` varchar(60) NOT NULL,
  `last_ip` varbinary(16) DEFAULT NULL COMMENT '(DC2Type:ip_address)',
  `last_accessed` datetime DEFAULT NULL,
  `created` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_C912ED9D7E3C61F9` (`owner_id`),
  CONSTRAINT `FK_C912ED9D7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `api_key`
--

LOCK TABLES `api_key` WRITE;
/*!40000 ALTER TABLE `api_key` DISABLE KEYS */;
INSERT INTO `api_key` VALUES
('VVnUxUBYBaZJg5G4wpr9ZgZKPhAgFXdS',1,'admin','$2y$10$Gn4iap7PUW9jkIO332FT2uR8NPqdhcK5arbxfyZaelvfxlT2uOt3S','¨\0','2026-12-15 15:29:41','2026-12-09 16:13:23');
/*!40000 ALTER TABLE `api_key` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `asset`
--

DROP TABLE IF EXISTS `asset`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `asset` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `media_type` varchar(255) NOT NULL,
  `storage_id` varchar(190) NOT NULL,
  `extension` varchar(255) DEFAULT NULL,
  `alt_text` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_2AF5A5C5CC5DB90` (`storage_id`),
  KEY `IDX_2AF5A5C7E3C61F9` (`owner_id`),
  CONSTRAINT `FK_2AF5A5C7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `asset`
--

LOCK TABLES `asset` WRITE;
/*!40000 ALTER TABLE `asset` DISABLE KEYS */;
INSERT INTO `asset` VALUES
(1,1,'banner.jpg','image/jpeg','5d25518e2f6881956ac572813c84bb9d93f8ce4c','jpg','https://www.pexels.com/fr-fr/photo/etoiles-stars-celebrites-astronomie-8022681/');
/*!40000 ALTER TABLE `asset` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `faceted_browse_category`
--

DROP TABLE IF EXISTS `faceted_browse_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `faceted_browse_category` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `site_id` int(11) NOT NULL,
  `page_id` int(10) unsigned NOT NULL,
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `query` longtext NOT NULL,
  `sort_by` varchar(255) DEFAULT NULL,
  `sort_order` varchar(255) DEFAULT NULL,
  `helper_text` longtext DEFAULT NULL,
  `helper_text_button_label` varchar(255) DEFAULT NULL,
  `value_facet_mode` varchar(255) DEFAULT NULL,
  `position` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_3AFD1257E3C61F9` (`owner_id`),
  KEY `IDX_3AFD125F6BD1646` (`site_id`),
  KEY `IDX_3AFD125C4663E4` (`page_id`),
  CONSTRAINT `FK_3AFD1257E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_3AFD125C4663E4` FOREIGN KEY (`page_id`) REFERENCES `faceted_browse_page` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_3AFD125F6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faceted_browse_category`
--

LOCK TABLES `faceted_browse_category` WRITE;
/*!40000 ALTER TABLE `faceted_browse_category` DISABLE KEYS */;
INSERT INTO `faceted_browse_category` VALUES
(1,1,1,1,'2026-12-09 17:21:25','2026-12-15 15:29:41','All resources','','title','asc','Write some words in the search box, or click on a type, a collection, a subject or a month. You can use several filters at the same time.','How to search','and',1);
/*!40000 ALTER TABLE `faceted_browse_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `faceted_browse_column`
--

DROP TABLE IF EXISTS `faceted_browse_column`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `faceted_browse_column` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` int(10) unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` varchar(255) NOT NULL,
  `exclude_sort_by` tinyint(1) NOT NULL,
  `data` longtext NOT NULL COMMENT '(DC2Type:json)',
  `position` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_81AF52F612469DE2` (`category_id`),
  CONSTRAINT `FK_81AF52F612469DE2` FOREIGN KEY (`category_id`) REFERENCES `faceted_browse_category` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faceted_browse_column`
--

LOCK TABLES `faceted_browse_column` WRITE;
/*!40000 ALTER TABLE `faceted_browse_column` DISABLE KEYS */;
INSERT INTO `faceted_browse_column` VALUES
(1,1,'Title','title',0,'[]',1),
(2,1,'Type','resource_class',0,'[]',2),
(3,1,'Date','value',0,'{\"property_term\":\"dcterms:date\",\"max_values\":1}',3);
/*!40000 ALTER TABLE `faceted_browse_column` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `faceted_browse_facet`
--

DROP TABLE IF EXISTS `faceted_browse_facet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `faceted_browse_facet` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` int(10) unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` varchar(255) NOT NULL,
  `data` longtext NOT NULL COMMENT '(DC2Type:json)',
  `position` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_13E44E7312469DE2` (`category_id`),
  CONSTRAINT `FK_13E44E7312469DE2` FOREIGN KEY (`category_id`) REFERENCES `faceted_browse_category` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faceted_browse_facet`
--

LOCK TABLES `faceted_browse_facet` WRITE;
/*!40000 ALTER TABLE `faceted_browse_facet` DISABLE KEYS */;
INSERT INTO `faceted_browse_facet` VALUES
(1,1,'Search','full_text','[]',1),
(2,1,'Type','resource_class','{\"select_type\":\"single_list\",\"class_ids\":[33,34,31]}',2),
(3,1,'Collection','item_set','{\"select_type\":\"single_list\",\"item_set_ids\":[1,2,3]}',3),
(4,1,'Subject (UAT)','value','{\"property_id\":3,\"query_type\":\"eq\",\"select_type\":\"multiple_list\",\"truncate_values\":\"15\",\"values\":\"Mars\\nThe Sun\\nMilky Way Galaxy\\nThe Moon\\nInternational Space Station\\nJames Webb Space Telescope\\nAsteroids\\nHubble Space Telescope\\nStar formation\\nNebulae\\nSolar system\\nSpace research\\nEarth (planet)\\nLunar surface\\nJupiter\\nSpace telescopes\\nSpace probes\\nInterstellar dust\\nAndromeda Galaxy\\nMicrogravity\\nGravitational lensing\\nNeutron stars\\nVolcanoes\\nEuropa\\nMagnetic fields\\nGamma-ray bursts\\nField of view\\nSpace weather\\nExoplanets\\nSaturn\\nStar clusters\\nInterstellar filaments\\nDark energy\\nGalactic center\\nMartian satellites\\nRegolith\\nDetection\\nSupermassive black holes\\nSpectroscopy\\nChemical abundances\\nUpper atmosphere\\nInterstellar clouds\\nHeliophysics\\nDark interstellar clouds\\nCarbon dioxide\\nGalaxy clusters\\nLarge Magellanic Cloud\\nThermosphere\\nSolar wind\\nMeteor showers\\nOcean tides\\nVernal equinox\\nWhite dwarf stars\\nObservatories\\nMeteors\\nSpiral arms\\nStellar winds\\nVenus\\nDense interstellar clouds\\nAzimuth\\nCalibration\\nInterstellar medium\\nOrbiters\\nPlanet formation\\nGround telescopes\\nExtrasolar rocky planets\\nGlobular star clusters\\nSurveys\\nConstellations\\nGravitational waves\\nSupernova remnants\\nMolecular clouds\\nLibration\\nAstrobiology\\nCraters\\nStar forming regions\\nAstronomical techniques\\nStellar populations\\nSurface composition\\nEnceladus\\nMagnitude\\nAstronomical instrumentation\\nOpposition\\nReflection nebulae\\nAstrophotography\\nIonization\\nAccretion\\nAperture\\nMercury (planet)\\nMassive stars\\nOccultation\\nDark matter\\nPlanetary science\\nRovers\\nNear-Earth objects\\nInterstellar magnetic fields\\nHeliosphere\\nAtmospheric clouds\\nBrown dwarfs\\nVery Large Telescope\\nDynamical evolution\\nTermination shock\\nCosmic rays\\nEmission nebulae\\nHerbig-Haro objects\\nRed giant stars\\nActive galactic nuclei\\nGalaxy pairs\\nSpiral galaxies\\nType Ia supernovae\\nHabitable zone\\nSmall Magellanic Cloud\\nOptical telescopes\\nSolar flares\\nTides\\nLight pollution\\nGravitational microlensing\\nAmateur astronomers\\nEcliptic longitude\\nRight ascension\\nPosition angle\\nPulsars\\nGalactic bulge\\nGalaxy evolution\\nZenith\\nGravitational wave sources\\nSolar system gas giant planets\\nMagnetotail\\nDwarf galaxies\\nComets\\nX-ray telescopes\\nActive galaxies\\nX-ray astronomy\\nSolar storm\\nGlaciers\\nMass spectrometry\\nStellar jets\\nAmateur astronomy\\nBinoculars\\nSolar activity\\nBlack holes\\nSolstice\\nRedshifted\\nLight year\\nElliptical orbits\\nZodiacal cloud\\nEvaporating gaseous globules\\nInfrared astronomy\\nPre-biotic astrochemistry\\nMeteorites\\nHydrosphere\\nAsteroid belt\\nLanders\\nInterstellar medium wind\\nFast solar wind\\nSlow solar wind\\nPlanetary nebulae\\nAsteroseismology\\nLarge-scale structure of the universe\\nInteracting galaxies\\nGalactic archaeology\\nCompanion galaxies\\nDirect imaging\\nSolar analogs\\nStellar distance\\nRR Lyrae variable stars\\nStellar evolution\\nStellar activity\\nWinter solstice\\nLimiting magnitude\\nNight vision\\nLIGO\\nSurface processes\\nBarred spiral galaxies\\nCircular orbits\\nDust composition\\nGamma-ray sources\\nAsteroid satellites\\nGaia\\nCommon envelope evolution\\nStellar mergers\\nStarburst galaxies\\nElliptical galaxies\\nAstrophysicists\\nRadial velocity\\nClose binary stars\\nDoppler shift\\nSolar granules\\nPlanetary mineralogy\\nPlate tectonics\\nOptical bursts\\nX-ray point sources\\nFireballs\\nCircumgalactic medium\\nIntergalactic medium\\nPlanetary alignment\\nStellar feedback\\nFree floating planets\\nGalaxy mergers\\nCosmology\\nTheoretical models\\nMagellanic Clouds\\nAtmospheric circulation\\nAstronomical methods\\nCosmological models\\nSecondary mirror\\nReionization\\nPhotometer\\nRadio telescopes\\nBiosignatures\\nRadio transient sources\\nNitrous oxide\\nMultiple stars\\nPhotometry\\nLow mass stars\\nStratosphere\\nLightning\\nPopulation III stars\\nKuiper belt\\nSolar system terrestrial planets\\nAperture synthesis\\nSolar radiation\\nBrightness temperature\\nHubble constant\\nX-ray binary stars\\nLine positions\\nTrojan asteroids\\nExoplanet detection methods\\nHot Jupiters\\nCore-collapse supernovae\\nGeological processes\\nCompanion stars\\nTrans-Neptunian objects\\nEarly universe\\nAlgorithms\\nMethane\\nAtmospheric structure\\nSolar system planets\\nAtmospheric dynamics\\nLunar science\\nInfrared telescopes\\nPrimary mirror\\nExoplanet atmospheres\\nStellar surfaces\\nGravitational interaction\\nDwarf irregular galaxies\\nSpace plasmas\\nGamma-ray observatories\\nMeteor streams\\nPerihelion\\nRadio sources\\nMeridian\\nO stars\\nConjunction\\nMolecular gas\\nPerigee\\nNeptune\\nTriton\\nCelestial mechanics\\nSupernovae\\nSpace debris\\nProplyds\\nDwarf stars\\nGanymede\\nCallisto\\nLunar maria\\nSurface gravity\\nSpokes\\nAuroral oval\\nH II regions\\nLunar phase\\nSunspots\\nAnalemma\\nOblateness\\nEquinox\\nTriangulum Galaxy\\nVariable stars\\nNuclear fusion\"}',5),
(5,1,'Month','value','{\"property_id\":7,\"query_type\":\"in\",\"select_type\":\"single_list\",\"truncate_values\":\"\",\"values\":\"2026-12\\n2026-11\\n2026-10\\n2026-09\\n2026-08\"}',6);
/*!40000 ALTER TABLE `faceted_browse_facet` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `faceted_browse_page`
--

DROP TABLE IF EXISTS `faceted_browse_page`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `faceted_browse_page` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `site_id` int(11) NOT NULL,
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `resource_type` varchar(255) NOT NULL,
  `thumbnail_type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_96A2980D7E3C61F9` (`owner_id`),
  KEY `IDX_96A2980DF6BD1646` (`site_id`),
  CONSTRAINT `FK_96A2980D7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_96A2980DF6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faceted_browse_page`
--

LOCK TABLES `faceted_browse_page` WRITE;
/*!40000 ALTER TABLE `faceted_browse_page` DISABLE KEYS */;
INSERT INTO `faceted_browse_page` VALUES
(1,1,1,'2026-12-09 17:21:25','2026-12-09 19:06:02','Search','items','medium');
/*!40000 ALTER TABLE `faceted_browse_page` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fulltext_search`
--

DROP TABLE IF EXISTS `fulltext_search`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `fulltext_search` (
  `id` int(11) NOT NULL,
  `resource` varchar(190) NOT NULL,
  `owner_id` int(11) DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL,
  `title` longtext DEFAULT NULL,
  `text` longtext DEFAULT NULL,
  PRIMARY KEY (`id`,`resource`),
  KEY `IDX_AA31FE4A7E3C61F9` (`owner_id`),
  FULLTEXT KEY `IDX_AA31FE4A2B36786B3B8BA7C7` (`title`,`text`),
  CONSTRAINT `FK_AA31FE4A7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fulltext_search`
--

LOCK TABLES `fulltext_search` WRITE;
/*!40000 ALTER TABLE `fulltext_search` DISABLE KEYS */;
INSERT INTO `fulltext_search` VALUES
(1,'item_sets',1,1,'APOD Images','APOD Images\nAstronomy pictures from NASA\'s Astronomy Picture of the Day.'),
(2,'item_sets',1,1,'NASA Videos','NASA Videos\nExplanatory videos from NASA\'s YouTube channel.'),
(2,'site_pages',1,1,'Welcome','Welcome to the Astronomy Digital Library! This free library brings together space pictures, articles and videos from NASA, all in one place. Every resource links to its original page and is described with subjects from the Unified Astronomy Thesaurus (UAT), so you can easily find related resources.\n\nEnjoy!\n'),
(3,'item_sets',1,1,'NASA Science Articles','NASA Science Articles\nPopular science articles from NASA Science.'),
(3,'site_pages',1,1,'About','We are a group of students from the Universidad de Granada. We made this library for the course Gesti√≥n de Recursos Digitales (2026). Everything here comes from NASA and is free to use.\n\nContent\n\n\n	Images from APOD (Astronomy Picture of the Day), with the explanation written by astronomers.\n	Articles from NASA Science, with the full text.\n	Videos from the NASA YouTube channel. You can watch them on the item page.\n\n\nSources and subjects\n\nEach resource has a link to its original page (the Source field). We describe the resources with Dublin Core and give them subjects from the Unified Astronomy Thesaurus (UAT), a list of astronomy terms used by scientists. Click on a subject to see the other resources about it.\n\nHow we fill the library\n\nWe wrote a small Python program. It downloads the last resources of the three sources, cleans them, finds their UAT subjects and adds them here. When we run it again, it only adds the new ones. The code is on GitHub.\n'),
(4,'site_pages',1,1,'Tutorial','Here is how to add a resource by hand. You need an account for the admin area, so ask us first.\n\n1. Log in\n\nGo to the admin area and log in (/admin)\n\n2. Create the item\n\n\n	In the menu on the left, click Items, then Add new item.\n	In Resource template, choose Image, Video or Article. You then see the fields to fill in. The required ones are marked.\n\n\n3. Fill in the fields\n\n\n	Title: the title of the original page.\n	Description: a short summary\n	Creator: the author, or the credit of the image.\n	Date: the publication date, like 2026-12-08.\n	Source: the link to the original page.\n	Rights: the license or credit, for example Credit: NASA.\n	Language: en for English.\n	Identifier: a code that no other item has. We use the source and the date or id, for example apod-2026-12-08 or youtube- + the video id.\n	Content (only for articles): the full text.\n\n\n4. Add UAT subjects\n\n\n	Look for the topic on astrothesaurus.org, for example \"Black holes\".\n	Copy the URI of the term, for example http://astrothesaurus.org/uat/162.\n	In Subject, choose the type URI, paste the URI and write the name of the term as label.\n	Add one value per subject. Two to six subjects is enough.\n\n\n5. Add the media\n\nOpen the Media tab:\n\n\n	For an image, choose URL and paste the address of the image, or Upload to send a file from your computer.\n	For a video, choose YouTube and paste the link of the video.\n\n\n6. Choose the collection and save\n\nIn the Item sets tab, choose the collection (APOD Images, NASA Videos or NASA Science Articles). In the Sites tab, check that Astronomy Digital Library is selected. Then click Add. Your item is now in Browse and Search.\n\nDelete a resource\n\nIn the admin area, open Items, find the item and click Delete. Our program never deletes anything, so this is the only way.\n');
/*!40000 ALTER TABLE `fulltext_search` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item`
--

DROP TABLE IF EXISTS `item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `item` (
  `id` int(11) NOT NULL,
  `primary_media_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_1F1B251ECBE0B084` (`primary_media_id`),
  CONSTRAINT `FK_1F1B251EBF396750` FOREIGN KEY (`id`) REFERENCES `resource` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_1F1B251ECBE0B084` FOREIGN KEY (`primary_media_id`) REFERENCES `media` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item`
--

LOCK TABLES `item` WRITE;
/*!40000 ALTER TABLE `item` DISABLE KEYS */;
/*!40000 ALTER TABLE `item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_item_set`
--

DROP TABLE IF EXISTS `item_item_set`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_item_set` (
  `item_id` int(11) NOT NULL,
  `item_set_id` int(11) NOT NULL,
  PRIMARY KEY (`item_id`,`item_set_id`),
  KEY `IDX_6D0C9625126F525E` (`item_id`),
  KEY `IDX_6D0C9625960278D7` (`item_set_id`),
  CONSTRAINT `FK_6D0C9625126F525E` FOREIGN KEY (`item_id`) REFERENCES `item` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_6D0C9625960278D7` FOREIGN KEY (`item_set_id`) REFERENCES `item_set` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_item_set`
--

LOCK TABLES `item_item_set` WRITE;
/*!40000 ALTER TABLE `item_item_set` DISABLE KEYS */;
/*!40000 ALTER TABLE `item_item_set` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_set`
--

DROP TABLE IF EXISTS `item_set`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_set` (
  `id` int(11) NOT NULL,
  `is_open` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `FK_1015EEEBF396750` FOREIGN KEY (`id`) REFERENCES `resource` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_set`
--

LOCK TABLES `item_set` WRITE;
/*!40000 ALTER TABLE `item_set` DISABLE KEYS */;
INSERT INTO `item_set` VALUES
(1,0),
(2,0),
(3,0);
/*!40000 ALTER TABLE `item_set` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_site`
--

DROP TABLE IF EXISTS `item_site`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_site` (
  `item_id` int(11) NOT NULL,
  `site_id` int(11) NOT NULL,
  PRIMARY KEY (`item_id`,`site_id`),
  KEY `IDX_A1734D1F126F525E` (`item_id`),
  KEY `IDX_A1734D1FF6BD1646` (`site_id`),
  CONSTRAINT `FK_A1734D1F126F525E` FOREIGN KEY (`item_id`) REFERENCES `item` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_A1734D1FF6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_site`
--

LOCK TABLES `item_site` WRITE;
/*!40000 ALTER TABLE `item_site` DISABLE KEYS */;
/*!40000 ALTER TABLE `item_site` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job`
--

DROP TABLE IF EXISTS `job`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `job` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `pid` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `class` varchar(255) NOT NULL,
  `args` longtext DEFAULT NULL COMMENT '(DC2Type:json_array)',
  `log` longtext DEFAULT NULL,
  `started` datetime NOT NULL,
  `ended` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_FBD8E0F87E3C61F9` (`owner_id`),
  CONSTRAINT `FK_FBD8E0F87E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job`
--

LOCK TABLES `job` WRITE;
/*!40000 ALTER TABLE `job` DISABLE KEYS */;
/*!40000 ALTER TABLE `job` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `media`
--

DROP TABLE IF EXISTS `media`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `media` (
  `id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `ingester` varchar(255) NOT NULL,
  `renderer` varchar(255) NOT NULL,
  `data` longtext DEFAULT NULL COMMENT '(DC2Type:json_array)',
  `source` longtext DEFAULT NULL,
  `media_type` varchar(190) DEFAULT NULL,
  `storage_id` varchar(190) DEFAULT NULL,
  `extension` varchar(255) DEFAULT NULL,
  `sha256` char(64) DEFAULT NULL,
  `size` bigint(20) DEFAULT NULL,
  `has_original` tinyint(1) NOT NULL,
  `has_thumbnails` tinyint(1) NOT NULL,
  `position` int(11) DEFAULT NULL,
  `lang` varchar(190) DEFAULT NULL,
  `alt_text` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_6A2CA10C5CC5DB90` (`storage_id`),
  KEY `IDX_6A2CA10C126F525E` (`item_id`),
  KEY `item_position` (`item_id`,`position`),
  KEY `media_type` (`media_type`),
  CONSTRAINT `FK_6A2CA10C126F525E` FOREIGN KEY (`item_id`) REFERENCES `item` (`id`),
  CONSTRAINT `FK_6A2CA10CBF396750` FOREIGN KEY (`id`) REFERENCES `resource` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `media`
--

LOCK TABLES `media` WRITE;
/*!40000 ALTER TABLE `media` DISABLE KEYS */;
/*!40000 ALTER TABLE `media` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migration`
--

DROP TABLE IF EXISTS `migration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migration` (
  `version` varchar(16) NOT NULL,
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migration`
--

LOCK TABLES `migration` WRITE;
/*!40000 ALTER TABLE `migration` DISABLE KEYS */;
INSERT INTO `migration` VALUES
('20171128053327'),
('20180412035023'),
('20180919072656'),
('20180924033501'),
('20181002015551'),
('20181004043735'),
('20181106060421'),
('20190307043537'),
('20190319020708'),
('20190412090532'),
('20190423040354'),
('20190423071228'),
('20190514061351'),
('20190515055359'),
('20190729023728'),
('20190809092609'),
('20190815062003'),
('20200224022356'),
('20200226064602'),
('20200325091157'),
('20200326091310'),
('20200803000000'),
('20200831000000'),
('20210205101827'),
('20210225095734'),
('20210810083804'),
('20220718090449'),
('20220824103916'),
('20230124033031'),
('20230410074846'),
('20230523085358'),
('20230601060113'),
('20230713101012'),
('20231016000000'),
('20240103030617'),
('20240219000000'),
('20240614123811');
/*!40000 ALTER TABLE `migration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `module`
--

DROP TABLE IF EXISTS `module`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `module` (
  `id` varchar(190) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `version` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `module`
--

LOCK TABLES `module` WRITE;
/*!40000 ALTER TABLE `module` DISABLE KEYS */;
INSERT INTO `module` VALUES
('CSSEditor',1,'1.3.1'),
('FacetedBrowse',1,'1.10.1');
/*!40000 ALTER TABLE `module` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_creation`
--

DROP TABLE IF EXISTS `password_creation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_creation` (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `user_id` int(11) NOT NULL,
  `created` datetime NOT NULL,
  `activate` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_C77917B4A76ED395` (`user_id`),
  CONSTRAINT `FK_C77917B4A76ED395` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_creation`
--

LOCK TABLES `password_creation` WRITE;
/*!40000 ALTER TABLE `password_creation` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_creation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `property`
--

DROP TABLE IF EXISTS `property`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `property` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `vocabulary_id` int(11) NOT NULL,
  `local_name` varchar(190) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `label` varchar(255) NOT NULL,
  `comment` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_8BF21CDEAD0E05F6623C14D5` (`vocabulary_id`,`local_name`),
  KEY `IDX_8BF21CDE7E3C61F9` (`owner_id`),
  KEY `IDX_8BF21CDEAD0E05F6` (`vocabulary_id`),
  CONSTRAINT `FK_8BF21CDE7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_8BF21CDEAD0E05F6` FOREIGN KEY (`vocabulary_id`) REFERENCES `vocabulary` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `property`
--

LOCK TABLES `property` WRITE;
/*!40000 ALTER TABLE `property` DISABLE KEYS */;
INSERT INTO `property` VALUES
(1,NULL,1,'title','Title','A name given to the resource.'),
(2,NULL,1,'creator','Creator','An entity primarily responsible for making the resource.'),
(3,NULL,1,'subject','Subject','The topic of the resource.'),
(4,NULL,1,'description','Description','An account of the resource.'),
(5,NULL,1,'publisher','Publisher','An entity responsible for making the resource available.'),
(6,NULL,1,'contributor','Contributor','An entity responsible for making contributions to the resource.'),
(7,NULL,1,'date','Date','A point or period of time associated with an event in the lifecycle of the resource.'),
(8,NULL,1,'type','Type','The nature or genre of the resource.'),
(9,NULL,1,'format','Format','The file format, physical medium, or dimensions of the resource.'),
(10,NULL,1,'identifier','Identifier','An unambiguous reference to the resource within a given context.'),
(11,NULL,1,'source','Source','A related resource from which the described resource is derived.'),
(12,NULL,1,'language','Language','A language of the resource.'),
(13,NULL,1,'relation','Relation','A related resource.'),
(14,NULL,1,'coverage','Coverage','The spatial or temporal topic of the resource, the spatial applicability of the resource, or the jurisdiction under which the resource is relevant.'),
(15,NULL,1,'rights','Rights','Information about rights held in and over the resource.'),
(16,NULL,1,'audience','Audience','A class of entity for whom the resource is intended or useful.'),
(17,NULL,1,'alternative','Alternative Title','An alternative name for the resource.'),
(18,NULL,1,'tableOfContents','Table Of Contents','A list of subunits of the resource.'),
(19,NULL,1,'abstract','Abstract','A summary of the resource.'),
(20,NULL,1,'created','Date Created','Date of creation of the resource.'),
(21,NULL,1,'valid','Date Valid','Date (often a range) of validity of a resource.'),
(22,NULL,1,'available','Date Available','Date (often a range) that the resource became or will become available.'),
(23,NULL,1,'issued','Date Issued','Date of formal issuance (e.g., publication) of the resource.'),
(24,NULL,1,'modified','Date Modified','Date on which the resource was changed.'),
(25,NULL,1,'extent','Extent','The size or duration of the resource.'),
(26,NULL,1,'medium','Medium','The material or physical carrier of the resource.'),
(27,NULL,1,'isVersionOf','Is Version Of','A related resource of which the described resource is a version, edition, or adaptation.'),
(28,NULL,1,'hasVersion','Has Version','A related resource that is a version, edition, or adaptation of the described resource.'),
(29,NULL,1,'isReplacedBy','Is Replaced By','A related resource that supplants, displaces, or supersedes the described resource.'),
(30,NULL,1,'replaces','Replaces','A related resource that is supplanted, displaced, or superseded by the described resource.'),
(31,NULL,1,'isRequiredBy','Is Required By','A related resource that requires the described resource to support its function, delivery, or coherence.'),
(32,NULL,1,'requires','Requires','A related resource that is required by the described resource to support its function, delivery, or coherence.'),
(33,NULL,1,'isPartOf','Is Part Of','A related resource in which the described resource is physically or logically included.'),
(34,NULL,1,'hasPart','Has Part','A related resource that is included either physically or logically in the described resource.'),
(35,NULL,1,'isReferencedBy','Is Referenced By','A related resource that references, cites, or otherwise points to the described resource.'),
(36,NULL,1,'references','References','A related resource that is referenced, cited, or otherwise pointed to by the described resource.'),
(37,NULL,1,'isFormatOf','Is Format Of','A related resource that is substantially the same as the described resource, but in another format.'),
(38,NULL,1,'hasFormat','Has Format','A related resource that is substantially the same as the pre-existing described resource, but in another format.'),
(39,NULL,1,'conformsTo','Conforms To','An established standard to which the described resource conforms.'),
(40,NULL,1,'spatial','Spatial Coverage','Spatial characteristics of the resource.'),
(41,NULL,1,'temporal','Temporal Coverage','Temporal characteristics of the resource.'),
(42,NULL,1,'mediator','Mediator','An entity that mediates access to the resource and for whom the resource is intended or useful.'),
(43,NULL,1,'dateAccepted','Date Accepted','Date of acceptance of the resource.'),
(44,NULL,1,'dateCopyrighted','Date Copyrighted','Date of copyright.'),
(45,NULL,1,'dateSubmitted','Date Submitted','Date of submission of the resource.'),
(46,NULL,1,'educationLevel','Audience Education Level','A class of entity, defined in terms of progression through an educational or training context, for which the described resource is intended.'),
(47,NULL,1,'accessRights','Access Rights','Information about who can access the resource or an indication of its security status.'),
(48,NULL,1,'bibliographicCitation','Bibliographic Citation','A bibliographic reference for the resource.'),
(49,NULL,1,'license','License','A legal document giving official permission to do something with the resource.'),
(50,NULL,1,'rightsHolder','Rights Holder','A person or organization owning or managing rights over the resource.'),
(51,NULL,1,'provenance','Provenance','A statement of any changes in ownership and custody of the resource since its creation that are significant for its authenticity, integrity, and interpretation.'),
(52,NULL,1,'instructionalMethod','Instructional Method','A process, used to engender knowledge, attitudes and skills, that the described resource is designed to support.'),
(53,NULL,1,'accrualMethod','Accrual Method','The method by which items are added to a collection.'),
(54,NULL,1,'accrualPeriodicity','Accrual Periodicity','The frequency with which items are added to a collection.'),
(55,NULL,1,'accrualPolicy','Accrual Policy','The policy governing the addition of items to a collection.'),
(56,NULL,3,'affirmedBy','affirmedBy','A legal decision that affirms a ruling.'),
(57,NULL,3,'annotates','annotates','Critical or explanatory note for a Document.'),
(58,NULL,3,'authorList','list of authors','An ordered list of authors. Normally, this list is seen as a priority list that order authors by importance.'),
(59,NULL,3,'citedBy','cited by','Relates a document to another document that cites the\nfirst document.'),
(60,NULL,3,'cites','cites','Relates a document to another document that is cited\nby the first document as reference, comment, review, quotation or for\nanother purpose.'),
(61,NULL,3,'contributorList','list of contributors','An ordered list of contributors. Normally, this list is seen as a priority list that order contributors by importance.'),
(62,NULL,3,'court','court','A court associated with a legal document; for example, that which issues a decision.'),
(63,NULL,3,'degree','degree','The thesis degree.'),
(64,NULL,3,'director','director','A Film director.'),
(65,NULL,3,'distributor','distributor','Distributor of a document or a collection of documents.'),
(66,NULL,3,'editor','editor','A person having managerial and sometimes policy-making responsibility for the editorial part of a publishing firm or of a newspaper, magazine, or other publication.'),
(67,NULL,3,'editorList','list of editors','An ordered list of editors. Normally, this list is seen as a priority list that order editors by importance.'),
(68,NULL,3,'interviewee','interviewee','An agent that is interviewed by another agent.'),
(69,NULL,3,'interviewer','interviewer','An agent that interview another agent.'),
(70,NULL,3,'issuer','issuer','An entity responsible for issuing often informally published documents such as press releases, reports, etc.'),
(71,NULL,3,'organizer','organizer','The organizer of an event; includes conference organizers, but also government agencies or other bodies that are responsible for conducting hearings.'),
(72,NULL,3,'owner','owner','Owner of a document or a collection of documents.'),
(73,NULL,3,'performer','performer',NULL),
(74,NULL,3,'presentedAt','presented at','Relates a document to an event; for example, a paper to a conference.'),
(75,NULL,3,'presents','presents','Relates an event to associated documents; for example, conference to a paper.'),
(76,NULL,3,'producer','producer','Producer of a document or a collection of documents.'),
(77,NULL,3,'recipient','recipient','An agent that receives a communication document.'),
(78,NULL,3,'reproducedIn','reproducedIn','The resource in which another resource is reproduced.'),
(79,NULL,3,'reversedBy','reversedBy','A legal decision that reverses a ruling.'),
(80,NULL,3,'reviewOf','review of','Relates a review document to a reviewed thing (resource, item, etc.).'),
(81,NULL,3,'status','status','The publication status of (typically academic) content.'),
(82,NULL,3,'subsequentLegalDecision','subsequentLegalDecision','A legal decision on appeal that takes action on a case (affirming it, reversing it, etc.).'),
(83,NULL,3,'transcriptOf','transcript of','Relates a document to some transcribed original.'),
(84,NULL,3,'translationOf','translation of','Relates a translated document to the original document.'),
(85,NULL,3,'translator','translator','A person who translates written document from one language to another.'),
(86,NULL,3,'abstract','abstract','A summary of the resource.'),
(87,NULL,3,'argued','date argued','The date on which a legal case is argued before a court. Date is of format xsd:date'),
(88,NULL,3,'asin','asin',NULL),
(89,NULL,3,'chapter','chapter','An chapter number'),
(90,NULL,3,'coden','coden',NULL),
(91,NULL,3,'content','content','This property is for a plain-text rendering of the content of a Document. While the plain-text content of an entire document could be described by this property.'),
(92,NULL,3,'doi','doi',NULL),
(93,NULL,3,'eanucc13','eanucc13',NULL),
(94,NULL,3,'edition','edition','The name defining a special edition of a document. Normally its a literal value composed of a version number and words.'),
(95,NULL,3,'eissn','eissn',NULL),
(96,NULL,3,'gtin14','gtin14',NULL),
(97,NULL,3,'handle','handle',NULL),
(98,NULL,3,'identifier','identifier',NULL),
(99,NULL,3,'isbn','isbn',NULL),
(100,NULL,3,'isbn10','isbn10',NULL),
(101,NULL,3,'isbn13','isbn13',NULL),
(102,NULL,3,'issn','issn',NULL),
(103,NULL,3,'issue','issue','An issue number'),
(104,NULL,3,'lccn','lccn',NULL),
(105,NULL,3,'locator','locator','A description (often numeric) that locates an item within a containing document or collection.'),
(106,NULL,3,'numPages','number of pages','The number of pages contained in a document'),
(107,NULL,3,'numVolumes','number of volumes','The number of volumes contained in a collection of documents (usually a series, periodical, etc.).'),
(108,NULL,3,'number','number','A generic item or document number. Not to be confused with issue number.'),
(109,NULL,3,'oclcnum','oclcnum',NULL),
(110,NULL,3,'pageEnd','page end','Ending page number within a continuous page range.'),
(111,NULL,3,'pageStart','page start','Starting page number within a continuous page range.'),
(112,NULL,3,'pages','pages','A string of non-contiguous page spans that locate a Document within a Collection. Example: 23-25, 34, 54-56. For continuous page ranges, use the pageStart and pageEnd properties.'),
(113,NULL,3,'pmid','pmid',NULL),
(114,NULL,3,'prefixName','prefix name','The prefix of a name'),
(115,NULL,3,'section','section','A section number'),
(116,NULL,3,'shortDescription','shortDescription',NULL),
(117,NULL,3,'shortTitle','short title','The abbreviation of a title.'),
(118,NULL,3,'sici','sici',NULL),
(119,NULL,3,'suffixName','suffix name','The suffix of a name'),
(120,NULL,3,'upc','upc',NULL),
(121,NULL,3,'uri','uri','Universal Resource Identifier of a document'),
(122,NULL,3,'volume','volume','A volume number'),
(123,NULL,4,'mbox','personal mailbox','A  personal mailbox, ie. an Internet mailbox associated with exactly one owner, the first owner of this mailbox. This is a \'static inverse functional property\', in that  there is (across time and change) at most one individual that ever has any particular value for foaf:mbox.'),
(124,NULL,4,'mbox_sha1sum','sha1sum of a personal mailbox URI name','The sha1sum of the URI of an Internet mailbox associated with exactly one owner, the  first owner of the mailbox.'),
(125,NULL,4,'gender','gender','The gender of this Agent (typically but not necessarily \'male\' or \'female\').'),
(126,NULL,4,'geekcode','geekcode','A textual geekcode for this person, see http://www.geekcode.com/geek.html'),
(127,NULL,4,'dnaChecksum','DNA checksum','A checksum for the DNA of some thing. Joke.'),
(128,NULL,4,'sha1','sha1sum (hex)','A sha1sum hash, in hex.'),
(129,NULL,4,'based_near','based near','A location that something is based near, for some broadly human notion of near.'),
(130,NULL,4,'title','title','Title (Mr, Mrs, Ms, Dr. etc)'),
(131,NULL,4,'nick','nickname','A short informal nickname characterising an agent (includes login identifiers, IRC and other chat nicknames).'),
(132,NULL,4,'jabberID','jabber ID','A jabber ID for something.'),
(133,NULL,4,'aimChatID','AIM chat ID','An AIM chat ID'),
(134,NULL,4,'skypeID','Skype ID','A Skype ID'),
(135,NULL,4,'icqChatID','ICQ chat ID','An ICQ chat ID'),
(136,NULL,4,'yahooChatID','Yahoo chat ID','A Yahoo chat ID'),
(137,NULL,4,'msnChatID','MSN chat ID','An MSN chat ID'),
(138,NULL,4,'name','name','A name for some thing.'),
(139,NULL,4,'firstName','firstName','The first name of a person.'),
(140,NULL,4,'lastName','lastName','The last name of a person.'),
(141,NULL,4,'givenName','Given name','The given name of some person.'),
(142,NULL,4,'givenname','Given name','The given name of some person.'),
(143,NULL,4,'surname','Surname','The surname of some person.'),
(144,NULL,4,'family_name','family_name','The family name of some person.'),
(145,NULL,4,'familyName','familyName','The family name of some person.'),
(146,NULL,4,'phone','phone','A phone,  specified using fully qualified tel: URI scheme (refs: http://www.w3.org/Addressing/schemes.html#tel).'),
(147,NULL,4,'homepage','homepage','A homepage for some thing.'),
(148,NULL,4,'weblog','weblog','A weblog of some thing (whether person, group, company etc.).'),
(149,NULL,4,'openid','openid','An OpenID for an Agent.'),
(150,NULL,4,'tipjar','tipjar','A tipjar document for this agent, describing means for payment and reward.'),
(151,NULL,4,'plan','plan','A .plan comment, in the tradition of finger and \'.plan\' files.'),
(152,NULL,4,'made','made','Something that was made by this agent.'),
(153,NULL,4,'maker','maker','An agent that  made this thing.'),
(154,NULL,4,'img','image','An image that can be used to represent some thing (ie. those depictions which are particularly representative of something, eg. one\'s photo on a homepage).'),
(155,NULL,4,'depiction','depiction','A depiction of some thing.'),
(156,NULL,4,'depicts','depicts','A thing depicted in this representation.'),
(157,NULL,4,'thumbnail','thumbnail','A derived thumbnail image.'),
(158,NULL,4,'myersBriggs','myersBriggs','A Myers Briggs (MBTI) personality classification.'),
(159,NULL,4,'workplaceHomepage','workplace homepage','A workplace homepage of some person; the homepage of an organization they work for.'),
(160,NULL,4,'workInfoHomepage','work info homepage','A work info homepage of some person; a page about their work for some organization.'),
(161,NULL,4,'schoolHomepage','schoolHomepage','A homepage of a school attended by the person.'),
(162,NULL,4,'knows','knows','A person known by this person (indicating some level of reciprocated interaction between the parties).'),
(163,NULL,4,'interest','interest','A page about a topic of interest to this person.'),
(164,NULL,4,'topic_interest','topic_interest','A thing of interest to this person.'),
(165,NULL,4,'publications','publications','A link to the publications of this person.'),
(166,NULL,4,'currentProject','current project','A current project this person works on.'),
(167,NULL,4,'pastProject','past project','A project this person has previously worked on.'),
(168,NULL,4,'fundedBy','funded by','An organization funding a project or person.'),
(169,NULL,4,'logo','logo','A logo representing some thing.'),
(170,NULL,4,'topic','topic','A topic of some page or document.'),
(171,NULL,4,'primaryTopic','primary topic','The primary topic of some page or document.'),
(172,NULL,4,'focus','focus','The underlying or \'focal\' entity associated with some SKOS-described concept.'),
(173,NULL,4,'isPrimaryTopicOf','is primary topic of','A document that this thing is the primary topic of.'),
(174,NULL,4,'page','page','A page or document about this thing.'),
(175,NULL,4,'theme','theme','A theme.'),
(176,NULL,4,'account','account','Indicates an account held by this agent.'),
(177,NULL,4,'holdsAccount','account','Indicates an account held by this agent.'),
(178,NULL,4,'accountServiceHomepage','account service homepage','Indicates a homepage of the service provide for this online account.'),
(179,NULL,4,'accountName','account name','Indicates the name (identifier) associated with this online account.'),
(180,NULL,4,'member','member','Indicates a member of a Group'),
(181,NULL,4,'membershipClass','membershipClass','Indicates the class of individuals that are a member of a Group'),
(182,NULL,4,'birthday','birthday','The birthday of this Agent, represented in mm-dd string form, eg. \'12-31\'.'),
(183,NULL,4,'age','age','The age in years of some agent.'),
(184,NULL,4,'status','status','A string expressing what the user is happy for the general public (normally) to know about their current activity.');
/*!40000 ALTER TABLE `property` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource`
--

DROP TABLE IF EXISTS `resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `resource_class_id` int(11) DEFAULT NULL,
  `resource_template_id` int(11) DEFAULT NULL,
  `thumbnail_id` int(11) DEFAULT NULL,
  `title` longtext DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL,
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  `resource_type` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_BC91F4167E3C61F9` (`owner_id`),
  KEY `IDX_BC91F416448CC1BD` (`resource_class_id`),
  KEY `IDX_BC91F41616131EA` (`resource_template_id`),
  KEY `IDX_BC91F416FDFF2E92` (`thumbnail_id`),
  KEY `title` (`title`(190)),
  KEY `is_public` (`is_public`),
  CONSTRAINT `FK_BC91F41616131EA` FOREIGN KEY (`resource_template_id`) REFERENCES `resource_template` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_BC91F416448CC1BD` FOREIGN KEY (`resource_class_id`) REFERENCES `resource_class` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_BC91F4167E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_BC91F416FDFF2E92` FOREIGN KEY (`thumbnail_id`) REFERENCES `asset` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource`
--

LOCK TABLES `resource` WRITE;
/*!40000 ALTER TABLE `resource` DISABLE KEYS */;
INSERT INTO `resource` VALUES
(1,1,NULL,NULL,NULL,'APOD Images',1,'2026-12-09 16:20:33','2026-12-09 16:20:33','Omeka\\Entity\\ItemSet'),
(2,1,NULL,NULL,NULL,'NASA Videos',1,'2026-12-09 16:21:12','2026-12-09 16:21:12','Omeka\\Entity\\ItemSet'),
(3,1,NULL,NULL,NULL,'NASA Science Articles',1,'2026-12-09 16:21:26','2026-12-09 16:21:26','Omeka\\Entity\\ItemSet');
/*!40000 ALTER TABLE `resource` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_class`
--

DROP TABLE IF EXISTS `resource_class`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_class` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `vocabulary_id` int(11) NOT NULL,
  `local_name` varchar(190) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `label` varchar(255) NOT NULL,
  `comment` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_C6F063ADAD0E05F6623C14D5` (`vocabulary_id`,`local_name`),
  KEY `IDX_C6F063AD7E3C61F9` (`owner_id`),
  KEY `IDX_C6F063ADAD0E05F6` (`vocabulary_id`),
  CONSTRAINT `FK_C6F063AD7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_C6F063ADAD0E05F6` FOREIGN KEY (`vocabulary_id`) REFERENCES `vocabulary` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource_class`
--

LOCK TABLES `resource_class` WRITE;
/*!40000 ALTER TABLE `resource_class` DISABLE KEYS */;
INSERT INTO `resource_class` VALUES
(1,NULL,1,'Agent','Agent','A resource that acts or has the power to act.'),
(2,NULL,1,'AgentClass','Agent Class','A group of agents.'),
(3,NULL,1,'BibliographicResource','Bibliographic Resource','A book, article, or other documentary resource.'),
(4,NULL,1,'FileFormat','File Format','A digital resource format.'),
(5,NULL,1,'Frequency','Frequency','A rate at which something recurs.'),
(6,NULL,1,'Jurisdiction','Jurisdiction','The extent or range of judicial, law enforcement, or other authority.'),
(7,NULL,1,'LicenseDocument','License Document','A legal document giving official permission to do something with a Resource.'),
(8,NULL,1,'LinguisticSystem','Linguistic System','A system of signs, symbols, sounds, gestures, or rules used in communication.'),
(9,NULL,1,'Location','Location','A spatial region or named place.'),
(10,NULL,1,'LocationPeriodOrJurisdiction','Location, Period, or Jurisdiction','A location, period of time, or jurisdiction.'),
(11,NULL,1,'MediaType','Media Type','A file format or physical medium.'),
(12,NULL,1,'MediaTypeOrExtent','Media Type or Extent','A media type or extent.'),
(13,NULL,1,'MethodOfInstruction','Method of Instruction','A process that is used to engender knowledge, attitudes, and skills.'),
(14,NULL,1,'MethodOfAccrual','Method of Accrual','A method by which resources are added to a collection.'),
(15,NULL,1,'PeriodOfTime','Period of Time','An interval of time that is named or defined by its start and end dates.'),
(16,NULL,1,'PhysicalMedium','Physical Medium','A physical material or carrier.'),
(17,NULL,1,'PhysicalResource','Physical Resource','A material thing.'),
(18,NULL,1,'Policy','Policy','A plan or course of action by an authority, intended to influence and determine decisions, actions, and other matters.'),
(19,NULL,1,'ProvenanceStatement','Provenance Statement','A statement of any changes in ownership and custody of a resource since its creation that are significant for its authenticity, integrity, and interpretation.'),
(20,NULL,1,'RightsStatement','Rights Statement','A statement about the intellectual property rights (IPR) held in or over a Resource, a legal document giving official permission to do something with a resource, or a statement about access rights.'),
(21,NULL,1,'SizeOrDuration','Size or Duration','A dimension or extent, or a time taken to play or execute.'),
(22,NULL,1,'Standard','Standard','A basis for comparison; a reference point against which other things can be evaluated.'),
(23,NULL,2,'Collection','Collection','An aggregation of resources.'),
(24,NULL,2,'Dataset','Dataset','Data encoded in a defined structure.'),
(25,NULL,2,'Event','Event','A non-persistent, time-based occurrence.'),
(26,NULL,2,'Image','Image','A visual representation other than text.'),
(27,NULL,2,'InteractiveResource','Interactive Resource','A resource requiring interaction from the user to be understood, executed, or experienced.'),
(28,NULL,2,'Service','Service','A system that provides one or more functions.'),
(29,NULL,2,'Software','Software','A computer program in source or compiled form.'),
(30,NULL,2,'Sound','Sound','A resource primarily intended to be heard.'),
(31,NULL,2,'Text','Text','A resource consisting primarily of words for reading.'),
(32,NULL,2,'PhysicalObject','Physical Object','An inanimate, three-dimensional object or substance.'),
(33,NULL,2,'StillImage','Still Image','A static visual representation.'),
(34,NULL,2,'MovingImage','Moving Image','A series of visual representations imparting an impression of motion when shown in succession.'),
(35,NULL,3,'AcademicArticle','Academic Article','A scholarly academic article, typically published in a journal.'),
(36,NULL,3,'Article','Article','A written composition in prose, usually nonfiction, on a specific topic, forming an independent part of a book or other publication, as a newspaper or magazine.'),
(37,NULL,3,'AudioDocument','audio document','An audio document; aka record.'),
(38,NULL,3,'AudioVisualDocument','audio-visual document','An audio-visual document; film, video, and so forth.'),
(39,NULL,3,'Bill','Bill','Draft legislation presented for discussion to a legal body.'),
(40,NULL,3,'Book','Book','A written or printed work of fiction or nonfiction, usually on sheets of paper fastened or bound together within covers.'),
(41,NULL,3,'BookSection','Book Section','A section of a book.'),
(42,NULL,3,'Brief','Brief','A written argument submitted to a court.'),
(43,NULL,3,'Chapter','Chapter','A chapter of a book.'),
(44,NULL,3,'Code','Code','A collection of statutes.'),
(45,NULL,3,'CollectedDocument','Collected Document','A document that simultaneously contains other documents.'),
(46,NULL,3,'Collection','Collection','A collection of Documents or Collections'),
(47,NULL,3,'Conference','Conference','A meeting for consultation or discussion.'),
(48,NULL,3,'CourtReporter','Court Reporter','A collection of legal cases.'),
(49,NULL,3,'Document','Document','A document (noun) is a bounded physical representation of body of information designed with the capacity (and usually intent) to communicate. A document may manifest symbolic, diagrammatic or sensory-representational information.'),
(50,NULL,3,'DocumentPart','document part','a distinct part of a larger document or collected document.'),
(51,NULL,3,'DocumentStatus','Document Status','The status of the publication of a document.'),
(52,NULL,3,'EditedBook','Edited Book','An edited book.'),
(53,NULL,3,'Email','EMail','A written communication addressed to a person or organization and transmitted electronically.'),
(54,NULL,3,'Event','Event',NULL),
(55,NULL,3,'Excerpt','Excerpt','A passage selected from a larger work.'),
(56,NULL,3,'Film','Film','aka movie.'),
(57,NULL,3,'Hearing','Hearing','An instance or a session in which testimony and arguments are presented, esp. before an official, as a judge in a lawsuit.'),
(58,NULL,3,'Image','Image','A document that presents visual or diagrammatic information.'),
(59,NULL,3,'Interview','Interview','A formalized discussion between two or more people.'),
(60,NULL,3,'Issue','Issue','something that is printed or published and distributed, esp. a given number of a periodical'),
(61,NULL,3,'Journal','Journal','A periodical of scholarly journal Articles.'),
(62,NULL,3,'LegalCaseDocument','Legal Case Document','A document accompanying a legal case.'),
(63,NULL,3,'LegalDecision','Decision','A document containing an authoritative determination (as a decree or judgment) made after consideration of facts or law.'),
(64,NULL,3,'LegalDocument','Legal Document','A legal document; for example, a court decision, a brief, and so forth.'),
(65,NULL,3,'Legislation','Legislation','A legal document proposing or enacting a law or a group of laws.'),
(66,NULL,3,'Letter','Letter','A written or printed communication addressed to a person or organization and usually transmitted by mail.'),
(67,NULL,3,'Magazine','Magazine','A periodical of magazine Articles. A magazine is a publication that is issued periodically, usually bound in a paper cover, and typically contains essays, stories, poems, etc., by many writers, and often photographs and drawings, frequently specializing in a particular subject or area, as hobbies, news, or sports.'),
(68,NULL,3,'Manual','Manual','A small reference book, especially one giving instructions.'),
(69,NULL,3,'Manuscript','Manuscript','An unpublished Document, which may also be submitted to a publisher for publication.'),
(70,NULL,3,'Map','Map','A graphical depiction of geographic features.'),
(71,NULL,3,'MultiVolumeBook','Multivolume Book','A loose, thematic, collection of Documents, often Books.'),
(72,NULL,3,'Newspaper','Newspaper','A periodical of documents, usually issued daily or weekly, containing current news, editorials, feature articles, and usually advertising.'),
(73,NULL,3,'Note','Note','Notes or annotations about a resource.'),
(74,NULL,3,'Patent','Patent','A document describing the exclusive right granted by a government to an inventor to manufacture, use, or sell an invention for a certain number of years.'),
(75,NULL,3,'Performance','Performance','A public performance.'),
(76,NULL,3,'Periodical','Periodical','A group of related documents issued at regular intervals.'),
(77,NULL,3,'PersonalCommunication','Personal Communication','A communication between an agent and one or more specific recipients.'),
(78,NULL,3,'PersonalCommunicationDocument','Personal Communication Document','A personal communication manifested in some document.'),
(79,NULL,3,'Proceedings','Proceedings','A compilation of documents published from an event, such as a conference.'),
(80,NULL,3,'Quote','Quote','An excerpted collection of words.'),
(81,NULL,3,'ReferenceSource','Reference Source','A document that presents authoritative reference information, such as a dictionary or encylopedia .'),
(82,NULL,3,'Report','Report','A document describing an account or statement describing in detail an event, situation, or the like, usually as the result of observation, inquiry, etc..'),
(83,NULL,3,'Series','Series','A loose, thematic, collection of Documents, often Books.'),
(84,NULL,3,'Slide','Slide','A slide in a slideshow'),
(85,NULL,3,'Slideshow','Slideshow','A presentation of a series of slides, usually presented in front of an audience with written text and images.'),
(86,NULL,3,'Standard','Standard','A document describing a standard'),
(87,NULL,3,'Statute','Statute','A bill enacted into law.'),
(88,NULL,3,'Thesis','Thesis','A document created to summarize research findings associated with the completion of an academic degree.'),
(89,NULL,3,'ThesisDegree','Thesis degree','The academic degree of a Thesis'),
(90,NULL,3,'Webpage','Webpage','A web page is an online document available (at least initially) on the world wide web. A web page is written first and foremost to appear on the web, as distinct from other online resources such as books, manuscripts or audio documents which use the web primarily as a distribution mechanism alongside other more traditional methods such as print.'),
(91,NULL,3,'Website','Website','A group of Webpages accessible on the Web.'),
(92,NULL,3,'Workshop','Workshop','A seminar, discussion group, or the like, that emphasizes zxchange of ideas and the demonstration and application of techniques, skills, etc.'),
(93,NULL,4,'LabelProperty','Label Property','A foaf:LabelProperty is any RDF property with texual values that serve as labels.'),
(94,NULL,4,'Person','Person','A person.'),
(95,NULL,4,'Document','Document','A document.'),
(96,NULL,4,'Organization','Organization','An organization.'),
(97,NULL,4,'Group','Group','A class of Agents.'),
(98,NULL,4,'Agent','Agent','An agent (eg. person, group, software or physical artifact).'),
(99,NULL,4,'Project','Project','A project (a collective endeavour of some kind).'),
(100,NULL,4,'Image','Image','An image.'),
(101,NULL,4,'PersonalProfileDocument','PersonalProfileDocument','A personal profile RDF document.'),
(102,NULL,4,'OnlineAccount','Online Account','An online account.'),
(103,NULL,4,'OnlineGamingAccount','Online Gaming Account','An online gaming account.'),
(104,NULL,4,'OnlineEcommerceAccount','Online E-commerce Account','An online e-commerce account.'),
(105,NULL,4,'OnlineChatAccount','Online Chat Account','An online chat account.');
/*!40000 ALTER TABLE `resource_class` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_template`
--

DROP TABLE IF EXISTS `resource_template`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_template` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `resource_class_id` int(11) DEFAULT NULL,
  `title_property_id` int(11) DEFAULT NULL,
  `description_property_id` int(11) DEFAULT NULL,
  `label` varchar(190) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_39ECD52EEA750E8` (`label`),
  KEY `IDX_39ECD52E7E3C61F9` (`owner_id`),
  KEY `IDX_39ECD52E448CC1BD` (`resource_class_id`),
  KEY `IDX_39ECD52E724734A3` (`title_property_id`),
  KEY `IDX_39ECD52EB84E0D1D` (`description_property_id`),
  CONSTRAINT `FK_39ECD52E448CC1BD` FOREIGN KEY (`resource_class_id`) REFERENCES `resource_class` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_39ECD52E724734A3` FOREIGN KEY (`title_property_id`) REFERENCES `property` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_39ECD52E7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_39ECD52EB84E0D1D` FOREIGN KEY (`description_property_id`) REFERENCES `property` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource_template`
--

LOCK TABLES `resource_template` WRITE;
/*!40000 ALTER TABLE `resource_template` DISABLE KEYS */;
INSERT INTO `resource_template` VALUES
(2,1,33,NULL,NULL,'Image'),
(3,1,34,NULL,NULL,'Video'),
(4,1,31,NULL,NULL,'Article');
/*!40000 ALTER TABLE `resource_template` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_template_property`
--

DROP TABLE IF EXISTS `resource_template_property`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_template_property` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `resource_template_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `alternate_label` varchar(255) DEFAULT NULL,
  `alternate_comment` longtext DEFAULT NULL,
  `position` int(11) DEFAULT NULL,
  `data_type` longtext DEFAULT NULL COMMENT '(DC2Type:json_array)',
  `is_required` tinyint(1) NOT NULL,
  `is_private` tinyint(1) NOT NULL,
  `default_lang` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_4689E2F116131EA549213EC` (`resource_template_id`,`property_id`),
  KEY `IDX_4689E2F116131EA` (`resource_template_id`),
  KEY `IDX_4689E2F1549213EC` (`property_id`),
  CONSTRAINT `FK_4689E2F116131EA` FOREIGN KEY (`resource_template_id`) REFERENCES `resource_template` (`id`),
  CONSTRAINT `FK_4689E2F1549213EC` FOREIGN KEY (`property_id`) REFERENCES `property` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource_template_property`
--

LOCK TABLES `resource_template_property` WRITE;
/*!40000 ALTER TABLE `resource_template_property` DISABLE KEYS */;
INSERT INTO `resource_template_property` VALUES
(21,2,1,NULL,'Title of the resource, as on the original page.',1,NULL,1,0,NULL),
(22,2,4,NULL,'Short summary of the resource.',2,NULL,1,0,NULL),
(23,2,2,NULL,'Author, photographer or channel.',3,NULL,0,0,NULL),
(24,2,7,NULL,'Publication date, format YYYY-MM-DD.',4,NULL,1,0,NULL),
(25,2,3,NULL,'UAT term',5,'[\"uri\"]',0,0,NULL),
(26,2,11,NULL,'Link to the original page.',6,'[\"uri\"]',1,0,NULL),
(27,2,15,NULL,'Credit or copyright, as on the original page.',7,NULL,1,0,NULL),
(28,2,12,NULL,'Language code, e.g. en.',8,NULL,0,0,NULL),
(29,2,10,NULL,'Unique id, e.g. apod-2026-12-08.',9,NULL,1,0,NULL),
(30,3,1,NULL,'Title of the resource, as on the original page.',1,NULL,1,0,NULL),
(31,3,4,NULL,'Short summary of the resource.',2,NULL,1,0,NULL),
(32,3,2,NULL,'Channel or author of the video.',3,NULL,0,0,NULL),
(33,3,7,NULL,'Publication date, format YYYY-MM-DD.',4,NULL,1,0,NULL),
(34,3,3,NULL,'UAT term: paste the link from astrothesaurus.org and write the term as label.',5,'[\"uri\"]',0,0,NULL),
(35,3,11,NULL,'Link to the original page.',6,'[\"uri\"]',1,0,NULL),
(36,3,15,NULL,'Credit or copyright, as on the original page.',7,NULL,1,0,NULL),
(37,3,12,NULL,'Language code, e.g. en.',8,NULL,0,0,NULL),
(38,3,10,NULL,'Unique id, e.g. youtube-<video id>.',9,NULL,1,0,NULL),
(39,4,1,NULL,'Title of the resource, as on the original page.',1,NULL,1,0,NULL),
(40,4,4,NULL,'Short summary of the resource.',2,NULL,1,0,NULL),
(41,4,2,NULL,'Author of the article.',3,NULL,0,0,NULL),
(42,4,7,NULL,'Publication date, format YYYY-MM-DD.',4,NULL,1,0,NULL),
(43,4,3,NULL,'UAT term: paste the link from astrothesaurus.org and write the term as label.',5,'[\"uri\"]',0,0,NULL),
(44,4,11,NULL,'Link to the original page.',6,'[\"uri\"]',1,0,NULL),
(45,4,15,NULL,'Credit or copyright, as on the original page.',7,NULL,1,0,NULL),
(46,4,12,NULL,'Language code, e.g. en.',8,NULL,0,0,NULL),
(47,4,10,NULL,'Unique id, e.g. nasa-science-<post id>.',9,NULL,1,0,NULL),
(48,4,91,'Full text','Full text of the article.',10,NULL,0,0,NULL);
/*!40000 ALTER TABLE `resource_template_property` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `session`
--

DROP TABLE IF EXISTS `session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `session` (
  `id` varchar(190) NOT NULL,
  `data` longblob NOT NULL,
  `modified` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `session`
--

LOCK TABLES `session` WRITE;
/*!40000 ALTER TABLE `session` DISABLE KEYS */;
/*!40000 ALTER TABLE `session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `setting`
--

DROP TABLE IF EXISTS `setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `setting` (
  `id` varchar(190) NOT NULL,
  `value` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `setting`
--

LOCK TABLES `setting` WRITE;
/*!40000 ALTER TABLE `setting` DISABLE KEYS */;
INSERT INTO `setting` VALUES
('administrator_email','\"admin@admin.com\"'),
('extension_whitelist','[\"aac\",\"aif\",\"aiff\",\"asf\",\"asx\",\"avi\",\"bmp\",\"c\",\"cc\",\"class\",\"css\",\"divx\",\"doc\",\"docx\",\"exe\",\"gif\",\"gz\",\"gzip\",\"h\",\"ico\",\"j2k\",\"jp2\",\"jpe\",\"jpeg\",\"jpg\",\"m4a\",\"m4v\",\"mdb\",\"mid\",\"midi\",\"mov\",\"mp2\",\"mp3\",\"mp4\",\"mpa\",\"mpe\",\"mpeg\",\"mpg\",\"mpp\",\"odb\",\"odc\",\"odf\",\"odg\",\"odp\",\"ods\",\"odt\",\"ogg\",\"opus\",\"pdf\",\"png\",\"pot\",\"pps\",\"ppt\",\"pptx\",\"qt\",\"ra\",\"ram\",\"rtf\",\"rtx\",\"swf\",\"tar\",\"tif\",\"tiff\",\"txt\",\"wav\",\"wax\",\"webm\",\"webp\",\"wma\",\"wmv\",\"wmx\",\"wri\",\"xla\",\"xls\",\"xlsx\",\"xlt\",\"xlw\",\"zip\"]'),
('installation_title','\"Astronomy Digital Library\"'),
('locale','\"\"'),
('media_type_whitelist','[\"application\\/msword\",\"application\\/ogg\",\"application\\/pdf\",\"application\\/rtf\",\"application\\/vnd.ms-access\",\"application\\/vnd.ms-excel\",\"application\\/vnd.ms-powerpoint\",\"application\\/vnd.ms-project\",\"application\\/vnd.ms-write\",\"application\\/vnd.oasis.opendocument.chart\",\"application\\/vnd.oasis.opendocument.database\",\"application\\/vnd.oasis.opendocument.formula\",\"application\\/vnd.oasis.opendocument.graphics\",\"application\\/vnd.oasis.opendocument.presentation\",\"application\\/vnd.oasis.opendocument.spreadsheet\",\"application\\/vnd.oasis.opendocument.text\",\"application\\/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application\\/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application\\/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application\\/x-gzip\",\"application\\/x-ms-wmp\",\"application\\/x-msdownload\",\"application\\/x-shockwave-flash\",\"application\\/x-tar\",\"application\\/zip\",\"audio\\/midi\",\"audio\\/mp4\",\"audio\\/mpeg\",\"audio\\/ogg\",\"audio\\/x-aac\",\"audio\\/x-aiff\",\"audio\\/x-ms-wma\",\"audio\\/x-ms-wax\",\"audio\\/x-realaudio\",\"audio\\/x-wav\",\"image\\/bmp\",\"image\\/gif\",\"image\\/jp2\",\"image\\/jpeg\",\"image\\/pjpeg\",\"image\\/png\",\"image\\/tiff\",\"image\\/webp\",\"image\\/x-icon\",\"text\\/css\",\"text\\/plain\",\"text\\/richtext\",\"video\\/divx\",\"video\\/mp4\",\"video\\/mpeg\",\"video\\/ogg\",\"video\\/quicktime\",\"video\\/webm\",\"video\\/x-ms-asf,\",\"video\\/x-msvideo\",\"video\\/x-ms-wmv\"]'),
('pagination_per_page','25'),
('time_zone','\"Europe\\/Madrid\"'),
('use_htmlpurifier','\"1\"'),
('version','\"4.2.1\"'),
('version_notifications','\"1\"');
/*!40000 ALTER TABLE `setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site`
--

DROP TABLE IF EXISTS `site`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `thumbnail_id` int(11) DEFAULT NULL,
  `homepage_id` int(11) DEFAULT NULL,
  `owner_id` int(11) DEFAULT NULL,
  `slug` varchar(190) NOT NULL,
  `theme` varchar(190) NOT NULL,
  `title` varchar(190) NOT NULL,
  `summary` longtext DEFAULT NULL,
  `navigation` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  `item_pool` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL,
  `assign_new_items` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_694309E4989D9B62` (`slug`),
  UNIQUE KEY `UNIQ_694309E4571EDDA` (`homepage_id`),
  KEY `IDX_694309E4FDFF2E92` (`thumbnail_id`),
  KEY `IDX_694309E47E3C61F9` (`owner_id`),
  CONSTRAINT `FK_694309E4571EDDA` FOREIGN KEY (`homepage_id`) REFERENCES `site_page` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_694309E47E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_694309E4FDFF2E92` FOREIGN KEY (`thumbnail_id`) REFERENCES `asset` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site`
--

LOCK TABLES `site` WRITE;
/*!40000 ALTER TABLE `site` DISABLE KEYS */;
INSERT INTO `site` VALUES
(1,NULL,2,1,'astronomia','foundation','Astronomy Digital Library','A free library about astronomy, with space pictures, articles and videos from NASA in one place.','[{\"type\":\"page\",\"data\":{\"label\":\"Home\",\"id\":2,\"is_public\":true},\"links\":[]},{\"type\":\"browse\",\"data\":{\"label\":\"Browse\",\"query\":\"\"},\"links\":[]},{\"type\":\"facetedBrowse\",\"data\":{\"label\":\"Search\",\"page_id\":\"1\"},\"links\":[]},{\"type\":\"browseItemSets\",\"data\":{\"label\":\"Collections\",\"query\":\"\"},\"links\":[]},{\"type\":\"page\",\"data\":{\"label\":\"About\",\"id\":3,\"is_public\":true},\"links\":[]},{\"type\":\"page\",\"data\":{\"label\":\"Tutorial\",\"id\":4,\"is_public\":true},\"links\":[]},{\"type\":\"url\",\"data\":{\"label\":\"Curators access\",\"url\":\"\\/login\",\"target_blank\":\"0\"},\"links\":[]}]','[]','2026-12-09 16:09:47','2026-12-15 16:12:52',1,1);
/*!40000 ALTER TABLE `site` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_block_attachment`
--

DROP TABLE IF EXISTS `site_block_attachment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_block_attachment` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `block_id` int(11) NOT NULL,
  `item_id` int(11) DEFAULT NULL,
  `media_id` int(11) DEFAULT NULL,
  `caption` longtext NOT NULL,
  `position` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_236473FEE9ED820C` (`block_id`),
  KEY `IDX_236473FE126F525E` (`item_id`),
  KEY `IDX_236473FEEA9FDD75` (`media_id`),
  KEY `block_position` (`block_id`,`position`),
  CONSTRAINT `FK_236473FE126F525E` FOREIGN KEY (`item_id`) REFERENCES `item` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_236473FEE9ED820C` FOREIGN KEY (`block_id`) REFERENCES `site_page_block` (`id`),
  CONSTRAINT `FK_236473FEEA9FDD75` FOREIGN KEY (`media_id`) REFERENCES `media` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_block_attachment`
--

LOCK TABLES `site_block_attachment` WRITE;
/*!40000 ALTER TABLE `site_block_attachment` DISABLE KEYS */;
/*!40000 ALTER TABLE `site_block_attachment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_item_set`
--

DROP TABLE IF EXISTS `site_item_set`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_item_set` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `site_id` int(11) NOT NULL,
  `item_set_id` int(11) NOT NULL,
  `position` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_D4CE134F6BD1646960278D7` (`site_id`,`item_set_id`),
  KEY `IDX_D4CE134F6BD1646` (`site_id`),
  KEY `IDX_D4CE134960278D7` (`item_set_id`),
  KEY `position` (`position`),
  CONSTRAINT `FK_D4CE134960278D7` FOREIGN KEY (`item_set_id`) REFERENCES `item_set` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_D4CE134F6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_item_set`
--

LOCK TABLES `site_item_set` WRITE;
/*!40000 ALTER TABLE `site_item_set` DISABLE KEYS */;
INSERT INTO `site_item_set` VALUES
(1,1,1,1),
(2,1,3,2),
(3,1,2,3);
/*!40000 ALTER TABLE `site_item_set` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_page`
--

DROP TABLE IF EXISTS `site_page`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_page` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `site_id` int(11) NOT NULL,
  `slug` varchar(190) NOT NULL,
  `title` varchar(190) NOT NULL,
  `is_public` tinyint(1) NOT NULL,
  `layout` varchar(255) DEFAULT NULL,
  `layout_data` longtext DEFAULT NULL COMMENT '(DC2Type:json)',
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_2F900BD9F6BD1646989D9B62` (`site_id`,`slug`),
  KEY `is_public` (`is_public`),
  KEY `IDX_2F900BD9F6BD1646` (`site_id`),
  CONSTRAINT `FK_2F900BD9F6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_page`
--

LOCK TABLES `site_page` WRITE;
/*!40000 ALTER TABLE `site_page` DISABLE KEYS */;
INSERT INTO `site_page` VALUES
(2,1,'home','Welcome',1,'','{\"grid_columns\":\"12\",\"template_name\":\"\",\"class\":\"\",\"grid_column_gap\":\"10\",\"grid_row_gap\":\"10\"}','2026-12-09 16:43:08','2026-12-15 16:31:19'),
(3,1,'about','About',1,'','{\"grid_columns\":\"12\",\"template_name\":\"\",\"class\":\"\",\"grid_column_gap\":\"10\",\"grid_row_gap\":\"10\"}','2026-12-09 17:21:25','2026-12-09 19:14:58'),
(4,1,'tutorial','Tutorial',1,'','{\"grid_columns\":\"12\",\"template_name\":\"\",\"class\":\"\",\"grid_column_gap\":\"10\",\"grid_row_gap\":\"10\"}','2026-12-09 17:21:25','2026-12-09 19:17:36');
/*!40000 ALTER TABLE `site_page` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_page_block`
--

DROP TABLE IF EXISTS `site_page_block`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_page_block` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `page_id` int(11) NOT NULL,
  `layout` varchar(80) NOT NULL,
  `data` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  `layout_data` longtext DEFAULT NULL COMMENT '(DC2Type:json)',
  `position` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_C593E731C4663E4` (`page_id`),
  KEY `page_position` (`page_id`,`position`),
  CONSTRAINT `FK_C593E731C4663E4` FOREIGN KEY (`page_id`) REFERENCES `site_page` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_page_block`
--

LOCK TABLES `site_page_block` WRITE;
/*!40000 ALTER TABLE `site_page_block` DISABLE KEYS */;
INSERT INTO `site_page_block` VALUES
(4,2,'pageTitle','[]','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',1),
(5,2,'html','{\"html\":\"<p dir=\\\"ltr\\\">Welcome to the Astronomy Digital Library! This free library brings together space pictures, articles and videos from NASA, all in one place. Every resource links to its original page and is described with subjects from the Unified Astronomy Thesaurus (UAT), so you can easily find related resources.<\\/p>\\n\\n<p dir=\\\"ltr\\\">Enjoy!<\\/p>\\n\"}','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',2),
(6,2,'browsePreview','{\"resource_type\":\"items\",\"query\":\"\",\"limit\":\"12\",\"components\":[\"resource-heading\",\"resource-body\",\"thumbnail\"],\"heading\":\"\",\"link-text\":\"Browse all\"}','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',3),
(7,3,'pageTitle','[]','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',1),
(8,3,'html','{\"html\":\"<p>We are a group of students from the Universidad de Granada. We made this library for the course Gesti\\u00f3n de Recursos Digitales (2026). Everything here comes from NASA and is free to use.<\\/p>\\n\\n<h3>Content<\\/h3>\\n\\n<ul>\\n\\t<li><strong>Images<\\/strong> from APOD (Astronomy Picture of the Day), with the explanation written by astronomers.<\\/li>\\n\\t<li><strong>Articles<\\/strong> from NASA Science, with the full text.<\\/li>\\n\\t<li><strong>Videos<\\/strong> from the NASA YouTube channel. You can watch them on the item page.<\\/li>\\n<\\/ul>\\n\\n<h3>Sources and subjects<\\/h3>\\n\\n<p>Each resource has a link to its original page (the Source field). We describe the resources with Dublin Core and give them subjects from the <a href=\\\"https:\\/\\/astrothesaurus.org\\\">Unified Astronomy Thesaurus (UAT)<\\/a>, a list of astronomy terms used by scientists. Click on a subject to see the other resources about it.<\\/p>\\n\\n<h3>How we fill the library<\\/h3>\\n\\n<p>We wrote a small Python program. It downloads the last resources of the three sources, cleans them, finds their UAT subjects and adds them here. When we run it again, it only adds the new ones. The code is on <a href=\\\"https:\\/\\/github.com\\/Gom01\\/biblioteca_digital_astronomia\\\">GitHub<\\/a>.<\\/p>\\n\"}','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',2),
(9,4,'pageTitle','[]','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',1),
(10,4,'html','{\"html\":\"<p>Here is how to add a resource by hand. You need an account for the admin area, so ask us first.<\\/p>\\n\\n<h3>1. Log in<\\/h3>\\n\\n<p>Go to the admin area and log in (\\/admin)<\\/p>\\n\\n<h3>2. Create the item<\\/h3>\\n\\n<ol>\\n\\t<li>In the menu on the left, click <strong>Items<\\/strong>, then <strong>Add new item<\\/strong>.<\\/li>\\n\\t<li>In <strong>Resource template<\\/strong>, choose <strong>Image<\\/strong>, <strong>Video<\\/strong> or <strong>Article<\\/strong>. You then see the fields to fill in. The required ones are marked.<\\/li>\\n<\\/ol>\\n\\n<h3>3. Fill in the fields<\\/h3>\\n\\n<ul>\\n\\t<li><strong>Title<\\/strong>: the title of the original page.<\\/li>\\n\\t<li><strong>Description<\\/strong>: a short summary<\\/li>\\n\\t<li><strong>Creator<\\/strong>: the author, or the credit of the image.<\\/li>\\n\\t<li><strong>Date<\\/strong>: the publication date, like <code>2026-12-08<\\/code>.<\\/li>\\n\\t<li><strong>Source<\\/strong>: the link to the original page.<\\/li>\\n\\t<li><strong>Rights<\\/strong>: the license or credit, for example <code>Credit: NASA<\\/code>.<\\/li>\\n\\t<li><strong>Language<\\/strong>: <code>en<\\/code> for English.<\\/li>\\n\\t<li><strong>Identifier<\\/strong>: a code that no other item has. We use the source and the date or id, for example <code>apod-2026-12-08<\\/code> or <code>youtube-<\\/code> + the video id.<\\/li>\\n\\t<li><strong>Content<\\/strong> (only for articles): the full text.<\\/li>\\n<\\/ul>\\n\\n<h3>4. Add UAT subjects<\\/h3>\\n\\n<ol>\\n\\t<li>Look for the topic on <a href=\\\"https:\\/\\/astrothesaurus.org\\\">astrothesaurus.org<\\/a>, for example \\\"Black holes\\\".<\\/li>\\n\\t<li>Copy the URI of the term, for example <code>http:\\/\\/astrothesaurus.org\\/uat\\/162<\\/code>.<\\/li>\\n\\t<li>In <strong>Subject<\\/strong>, choose the type <strong>URI<\\/strong>, paste the URI and write the name of the term as label.<\\/li>\\n\\t<li>Add one value per subject. Two to six subjects is enough.<\\/li>\\n<\\/ol>\\n\\n<h3>5. Add the media<\\/h3>\\n\\n<p>Open the <strong>Media<\\/strong> tab:<\\/p>\\n\\n<ul>\\n\\t<li>For an image, choose <strong>URL<\\/strong> and paste the address of the image, or <strong>Upload<\\/strong> to send a file from your computer.<\\/li>\\n\\t<li>For a video, choose <strong>YouTube<\\/strong> and paste the link of the video.<\\/li>\\n<\\/ul>\\n\\n<h3>6. Choose the collection and save<\\/h3>\\n\\n<p>In the <strong>Item sets<\\/strong> tab, choose the collection (APOD Images, NASA Videos or NASA Science Articles). In the <strong>Sites<\\/strong> tab, check that <strong>Astronomy Digital Library<\\/strong> is selected. Then click <strong>Add<\\/strong>. Your item is now in Browse and Search.<\\/p>\\n\\n<h3>Delete a resource<\\/h3>\\n\\n<p>In the admin area, open <strong>Items<\\/strong>, find the item and click <strong>Delete<\\/strong>. Our program never deletes anything, so this is the only way.<\\/p>\\n\"}','{\"grid_column_position\":\"auto\",\"grid_column_span\":\"12\"}',2);
/*!40000 ALTER TABLE `site_page_block` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_permission`
--

DROP TABLE IF EXISTS `site_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_permission` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `site_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` varchar(80) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_C0401D6FF6BD1646A76ED395` (`site_id`,`user_id`),
  KEY `IDX_C0401D6FF6BD1646` (`site_id`),
  KEY `IDX_C0401D6FA76ED395` (`user_id`),
  CONSTRAINT `FK_C0401D6FA76ED395` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_C0401D6FF6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_permission`
--

LOCK TABLES `site_permission` WRITE;
/*!40000 ALTER TABLE `site_permission` DISABLE KEYS */;
INSERT INTO `site_permission` VALUES
(1,1,1,'admin'),
(2,1,2,'viewer'),
(3,1,3,'editor');
/*!40000 ALTER TABLE `site_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_setting`
--

DROP TABLE IF EXISTS `site_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_setting` (
  `id` varchar(190) NOT NULL,
  `site_id` int(11) NOT NULL,
  `value` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  PRIMARY KEY (`id`,`site_id`),
  KEY `IDX_64D05A53F6BD1646` (`site_id`),
  CONSTRAINT `FK_64D05A53F6BD1646` FOREIGN KEY (`site_id`) REFERENCES `site` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_setting`
--

LOCK TABLES `site_setting` WRITE;
/*!40000 ALTER TABLE `site_setting` DISABLE KEYS */;
INSERT INTO `site_setting` VALUES
('attachment_link_type',1,'\"item\"'),
('browse_attached_items',1,'\"0\"'),
('browse_body_property_term',1,'\"dcterms:description\"'),
('browse_defaults_public_items',1,'{\"sort_by\":\"created\",\"sort_order\":\"desc\"}'),
('browse_heading_property_term',1,'\"\"'),
('css_editor_css',1,'\"\\/* Fonts: Space Grotesk for the titles, Inter for the text *\\/\\r\\n@import url(\\\"https:\\/\\/fonts.googleapis.com\\/css2?family=Inter:wght@400;600&family=Space+Grotesk:wght@500;700&display=swap\\\");\\r\\n\\r\\n\\/* Our colors (change them here only) *\\/\\r\\n:root {\\r\\n    --gold: #C9A000;       \\/* buttons and colored areas *\\/\\r\\n    --gold-dark: #A67C00;  \\/* buttons when the mouse is on them *\\/\\r\\n    --gold-text: #8A6500;  \\/* links on the white background *\\/\\r\\n}\\r\\n\\r\\n\\/* Fonts *\\/\\r\\nbody {\\r\\n    font-family: \\\"Inter\\\", sans-serif;\\r\\n}\\r\\nh1, h2, h3, h4, h5, h6, .site-title {\\r\\n    font-family: \\\"Space Grotesk\\\", sans-serif;\\r\\n}\\r\\n\\r\\n\\/* Links *\\/\\r\\na, .breadcrumbs a {\\r\\n    color: var(--gold-text);\\r\\n}\\r\\na:hover, a:focus {\\r\\n    color: var(--gold-dark);\\r\\n}\\r\\n\\r\\n\\/* Buttons *\\/\\r\\n.button, #search-submit, .browse-controls .sorting button,\\r\\n.site-page-pagination > a, #advanced-search [type=submit] {\\r\\n    background-color: var(--gold);\\r\\n    color: #0A0A0A;\\r\\n}\\r\\n.button:hover, #search-submit:hover, .browse-controls .sorting button:hover,\\r\\n.site-page-pagination > a:hover, #advanced-search [type=submit]:hover {\\r\\n    background-color: var(--gold-dark);\\r\\n    color: #0A0A0A;\\r\\n}\\r\\n\\r\\n\\/* Other yellow parts of the theme *\\/\\r\\n.pagination .current, .menu .active > a, .menu .is-active > a,\\r\\n.label.primary, .badge.primary, input:checked ~ .switch-paddle {\\r\\n    background: var(--gold);\\r\\n    color: #0A0A0A;\\r\\n}\\r\\nheader {\\r\\n    border-top-color: var(--gold);\\r\\n}\\r\\n.acceso-anotadores {\\r\\n  border: 1px solid #ccc;\\r\\n  border-radius: 6px;\\r\\n  padding: 1.25rem 1.5rem;\\r\\n  margin: 2rem 0;\\r\\n  max-width: 520px;\\r\\n}\\r\\n.acceso-anotadores h3 {\\r\\n  margin-top: 0;\\r\\n}\\r\\n.acceso-anotadores .button {\\r\\n  display: inline-block;\\r\\n  padding: 0.5rem 1.25rem;\\r\\n  border-radius: 4px;\\r\\n  text-decoration: none;\\r\\n}\"'),
('css_editor_external_css',1,'[]'),
('disable_jsonld_embed',1,'\"0\"'),
('exclude_resources_not_in_site',1,'\"0\"'),
('favicon',1,'\"\"'),
('filter_locale_values',1,'\"0\"'),
('iiif_viewer_sidebar',1,'\"0\"'),
('iiif_viewer_theme',1,'\"dark\"'),
('item_media_embed',1,'\"0\"'),
('locale',1,'\"en_US\"'),
('property_label_information',1,'\"none\"'),
('search_resource_names',1,'[\"site_pages\",\"items\",\"item_sets\"]'),
('search_restrict_templates',1,'\"0\"'),
('search_type',1,'\"sitewide\"'),
('show_attached_pages',1,'\"1\"'),
('show_locale_label',1,'\"1\"'),
('show_page_pagination',1,'\"1\"'),
('show_user_bar',1,'\"0\"'),
('show_value_annotations',1,'\"\"'),
('subnav_display',1,'\"\"'),
('theme_settings_default',1,'{\"accent_color\":\"#A8631A\",\"nav_depth\":\"0\",\"logo\":\"\",\"banner\":\"1\",\"banner_height\":\"400px\",\"banner_height_mobile\":\"200px\",\"banner_position\":\"center\",\"browse_body_truncation\":\"full\",\"footer\":\"Astronomy Digital Library \\u00b7 Banner photo: Jobzky on Pexels \\u00b7 Powered by Omeka S\"}'),
('theme_settings_foundation',1,'{\"stylesheet\":\"inkwell\",\"nav_layout\":\"vertical\",\"nav_show_levels\":\"0\",\"nav_depth\":\"0\",\"logo\":\"\",\"banner\":\"1\",\"banner_width\":\"fullbleed\",\"banner_height\":\"400px\",\"banner_height_mobile\":\"200px\",\"banner_position\":\"center\",\"footer\":\"Astronomy Digital Library \\u00b7 Banner photo: Jobzky on Pexels \\u00b7 Powered by Omeka S\",\"browse_layout\":\"togglegrid\",\"show_layout\":\"stack\",\"tab_navigation_layout\":\"horizontal\",\"tab_navigation_content\":\"full_width_main\",\"media_display\":\"topgallery\",\"media_caption\":\"none\",\"custom_callout\":\"\",\"truncate_body_property\":\"ellipsis\",\"resource_page_blocks\":{\"items\":{\"full_width_main\":[\"mediaEmbeds\"],\"main\":[\"values\"],\"right\":[\"itemSets\"]},\"item_sets\":{\"main\":[\"values\"]},\"media\":{\"main\":[\"mediaRender\",\"values\"]}}}'),
('vocabulary_scope',1,'\"\"');
/*!40000 ALTER TABLE `site_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(190) NOT NULL,
  `name` varchar(190) NOT NULL,
  `created` datetime NOT NULL,
  `modified` datetime DEFAULT NULL,
  `password_hash` varchar(60) DEFAULT NULL,
  `role` varchar(190) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_8D93D649E7927C74` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES
(1,'admin@admin.com','admin','2026-12-09 16:06:33','2026-12-15 15:52:49','$2y$10$pOpSopcQTU78iolb9wn8NOu092CObEOj/VXtsKq7Cafk1uhyeH.0G','global_admin',1),
(2,'curator@curator.com','curator1234','2026-12-15 16:00:23','2026-12-15 16:07:14','$2y$10$w31KBn5QgVtR9p5C9e5s/..Pg3./VJRD1sdk2C9RVzq1TjUBzrAfO','reviewer',1),
(3,'admincurator@admincurator.com','admincurator1234','2026-12-15 16:08:14','2026-12-15 16:08:25','$2y$10$l7msLZLTL/5cT2s5s96HHOpg04OLMGzYmZXjH899hYDmW8dGmnLCC','editor',1);
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_setting`
--

DROP TABLE IF EXISTS `user_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_setting` (
  `id` varchar(190) NOT NULL,
  `user_id` int(11) NOT NULL,
  `value` longtext NOT NULL COMMENT '(DC2Type:json_array)',
  PRIMARY KEY (`id`,`user_id`),
  KEY `IDX_C779A692A76ED395` (`user_id`),
  CONSTRAINT `FK_C779A692A76ED395` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_setting`
--

LOCK TABLES `user_setting` WRITE;
/*!40000 ALTER TABLE `user_setting` DISABLE KEYS */;
INSERT INTO `user_setting` VALUES
('browse_defaults_admin_item_sets',1,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_item_sets',2,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_item_sets',3,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_items',1,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_items',2,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_items',3,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_media',1,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_media',2,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_media',3,'{\"sort_by\":\"id\",\"sort_order\":\"desc\"}'),
('browse_defaults_admin_sites',1,'{\"sort_by\":\"title\",\"sort_order\":\"asc\"}'),
('browse_defaults_admin_sites',2,'{\"sort_by\":\"title\",\"sort_order\":\"asc\"}'),
('browse_defaults_admin_sites',3,'{\"sort_by\":\"title\",\"sort_order\":\"asc\"}'),
('columns_admin_item_sets',1,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_item_sets',2,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_item_sets',3,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_items',1,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_items',2,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_items',3,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_media',1,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_media',2,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_media',3,'[{\"type\":\"resource_class\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_sites',1,'[{\"type\":\"slug\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_sites',2,'[{\"type\":\"slug\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('columns_admin_sites',3,'[{\"type\":\"slug\",\"default\":null,\"header\":null},{\"type\":\"owner\",\"default\":null,\"header\":null},{\"type\":\"created\",\"default\":null,\"header\":null}]'),
('default_resource_template',1,'\"\"'),
('default_resource_template',2,'\"\"'),
('default_resource_template',3,'\"\"'),
('locale',1,'\"\"'),
('locale',2,'\"\"'),
('locale',3,'\"\"');
/*!40000 ALTER TABLE `user_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `value`
--

DROP TABLE IF EXISTS `value`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `value` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `resource_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `value_resource_id` int(11) DEFAULT NULL,
  `value_annotation_id` int(11) DEFAULT NULL,
  `type` varchar(255) NOT NULL,
  `lang` varchar(255) DEFAULT NULL,
  `value` longtext DEFAULT NULL,
  `uri` longtext DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_1D7758349B66727E` (`value_annotation_id`),
  KEY `IDX_1D77583489329D25` (`resource_id`),
  KEY `IDX_1D775834549213EC` (`property_id`),
  KEY `IDX_1D7758344BC72506` (`value_resource_id`),
  KEY `value` (`value`(190)),
  KEY `uri` (`uri`(190)),
  KEY `is_public` (`is_public`),
  CONSTRAINT `FK_1D7758344BC72506` FOREIGN KEY (`value_resource_id`) REFERENCES `resource` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_1D775834549213EC` FOREIGN KEY (`property_id`) REFERENCES `property` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_1D77583489329D25` FOREIGN KEY (`resource_id`) REFERENCES `resource` (`id`),
  CONSTRAINT `FK_1D7758349B66727E` FOREIGN KEY (`value_annotation_id`) REFERENCES `value_annotation` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `value`
--

LOCK TABLES `value` WRITE;
/*!40000 ALTER TABLE `value` DISABLE KEYS */;
INSERT INTO `value` VALUES
(1,1,1,NULL,NULL,'literal','','APOD Images',NULL,1),
(2,1,4,NULL,NULL,'literal','','Astronomy pictures from NASA\'s Astronomy Picture of the Day.',NULL,1),
(3,2,1,NULL,NULL,'literal','','NASA Videos',NULL,1),
(4,2,4,NULL,NULL,'literal','','Explanatory videos from NASA\'s YouTube channel.',NULL,1),
(5,3,1,NULL,NULL,'literal','','NASA Science Articles',NULL,1),
(6,3,4,NULL,NULL,'literal','','Popular science articles from NASA Science.',NULL,1);
/*!40000 ALTER TABLE `value` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `value_annotation`
--

DROP TABLE IF EXISTS `value_annotation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `value_annotation` (
  `id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `FK_C03BA4EBF396750` FOREIGN KEY (`id`) REFERENCES `resource` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `value_annotation`
--

LOCK TABLES `value_annotation` WRITE;
/*!40000 ALTER TABLE `value_annotation` DISABLE KEYS */;
/*!40000 ALTER TABLE `value_annotation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vocabulary`
--

DROP TABLE IF EXISTS `vocabulary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vocabulary` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `namespace_uri` varchar(190) NOT NULL,
  `prefix` varchar(190) NOT NULL,
  `label` varchar(255) NOT NULL,
  `comment` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_9099C97B9B267FDF` (`namespace_uri`),
  UNIQUE KEY `UNIQ_9099C97B93B1868E` (`prefix`),
  KEY `IDX_9099C97B7E3C61F9` (`owner_id`),
  CONSTRAINT `FK_9099C97B7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vocabulary`
--

LOCK TABLES `vocabulary` WRITE;
/*!40000 ALTER TABLE `vocabulary` DISABLE KEYS */;
INSERT INTO `vocabulary` VALUES
(1,NULL,'http://purl.org/dc/terms/','dcterms','Dublin Core','Basic resource metadata (DCMI Metadata Terms)'),
(2,NULL,'http://purl.org/dc/dcmitype/','dctype','Dublin Core Type','Basic resource types (DCMI Type Vocabulary)'),
(3,NULL,'http://purl.org/ontology/bibo/','bibo','Bibliographic Ontology','Bibliographic metadata (BIBO)'),
(4,NULL,'http://xmlns.com/foaf/0.1/','foaf','Friend of a Friend','Relationships between people and organizations (FOAF)');
/*!40000 ALTER TABLE `vocabulary` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-15 16:42:36
