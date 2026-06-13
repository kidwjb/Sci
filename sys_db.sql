/*
 Navicat Premium Data Transfer

 Source Server         : LFT
 Source Server Type    : MySQL
 Source Server Version : 80034
 Source Host           : localhost:3306
 Source Schema         : sys_db

 Target Server Type    : MySQL
 Target Server Version : 80034
 File Encoding         : 65001

 Date: 03/06/2026 14:50:55
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for conclusion_opinion
-- ----------------------------
DROP TABLE IF EXISTS `conclusion_opinion`;
CREATE TABLE `conclusion_opinion`  (
  `opinion_id` int NOT NULL AUTO_INCREMENT COMMENT '意见编号',
  `pro_id` int NOT NULL COMMENT '项目id',
  `user_id` int NULL DEFAULT NULL COMMENT '项目负责人',
  `user_school_id` int NULL DEFAULT NULL COMMENT '所属学院',
  `conclusion_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '意见类型(学校意见/上级意见)',
  `conclusion_result` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结论',
  `conclusion_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '意见内容',
  `conclusion_score` int NULL DEFAULT NULL COMMENT '评分',
  `auditor_id` int NULL DEFAULT NULL COMMENT '审核人',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`opinion_id`) USING BTREE,
  INDEX `idx_conclusion_project`(`pro_id` ASC) USING BTREE,
  INDEX `user_school_id`(`user_school_id` ASC) USING BTREE,
  CONSTRAINT `conclusion_opinion_ibfk_1` FOREIGN KEY (`user_school_id`) REFERENCES `school` (`school_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_conclusion_project` FOREIGN KEY (`pro_id`) REFERENCES `project` (`pro_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结题意见表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of conclusion_opinion
-- ----------------------------
INSERT INTO `conclusion_opinion` VALUES (7, 1, 2, NULL, '上级意见', '优秀', '项目完成情况良好，成果突出，建议通过结题验收。', NULL, 5, '2026-06-01 20:54:22', '2026-06-01 20:54:22', '2026-06-01 20:54:22', 0);
INSERT INTO `conclusion_opinion` VALUES (8, 2, 3, NULL, '上级意见', '良好', '项目进展顺利，基本达到预期目标，可申请结题。', NULL, 5, '2026-06-01 20:54:22', '2026-06-01 20:54:22', '2026-06-01 20:54:22', 0);
INSERT INTO `conclusion_opinion` VALUES (9, 3, 4, NULL, '上级意见', '优秀', '项目成果丰硕，超额完成预期目标，同意结题。', NULL, 5, '2026-06-01 20:54:22', '2026-06-01 20:54:22', '2026-06-01 20:54:22', 0);
INSERT INTO `conclusion_opinion` VALUES (10, 1, 2, NULL, '最终意见', '优秀', '经答辩评审，一致同意该项目通过结题验收，评级优秀。', NULL, 5, '2026-06-01 20:54:22', '2026-06-01 20:54:22', '2026-06-01 20:54:22', 0);
INSERT INTO `conclusion_opinion` VALUES (11, 2, 3, NULL, '最终意见', '良好', '答辩通过，同意结题，建议后续继续完善相关成果。', NULL, 5, '2026-06-01 20:54:22', '2026-06-01 20:54:22', '2026-06-01 20:54:22', 0);

-- ----------------------------
-- Table structure for credit_score
-- ----------------------------
DROP TABLE IF EXISTS `credit_score`;
CREATE TABLE `credit_score`  (
  `credit_id` int NOT NULL AUTO_INCREMENT COMMENT '信用记录编号',
  `user_id` int NOT NULL COMMENT '用户id',
  `user_school_id` int NULL DEFAULT NULL COMMENT '所属学院',
  `credit_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作类型',
  `credit_score` int NOT NULL COMMENT '信用分变化值',
  `current_score` int NULL DEFAULT NULL COMMENT '当前信用分',
  `credit_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '原因',
  `related_pro_id` int NULL DEFAULT NULL COMMENT '关联项目id',
  `operate_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`credit_id`) USING BTREE,
  INDEX `idx_credit_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_credit_pro`(`related_pro_id` ASC) USING BTREE,
  CONSTRAINT `fk_credit_pro` FOREIGN KEY (`related_pro_id`) REFERENCES `project` (`pro_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_credit_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '信用分表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of credit_score
-- ----------------------------
INSERT INTO `credit_score` VALUES (1, 1, 1, '奖励', 10, 100, '项目获省级优秀成果奖', 1, '2026-06-01 20:54:50', 0);
INSERT INTO `credit_score` VALUES (2, 1, 1, '奖励', 5, 100, '按时完成中期检查', 1, '2026-06-01 20:54:50', 0);
INSERT INTO `credit_score` VALUES (3, 1, 1, '处罚', -5, 95, '项目延期未按时完成', 5, '2026-06-02 20:54:50', 0);
INSERT INTO `credit_score` VALUES (4, 4, 2, '奖励', 20, 120, '发表核心期刊论文', 3, '2026-06-01 20:54:50', 0);
INSERT INTO `credit_score` VALUES (5, 3, 1, '奖励', 15, 110, '项目结题获优秀评级', 2, '2026-06-01 20:54:50', 0);

-- ----------------------------
-- Table structure for defense
-- ----------------------------
DROP TABLE IF EXISTS `defense`;
CREATE TABLE `defense`  (
  `defense_id` int NOT NULL AUTO_INCREMENT COMMENT '答辩编号',
  `pro_id` int NOT NULL COMMENT '项目id',
  `defense_date` date NULL DEFAULT NULL COMMENT '答辩日期',
  `defense_time` time NULL DEFAULT NULL COMMENT '答辩时间',
  `defense_location` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '答辩地点',
  `defense_committee` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '答辩委员会成员',
  `defense_notice` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '答辩须知',
  `defense_result` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '答辩结果',
  `defense_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '答辩评语',
  `publisher_id` int NULL DEFAULT NULL COMMENT '发布人',
  `publish_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`defense_id`) USING BTREE,
  INDEX `idx_defense_project`(`pro_id` ASC) USING BTREE,
  CONSTRAINT `fk_defense_project` FOREIGN KEY (`pro_id`) REFERENCES `project` (`pro_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结题答辩表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of defense
-- ----------------------------
INSERT INTO `defense` VALUES (1, 1, '2025-12-15', '14:00:00', '行政楼301会议室', '专家组A', NULL, '优秀', '答辩表现优异，评审一致通过，建议评为优秀项目', 1, '2026-06-01 20:54:46', '2026-06-02 21:45:24', 0);
INSERT INTO `defense` VALUES (2, 2, '2025-12-20', '09:00:00', '实验楼202', '专家组B', NULL, '良好', '答辩流畅，回答准确，建议后续继续完善', 1, '2026-06-01 20:54:46', '2026-06-02 23:50:51', 0);
INSERT INTO `defense` VALUES (3, 3, '2025-12-18', '10:30:00', '行政楼401', '专家组C', NULL, '优秀', '成果突出，创新性强，达到预期目标', 1, '2026-06-01 20:54:46', '2026-06-02 23:50:53', 0);

-- ----------------------------
-- Table structure for extension_request
-- ----------------------------
DROP TABLE IF EXISTS `extension_request`;
CREATE TABLE `extension_request`  (
  `extension_id` int NOT NULL AUTO_INCREMENT COMMENT '延期申请编号',
  `pro_id` int NOT NULL COMMENT '项目id',
  `user_id` int NOT NULL COMMENT '申请人id',
  `user_school_id` int NULL DEFAULT NULL COMMENT '所属学院',
  `original_end_date` date NULL DEFAULT NULL COMMENT '原计划结束日期',
  `new_end_date` date NOT NULL COMMENT '申请延期至',
  `extension_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '延期原因',
  `extension_status_id` int NULL DEFAULT NULL COMMENT '审核状态',
  `school_audit_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '学院审核意见',
  `school_audit_time` datetime NULL DEFAULT NULL COMMENT '学院审核时间',
  `school_auditor_id` int NULL DEFAULT NULL COMMENT '学院审核人',
  `superior_audit_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '上级审核意见',
  `superior_audit_time` datetime NULL DEFAULT NULL COMMENT '上级审核时间',
  `superior_auditor_id` int NULL DEFAULT NULL COMMENT '上级审核人',
  `apply_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`extension_id`) USING BTREE,
  INDEX `idx_ext_project`(`pro_id` ASC) USING BTREE,
  INDEX `idx_ext_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_ext_status`(`extension_status_id` ASC) USING BTREE,
  INDEX `user_school_id`(`user_school_id` ASC) USING BTREE,
  INDEX `school_auditor_id`(`school_auditor_id` ASC) USING BTREE,
  INDEX `superior_auditor_id`(`superior_auditor_id` ASC) USING BTREE,
  CONSTRAINT `extension_request_ibfk_1` FOREIGN KEY (`user_school_id`) REFERENCES `school` (`school_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `extension_request_ibfk_2` FOREIGN KEY (`school_auditor_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `extension_request_ibfk_3` FOREIGN KEY (`superior_auditor_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_ext_project` FOREIGN KEY (`pro_id`) REFERENCES `project` (`pro_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_ext_status` FOREIGN KEY (`extension_status_id`) REFERENCES `status` (`status_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_ext_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '延期申请表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of extension_request
-- ----------------------------
INSERT INTO `extension_request` VALUES (1, 1, 1, 2, '2026-05-06', '2026-06-18', '伤病', 16, '', '2026-06-01 20:58:08', NULL, '', '2026-06-01 20:58:21', NULL, '2026-06-01 20:58:39', '2026-06-02 23:44:54', 0);
INSERT INTO `extension_request` VALUES (10, 3, 1, 1, '2026-06-11', '2026-08-06', '研究进度受阻，需要推迟', 16, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-02 17:21:07', '2026-06-02 23:42:00', 0);

-- ----------------------------
-- Table structure for files
-- ----------------------------
DROP TABLE IF EXISTS `files`;
CREATE TABLE `files`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '文件id',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件名',
  `original_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原始文件名',
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件类型',
  `size` bigint NULL DEFAULT NULL COMMENT '文件大小',
  `md5` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件唯一标识',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件地址',
  `upload_user_id` int NULL DEFAULT NULL COMMENT '上传用户id',
  `upload_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_file_user`(`upload_user_id` ASC) USING BTREE,
  CONSTRAINT `fk_file_user` FOREIGN KEY (`upload_user_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 20 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of files
-- ----------------------------
INSERT INTO `files` VALUES (1, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:33:59', 0);
INSERT INTO `files` VALUES (2, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:34:09', 0);
INSERT INTO `files` VALUES (3, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:35:26', 0);
INSERT INTO `files` VALUES (4, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:35:42', 0);
INSERT INTO `files` VALUES (5, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-01 23:42:47', 0);
INSERT INTO `files` VALUES (6, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:45:38', 0);
INSERT INTO `files` VALUES (7, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-01 23:45:53', 0);
INSERT INTO `files` VALUES (8, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-01 23:53:01', 0);
INSERT INTO `files` VALUES (9, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-02 18:09:35', 0);
INSERT INTO `files` VALUES (10, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-02 19:54:20', 0);
INSERT INTO `files` VALUES (11, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-02 19:57:12', 0);
INSERT INTO `files` VALUES (12, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-02 19:57:16', 0);
INSERT INTO `files` VALUES (13, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-02 19:58:16', 0);
INSERT INTO `files` VALUES (14, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-02 20:01:16', 0);
INSERT INTO `files` VALUES (15, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-02 20:01:19', 0);
INSERT INTO `files` VALUES (16, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-02 20:03:03', 0);
INSERT INTO `files` VALUES (17, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-02 20:03:06', 0);
INSERT INTO `files` VALUES (18, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-02 20:42:59', 0);
INSERT INTO `files` VALUES (19, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-02 20:45:30', 0);
INSERT INTO `files` VALUES (20, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-03 10:47:18', 0);
INSERT INTO `files` VALUES (21, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-03 10:47:23', 0);
INSERT INTO `files` VALUES (22, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-03 10:55:41', 0);
INSERT INTO `files` VALUES (23, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-03 10:59:20', 0);
INSERT INTO `files` VALUES (24, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-03 11:02:20', 0);
INSERT INTO `files` VALUES (25, '我勒个逗逗小组-需求分析.docx', NULL, 'docx', 835, '68d928d9a0e1e452ab7290e0a1725fb9', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, '2026-06-03 11:04:46', 0);
INSERT INTO `files` VALUES (26, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-03 11:44:50', 0);
INSERT INTO `files` VALUES (27, '需求分析示例1.pdf', NULL, 'pdf', 1025, '80b7a38853a7cb2306641a1e20ac33b2', 'http://localhost:9999/files/2ce14e3ab9954e15bcca13e4f96a9445.pdf', NULL, '2026-06-03 11:52:51', 0);
INSERT INTO `files` VALUES (28, '文档3：GBT9385-2008计算机软件需求说明编制指南.pdf', NULL, 'pdf', 1346, '9baaa04c0a50cae3df71b55239ab8282', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, '2026-06-03 11:55:49', 0);
INSERT INTO `files` VALUES (29, '3《专业综合实践与训练》设计报告格式.docx', NULL, 'docx', 33, '4ca2947d4cba5f6d667b463bbc793d99', 'http://localhost:9999/files/e63f0c78ef3f4960a54c7bd96fe1707c.docx', NULL, '2026-06-03 13:00:28', 0);

-- ----------------------------
-- Table structure for menu
-- ----------------------------
DROP TABLE IF EXISTS `menu`;
CREATE TABLE `menu`  (
  `menu_id` int NOT NULL AUTO_INCREMENT COMMENT '菜单id',
  `component` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '组件路径',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '路由地址',
  `redirect` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '指定跳转路径',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '路由名称',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '菜单标题',
  `icon` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '菜单图标',
  `parent_id` int NULL DEFAULT 0 COMMENT '父菜单id',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `is_leaf` tinyint(1) NULL DEFAULT 1 COMMENT '是否为叶子菜单',
  `hidden` tinyint(1) NULL DEFAULT 0 COMMENT '是否隐藏',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`menu_id`) USING BTREE,
  INDEX `idx_menu_parent`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 54 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '菜单表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of menu
-- ----------------------------
INSERT INTO `menu` VALUES (1, 'Layout', '/sys', '/sys/user', 'sysManage', '系统管理', 'el-icon-user', 0, 1, 0, 0, '2026-05-31 19:52:56', '2026-05-31 20:00:26');
INSERT INTO `menu` VALUES (2, 'Layout', '/sci', '/sci/pro/list', 'sciManage', '教师科研管理', 'el-icon-reading', 0, 2, 0, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (3, 'Layout', '/schAdmin', '/schAdmin/pro/list', 'schAdminManage', '学校科研部门', 'el-icon-school', 0, 3, 0, 0, '2026-05-31 19:52:56', '2026-05-31 20:02:14');
INSERT INTO `menu` VALUES (4, 'Layout', '/superAdmin', '/superAdmin/pro/list', 'superAdminManage', '上级科研部门', 'el-icon-sunny ', 0, 4, 0, 0, '2026-05-31 19:52:56', '2026-05-31 20:03:22');
INSERT INTO `menu` VALUES (5, 'sys/user', '/sys/user', NULL, 'sysUser', '用户管理', 'el-icon-user', 1, 1, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (6, 'sys/role', '/sys/role', NULL, 'sysRole', '角色管理', 'el-icon-key', 1, 2, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (7, 'sys/menu', '/sys/menu', NULL, 'sysMenu', '菜单管理', 'el-icon-menu', 1, 3, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (8, 'sys/school', '/sys/school', NULL, 'sysSchool', '学院管理', 'el-icon-office-building', 1, 4, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (9, 'sys/notice', '/sys/notice', NULL, 'sysNotice', '通知管理', 'el-icon-bell', 1, 5, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (10, 'sys/status', '/sys/status', NULL, 'sysStatus', '状态管理', 'el-icon-s-flag', 1, 6, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (11, 'sys/resultsType', '/sys/resultsType', NULL, 'sysResultsType', '成果类型', 'el-icon-trophy', 1, 7, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (12, 'Layout2', '/sci/pro', '/sci/pro/list', 'sciPro', '科研项目管理', 'el-icon-folder-opened', 2, 1, 0, 0, '2026-05-31 19:52:56', '2026-05-31 21:23:51');
INSERT INTO `menu` VALUES (13, 'sci/pro/list', '/sci/pro/list', NULL, 'sciProList', '项目列表', 'el-icon-tickets', 12, 1, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (14, 'sci/pro/declaration', '/sci/pro/declaration', NULL, 'sciProDeclaration', '项目申报', 'el-icon-document-add', 12, 2, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (15, 'sci/pro/conclusion', '/sci/pro/conclusion', NULL, 'sciProConclusion', '结题管理', 'el-icon-circle-check', 12, 3, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (16, 'sci/pro/defense', '/sci/pro/defense', NULL, 'sciProDefense', '答辩管理', 'el-icon-mic', 12, 4, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (17, 'sci/pro/extension', '/sci/pro/extension', NULL, 'sciProExtension', '延期申请', 'el-icon-time', 12, 5, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (18, 'sci/pro/InterimInspect', '/sci/pro/InterimInspect', NULL, 'sciProInterimInspect', '中期检查', 'el-icon-data-analysis', 12, 6, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (19, 'Layout2', '/sci/res', '/sci/res/list', 'sciRes', '科研成果管理', 'el-icon-medal', 2, 2, 0, 0, '2026-05-31 19:52:56', '2026-05-31 21:23:56');
INSERT INTO `menu` VALUES (20, 'sci/res/list', '/sci/res/list', NULL, 'sciResList', '成果列表', 'el-icon-trophy', 19, 1, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (21, 'sci/res/declaration', '/sci/res/declaration', NULL, 'sciDeclaration', '成果申请', 'el-icon-document', 19, 2, 1, 0, '2026-05-31 19:52:56', '2026-06-03 09:11:01');
INSERT INTO `menu` VALUES (22, 'person/creditRecord', '/sci/creditRecord', NULL, 'creditRecord', '信誉中心', 'el-icon-user', 2, 3, 1, 0, '2026-05-31 19:52:56', '2026-06-02 20:11:40');
INSERT INTO `menu` VALUES (23, 'Layout2', '/schAdmin/pro', '/schAdmin/pro/list', 'schAdminPro', '项目管理', 'el-icon-folder-opened', 3, 1, 0, 0, '2026-05-31 19:52:56', '2026-05-31 21:24:02');
INSERT INTO `menu` VALUES (24, 'schAdmin/pro/list', '/schAdmin/pro/list', NULL, 'schAdminProList', '项目列表', 'el-icon-tickets', 23, 1, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (25, 'schAdmin/pro/audit', '/schAdmin/pro/audit', NULL, 'schAdminProAudit', '审核管理', 'el-icon-edit-outline', 23, 2, 1, 0, '2026-05-31 19:52:56', '2026-06-01 17:07:47');
INSERT INTO `menu` VALUES (30, 'schAdmin/pro/defenseManage', '/schAdmin/pro/defenseManage', NULL, 'schAdminProDefenseManage', '答辩管理', 'el-icon-finished', 23, 7, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (33, 'schAdmin/pro/statistics', '/schAdmin/pro/statistics', NULL, 'schAdminProStatistics', '项目统计', 'el-icon-pie-chart', 23, 10, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (34, 'Layout2', '/schAdmin/res', '/schAdmin/res/list', 'schAdminRes', '成果管理', 'el-icon-medal', 3, 2, 0, 0, '2026-05-31 19:52:56', '2026-06-01 09:09:17');
INSERT INTO `menu` VALUES (35, 'schAdmin/res/list', '/schAdmin/res/list', NULL, 'schAdminResList', '成果统计', 'el-icon-trophy', 34, 1, 1, 0, '2026-05-31 19:52:56', '2026-06-03 09:18:48');
INSERT INTO `menu` VALUES (37, 'schAdmin/res/aduit', '/schAdmin/res/aduit', NULL, 'schAdminAduit', '成果审核', 'el-icon-s-data', 34, 3, 1, 0, '2026-05-31 19:52:56', '2026-06-03 09:12:25');
INSERT INTO `menu` VALUES (38, 'schAdmin/notice/list', '/schAdmin/notice/list', NULL, 'schAdminNotice', '通知管理', 'el-icon-bell', 3, 3, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (39, 'Layout2', '/superAdmin/pro', '/superAdmin/pro/list', 'superAdminPro', '项目管理', 'el-icon-folder-opened', 4, 1, 0, 0, '2026-05-31 19:52:56', '2026-06-01 09:09:28');
INSERT INTO `menu` VALUES (40, 'superAdmin/pro/dataQueryStatistics', '/superAdmin/pro/dataQueryStatistics', NULL, 'superAdminProDataQueryStatistics', '数据查询统计', 'el-icon-tickets', 39, 1, 1, 0, '2026-05-31 19:52:56', '2026-06-01 14:28:13');
INSERT INTO `menu` VALUES (41, 'superAdmin/pro/approvalManage', '/superAdmin/pro/approvalManage', NULL, 'superAdminProApprovalManage', '审批管理', 'el-icon-edit-outline', 39, 2, 1, 0, '2026-05-31 19:52:56', '2026-06-01 14:26:45');
INSERT INTO `menu` VALUES (44, 'superAdmin/pro/defense', '/superAdmin/pro/defense', NULL, 'superAdminProDefense', '答辩管理', 'el-icon-microphone', 39, 5, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `menu` VALUES (49, 'superAdmin/res/resultsManage', '/superAdmin/res/resultsManage', NULL, 'superAdminResResultsManage', '成果管理', 'el-icon-trophy', 4, 2, 0, 0, '2026-05-31 19:52:56', '2026-06-01 14:29:30');
INSERT INTO `menu` VALUES (52, 'superAdmin/school/list', '/superAdmin/school/list', NULL, 'superAdminSchool', '学院管理', 'el-icon-office-building', 4, 4, 1, 0, '2026-05-31 19:52:56', '2026-06-01 14:58:18');
INSERT INTO `menu` VALUES (53, 'superAdmin/notice/list', '/superAdmin/notice/list', NULL, 'superAdminNotice', '通知管理', 'el-icon-bell', 4, 5, 1, 0, '2026-05-31 19:52:56', '2026-05-31 19:52:56');

-- ----------------------------
-- Table structure for notice
-- ----------------------------
DROP TABLE IF EXISTS `notice`;
CREATE TABLE `notice`  (
  `notice_id` int NOT NULL AUTO_INCREMENT COMMENT '通知编号',
  `notice_title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通知标题',
  `notice_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '通知详情',
  `notice_file_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '通知文件',
  `school_id` int NULL DEFAULT NULL COMMENT '所属学院(空表示校级)',
  `notice_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '通知时间',
  `publisher_id` int NULL DEFAULT NULL COMMENT '发布人id',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`notice_id`) USING BTREE,
  INDEX `idx_notice_school`(`school_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '通知表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notice
-- ----------------------------
INSERT INTO `notice` VALUES (1, '通知1', '手动阀手动阀手动阀手动阀撒旦', NULL, NULL, '2026-05-31 21:30:32', 1, 0);

-- ----------------------------
-- Table structure for project
-- ----------------------------
DROP TABLE IF EXISTS `project`;
CREATE TABLE `project`  (
  `pro_id` int NOT NULL AUTO_INCREMENT COMMENT '项目编号',
  `pro_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '项目名称',
  `user_id` int NULL DEFAULT NULL COMMENT '项目负责人编号',
  `user_school_id` int NULL DEFAULT NULL COMMENT '所属学院编号',
  `pro_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属学科',
  `pro_status_id` int NULL DEFAULT NULL COMMENT '项目状态编号',
  `pro_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '项目层次(校级/市级/省部级/国家级)',
  `pro_category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '项目类别',
  `members` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '项目成员',
  `budget` decimal(20, 2) NULL DEFAULT NULL COMMENT '项目预算',
  `actual_fund` decimal(20, 2) NULL DEFAULT NULL COMMENT '实际经费',
  `start_date` date NULL DEFAULT NULL COMMENT '开始日期',
  `reject_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '驳回原因',
  `end_date` date NULL DEFAULT NULL COMMENT '结束日期',
  `purpose` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '立项目的',
  `expected_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '预期成果',
  `scheme_analysis` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '方案分析',
  `pro_proposal_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '项目申报书',
  `inter_inspect_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '中期检查报告',
  `pro_endfile_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '项目结项书',
  `submit_time` datetime NULL DEFAULT NULL COMMENT '提交时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `start_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`pro_id`) USING BTREE,
  INDEX `idx_project_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_project_school`(`user_school_id` ASC) USING BTREE,
  INDEX `idx_project_status`(`pro_status_id` ASC) USING BTREE,
  CONSTRAINT `fk_project_school` FOREIGN KEY (`user_school_id`) REFERENCES `school` (`school_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_project_status` FOREIGN KEY (`pro_status_id`) REFERENCES `status` (`status_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_project_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '项目表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of project
-- ----------------------------
INSERT INTO `project` VALUES (1, '基于深度学习的图像识别研究', 3, 4, '计算机科学', 10, '省部级', '重点项目', NULL, 435345.00, NULL, '2026-05-12', NULL, '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-03 13:31:08', '2026-06-01 20:54:22', 0);
INSERT INTO `project` VALUES (2, '智能物联网控制系统开发', 1, 9, '电子工程', 10, '校级', '一般项目', '廖凤婷', 42343223.00, NULL, '2026-05-20', NULL, '2026-06-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-03 14:36:05', '2026-06-01 20:54:22', 0);
INSERT INTO `project` VALUES (3, '新能源汽车电池管理技术', 1, 2, '机械工程', 9, '市级', '一般项目', NULL, 4352465.00, NULL, '2026-05-04', NULL, '2026-06-11', NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-02 23:06:46', '2026-06-03 14:33:58', '2026-06-01 20:54:22', 0);
INSERT INTO `project` VALUES (4, '大数据分析平台建设', 1, 7, '计算机科学', 7, '国家级', '重点项目', NULL, 7566345.00, NULL, '2026-05-12', NULL, '2026-06-02', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-03 14:35:51', '2026-06-01 20:54:22', 0);
INSERT INTO `project` VALUES (5, '新型材料研发项目', 1, 6, '材料科学', 8, '省部级', '一般项目', NULL, 423523534.00, NULL, '2026-04-21', NULL, '2026-06-28', NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-02 23:05:25', '2026-06-03 14:35:56', '2026-06-01 20:54:22', 0);
INSERT INTO `project` VALUES (8, '国际化', 1, 4, '环境', 11, '省部级', '重点项目', '环境', 10000000.00, NULL, '2026-06-17', NULL, '2027-06-09', '规范化', '环境', '看', 'http://localhost:9999/files/1af66dafd0c2453795f3f7ad2123ef65.docx', NULL, NULL, NULL, '2026-06-03 14:34:02', '2026-06-01 23:53:05', 0);
INSERT INTO `project` VALUES (14, '去上课', 1, 1, '12', 11, '国家级', '一般项目', '23423', 23423.00, NULL, '2026-06-03', NULL, '2026-06-19', '3', '3', '3', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, NULL, '2026-06-03 11:55:54', '2026-06-03 14:34:07', '2026-06-03 11:36:00', 0);
INSERT INTO `project` VALUES (15, '111', 1, 1, '22', 2, '省部级', '一般项目', '挖的', 88.00, NULL, '2026-06-04', NULL, '2026-06-20', '是', '的', '的', 'http://localhost:9999/files/e63f0c78ef3f4960a54c7bd96fe1707c.docx', NULL, NULL, NULL, '2026-06-03 13:00:00', '2026-06-03 12:58:00', 0);
INSERT INTO `project` VALUES (16, '人工智能辅助教学平台建设', 1, 4, '计算机科学', 4, '校级', '重点项目', '张三,李四', 500000.00, NULL, '2026-06-01', NULL, '2027-06-01', '提升教学质量', '开发在线教学辅助系统', '技术方案已通过评审', NULL, NULL, NULL, NULL, '2026-06-10 10:00:00', '2026-06-10 09:30:00', 0);
INSERT INTO `project` VALUES (17, '新能源材料制备工艺优化', 1, 6, '材料科学', 4, '省部级', '一般项目', '王五,赵六', 300000.00, NULL, '2026-06-05', NULL, '2027-06-05', '优化制备工艺', '提高材料性能', '方案可行', NULL, NULL, NULL, NULL, '2026-06-11 14:00:00', '2026-06-11 13:30:00', 0);
INSERT INTO `project` VALUES (18, '智慧城市交通流量预测系统', 1, 7, '交通运输', 4, '市级', '重点项目', '陈七,周八', 800000.00, NULL, '2026-06-02', NULL, '2027-12-31', '构建城市交通大数据预测模型', '发表SCI论文2篇，申请专利1项', '基于深度学习的混合预测方案', NULL, NULL, NULL, NULL, '2026-06-12 09:00:00', '2026-06-12 08:30:00', 0);
INSERT INTO `project` VALUES (19, '区块链在供应链金融中的应用', 1, 2, '金融学', 4, '国家级', '一般项目', '吴九', 1200000.00, NULL, '2026-05-20', NULL, '2028-05-20', '研究区块链技术赋能供应链金融', '建立可信供应链金融原型系统', '采用联盟链架构，结合智能合约', NULL, NULL, NULL, NULL, '2026-06-11 16:00:00', '2026-06-11 15:30:00', 0);
INSERT INTO `project` VALUES (20, '基于边缘计算的工业物联网平台', 1, 3, '电子工程', 4, '省部级', '重点项目', '郑十,冯十一', 650000.00, NULL, '2026-05-28', NULL, '2027-05-28', '开发低延迟工业物联网平台', '搭建边缘计算原型系统，支撑智能制造', '边缘-云协同架构设计', NULL, NULL, NULL, NULL, '2026-06-13 10:00:00', '2026-06-13 09:50:00', 0);
INSERT INTO `project` VALUES (21, '高强度轻质合金材料开发', 1, 4, '材料科学', 4, '国家级', '重点项目', '褚十二', 1500000.00, NULL, '2026-04-15', NULL, '2028-04-15', '开发新型航空航天用轻质合金', '实现材料强度提升30%，重量降低20%', '采用粉末冶金+热处理工艺路线', NULL, NULL, NULL, NULL, '2026-06-12 14:30:00', '2026-06-12 14:00:00', 0);
INSERT INTO `project` VALUES (22, '城市碳达峰路径优化研究', 1, 8, '环境科学', 4, '省部级', '一般项目', '卫十三', 450000.00, NULL, '2026-06-08', NULL, '2027-12-08', '研究城市碳排放峰值到达路径', '提出区域碳达峰路径规划方案', '基于LMDI因素分解与情景分析', NULL, NULL, NULL, NULL, '2026-06-13 11:20:00', '2026-06-13 11:00:00', 0);
INSERT INTO `project` VALUES (23, '智能驾驶感知决策一体化研究', 1, 7, '交通运输', 4, '市级', '重点项目', '蒋十四,沈十五', 950000.00, NULL, '2026-06-10', NULL, '2027-09-10', '突破感知决策一体化算法瓶颈', '发表高水平论文3篇，申请发明专利2项', '采用BEV+Transformer端到端方案', NULL, NULL, NULL, NULL, '2026-06-13 13:00:00', '2026-06-13 12:40:00', 0);
INSERT INTO `project` VALUES (24, '基于大语言模型的智能问答系统', 1, 2, '计算机科学', 4, '校级', '重点项目', '韩十六', 400000.00, NULL, '2026-06-12', NULL, '2027-06-12', '构建面向科研领域的智能问答平台', '开发科研助手原型系统，准确率>90%', '基于RAG架构，结合领域知识库', NULL, NULL, NULL, NULL, '2026-06-13 14:15:00', '2026-06-13 14:00:00', 0);
INSERT INTO `project` VALUES (25, '柔性电子传感器制备研究', 1, 3, '电子工程', 4, '省部级', '一般项目', '杨十七', 550000.00, NULL, '2026-06-03', NULL, '2027-08-03', '开发高性能柔性压力传感器', '实现传感器灵敏度>10kPa-1', '采用微结构PDMS与导电填料复合', NULL, NULL, NULL, NULL, '2026-06-13 15:30:00', '2026-06-13 15:10:00', 0);
INSERT INTO `project` VALUES (26, '文化遗产数字化保护技术研究', 1, 6, '历史学', 4, '校级', '重点项目', '朱十八', 350000.00, NULL, '2026-06-15', NULL, '2027-12-15', '运用数字技术保护濒危文化遗产', '建立文化遗产三维数字档案库', '三维激光扫描+BIM建模技术路线', NULL, NULL, NULL, NULL, '2026-06-13 16:00:00', '2026-06-13 15:45:00', 0);
INSERT INTO `project` VALUES (27, '盐碱地生态修复关键技术', 1, 8, '生态学', 4, '国家级', '一般项目', '秦十九', 1100000.00, NULL, '2026-05-10', NULL, '2028-05-10', '开发盐碱地生态修复集成技术', '建立100亩示范区，土壤改良率>60%', '微生物-植物联合修复技术路线', NULL, NULL, NULL, NULL, '2026-06-12 10:30:00', '2026-06-12 10:00:00', 0);
INSERT INTO `project` VALUES (28, '量子通信网络组网技术研究', 1, 3, '通信工程', 4, '省部级', '重点项目', '尤二十', 1350000.00, NULL, '2026-06-18', NULL, '2028-06-18', '突破城域量子通信组网关键技术', '建立量子密钥分发城域示范网', '基于纠缠光子对分发与量子中继方案', NULL, NULL, NULL, NULL, '2026-06-13 16:30:00', '2026-06-13 16:15:00', 0);

-- ----------------------------
-- Table structure for results
-- ----------------------------
DROP TABLE IF EXISTS `results`;
CREATE TABLE `results`  (
  `results_id` int NOT NULL AUTO_INCREMENT COMMENT '成果编号',
  `results_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '成果名称',
  `user_id` int NULL DEFAULT NULL COMMENT '成果所属人编号',
  `user_school_id` int NULL DEFAULT NULL COMMENT '成果所属学院编号',
  `results_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属学科',
  `results_type_id` int NULL DEFAULT NULL COMMENT '成果类型编号',
  `results_status_id` int NULL DEFAULT NULL COMMENT '成果状态编号',
  `results_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '成果描述',
  `results_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '相关文件',
  `audit_opinion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核意见',
  `publish_date` date NULL DEFAULT NULL COMMENT '发表日期',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `submit_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`results_id`) USING BTREE,
  INDEX `idx_result_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_result_school`(`user_school_id` ASC) USING BTREE,
  INDEX `idx_result_type`(`results_type_id` ASC) USING BTREE,
  INDEX `idx_result_status`(`results_status_id` ASC) USING BTREE,
  CONSTRAINT `fk_result_school` FOREIGN KEY (`user_school_id`) REFERENCES `school` (`school_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_result_status` FOREIGN KEY (`results_status_id`) REFERENCES `status` (`status_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_result_type` FOREIGN KEY (`results_type_id`) REFERENCES `results_type` (`results_type_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_result_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成果表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of results
-- ----------------------------
INSERT INTO `results` VALUES (1, '成果1', 5, 2, '计算机科学与技术', 4, 23, NULL, NULL, NULL, '2026-06-19', '2026-06-03 09:43:31', NULL, 0);
INSERT INTO `results` VALUES (2, '发士大夫', 1, 1, '的说法是', 1, 28, '是否是', 'http://localhost:9999/files/2bd66ebc2eed40f7bf30d368103e1032.pdf', NULL, NULL, '2026-06-03 09:24:49', '2026-06-02 20:45:31', 0);

-- ----------------------------
-- Table structure for results_type
-- ----------------------------
DROP TABLE IF EXISTS `results_type`;
CREATE TABLE `results_type`  (
  `results_type_id` int NOT NULL AUTO_INCREMENT COMMENT '编号',
  `results_type_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '成果类别名',
  `results_type_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '成果类别描述',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`results_type_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成果类别表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of results_type
-- ----------------------------
INSERT INTO `results_type` VALUES (1, '论文', '学术论文', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `results_type` VALUES (2, '专利', '发明专利、实用新型专利、外观设计专利', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `results_type` VALUES (3, '软件著作权', '软件著作权登记', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `results_type` VALUES (4, '著作', '专著、译著、教材', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `results_type` VALUES (5, '科研项目', '国家级、省部级、市厅级、校级项目', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `results_type` VALUES (6, '科研奖励', '科技奖励', '2026-05-31 19:52:56', '2026-05-31 19:52:56');

-- ----------------------------
-- Table structure for role
-- ----------------------------
DROP TABLE IF EXISTS `role`;
CREATE TABLE `role`  (
  `role_id` int NOT NULL AUTO_INCREMENT COMMENT '角色编号',
  `role_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色名',
  `role_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '角色编码',
  `role_desc` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '角色描述',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`role_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of role
-- ----------------------------
INSERT INTO `role` VALUES (1, '系统管理员', 'admin', '系统管理员', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `role` VALUES (2, '上级科研管理员', 'school_admin', '上级科研管理员', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `role` VALUES (3, '学校科研管理员', 'school_manager', '学校科研管理员', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `role` VALUES (4, '教师', 'teacher', '教师', '2026-05-31 19:52:56', '2026-05-31 19:52:56');

-- ----------------------------
-- Table structure for role_menu
-- ----------------------------
DROP TABLE IF EXISTS `role_menu`;
CREATE TABLE `role_menu`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '编号',
  `role_id` int NOT NULL COMMENT '角色id',
  `menu_id` int NOT NULL COMMENT '菜单id',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_menu`(`role_id` ASC, `menu_id` ASC) USING BTREE,
  INDEX `idx_rm_role`(`role_id` ASC) USING BTREE,
  INDEX `idx_rm_menu`(`menu_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 210 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of role_menu
-- ----------------------------
INSERT INTO `role_menu` VALUES (141, 1, 1);
INSERT INTO `role_menu` VALUES (149, 1, 2);
INSERT INTO `role_menu` VALUES (161, 1, 3);
INSERT INTO `role_menu` VALUES (178, 1, 4);
INSERT INTO `role_menu` VALUES (142, 1, 5);
INSERT INTO `role_menu` VALUES (143, 1, 6);
INSERT INTO `role_menu` VALUES (144, 1, 7);
INSERT INTO `role_menu` VALUES (145, 1, 8);
INSERT INTO `role_menu` VALUES (146, 1, 9);
INSERT INTO `role_menu` VALUES (147, 1, 10);
INSERT INTO `role_menu` VALUES (148, 1, 11);
INSERT INTO `role_menu` VALUES (150, 1, 12);
INSERT INTO `role_menu` VALUES (151, 1, 13);
INSERT INTO `role_menu` VALUES (152, 1, 14);
INSERT INTO `role_menu` VALUES (153, 1, 15);
INSERT INTO `role_menu` VALUES (154, 1, 16);
INSERT INTO `role_menu` VALUES (155, 1, 17);
INSERT INTO `role_menu` VALUES (156, 1, 18);
INSERT INTO `role_menu` VALUES (157, 1, 19);
INSERT INTO `role_menu` VALUES (158, 1, 20);
INSERT INTO `role_menu` VALUES (159, 1, 21);
INSERT INTO `role_menu` VALUES (160, 1, 22);
INSERT INTO `role_menu` VALUES (162, 1, 23);
INSERT INTO `role_menu` VALUES (163, 1, 24);
INSERT INTO `role_menu` VALUES (164, 1, 25);
INSERT INTO `role_menu` VALUES (165, 1, 26);
INSERT INTO `role_menu` VALUES (166, 1, 27);
INSERT INTO `role_menu` VALUES (167, 1, 28);
INSERT INTO `role_menu` VALUES (168, 1, 29);
INSERT INTO `role_menu` VALUES (169, 1, 30);
INSERT INTO `role_menu` VALUES (170, 1, 31);
INSERT INTO `role_menu` VALUES (171, 1, 32);
INSERT INTO `role_menu` VALUES (172, 1, 33);
INSERT INTO `role_menu` VALUES (173, 1, 34);
INSERT INTO `role_menu` VALUES (174, 1, 35);
INSERT INTO `role_menu` VALUES (175, 1, 36);
INSERT INTO `role_menu` VALUES (176, 1, 37);
INSERT INTO `role_menu` VALUES (177, 1, 38);
INSERT INTO `role_menu` VALUES (179, 1, 39);
INSERT INTO `role_menu` VALUES (180, 1, 40);
INSERT INTO `role_menu` VALUES (181, 1, 41);
INSERT INTO `role_menu` VALUES (182, 1, 42);
INSERT INTO `role_menu` VALUES (183, 1, 43);
INSERT INTO `role_menu` VALUES (184, 1, 44);
INSERT INTO `role_menu` VALUES (185, 1, 45);
INSERT INTO `role_menu` VALUES (186, 1, 46);
INSERT INTO `role_menu` VALUES (187, 1, 47);
INSERT INTO `role_menu` VALUES (188, 1, 48);
INSERT INTO `role_menu` VALUES (189, 1, 49);
INSERT INTO `role_menu` VALUES (190, 1, 50);
INSERT INTO `role_menu` VALUES (191, 1, 51);
INSERT INTO `role_menu` VALUES (192, 1, 52);
INSERT INTO `role_menu` VALUES (193, 1, 53);
INSERT INTO `role_menu` VALUES (194, 2, 4);
INSERT INTO `role_menu` VALUES (195, 2, 39);
INSERT INTO `role_menu` VALUES (196, 2, 40);
INSERT INTO `role_menu` VALUES (197, 2, 41);
INSERT INTO `role_menu` VALUES (198, 2, 42);
INSERT INTO `role_menu` VALUES (199, 2, 43);
INSERT INTO `role_menu` VALUES (200, 2, 44);
INSERT INTO `role_menu` VALUES (201, 2, 45);
INSERT INTO `role_menu` VALUES (202, 2, 46);
INSERT INTO `role_menu` VALUES (203, 2, 47);
INSERT INTO `role_menu` VALUES (204, 2, 48);
INSERT INTO `role_menu` VALUES (205, 2, 49);
INSERT INTO `role_menu` VALUES (206, 2, 50);
INSERT INTO `role_menu` VALUES (207, 2, 51);
INSERT INTO `role_menu` VALUES (208, 2, 52);
INSERT INTO `role_menu` VALUES (209, 2, 53);
INSERT INTO `role_menu` VALUES (79, 3, 3);
INSERT INTO `role_menu` VALUES (80, 3, 23);
INSERT INTO `role_menu` VALUES (83, 3, 24);
INSERT INTO `role_menu` VALUES (84, 3, 25);
INSERT INTO `role_menu` VALUES (85, 3, 26);
INSERT INTO `role_menu` VALUES (86, 3, 27);
INSERT INTO `role_menu` VALUES (87, 3, 28);
INSERT INTO `role_menu` VALUES (88, 3, 29);
INSERT INTO `role_menu` VALUES (89, 3, 30);
INSERT INTO `role_menu` VALUES (90, 3, 31);
INSERT INTO `role_menu` VALUES (91, 3, 32);
INSERT INTO `role_menu` VALUES (92, 3, 33);
INSERT INTO `role_menu` VALUES (81, 3, 34);
INSERT INTO `role_menu` VALUES (93, 3, 35);
INSERT INTO `role_menu` VALUES (94, 3, 36);
INSERT INTO `role_menu` VALUES (95, 3, 37);
INSERT INTO `role_menu` VALUES (82, 3, 38);
INSERT INTO `role_menu` VALUES (64, 4, 2);
INSERT INTO `role_menu` VALUES (65, 4, 12);
INSERT INTO `role_menu` VALUES (68, 4, 13);
INSERT INTO `role_menu` VALUES (69, 4, 14);
INSERT INTO `role_menu` VALUES (70, 4, 15);
INSERT INTO `role_menu` VALUES (71, 4, 16);
INSERT INTO `role_menu` VALUES (72, 4, 17);
INSERT INTO `role_menu` VALUES (73, 4, 18);
INSERT INTO `role_menu` VALUES (66, 4, 19);
INSERT INTO `role_menu` VALUES (74, 4, 20);
INSERT INTO `role_menu` VALUES (75, 4, 21);
INSERT INTO `role_menu` VALUES (67, 4, 22);

-- ----------------------------
-- Table structure for school
-- ----------------------------
DROP TABLE IF EXISTS `school`;
CREATE TABLE `school`  (
  `school_id` int NOT NULL AUTO_INCREMENT COMMENT '学院编号',
  `school_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学院名称',
  `school_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '学院描述',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`school_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '学院表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of school
-- ----------------------------
INSERT INTO `school` VALUES (1, '学校', '学校', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (2, '计算机学院', '计算机学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (3, '电气学院', '电气学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (4, '材料学院', '材料学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (5, '化工学院', '化工学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (6, '机械学院', '机械学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (7, '汽车学院', '汽车学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (8, '土木学院', '土木学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (9, '经管学院', '经管学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (10, '外语学院', '外语学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (11, '理学院', '理学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (12, '法学院', '法学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');
INSERT INTO `school` VALUES (13, '艺术学院', '艺术学院', '2026-05-31 19:52:56', '2026-05-31 19:52:56');

-- ----------------------------
-- Table structure for status
-- ----------------------------
DROP TABLE IF EXISTS `status`;
CREATE TABLE `status`  (
  `status_id` int NOT NULL AUTO_INCREMENT COMMENT '编号',
  `status_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '状态名',
  `status_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '状态描述',
  `status_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '状态类型 (project/result)',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`status_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '状态表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of status
-- ----------------------------
INSERT INTO `status` VALUES (1, '草稿', '项目信息填写中，未提交', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (2, '待校级立项审核', '已提交，等待校级管理部门形式立项审核', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (3, '校级驳回', '校级审核不通过，需修改后重新提交', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (4, '待上级立项审核', '校级立项审核通过，等待上级科研管理部门审核', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (5, '上级驳回', '上级审批不通过，项目不予以立项', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (6, '暂缓立项', '项目暂缓，需补充材料后重新审批', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (7, '已立项', '项目正式立项，进入执行阶段', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (8, '执行中', '项目正在执行中', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (9, '中期检查待审核', '提交了中期检查报告，等待审核', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (10, '中期检查通过', '中期检查审核通过', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (11, '中期检查不通过', '中期检查审核不通过，需整改', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (12, '延期待校级审批', '提交了延期申请，等待校级审批', 'project', '2026-06-02 12:25:36', '2026-06-02 23:46:17');
INSERT INTO `status` VALUES (13, '延期待上级审批', '延期申请校级已批准，上传至上级进行审批', 'project', '2026-06-02 12:25:36', '2026-06-02 23:46:05');
INSERT INTO `status` VALUES (14, '延期驳回', '延期申请被驳回', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (15, '违约', '项目违约，触发信用惩戒', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (16, '结题待审核', '提交了结题申请，等待审核', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (17, '结题校级通过', '校级审核通过，等待上级验收', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (18, '结题答辩待发布', '需要答辩的项目，等待答辩发布', 'project', '2026-06-02 12:25:36', '2026-06-03 13:29:30');
INSERT INTO `status` VALUES (19, '已结题', '项目正式结题，流程完成', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (20, '结题不通过', '结题审核未通过，需整改或终止', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (21, '已终止', '项目被终止，不再进行', 'project', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (22, '成果草稿', '成果信息填写中', 'result', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (23, '成果待学校审核', '成果提交后待学校审核', 'result', '2026-06-02 12:25:36', '2026-06-02 20:07:14');
INSERT INTO `status` VALUES (24, '成果待上级审核', '学校审核完毕待上级审核', 'result', '2026-06-02 12:25:36', '2026-06-02 20:07:45');
INSERT INTO `status` VALUES (25, '成果驳回', '成果审核不通过', 'result', '2026-06-02 12:25:36', '2026-06-02 12:25:36');
INSERT INTO `status` VALUES (26, '成果已发布', '成果发布', 'result', '2026-06-02 20:08:10', '2026-06-02 20:09:20');
INSERT INTO `status` VALUES (27, '成果校级驳回', '学校审核不通过请重新申请', 'result', '2026-06-02 20:09:10', '2026-06-02 20:09:15');
INSERT INTO `status` VALUES (28, '延期批准', '延期申请已批准', 'project', '2026-06-02 23:46:45', '2026-06-02 23:46:45');
INSERT INTO `status` VALUES (29, '结题答辩待审核', '已完成答辩，请记录答辩结果', 'project', '2026-06-03 10:24:39', '2026-06-03 10:24:39');

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `user_id` int NOT NULL AUTO_INCREMENT COMMENT '用户编号',
  `card` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '工号',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户名',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '密码 (加密存储)',
  `user_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '电话',
  `user_email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '电子邮件',
  `user_role_id` int NULL DEFAULT NULL COMMENT '角色id',
  `user_school_id` int NULL DEFAULT NULL COMMENT '所属学院id',
  `user_avatar` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像地址',
  `created_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` int NULL DEFAULT 0 COMMENT '删除标志',
  PRIMARY KEY (`user_id`) USING BTREE,
  INDEX `idx_user_role`(`user_role_id` ASC) USING BTREE,
  INDEX `idx_user_school`(`user_school_id` ASC) USING BTREE,
  CONSTRAINT `fk_user_role` FOREIGN KEY (`user_role_id`) REFERENCES `role` (`role_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_user_school` FOREIGN KEY (`user_school_id`) REFERENCES `school` (`school_id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'A001', 'admin', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800000001', 'admin@example.com', 1, 1, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (2, 'A002', 'school_admin', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800000002', 'school_admin@example.com', 2, 1, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (3, 'S001', 'zhang_computer', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001001', 'zhang@example.com', 3, 2, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (4, 'S002', 'li_electrical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001002', 'li@example.com', 3, 3, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (5, 'S003', 'wang_material', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001003', 'wang@example.com', 3, 4, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (6, 'S004', 'zhao_chemical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001004', 'zhao@example.com', 3, 5, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (7, 'S005', 'liu_mechanical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001005', 'liu@example.com', 3, 6, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (8, 'S006', 'chen_automotive', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001006', 'chen@example.com', 3, 7, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (9, 'T001', 'teacher_wang', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002001', 'teacher_wang@example.com', 4, 2, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (10, 'T002', 'teacher_li', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002002', 'teacher_li@example.com', 4, 3, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (11, 'T003', 'teacher_zhang', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002003', 'teacher_zhang@example.com', 4, 4, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (12, 'T004', 'teacher_liu', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002004', 'teacher_liu@example.com', 4, 5, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (13, 'ST001', 'student_chen', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003001', 'student_chen@example.com', 4, 2, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (14, 'ST002', 'student_zhou', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003002', 'student_zhou@example.com', 3, 2, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);
INSERT INTO `user` VALUES (15, 'ST003', 'student_wu', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003003', 'student_wu@example.com', 2, 3, NULL, '2026-05-31 19:52:56', '2026-05-31 19:52:56', 0);

SET FOREIGN_KEY_CHECKS = 1;
