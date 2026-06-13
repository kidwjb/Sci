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

 Date: 02/06/2026 17:29:37
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '延期申请表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of extension_request
-- ----------------------------
INSERT INTO `extension_request` VALUES (1, 1, 1, 2, '2026-05-06', '2026-06-18', '伤病', 14, '同意', '2026-06-01 20:58:08', 1, '统一', '2026-06-01 20:58:21', 2, '2026-06-01 20:58:39', '2026-06-01 20:58:48', 0);
INSERT INTO `extension_request` VALUES (10, 3, 1, 1, '2026-06-11', '2026-08-06', '研究进度受阻，需要推迟', 12, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-02 17:21:07', '2026-06-02 17:21:55', 0);

SET FOREIGN_KEY_CHECKS = 1;
