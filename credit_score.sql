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

 Date: 02/06/2026 21:21:32
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
INSERT INTO `credit_score` VALUES (3, 1, 1, '处罚', -5, 95, '项目延期未按时完成', 5, '2026-06-01 20:54:50', 0);
INSERT INTO `credit_score` VALUES (4, 4, 2, '奖励', 20, 120, '发表核心期刊论文', 3, '2026-06-01 20:54:50', 0);
INSERT INTO `credit_score` VALUES (5, 3, 1, '奖励', 15, 110, '项目结题获优秀评级', 2, '2026-06-01 20:54:50', 0);

SET FOREIGN_KEY_CHECKS = 1;
