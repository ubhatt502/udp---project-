-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Oct 24, 2026 at 02:05 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `campus_hub`
--

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` int(11) NOT NULL,
  `professor_id` int(11) NOT NULL,
  `university` varchar(150) NOT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `image_path` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `announcements`
--

INSERT INTO `announcements` (`id`, `professor_id`, `university`, `title`, `message`, `image_path`, `created_at`) VALUES
(1, 2, 'Test University', 'time-table', 'exam time-table', NULL, '2026-10-11 18:04:09'),
(2, 2, 'Test University', 'exam date', '20/10/26', NULL, '2026-10-17 07:03:28'),
(3, 2, 'Test University', 'time table', 'todays time table', NULL, '2026-10-17 13:18:45'),
(4, 2, 'LJ University', 'time table', 'todays time table', NULL, '2026-10-17 13:42:58'),
(5, 2, 'LJ University', 'mid sem exam date', 'mid sem start date :- 20/10/26', NULL, '2026-10-17 15:27:29'),
(6, 2, 'LJ University', 'image', 'check this image', 'uploads/announcements/506b267d763be659eae231260ef1df0a.png', '2026-10-18 13:58:06'),
(7, 2, 'LJ University', 'holiday', 'tomorrow is holiday', NULL, '2026-10-18 14:08:21');

-- --------------------------------------------------------

--
-- Table structure for table `chat_conversations`
--

CREATE TABLE `chat_conversations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user1_id` int(11) NOT NULL,
  `user2_id` int(11) NOT NULL,
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `chat_conversations`
--

INSERT INTO `chat_conversations` (`id`, `user1_id`, `user2_id`, `created_by`, `created_at`) VALUES
(1, 2, 3, 3, '2026-10-18 09:48:36'),
(3, 1, 3, 3, '2026-10-18 10:07:57');

-- --------------------------------------------------------

--
-- Table structure for table `chat_messages`
--

CREATE TABLE `chat_messages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `sender_id` int(11) NOT NULL,
  `receiver_id` int(11) NOT NULL,
  `university` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `chat_messages`
--

INSERT INTO `chat_messages` (`id`, `sender_id`, `receiver_id`, `university`, `message`, `created_at`) VALUES
(1, 3, 2, 'LJ University', 'hello', '2026-10-18 08:06:26'),
(2, 3, 2, 'LJ University', 'hello', '2026-10-18 09:48:36'),
(3, 3, 1, 'LJ University', 'hyy', '2026-10-18 10:08:10'),
(4, 2, 3, 'LJ University', 'hello prachi', '2026-10-18 11:56:24');

-- --------------------------------------------------------

--
-- Table structure for table `community_messages`
--

CREATE TABLE `community_messages` (
  `id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `university` varchar(150) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `community_messages`
--

INSERT INTO `community_messages` (`id`, `sender_id`, `university`, `message`, `created_at`) VALUES
(1, 2, 'LJ University', 'hello all', '2026-10-18 17:46:14'),
(2, 4, 'LJ University', 'hello i an aesha', '2026-10-18 17:50:17'),
(3, 3, 'LJ University', 'Hyy I am prachi', '2026-10-18 22:11:54');

-- --------------------------------------------------------

--
-- Table structure for table `study_materials`
--

CREATE TABLE `study_materials` (
  `id` int(11) NOT NULL,
  `professor_id` int(11) NOT NULL,
  `university` varchar(255) NOT NULL,
  `title` varchar(255) NOT NULL,
  `subject` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_type` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `category` varchar(50) NOT NULL DEFAULT 'Other'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `study_materials`
--

INSERT INTO `study_materials` (`id`, `professor_id`, `university`, `title`, `subject`, `description`, `file_name`, `file_path`, `file_type`, `created_at`, `category`) VALUES
(1, 2, 'LJ University', 'unit 1', 'flutter', '', 'Unit-1 practical (1).pdf', 'uploads/materials/07b9f9301bf48bb222546ecefd38e494.pdf', 'pdf', '2026-10-18 05:51:30', 'Other'),
(2, 2, 'LJ University', 'unit 1', 'FON', 'question bank', 'Unit1_final.pdf', 'uploads/materials/a056caa367ba5c4221de0bf794187dcd.pdf', 'pdf', '2026-10-18 06:11:41', 'Other'),
(3, 2, 'LJ University', 'last year paper', 'os', '', '3129790.3129801.pdf', 'uploads/materials/f2189cc3bb50733d97d8af7b493af184.pdf', 'pdf', '2026-10-18 11:01:23', 'Previous Papers'),
(4, 2, 'LJ University', 'syllabus', 'DM', '', 'Core-14-Digital-Marketing (1).pdf', 'uploads/materials/10b26f54e3d813bc0555dbcba6c734ba.pdf', 'pdf', '2026-10-18 13:32:31', 'Syllabus');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `user_id` varchar(100) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('student','professor','admin') NOT NULL,
  `university` varchar(150) NOT NULL,
  `course` varchar(120) DEFAULT NULL,
  `semester` varchar(30) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `full_name`, `user_id`, `email`, `password_hash`, `role`, `university`, `course`, `semester`, `created_at`) VALUES
