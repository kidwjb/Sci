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

 Date: 02/06/2026 13:33:54
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '结题答辩表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of defense
-- ----------------------------
INSERT INTO `defense` VALUES (1, 1, '2025-12-15', '14:00:00', '行政楼301会议室', '专家组A', NULL, '优秀', '答辩表现优异，评审一致通过，建议评为优秀项目', NULL, '2026-06-01 20:54:46', '2026-06-01 20:54:46', 0);
INSERT INTO `defense` VALUES (2, 2, '2025-12-20', '09:00:00', '实验楼202', '专家组B', NULL, '良好', '答辩流畅，回答准确，建议后续继续完善', NULL, '2026-06-01 20:54:46', '2026-06-01 20:54:46', 0);
INSERT INTO `defense` VALUES (3, 3, '2025-12-18', '10:30:00', '行政楼401', '专家组C', NULL, '优秀', '成果突出，创新性强，达到预期目标', NULL, '2026-06-01 20:54:46', '2026-06-01 20:54:46', 0);

SET FOREIGN_KEY_CHECKS = 1;
