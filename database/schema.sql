-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: localhost    Database: onlinefooddelivery
-- ------------------------------------------------------
-- Server version	8.0.43

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `category`
--

DROP TABLE IF EXISTS `category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `category` (
  `CategoryID` int NOT NULL AUTO_INCREMENT,
  `CategoryName` varchar(100) NOT NULL,
  `Description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`CategoryID`),
  UNIQUE KEY `CategoryName` (`CategoryName`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `coupon`
--

DROP TABLE IF EXISTS `coupon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coupon` (
  `CouponID` int NOT NULL AUTO_INCREMENT,
  `CouponCode` varchar(30) NOT NULL,
  `Description` varchar(255) DEFAULT NULL,
  `DiscountType` enum('PERCENTAGE','FIXED') NOT NULL,
  `DiscountValue` decimal(10,2) NOT NULL,
  `MinimumOrderAmount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `MaximumDiscount` decimal(10,2) NOT NULL,
  `StartDate` datetime NOT NULL,
  `ExpiryDate` datetime NOT NULL,
  `UsageLimit` int NOT NULL DEFAULT '100',
  `PerUserLimit` int NOT NULL DEFAULT '1',
  `FirstOrderOnly` tinyint(1) NOT NULL DEFAULT '0',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`CouponID`),
  UNIQUE KEY `CouponCode` (`CouponCode`),
  CONSTRAINT `chk_rf_coupon_amounts` CHECK (((`MinimumOrderAmount` >= 0) and (`MaximumDiscount` > 0))),
  CONSTRAINT `chk_rf_coupon_dates` CHECK ((`ExpiryDate` > `StartDate`)),
  CONSTRAINT `chk_rf_coupon_limits` CHECK (((`UsageLimit` > 0) and (`PerUserLimit` > 0))),
  CONSTRAINT `chk_rf_coupon_percentage` CHECK (((`DiscountType` <> _utf8mb4'PERCENTAGE') or (`DiscountValue` <= 100))),
  CONSTRAINT `chk_rf_coupon_value` CHECK ((`DiscountValue` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `coupon_usage`
--

DROP TABLE IF EXISTS `coupon_usage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coupon_usage` (
  `UsageID` int NOT NULL AUTO_INCREMENT,
  `CouponID` int NOT NULL,
  `UserID` int NOT NULL,
  `OrderID` int NOT NULL,
  `DiscountAmount` decimal(10,2) NOT NULL,
  `UsedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`UsageID`),
  UNIQUE KEY `uq_rf_coupon_order` (`OrderID`),
  KEY `UserID` (`UserID`),
  KEY `idx_rf_coupon_user` (`CouponID`,`UserID`),
  CONSTRAINT `coupon_usage_ibfk_1` FOREIGN KEY (`CouponID`) REFERENCES `coupon` (`CouponID`),
  CONSTRAINT `coupon_usage_ibfk_2` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`),
  CONSTRAINT `coupon_usage_ibfk_3` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`),
  CONSTRAINT `chk_rf_usage_discount` CHECK ((`DiscountAmount` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `favourite_food`
--

DROP TABLE IF EXISTS `favourite_food`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favourite_food` (
  `FavouriteID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `MenuID` int NOT NULL,
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`FavouriteID`),
  UNIQUE KEY `uq_favourite_food` (`UserID`,`MenuID`),
  KEY `fk_favourite_food_menu` (`MenuID`),
  CONSTRAINT `fk_favourite_food_menu` FOREIGN KEY (`MenuID`) REFERENCES `menu` (`MenuID`) ON DELETE CASCADE,
  CONSTRAINT `fk_favourite_food_user` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `favourite_restaurant`
--

DROP TABLE IF EXISTS `favourite_restaurant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favourite_restaurant` (
  `FavouriteID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `RestaurantID` int NOT NULL,
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`FavouriteID`),
  UNIQUE KEY `uq_favourite_restaurant` (`UserID`,`RestaurantID`),
  KEY `fk_favourite_restaurant_restaurant` (`RestaurantID`),
  CONSTRAINT `fk_favourite_restaurant_restaurant` FOREIGN KEY (`RestaurantID`) REFERENCES `restaurant` (`RestaurantID`) ON DELETE CASCADE,
  CONSTRAINT `fk_favourite_restaurant_user` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `food_rating_summary`
--

DROP TABLE IF EXISTS `food_rating_summary`;
/*!50001 DROP VIEW IF EXISTS `food_rating_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `food_rating_summary` AS SELECT 
 1 AS `MenuID`,
 1 AS `AverageRating`,
 1 AS `ReviewCount`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `food_review`
--

DROP TABLE IF EXISTS `food_review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `food_review` (
  `ReviewID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `OrderID` int NOT NULL,
  `MenuID` int NOT NULL,
  `Rating` tinyint NOT NULL,
  `ReviewText` varchar(1000) DEFAULT NULL,
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `UpdatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ReviewID`),
  UNIQUE KEY `uq_food_review` (`UserID`,`OrderID`,`MenuID`),
  KEY `OrderID` (`OrderID`),
  KEY `idx_food_rating` (`MenuID`),
  CONSTRAINT `food_review_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`),
  CONSTRAINT `food_review_ibfk_2` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`),
  CONSTRAINT `food_review_ibfk_3` FOREIGN KEY (`MenuID`) REFERENCES `menu` (`MenuID`),
  CONSTRAINT `chk_food_review_rating` CHECK ((`Rating` between 1 and 5))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `menu`
--

DROP TABLE IF EXISTS `menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `menu` (
  `MenuID` int NOT NULL AUTO_INCREMENT,
  `RestaurantID` int NOT NULL,
  `ItemName` varchar(150) NOT NULL,
  `Description` text,
  `Price` decimal(10,2) NOT NULL,
  `IsAvailable` tinyint(1) NOT NULL DEFAULT '1',
  `ImagePath` varchar(500) DEFAULT NULL,
  `CategoryID` int DEFAULT NULL,
  `FoodType` enum('VEG','NON-VEG') DEFAULT NULL,
  PRIMARY KEY (`MenuID`),
  KEY `idx_menu_restaurant` (`RestaurantID`),
  KEY `idx_menu_item_name` (`ItemName`),
  CONSTRAINT `fk_menu_restaurant` FOREIGN KEY (`RestaurantID`) REFERENCES `restaurant` (`RestaurantID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_menu_price` CHECK ((`Price` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=80 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mock_payment`
--

DROP TABLE IF EXISTS `mock_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mock_payment` (
  `PaymentID` int NOT NULL AUTO_INCREMENT,
  `OrderID` int DEFAULT NULL,
  `UserID` int NOT NULL,
  `TransactionID` varchar(70) NOT NULL,
  `CheckoutToken` varchar(64) NOT NULL,
  `AttemptToken` varchar(64) NOT NULL,
  `SuccessKey` varchar(64) DEFAULT NULL,
  `Amount` decimal(10,2) NOT NULL,
  `PaymentMethod` enum('UPI','CARD','NET_BANKING') NOT NULL,
  `PaymentStatus` enum('SUCCESS','FAILED') NOT NULL,
  `PaymentDate` datetime DEFAULT CURRENT_TIMESTAMP,
  `FailureReason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`PaymentID`),
  UNIQUE KEY `TransactionID` (`TransactionID`),
  UNIQUE KEY `AttemptToken` (`AttemptToken`),
  UNIQUE KEY `SuccessKey` (`SuccessKey`),
  KEY `OrderID` (`OrderID`),
  KEY `idx_payment_user` (`UserID`),
  KEY `idx_payment_checkout` (`CheckoutToken`),
  CONSTRAINT `mock_payment_ibfk_1` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`),
  CONSTRAINT `mock_payment_ibfk_2` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `orderitem`
--

DROP TABLE IF EXISTS `orderitem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orderitem` (
  `OrderItemID` int NOT NULL AUTO_INCREMENT,
  `OrderID` int NOT NULL,
  `Quantity` int NOT NULL,
  `ItemTotal` decimal(10,2) NOT NULL,
  `MenuID` int NOT NULL,
  PRIMARY KEY (`OrderItemID`),
  KEY `idx_orderitem_order` (`OrderID`),
  KEY `idx_orderitem_menu` (`MenuID`),
  CONSTRAINT `fk_orderitem_menu` FOREIGN KEY (`MenuID`) REFERENCES `menu` (`MenuID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_orderitem_order` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_order_item_quantity` CHECK ((`Quantity` > 0)),
  CONSTRAINT `chk_order_item_total` CHECK ((`ItemTotal` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `ordertable`
--

DROP TABLE IF EXISTS `ordertable`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ordertable` (
  `OrderID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `OrderDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `TotalAmount` decimal(10,2) NOT NULL,
  `Status` enum('PENDING','CONFIRMED','PREPARING','OUT_FOR_DELIVERY','DELIVERED','CANCELLED') NOT NULL DEFAULT 'PENDING',
  `PaymentMethod` enum('COD','ONLINE') NOT NULL,
  `RestaurantID` int NOT NULL,
  `ReceiverName` varchar(100) DEFAULT NULL,
  `PhoneNumber` varchar(15) DEFAULT NULL,
  `DeliveryAddress` text,
  `Landmark` varchar(150) DEFAULT NULL,
  `AddressType` varchar(20) DEFAULT NULL,
  `PaymentStatus` enum('UNPAID','PENDING','PAID','FAILED','REFUND_PENDING','REFUNDED') NOT NULL DEFAULT 'UNPAID',
  `Subtotal` decimal(10,2) DEFAULT NULL,
  `DiscountAmount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `CouponCode` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`OrderID`),
  KEY `idx_order_user` (`UserID`),
  KEY `idx_order_restaurant` (`RestaurantID`),
  KEY `idx_order_status` (`Status`),
  KEY `idx_order_date` (`OrderDate`),
  CONSTRAINT `fk_order_restaurant` FOREIGN KEY (`RestaurantID`) REFERENCES `restaurant` (`RestaurantID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_order_user` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_order_total` CHECK ((`TotalAmount` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment` (
  `PaymentID` int NOT NULL AUTO_INCREMENT,
  `OrderID` int NOT NULL,
  `ReferenceID` varchar(40) NOT NULL,
  `RazorpayPaymentLinkID` varchar(100) DEFAULT NULL,
  `RazorpayPaymentID` varchar(100) DEFAULT NULL,
  `PaymentURL` varchar(500) DEFAULT NULL,
  `Amount` decimal(10,2) NOT NULL,
  `Currency` char(3) NOT NULL DEFAULT 'INR',
  `PaymentStatus` enum('PENDING','PAID','FAILED','EXPIRED','CANCELLED','REFUND_PENDING','REFUNDED') NOT NULL DEFAULT 'PENDING',
  `CreatedDate` datetime DEFAULT CURRENT_TIMESTAMP,
  `PaidDate` datetime DEFAULT NULL,
  PRIMARY KEY (`PaymentID`),
  UNIQUE KEY `ReferenceID` (`ReferenceID`),
  UNIQUE KEY `RazorpayPaymentLinkID` (`RazorpayPaymentLinkID`),
  UNIQUE KEY `RazorpayPaymentID` (`RazorpayPaymentID`),
  KEY `fk_payment_order` (`OrderID`),
  CONSTRAINT `fk_payment_order` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`),
  CONSTRAINT `chk_payment_amount` CHECK ((`Amount` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `restaurant`
--

DROP TABLE IF EXISTS `restaurant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `restaurant` (
  `RestaurantID` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(150) NOT NULL,
  `CuisineType` varchar(100) NOT NULL,
  `DeliveryTime` int NOT NULL COMMENT 'Estimated delivery time in minutes',
  `Address` text NOT NULL,
  `Rating` decimal(2,1) NOT NULL DEFAULT '0.0',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `ImagePath` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`RestaurantID`),
  CONSTRAINT `chk_restaurant_delivery_time` CHECK ((`DeliveryTime` > 0)),
  CONSTRAINT `chk_restaurant_rating` CHECK ((`Rating` between 0.0 and 5.0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `restaurant_rating_summary`
--

DROP TABLE IF EXISTS `restaurant_rating_summary`;
/*!50001 DROP VIEW IF EXISTS `restaurant_rating_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `restaurant_rating_summary` AS SELECT 
 1 AS `RestaurantID`,
 1 AS `AverageRating`,
 1 AS `ReviewCount`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `restaurant_review`
--

DROP TABLE IF EXISTS `restaurant_review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `restaurant_review` (
  `ReviewID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `OrderID` int NOT NULL,
  `RestaurantID` int NOT NULL,
  `Rating` tinyint NOT NULL,
  `ReviewText` varchar(1000) DEFAULT NULL,
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `UpdatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ReviewID`),
  UNIQUE KEY `uq_restaurant_review` (`UserID`,`OrderID`,`RestaurantID`),
  KEY `OrderID` (`OrderID`),
  KEY `idx_restaurant_rating` (`RestaurantID`),
  CONSTRAINT `restaurant_review_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`),
  CONSTRAINT `restaurant_review_ibfk_2` FOREIGN KEY (`OrderID`) REFERENCES `ordertable` (`OrderID`),
  CONSTRAINT `restaurant_review_ibfk_3` FOREIGN KEY (`RestaurantID`) REFERENCES `restaurant` (`RestaurantID`),
  CONSTRAINT `chk_restaurant_review_rating` CHECK ((`Rating` between 1 and 5))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `UserID` int NOT NULL AUTO_INCREMENT,
  `Username` varchar(100) NOT NULL,
  `Password` varchar(255) NOT NULL,
  `Email` varchar(150) NOT NULL,
  `Address` text,
  `Role` enum('CUSTOMER','ADMIN') NOT NULL DEFAULT 'CUSTOMER',
  `CreatedDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `LastLoginDate` datetime DEFAULT NULL,
  PRIMARY KEY (`UserID`),
  UNIQUE KEY `Email` (`Email`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Final view structure for view `food_rating_summary`
--

/*!50001 DROP VIEW IF EXISTS `food_rating_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY INVOKER */
/*!50001 VIEW `food_rating_summary` AS select `food_review`.`MenuID` AS `MenuID`,round(avg(`food_review`.`Rating`),1) AS `AverageRating`,count(0) AS `ReviewCount` from `food_review` group by `food_review`.`MenuID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `restaurant_rating_summary`
--

/*!50001 DROP VIEW IF EXISTS `restaurant_rating_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY INVOKER */
/*!50001 VIEW `restaurant_rating_summary` AS select `restaurant_review`.`RestaurantID` AS `RestaurantID`,round(avg(`restaurant_review`.`Rating`),1) AS `AverageRating`,count(0) AS `ReviewCount` from `restaurant_review` group by `restaurant_review`.`RestaurantID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-13 16:19:19