(1, 'Test Student', 'STU1001', 'student1001@example.com', '$2y$10$NXRNWbYqv.PMaDQIOh0CyuRWMoNvcagppcCWQf47eOBDGzxtpHGrK', 'student', 'Test University', 'BCA', 'Semester 5', '2026-10-09 11:46:06'),
(2, 'Professor', 'professor@ex.com', 'professor@ex.com', '$2y$10$LbOnCAlkDYWeoqSj5AiEM.MGrDo93qrNRIwZgtbQG.vyAAZ5424pq', 'professor', 'LJ University', 'BCA', 'Semester 5', '2026-10-11 17:59:30'),
(3, 'shah prachi', '24004501210397', 'prachi@gmail.com', '$2y$10$iWVj40cvwYzRL4lJEoh46OIN.3MRg/.RmNQmw42X1XZyHCAIBx7yC', 'student', 'LJ University', 'BCA', 'Semester 5', '2026-10-15 14:04:25'),
(4, 'aesha shah', '24004501210398', 'aesha@gmail.com', '$2y$10$iTJhR7q.a.y4WMCHF0efwuqpDk4yBpEhrqZK5nxf5e5gjJP7kFRhq', 'student', 'LJ University', 'BCA', 'Semester 5', '2026-10-18 17:49:13'),
(5, 'CampusHub Administrator', 'ADMIN001', 'admin@ex.com', '$2y$10$Ib0sUiQR4kPJhM8AYSlSZOtnJyawCVyNdx30gvoL4fsY2gslfGXk.', 'admin', 'LJ University', NULL, NULL, '2026-10-18 18:25:54');

-- --------------------------------------------------------

--
-- Table structure for table `user_tokens`
--

