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

 Date: 02/06/2026 20:33:13
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成果表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of results
-- ----------------------------
INSERT INTO `results` VALUES (1, '成果1', 1, 2, '计算机科学与技术', 4, 21, NULL, NULL, '2026-06-19', '2026-06-02 20:08:21', '2026-06-02 20:04:21', 0);

SET FOREIGN_KEY_CHECKS = 1;
