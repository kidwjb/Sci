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

 Date: 03/06/2026 16:32:26
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
INSERT INTO `status` VALUES (25, '成果校级驳回', '校级审核不通过，请重新申请', 'result', '2026-06-02 12:25:36', '2026-06-03 16:31:10');
INSERT INTO `status` VALUES (26, '成果已发布', '成果发布', 'result', '2026-06-02 20:08:10', '2026-06-02 20:09:20');
INSERT INTO `status` VALUES (27, '成果上级驳回', '上级审核不通过，请重新申请', 'result', '2026-06-02 20:09:10', '2026-06-03 16:31:23');
INSERT INTO `status` VALUES (28, '延期批准', '延期申请已批准', 'project', '2026-06-02 23:46:45', '2026-06-02 23:46:45');
INSERT INTO `status` VALUES (29, '结题答辩待审核', '已完成答辩，请记录答辩结果', 'project', '2026-06-03 10:24:39', '2026-06-03 10:24:39');

SET FOREIGN_KEY_CHECKS = 1;