CREATE TABLE `user_tokens` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_tokens`
--

INSERT INTO `user_tokens` (`id`, `user_id`, `token_hash`, `expires_at`, `created_at`) VALUES
(1, 1, 'ad89bbbd3803bd9a5434b7785258d7526708f44be1fd63c165772554949f4169', '2026-10-16 14:06:08', '2026-10-09 12:06:08'),
(2, 1, '6e56b83257f0901b0be5c76d27efc9c2c8357afa157fbb0a74f1cace0bfbaf6a', '2026-10-16 14:13:11', '2026-10-09 12:13:11'),
(3, 1, '330076368710ae583ed970a32c917618139957dc159448de27e0d4bc62b08fea', '2026-10-16 14:15:04', '2026-10-09 12:15:04'),
(4, 1, '4a1ddeff74ea5c5355790c769db71c08a151db5dc4fb1376900f6e96ad872662', '2026-10-16 16:08:49', '2026-10-09 14:08:49'),
(5, 1, 'fa69db7384b7d4664b8ac78d3ef6292591af266fbbb99517157a3d8d33f42046', '2026-10-16 16:45:34', '2026-10-09 14:45:34'),
(6, 1, 'c505cd39ea688f0aee6aa23d5293bf4ea6d6698b7ed12972a6259f264a7254a7', '2026-10-16 16:59:03', '2026-10-09 14:59:03'),
(7, 1, '2cb05fd910f060c479fbebedc694090701adc8ef85dc794a5931e0e398bf8263', '2026-10-16 17:00:21', '2026-10-09 15:00:21'),
(8, 1, '626e1613edeb9882bf1a4772acc6d2a79c60cf3f538a42658546f64e8a261f1a', '2026-10-16 17:09:07', '2026-10-09 15:09:07'),
(9, 1, 'ab71d9bd71be7d53b5869670c2bb8d78208c53e1f938ce5f96d9dad703576a1a', '2026-10-16 17:09:16', '2026-10-09 15:09:16'),
(10, 1, 'ebb1dbc9f551d1cab1b9671c3aca00a2f7a3408087b672fad3365c8d92791cf8', '2026-10-16 17:12:23', '2026-10-09 15:12:23'),
(11, 1, '13978e7416187beb5753ab57222cf3e52ced15e859e7578a1bb55f1e430eaa80', '2026-10-16 17:12:53', '2026-10-09 15:12:53'),
(12, 1, 'ba32a7669d7fc0b16a855589f7ef734351bbe589b9339f8f38d6eb8121b6666c', '2026-10-16 17:12:59', '2026-10-09 15:12:59'),
(13, 1, '190385e5b6b818fcd0a403c4bb1a6b7ada91def8760c4c71cee03d184c623725', '2026-10-16 17:13:05', '2026-10-09 15:13:05'),
(14, 1, '6f64cf03a43796320e62118e9e7a1d2684e81277589e4effa7551a28e6a82e8d', '2026-10-16 17:18:50', '2026-10-09 15:18:50'),
(15, 1, 'db07bc6da31d5f23d7faf7ae219b345fbd57304ff4138175b3d06c9daebcdd3d', '2026-10-16 19:15:21', '2026-10-09 17:15:21'),
(16, 2, 'fbf207d612bab8105b063d047bab41e68e0bfa3434f40b6e7b8726d31260c632', '2026-10-18 19:59:57', '2026-10-11 17:59:57'),
(17, 1, '4f3f8860863c4172fd88c6b53c76a8cab241656afe0adc045706b4079c633033', '2026-10-18 21:07:40', '2026-10-11 19:07:40'),
(18, 2, '5f0b980fc5f2e721ab65da1aced6d8bb85cad7ea30449dbecf47b3d4d90308ff', '2026-10-22 14:47:39', '2026-10-15 12:47:39'),
(19, 3, 'a3b9332bb0dc789dfc9d72999395023cfd970804d2ae43c0d4ed75456c5fa5e8', '2026-10-22 16:04:56', '2026-10-15 14:04:56'),
(20, 2, 'de1262e88d4885b9fd5c8de6e17441967d1852b8aa07098b4aa6d5d4afcd8469', '2026-10-24 08:24:30', '2026-10-17 06:24:30'),
(21, 3, 'e0598a196273253d9b9313eb9a01f7eb8003381f40ed73dcb660a9b742fa68f7', '2026-10-24 08:25:32', '2026-10-17 06:25:32'),
(22, 3, 'e8ebf538811d7d7ea1fe3c2e88bd900fa1f2e933f1bcc6b9be9fc1bd4af1383c', '2026-10-24 08:27:49', '2026-10-17 06:27:49'),
(23, 2, 'ae6bc267522b5fcb2e0b7ba3b2fc15e783a9c6445e9d9dfaeb8359d80327a508', '2026-10-24 09:02:50', '2026-10-17 07:02:50'),
(24, 3, 'e10e35b529b5f4ad8784080d7dba8cebbecd3abf67e15567aaffe92ee9bec18d', '2026-10-24 09:04:05', '2026-10-17 07:04:05'),
(25, 1, '7a5c97d85eb887fe578d0fda8c178161166a0dd936bf9de7b83dc8932c93fa74', '2026-10-24 14:38:25', '2026-10-17 12:38:25'),
(26, 3, '41901545ebb740e9c0ccad6f8d38ae5f76f2e864678940e65b26339af9f33c36', '2026-10-24 15:04:21', '2026-10-17 13:04:21'),
(27, 2, '3760459bf3caf1f0c415930e6c0b767967ce0e91be21a169d104f15a99259b82', '2026-10-24 15:17:37', '2026-10-17 13:17:37'),
(28, 3, 'b759c0a25f0e016c201e0d7ad1e99217c849dc28f8e26ddaf67c5af526050cbf', '2026-10-24 15:19:10', '2026-10-17 13:19:10'),
(29, 2, 'e960877b081016cee924c0ec32f7d0ba44c22ed3f9e65740cad97f21bd786579', '2026-10-24 15:42:27', '2026-10-17 13:42:27'),
(30, 3, 'cf7f4027f620adbbb6cdd397e8cea9e426896ad875337256fbb4af1982803463', '2026-10-24 15:43:39', '2026-10-17 13:43:39'),
(31, 2, '1349418c45d84d98acec86ca62499603db4c8e640ac533325c3b7850ce31c229', '2026-10-24 17:25:21', '2026-10-17 15:25:21'),
(32, 3, '01e58a73c9de7412b33fd4b09b1b757c9a57023615195805c4006666f9e49d61', '2026-10-24 17:27:57', '2026-10-17 15:27:57'),
(33, 2, '6951b184cf5b6304c53864ec1040e836507cd7026c2997e54e5e26f52eb5415f', '2026-10-24 21:05:17', '2026-10-17 19:05:17'),
(34, 2, 'cda9f71675acf0a55da50d5098395c572aa55102cb756d0b63eb0435babd1938', '2026-10-24 21:28:24', '2026-10-17 19:28:24'),
(35, 2, '932a2c0b9d8892cb8ff0fb0fb7c88af41083d78e0a4a62d5ae6e76bceaef701c', '2026-10-25 06:46:34', '2026-10-18 05:46:34'),
(36, 2, '69390b3f5feb527d0bbd6ac43e6a48b40c982850d68ac9475ec9a7cbe2dccc31', '2026-10-25 06:49:55', '2026-10-18 05:49:55'),
(37, 3, '24c13c40239ef726f133b1b9a365b81ad0e57906c3e6c96cc765e6066b83b357', '2026-10-25 06:52:20', '2026-10-18 05:52:20'),
(38, 3, '28cfe03cb3e2f1bb5c70957140239e5bfd38fcd17acfe2ac02d6f9f3023e87aa', '2026-10-25 07:05:23', '2026-10-18 06:05:23'),
(39, 2, '47e431c279a77e273a43adf4c8eae291752138c5bc3e51cf29fcb41923bb803e', '2026-10-25 07:09:54', '2026-10-18 06:09:54'),
(40, 3, 'eb5726ed9d0617f0aeb4d048171d78e36bd8391a1290c524030f7316f1891e26', '2026-10-25 07:12:02', '2026-10-18 06:12:02'),
(41, 3, 'b67eb8636c29bf86e227e3e43b875a4ddf57c72f79e1490553f583d8552a0f2c', '2026-10-25 07:30:06', '2026-10-18 06:30:06'),
(42, 3, 'dbeb758dc7490f2703634862766f48c46a3d6af67ff4c7734797b98b4902b726', '2026-10-25 07:40:58', '2026-10-18 06:40:58'),
(43, 3, 'cffac2d7d43b7780f19e67755e63a4999edfaa4b2e1f26d97f4f2ae5d38f095e', '2026-10-25 07:47:46', '2026-10-18 06:47:46'),
(44, 3, 'a58e5b7041c8db5a41f8cfe11821e898e3ed81f19c52f556b01e065da3709c67', '2026-10-25 08:39:14', '2026-10-18 07:39:14'),
(45, 3, '21d6e59483f03a4b6be722d284b67ef11511b44cb8d0250fa933e43bd98ce600', '2026-10-25 09:05:45', '2026-10-18 08:05:45'),
(46, 2, '4f1ee0905a8f6fdcb785e39cfd239d037389ecd4d9582acb7b4ec78bc9ef5bc6', '2026-10-25 09:07:47', '2026-10-18 08:07:47'),
(47, 3, '437deedeb8b540d69cef7a0f1fba9e84c26257bf887824a1653f8851a4f6f5c7', '2026-10-25 09:08:38', '2026-10-18 08:08:38'),
(48, 3, '8d6e5ca1423ea03241b4081f6bc5a275d46dab694855bd02091948942bcc98d6', '2026-10-25 10:47:11', '2026-10-18 09:47:11'),
(49, 3, '8846294e58dba70a4fa6c05478e39ace131790537697062d4ddbad04824caa36', '2026-10-25 10:56:07', '2026-10-18 09:56:07'),
(50, 3, '0d12c94b11eaa33501a00b0b82bc648479e92fcee3fd87ca45fd9e77f7fddd80', '2026-10-25 10:57:51', '2026-10-18 09:57:51'),
(51, 3, '4c073f1f2f0630b1fa2f108e6b1950f08006295670814da7e01b945abc1b2ca3', '2026-10-25 11:05:15', '2026-10-18 10:05:15'),
(52, 3, '599fb0e5c40ee5347174c942c8abf99da5178c11af8e6b2dd7e1ed59abeef7d4', '2026-10-25 11:07:34', '2026-10-18 10:07:34'),
(53, 1, '6a4e9420ce92f8afe3c1a24ad5ba087e3420a2c3a39ad21a40851d0355935220', '2026-10-25 11:10:17', '2026-10-18 10:10:17'),
(54, 2, '64c3e29dd71551a03464c7d431c9ad859f96ba4ffa77969a44df7fdf53208758', '2026-10-25 11:15:04', '2026-10-18 10:15:04'),
(55, 1, 'f10ecffa4867b10d84a162bab5b62bad00aade91d8257dd387b6d8a92792b22e', '2026-10-25 11:16:46', '2026-10-18 10:16:46'),
(56, 2, '288c31b4db820888f430a804f744dcc3412d36798aab57958c2558a839a9b422', '2026-10-25 11:55:06', '2026-10-18 10:55:06'),
(57, 2, 'f18f36c22f233565bfe986bd7dd5ca8eccce15be32882556d0d23443b9bae15e', '2026-10-25 11:59:16', '2026-10-18 10:59:16'),
(58, 3, '2c2d86c1f8e088b5a27998d553cc8d795615c6c0dee3b0e5eb6316d703718517', '2026-10-25 12:02:14', '2026-10-18 11:02:14'),
(59, 2, '805c4b0034780f60ff8ecb4effdc1b3a55b2c9256c0c160b8db94cfc2f84a846', '2026-10-25 12:51:15', '2026-10-18 11:51:15'),
(60, 2, '54ee36210273e1f2a0d4cb78928a9e8e3342acbe0099365b6d335ed837bdf624', '2026-10-25 13:02:46', '2026-10-18 12:02:46'),
(61, 2, 'd752addbc0e81715ea1435197a0c75ba0c0a46854104fc46aa062aa04aa4d64b', '2026-10-25 13:13:47', '2026-10-18 12:13:47'),
(62, 3, 'cc39e5a59be71a8fd6913be8d745a81bea2bc05ece5ce26af1f9b4ed33d0f62e', '2026-10-25 13:18:21', '2026-10-18 12:18:21'),
(63, 3, '84eca6295d815eac1d386be9e61075560bda88dc7ab5fb27d30db1ba0a629556', '2026-10-25 14:00:43', '2026-10-18 13:00:43'),
(64, 2, '0e67092a2755e5d6e82dcd9df32389bf1c89fe1f4683f2245286eccc70c4a45e', '2026-10-25 14:03:05', '2026-10-18 13:03:05'),
(65, 3, '5f913a6b1dfac9e2a99555b30f18eaa3eed28b70dde53fe2ddeb51f830464d1e', '2026-10-25 14:28:33', '2026-10-18 13:28:33'),
(66, 2, 'a1d41c0d4227e9de7207f8e53713b586af963a6a1c9d081cbf4223728bd478a8', '2026-10-25 14:31:05', '2026-10-18 13:31:05'),
(67, 2, 'b08489e001d8fda1f1300a7fcdc190457d36d7fba909f56ecdd1461467c2322c', '2026-10-25 14:55:52', '2026-10-18 13:55:52'),
(68, 3, '91a68e1c56b8d4413debec34465e086793e16a5d442d4d9d5a353dc0e535a1c4', '2026-10-25 14:59:09', '2026-10-18 13:59:09'),
(69, 2, 'c8e0fbedba6c8e6c58b4d79438f7b1861347260ad98b9d72f367d4906531801f', '2026-10-25 15:07:18', '2026-10-18 14:07:18'),
(70, 3, '83d4aa8fcae84fc35ce799312be775eb4e55682b95ddb2bcadb73449113396d6', '2026-10-25 15:09:18', '2026-10-18 14:09:18'),
(71, 2, '84375211d690a92c7581d075438ae881b253eac9ef6dd18d312e2e358faed6c3', '2026-10-25 18:45:25', '2026-10-18 17:45:25'),
(72, 4, '91b4294c8cbba056699e405c853c7511179b8a716cd6b4deaf1e421a3ad4be06', '2026-10-25 18:49:35', '2026-10-18 17:49:35'),
(73, 3, '148721fcc0aa4c65cfe925bf598fd55145fbd7a223d551cf7c91afc23c85ee2e', '2026-10-25 18:51:14', '2026-10-18 17:51:14'),
(74, 5, '3c9d29a9b4d473896102b07274ea79867750d52cb92afe5576a212daf31e0943', '2026-10-25 19:41:26', '2026-10-18 18:41:26'),
(75, 5, '3c5935963f409f576bf78fcf9fdd470f1c5d22152faad6ede8ed5a1ca636a5dd', '2026-10-25 19:56:12', '2026-10-18 18:56:12'),
(76, 5, '2bd37bbc332432e94fb3fe8ab0b0c5d03f9f133aa901f9075f643321e63f75ea', '2026-10-25 20:08:08', '2026-10-18 19:08:08'),
(77, 5, 'd9f08ad95ab19b8be4d5f3a0065a8767a10e4fc153bdcc3590cc6095608338fd', '2026-10-25 20:15:22', '2026-10-18 19:15:22'),
(79, 3, '2a70de106f5fda3aa42b58aa265c0613f9418ea04d61a893e54fec90cb2c94f3', '2026-10-25 23:10:54', '2026-10-18 22:10:54'),
(80, 3, 'b94810ec2177e4965c32dd6d9b382045e5968fb9a96f95736827450a2599358b', '2026-10-25 23:26:49', '2026-10-18 22:26:49'),
(81, 3, '23e1d389adc9f86af2c163d3166877967470618f2c5cb08342aa150f20c7d35d', '2026-10-26 07:19:47', '2026-10-19 06:19:47'),
(82, 3, '02101cb18b6d40ee90ecbf1bccc48f417618ef6f8b18fe7ecf219c209a661b77', '2026-10-26 07:26:00', '2026-10-19 06:26:00'),
(83, 2, '72a320888f092923f607e4f8e39c475b8ad745d78001f411802c13502b8315b6', '2026-10-26 07:34:31', '2026-10-19 06:34:31'),
(84, 5, 'f22e49421c8d82eec70aed2d1ae7ee21fd7fba6de22e63b8a5b1c72da9d79315', '2026-10-26 07:37:58', '2026-10-19 06:37:58');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `professor_id` (`professor_id`),
  ADD KEY `idx_announcements_university` (`university`,`created_at`);

--
-- Indexes for table `chat_conversations`
--
ALTER TABLE `chat_conversations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_conversation` (`user1_id`,`user2_id`),
  ADD KEY `idx_created_by` (`created_by`);

--
-- Indexes for table `chat_messages`
--
ALTER TABLE `chat_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_chat_sender_receiver` (`sender_id`,`receiver_id`,`id`),
  ADD KEY `idx_chat_receiver_sender` (`receiver_id`,`sender_id`,`id`);

--
-- Indexes for table `community_messages`
--
ALTER TABLE `community_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_university_created` (`university`,`created_at`),
  ADD KEY `sender_id` (`sender_id`);

--
-- Indexes for table `study_materials`
--
ALTER TABLE `study_materials`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_materials_university` (`university`),
  ADD KEY `idx_materials_professor` (`professor_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `unique_enrollment_number` (`user_id`);

--
-- Indexes for table `user_tokens`
--
ALTER TABLE `user_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `chat_conversations`
--
ALTER TABLE `chat_conversations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `chat_messages`
--
ALTER TABLE `chat_messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `community_messages`
--
ALTER TABLE `community_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `study_materials`
--
ALTER TABLE `study_materials`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `user_tokens`
--
ALTER TABLE `user_tokens`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=85;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `announcements`
--
ALTER TABLE `announcements`
  ADD CONSTRAINT `announcements_ibfk_1` FOREIGN KEY (`professor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `community_messages`
--
ALTER TABLE `community_messages`
  ADD CONSTRAINT `community_messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `study_materials`
--
ALTER TABLE `study_materials`
  ADD CONSTRAINT `fk_materials_professor` FOREIGN KEY (`professor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_tokens`
--
ALTER TABLE `user_tokens`
  ADD CONSTRAINT `user_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
