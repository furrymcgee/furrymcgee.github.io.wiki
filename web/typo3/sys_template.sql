-- MySQL dump 10.16  Distrib 10.1.37-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: typo3
-- ------------------------------------------------------
-- Server version	10.1.37-MariaDB-0+deb9u1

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
-- Table structure for table `sys_template`
--

DROP TABLE IF EXISTS `sys_template`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sys_template` (
  `uid` int(11) NOT NULL AUTO_INCREMENT,
  `pid` int(11) NOT NULL DEFAULT '0',
  `t3ver_oid` int(11) NOT NULL DEFAULT '0',
  `t3ver_id` int(11) NOT NULL DEFAULT '0',
  `t3ver_wsid` int(11) NOT NULL DEFAULT '0',
  `t3ver_label` varchar(255) COLLATE utf8_unicode_ci NOT NULL DEFAULT '',
  `t3ver_state` smallint(6) NOT NULL DEFAULT '0',
  `t3ver_stage` int(11) NOT NULL DEFAULT '0',
  `t3ver_count` int(11) NOT NULL DEFAULT '0',
  `t3ver_tstamp` int(11) NOT NULL DEFAULT '0',
  `t3ver_move_id` int(11) NOT NULL DEFAULT '0',
  `t3_origuid` int(11) NOT NULL DEFAULT '0',
  `tstamp` int(10) unsigned NOT NULL DEFAULT '0',
  `sorting` int(10) unsigned NOT NULL DEFAULT '0',
  `crdate` int(10) unsigned NOT NULL DEFAULT '0',
  `cruser_id` int(10) unsigned NOT NULL DEFAULT '0',
  `title` varchar(255) COLLATE utf8_unicode_ci NOT NULL DEFAULT '',
  `sitetitle` varchar(255) COLLATE utf8_unicode_ci NOT NULL DEFAULT '',
  `hidden` smallint(5) unsigned NOT NULL DEFAULT '0',
  `starttime` int(10) unsigned NOT NULL DEFAULT '0',
  `endtime` int(10) unsigned NOT NULL DEFAULT '0',
  `root` smallint(5) unsigned NOT NULL DEFAULT '0',
  `clear` smallint(5) unsigned NOT NULL DEFAULT '0',
  `include_static_file` text COLLATE utf8_unicode_ci,
  `constants` text COLLATE utf8_unicode_ci,
  `config` text COLLATE utf8_unicode_ci,
  `nextLevel` varchar(5) COLLATE utf8_unicode_ci NOT NULL DEFAULT '',
  `description` text COLLATE utf8_unicode_ci,
  `basedOn` tinytext COLLATE utf8_unicode_ci,
  `deleted` smallint(5) unsigned NOT NULL DEFAULT '0',
  `includeStaticAfterBasedOn` smallint(5) unsigned NOT NULL DEFAULT '0',
  `static_file_mode` smallint(5) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`uid`),
  KEY `t3ver_oid` (`t3ver_oid`,`t3ver_wsid`),
  KEY `parent` (`pid`,`deleted`,`hidden`,`sorting`),
  KEY `roottemplate` (`deleted`,`hidden`,`root`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_template`
--

LOCK TABLES `sys_template` WRITE;
/*!40000 ALTER TABLE `sys_template` DISABLE KEYS */;
INSERT INTO `sys_template` VALUES (1,1,0,0,0,'',0,0,0,0,0,0,1551283427,256,1551283083,1,'Home','',0,0,0,1,0,'','src=\"about.html\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(2,2,0,0,0,'',0,0,0,0,0,1,1551283302,256,1551283102,1,'CD Image','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/cdimage\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(3,3,0,0,0,'',0,0,0,0,0,1,1551283318,256,1551283110,1,'Jenkins','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/jenkins\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(4,4,0,0,0,'',0,0,0,0,0,1,1551283524,256,1551283114,1,'PostgreSQL','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/postgres\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(5,5,0,0,0,'',0,0,0,0,0,1,1551283555,256,1551283117,1,'Shellinabox','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/shellinabox\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(6,6,0,0,0,'',0,0,0,0,0,1,1551283563,256,1551283120,1,'Supermin','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/supermin\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(7,7,0,0,0,'',0,0,0,0,0,1,1551283571,256,1551283135,1,'Typo3','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/typo3\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0),(8,8,0,0,0,'',0,0,0,0,0,1,1551283571,256,1551283135,1,'Android','',0,0,0,0,0,'','src=\"https://lippydanger.jumpingcrab.com/cgi-bin/android\"','<INCLUDE_TYPOSCRIPT: source=\"FILE:typo3conf/ext/menu.txt\">','','','',0,0,0);
/*!40000 ALTER TABLE `sys_template` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2019-02-28 16:37:24
