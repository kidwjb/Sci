-- ============================================
-- 高校科研管理信息系统 - 完整数据库脚本
-- 包含菜单、角色、用户、权限分配
-- ============================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS sys_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sys_db;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 1. 用户表 (User)
-- ============================================
DROP TABLE IF EXISTS user;
CREATE TABLE user (
                      user_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '用户编号',
                      card VARCHAR(50) COMMENT '工号',
                      username VARCHAR(50) NOT NULL COMMENT '用户名',
                      password VARCHAR(255) COMMENT '密码 (加密存储)',
                      user_phone VARCHAR(20) COMMENT '电话',
                      user_email VARCHAR(100) COMMENT '电子邮件',
                      user_role_id INT COMMENT '角色id',
                      user_school_id INT COMMENT '所属学院id',
                      user_avatar VARCHAR(500) COMMENT '头像地址',
                      created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                      updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                      deleted INT DEFAULT 0 COMMENT '删除标志',
                      INDEX idx_user_role (user_role_id),
                      INDEX idx_user_school (user_school_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ============================================
-- 2. 学院表 (School)
-- ============================================
DROP TABLE IF EXISTS school;
CREATE TABLE school (
                        school_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '学院编号',
                        school_name VARCHAR(100) NOT NULL COMMENT '学院名称',
                        school_desc TEXT COMMENT '学院描述',
                        created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                        updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学院表';

-- ============================================
-- 3. 角色表 (Role)
-- ============================================
DROP TABLE IF EXISTS role;
CREATE TABLE role (
                      role_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '角色编号',
                      role_name VARCHAR(50) NOT NULL COMMENT '角色名',
                      role_code VARCHAR(50) COMMENT '角色编码',
                      role_desc VARCHAR(200) COMMENT '角色描述',
                      created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                      updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- ============================================
-- 4. 菜单表 (Menu) - 核心：四的一级菜单
-- ============================================
DROP TABLE IF EXISTS menu;
CREATE TABLE menu (
                      menu_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '菜单id',
                      component VARCHAR(200) COMMENT '组件路径',
                      path VARCHAR(200) COMMENT '路由地址',
                      redirect VARCHAR(200) COMMENT '指定跳转路径',
                      name VARCHAR(50) COMMENT '路由名称',
                      title VARCHAR(50) COMMENT '菜单标题',
                      icon VARCHAR(50) COMMENT '菜单图标',
                      parent_id INT DEFAULT 0 COMMENT '父菜单id',
                      sort_order INT DEFAULT 0 COMMENT '排序权重',
                      is_leaf TINYINT(1) DEFAULT 1 COMMENT '是否为叶子菜单',
                      hidden TINYINT(1) DEFAULT 0 COMMENT '是否隐藏',
                      created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                      updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                      INDEX idx_menu_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

-- ============================================
-- 5. 角色菜单关联表 (RoleMenu)
-- ============================================
DROP TABLE IF EXISTS role_menu;
CREATE TABLE role_menu (
                           id INT AUTO_INCREMENT PRIMARY KEY COMMENT '编号',
                           role_id INT NOT NULL COMMENT '角色id',
                           menu_id INT NOT NULL COMMENT '菜单id',
                           UNIQUE KEY uk_role_menu (role_id, menu_id),
                           INDEX idx_rm_role (role_id),
                           INDEX idx_rm_menu (menu_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色菜单关联表';

-- ============================================
-- 6. 成果类别表 (ResultsType)
-- ============================================
DROP TABLE IF EXISTS results_type;
CREATE TABLE results_type (
                              results_type_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '编号',
                              results_type_name VARCHAR(100) NOT NULL COMMENT '成果类别名',
                              results_type_desc TEXT COMMENT '成果类别描述',
                              created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成果类别表';

-- ============================================
-- 7. 状态表 (Status)
-- ============================================
DROP TABLE IF EXISTS status;
CREATE TABLE status (
                        status_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '编号',
                        status_name VARCHAR(50) NOT NULL COMMENT '状态名',
                        status_desc TEXT COMMENT '状态描述',
                        status_type VARCHAR(50) COMMENT '状态类型 (project/result)',
                        created_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                        updated_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='状态表';

-- ============================================
-- 8. 项目表 (Project)
-- ============================================
DROP TABLE IF EXISTS project;
CREATE TABLE project (
                         pro_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '项目编号',
                         pro_name VARCHAR(200) NOT NULL COMMENT '项目名称',
                         user_id INT COMMENT '项目负责人编号',
                         user_school_id INT COMMENT '所属学院编号',
                         pro_subject VARCHAR(100) COMMENT '所属学科',
                         results_type_id INT COMMENT '项目类别编号',
                         pro_status_id INT COMMENT '项目状态编号',
                         pro_level VARCHAR(50) COMMENT '项目层次(校级/市级/省部级/国家级)',
                         pro_category VARCHAR(100) COMMENT '项目类别',
                         members TEXT COMMENT '项目成员',
                         budget DECIMAL(12,2) COMMENT '项目预算',
                         actual_fund DECIMAL(12,2) COMMENT '实际经费',
                         start_date DATE COMMENT '开始日期',
                         end_date DATE COMMENT '结束日期',
                         purpose TEXT COMMENT '立项目的',
                         expected_result TEXT COMMENT '预期成果',
                         scheme_analysis TEXT COMMENT '方案分析',
                         pro_proposal_url VARCHAR(500) COMMENT '项目申报书',
                         inter_inspect_url VARCHAR(500) COMMENT '中期检查报告',
                         pro_endfile_url VARCHAR(500) COMMENT '项目结项书',
                         update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
                         submit_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
                         deleted INT DEFAULT 0 COMMENT '删除标志',
                         INDEX idx_project_user (user_id),
                         INDEX idx_project_school (user_school_id),
                         INDEX idx_project_type (results_type_id),
                         INDEX idx_project_status (pro_status_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='项目表';

-- ============================================
-- 9. 成果表 (Results)
-- ============================================
DROP TABLE IF EXISTS results;
CREATE TABLE results (
                         results_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '成果编号',
                         results_name VARCHAR(200) NOT NULL COMMENT '成果名称',
                         user_id INT COMMENT '成果所属人编号',
                         user_school_id INT COMMENT '成果所属学院编号',
                         results_subject VARCHAR(100) COMMENT '所属学科',
                         results_type_id INT COMMENT '成果类型编号',
                         results_status_id INT COMMENT '成果状态编号',
                         results_desc TEXT COMMENT '成果描述',
                         results_url VARCHAR(500) COMMENT '相关文件',
                         authors TEXT COMMENT '作者列表',
                         publish_date DATE COMMENT '发表日期',
                         journal_name VARCHAR(200) COMMENT '期刊/会议名称',
                         doi VARCHAR(100) COMMENT 'DOI编号',
                         update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
                         submit_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
                         deleted INT DEFAULT 0 COMMENT '删除标志',
                         INDEX idx_result_user (user_id),
                         INDEX idx_result_school (user_school_id),
                         INDEX idx_result_type (results_type_id),
                         INDEX idx_result_status (results_status_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成果表';

-- ============================================
-- 10. 通知表 (Notice)
-- ============================================
DROP TABLE IF EXISTS notice;
CREATE TABLE notice (
                        notice_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '通知编号',
                        notice_title VARCHAR(200) NOT NULL COMMENT '通知标题',
                        notice_desc TEXT COMMENT '通知详情',
                        notice_file_url VARCHAR(500) COMMENT '通知文件',
                        school_id INT COMMENT '所属学院(空表示校级)',
                        notice_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '通知时间',
                        publisher_id INT COMMENT '发布人id',
                        deleted INT DEFAULT 0 COMMENT '删除标志',
                        INDEX idx_notice_school (school_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知表';

-- ============================================
-- 11. 延期申请表 (ExtensionRequest)
-- ============================================
DROP TABLE IF EXISTS extension_request;
CREATE TABLE extension_request (
                                   extension_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '延期申请编号',
                                   pro_id INT NOT NULL COMMENT '项目id',
                                   user_id INT NOT NULL COMMENT '申请人id',
                                   user_school_id INT COMMENT '所属学院',
                                   original_end_date DATE COMMENT '原计划结束日期',
                                   new_end_date DATE NOT NULL COMMENT '申请延期至',
                                   extension_reason TEXT NOT NULL COMMENT '延期原因',
                                   extension_status_id INT COMMENT '审核状态',
                                   school_audit_comment TEXT COMMENT '学院审核意见',
                                   school_audit_time DATETIME COMMENT '学院审核时间',
                                   school_auditor_id INT COMMENT '学院审核人',
                                   superior_audit_comment TEXT COMMENT '上级审核意见',
                                   superior_audit_time DATETIME COMMENT '上级审核时间',
                                   superior_auditor_id INT COMMENT '上级审核人',
                                   apply_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
                                   update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                   deleted INT DEFAULT 0 COMMENT '删除标志',
                                   INDEX idx_ext_project (pro_id),
                                   INDEX idx_ext_user (user_id),
                                   INDEX idx_ext_status (extension_status_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='延期申请表';

-- ============================================
-- 12. 结题答辩表 (Defense)
-- ============================================
DROP TABLE IF EXISTS defense;
CREATE TABLE defense (
                         defense_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '答辩编号',
                         pro_id INT NOT NULL COMMENT '项目id',
                         defense_date DATE COMMENT '答辩日期',
                         defense_time TIME COMMENT '答辩时间',
                         defense_location VARCHAR(200) COMMENT '答辩地点',
                         defense_committee VARCHAR(500) COMMENT '答辩委员会成员',
                         defense_notice TEXT COMMENT '答辩须知',
                         defense_result VARCHAR(50) COMMENT '答辩结果',
                         defense_comment TEXT COMMENT '答辩评语',
                         publisher_id INT COMMENT '发布人',
                         publish_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
                         update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                         deleted INT DEFAULT 0 COMMENT '删除标志',
                         INDEX idx_defense_project (pro_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='结题答辩表';

-- ============================================
-- 13. 信用分表 (CreditScore)
-- ============================================
DROP TABLE IF EXISTS credit_score;
CREATE TABLE credit_score (
                              credit_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '信用记录编号',
                              user_id INT NOT NULL COMMENT '用户id',
                              user_school_id INT COMMENT '所属学院',
                              credit_type VARCHAR(50) COMMENT '操作类型',
                              credit_score INT NOT NULL COMMENT '信用分变化值',
                              current_score INT COMMENT '当前信用分',
                              credit_reason VARCHAR(200) NOT NULL COMMENT '原因',
                              related_pro_id INT COMMENT '关联项目id',
                              operator_id INT COMMENT '操作人',
                              operate_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
                              deleted INT DEFAULT 0 COMMENT '删除标志',
                              INDEX idx_credit_user (user_id),
                              INDEX idx_credit_pro (related_pro_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='信用分表';

-- ============================================
-- 14. 结题意见表 (ConclusionOpinion)
-- ============================================
DROP TABLE IF EXISTS conclusion_opinion;
CREATE TABLE conclusion_opinion (
                                    opinion_id INT AUTO_INCREMENT PRIMARY KEY COMMENT '意见编号',
                                    pro_id INT NOT NULL COMMENT '项目id',
                                    user_id INT COMMENT '项目负责人',
                                    user_school_id INT COMMENT '所属学院',
                                    conclusion_type VARCHAR(50) COMMENT '意见类型(学校意见/上级意见)',
                                    conclusion_result VARCHAR(50) COMMENT '结论',
                                    conclusion_content TEXT COMMENT '意见内容',
                                    conclusion_score INT COMMENT '评分',
                                    auditor_id INT COMMENT '审核人',
                                    audit_time DATETIME COMMENT '审核时间',
                                    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                    deleted INT DEFAULT 0 COMMENT '删除标志',
                                    INDEX idx_conclusion_project (pro_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='结题意见表';

-- ============================================
-- 15. 项目成员关联表 (ProjectMember)
-- ============================================
DROP TABLE IF EXISTS project_member;
CREATE TABLE project_member (
                                id INT AUTO_INCREMENT PRIMARY KEY COMMENT '编号',
                                pro_id INT NOT NULL COMMENT '项目id',
                                user_id INT NOT NULL COMMENT '成员用户id',
                                role_in_project VARCHAR(50) COMMENT '项目中角色',
                                UNIQUE KEY uk_pro_member (pro_id, user_id),
                                INDEX idx_pm_project (pro_id),
                                INDEX idx_pm_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='项目成员关联表';

-- ============================================
-- 16. 文件表 (Files)
-- ============================================
DROP TABLE IF EXISTS files;
CREATE TABLE files (
                       id INT AUTO_INCREMENT PRIMARY KEY COMMENT '文件id',
                       name VARCHAR(255) COMMENT '文件名',
                       original_name VARCHAR(255) COMMENT '原始文件名',
                       type VARCHAR(50) COMMENT '文件类型',
                       size BIGINT COMMENT '文件大小',
                       md5 VARCHAR(32) COMMENT '文件唯一标识',
                       url VARCHAR(500) COMMENT '文件地址',
                       upload_user_id INT COMMENT '上传用户id',
                       upload_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
                       deleted INT DEFAULT 0 COMMENT '删除标志',
                       INDEX idx_file_user (upload_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文件表';

-- ============================================
-- 添加外键约束
-- ============================================
ALTER TABLE user
    ADD CONSTRAINT fk_user_role FOREIGN KEY (user_role_id) REFERENCES role(role_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_user_school FOREIGN KEY (user_school_id) REFERENCES school(school_id) ON DELETE SET NULL;

ALTER TABLE project
    ADD CONSTRAINT fk_project_user FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_project_school FOREIGN KEY (user_school_id) REFERENCES school(school_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_project_type FOREIGN KEY (results_type_id) REFERENCES results_type(results_type_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_project_status FOREIGN KEY (pro_status_id) REFERENCES status(status_id) ON DELETE SET NULL;

ALTER TABLE results
    ADD CONSTRAINT fk_result_user FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_result_school FOREIGN KEY (user_school_id) REFERENCES school(school_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_result_type FOREIGN KEY (results_type_id) REFERENCES results_type(results_type_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_result_status FOREIGN KEY (results_status_id) REFERENCES status(status_id) ON DELETE SET NULL;

ALTER TABLE extension_request
    ADD CONSTRAINT fk_ext_project FOREIGN KEY (pro_id) REFERENCES project(pro_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_ext_user FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_ext_status FOREIGN KEY (extension_status_id) REFERENCES status(status_id) ON DELETE SET NULL;

ALTER TABLE defense
    ADD CONSTRAINT fk_defense_project FOREIGN KEY (pro_id) REFERENCES project(pro_id) ON DELETE CASCADE;

ALTER TABLE credit_score
    ADD CONSTRAINT fk_credit_user FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_credit_pro FOREIGN KEY (related_pro_id) REFERENCES project(pro_id) ON DELETE SET NULL;

ALTER TABLE conclusion_opinion
    ADD CONSTRAINT fk_conclusion_project FOREIGN KEY (pro_id) REFERENCES project(pro_id) ON DELETE CASCADE;

ALTER TABLE project_member
    ADD CONSTRAINT fk_pm_project FOREIGN KEY (pro_id) REFERENCES project(pro_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_pm_user FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE;

ALTER TABLE files
    ADD CONSTRAINT fk_file_user FOREIGN KEY (upload_user_id) REFERENCES user(user_id) ON DELETE SET NULL;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================
-- 初始化种子数据
-- ============================================

-- 插入学院数据 (school_id: 1-13)
INSERT INTO school (school_id, school_name, school_desc) VALUES
                                                             (1, '学校', '学校'),
                                                             (2, '计算机学院', '计算机学院'),
                                                             (3, '电气学院', '电气学院'),
                                                             (4, '材料学院', '材料学院'),
                                                             (5, '化工学院', '化工学院'),
                                                             (6, '机械学院', '机械学院'),
                                                             (7, '汽车学院', '汽车学院'),
                                                             (8, '土木学院', '土木学院'),
                                                             (9, '经管学院', '经管学院'),
                                                             (10, '外语学院', '外语学院'),
                                                             (11, '理学院', '理学院'),
                                                             (12, '法学院', '法学院'),
                                                             (13, '艺术学院', '艺术学院');

-- 插入角色数据
INSERT INTO role (role_id, role_name, role_code, role_desc) VALUES
                                                                (1, '系统管理员', 'admin', '系统管理员'),
                                                                (2, '上级科研管理员', 'school_admin', '上级科研管理员'),
                                                                (3, '学校科研管理员', 'school_manager', '学校科研管理员'),
                                                                (4, '教师', 'teacher', '教师'),
                                                                (5, '学生', 'student', '学生');
-- 插入用户数据 (确保 user_school_id 不为空)
-- 注意：user_role_id 对应角色表，user_school_id 对应学院表 (1-13)
INSERT INTO user (user_id, card, username, password, user_phone, user_email, user_role_id, user_school_id) VALUES
                                                                                                               (1, 'A001', 'admin', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800000001', 'admin@example.com', 1, 1),
                                                                                                               (2, 'A002', 'school_admin', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800000002', 'school_admin@example.com', 2, 1),
                                                                                                               (3, 'S001', 'zhang_computer', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001001', 'zhang@example.com', 3, 2),
                                                                                                               (4, 'S002', 'li_electrical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001002', 'li@example.com', 3, 3),
                                                                                                               (5, 'S003', 'wang_material', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001003', 'wang@example.com', 3, 4),
                                                                                                               (6, 'S004', 'zhao_chemical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001004', 'zhao@example.com', 3, 5),
                                                                                                               (7, 'S005', 'liu_mechanical', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001005', 'liu@example.com', 3, 6),
                                                                                                               (8, 'S006', 'chen_automotive', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800001006', 'chen@example.com', 3, 7),
                                                                                                               (9, 'T001', 'teacher_wang', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002001', 'teacher_wang@example.com', 4, 2),
                                                                                                               (10, 'T002', 'teacher_li', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002002', 'teacher_li@example.com', 4, 3),
                                                                                                               (11, 'T003', 'teacher_zhang', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002003', 'teacher_zhang@example.com', 4, 4),
                                                                                                               (12, 'T004', 'teacher_liu', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800002004', 'teacher_liu@example.com', 4, 5),
                                                                                                               (13, 'ST001', 'student_chen', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003001', 'student_chen@example.com', 4, 2),
                                                                                                               (14, 'ST002', 'student_zhou', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003002', 'student_zhou@example.com', 3, 2),
                                                                                                               (15, 'ST003', 'student_wu', '$2a$10$iKa9OUOxtYP9YfX/dTdoFu41rTHMLS9V71sPTIev1tYJkaVhgyemy', '13800003003', 'student_wu@example.com', 2, 3);

-- 插入成果类别数据
INSERT INTO results_type (results_type_id, results_type_name, results_type_desc) VALUES
                                                                                     (1, '论文', '学术论文'),
                                                                                     (2, '专利', '发明专利、实用新型专利、外观设计专利'),
                                                                                     (3, '软件著作权', '软件著作权登记'),
                                                                                     (4, '著作', '专著、译著、教材'),
                                                                                     (5, '科研项目', '国家级、省部级、市厅级、校级项目'),
                                                                                     (6, '科研奖励', '科技奖励');

-- 插入状态数据
INSERT INTO status (status_id, status_name, status_desc, status_type) VALUES
                                                                          (1, '待提交', '待提交', 'project'),
                                                                          (2, '待学院审核', '待学院审核', 'project'),
                                                                          (3, '待学校审核', '待学校审核', 'project'),
                                                                          (4, '已通过', '已通过', 'project'),
                                                                          (5, '已驳回', '已驳回', 'project'),
                                                                          (6, '已结题', '已结题', 'project'),
                                                                          (7, '待提交', '待提交', 'result'),
                                                                          (8, '待审核', '待审核', 'result'),
                                                                          (9, '已发布', '已发布', 'result'),
                                                                          (10, '已驳回', '已驳回', 'result');



-- ============================================
-- 插入菜单数据 - 核心：四个一级菜单
-- ============================================
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
-- 一级菜单 (parent_id = 0)
('Layout', '/sys', '/sys/user', 'sysManage', '系统管理', 'sys', 0, 1, 0, 0),
('Layout', '/sci', '/sci/pro/list', 'sciManage', '教师科研管理', 'el-icon-reading', 0, 2, 0, 0),
('Layout', '/schAdmin', '/schAdmin/pro/list', 'schAdminManage', '学校科研部门', 'school', 0, 3, 0, 0),
('Layout', '/superAdmin', '/superAdmin/pro/list', 'superAdminManage', '上级科研部门', 'admin', 0, 4, 0, 0),

-- 系统管理子菜单 (parent_id = 1)
('sys/user', '/sys/user', NULL, 'sysUser', '用户管理', 'el-icon-user', 1, 1, 1, 0),
('sys/role', '/sys/role', NULL, 'sysRole', '角色管理', 'el-icon-key', 1, 2, 1, 0),
('sys/menu', '/sys/menu', NULL, 'sysMenu', '菜单管理', 'el-icon-menu', 1, 3, 1, 0),
('sys/school', '/sys/school', NULL, 'sysSchool', '学院管理', 'el-icon-office-building', 1, 4, 1, 0),
('sys/notice', '/sys/notice', NULL, 'sysNotice', '通知管理', 'el-icon-bell', 1, 5, 1, 0),
('sys/status', '/sys/status', NULL, 'sysStatus', '状态管理', 'el-icon-s-flag', 1, 6, 1, 0),
('sys/resultsType', '/sys/resultsType', NULL, 'sysResultsType', '成果类型', 'el-icon-trophy', 1, 7, 1, 0);

-- 教师科研管理子菜单
-- parent_id = 2 (教师科研管理一级菜单)
-- ============================================

-- 科研项目管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/sci/pro', '/sci/pro/list', 'sciPro', '科研项目管理', 'el-icon-folder-opened', 2, 1, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/list', '/sci/pro/list', NULL, 'sciProList', '项目列表', 'el-icon-tickets', 12, 1, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/declaration', '/sci/pro/declaration', NULL, 'sciProDeclaration', '项目申报', 'el-icon-document-add', 12, 2, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/conclusion', '/sci/pro/conclusion', NULL, 'sciProConclusion', '结题管理', 'el-icon-circle-check', 12, 3, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/defense', '/sci/pro/defense', NULL, 'sciProDefense', '答辩管理', 'el-icon-mic', 12, 4, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/extension', '/sci/pro/extension', NULL, 'sciProExtension', '延期申请', 'el-icon-time', 12, 5, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/pro/InterimInspect', '/sci/pro/InterimInspect', NULL, 'sciProInterimInspect', '中期检查', 'el-icon-data-analysis', 12, 6, 1, 0);

-- 科研成果管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/sci/res', '/sci/res/list', 'sciRes', '科研成果管理', 'el-icon-medal', 2, 2, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/res/list', '/sci/res/list', NULL, 'sciResList', '成果列表', 'el-icon-trophy', 19, 1, 1, 0);
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('sci/res/declaration', '/sci/res/declaration', NULL, 'sciResDeclaration', '成果申报', 'el-icon-document', 19, 2, 1, 0);

-- 个人中心 - 信誉分
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('person/creditRecord', '/sci/creditRecord', NULL, 'creditRecord', '个人中心', 'el-icon-user', 2, 3, 1, 0);

-- ============================================
-- 学校科研部门子菜单 (parent_id = 3)
-- ============================================

-- 项目审核管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/schAdmin/pro', '/schAdmin/pro/list', 'schAdminPro', '项目管理', 'el-icon-folder-opened', 3, 1, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
                                                                                                            ('schAdmin/pro/list', '/schAdmin/pro/list', NULL, 'schAdminProList', '项目列表', 'el-icon-tickets', 23, 1, 1, 0),
                                                                                                            ('schAdmin/pro/audit', '/schAdmin/pro/audit', NULL, 'schAdminProAudit', '申报审核', 'el-icon-edit-outline', 23, 2, 1, 0),
                                                                                                            ('schAdmin/pro/interimAudit', '/schAdmin/pro/interimAudit', NULL, 'schAdminProInterimAudit', '中期检查审核', 'el-icon-data-line', 23, 3, 1, 0),
                                                                                                            ('schAdmin/pro/conclusionAudit', '/schAdmin/pro/conclusionAudit', NULL, 'schAdminProConclusionAudit', '结题审核', 'el-icon-circle-check', 23, 4, 1, 0),
                                                                                                            ('schAdmin/pro/conclusionManage', '/schAdmin/pro/conclusionManage', NULL, 'schAdminProConclusionManage', '结题管理', 'el-icon-document-checked', 23, 5, 1, 0),
                                                                                                            ('schAdmin/pro/defensePublish', '/schAdmin/pro/defensePublish', NULL, 'schAdminProDefensePublish', '答辩发布', 'el-icon-mic', 23, 6, 1, 0),
                                                                                                            ('schAdmin/pro/defenseManage', '/schAdmin/pro/defenseManage', NULL, 'schAdminProDefenseManage', '答辩管理', 'el-icon-finished', 23, 7, 1, 0),
                                                                                                            ('schAdmin/pro/extensionAudit', '/schAdmin/pro/extensionAudit', NULL, 'schAdminProExtensionAudit', '延期审核', 'el-icon-time', 23, 8, 1, 0),
                                                                                                            ('schAdmin/pro/submitSuperior', '/schAdmin/pro/submitSuperior', NULL, 'schAdminProSubmitSuperior', '提交上级', 'el-icon-upload2', 23, 9, 1, 0),
                                                                                                            ('schAdmin/pro/statistics', '/schAdmin/pro/statistics', NULL, 'schAdminProStatistics', '项目统计', 'el-icon-pie-chart', 23, 10, 1, 0);

-- 成果管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/schAdmin/res', '/schAdmin/res/list', 'schAdminRes', '成果管理', 'el-icon-medal', 3, 2, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
                                                                                                            ('schAdmin/res/list', '/schAdmin/res/list', NULL, 'schAdminResList', '成果列表', 'el-icon-trophy', 34, 1, 1, 0),
                                                                                                            ('schAdmin/res/audit', '/schAdmin/res/audit', NULL, 'schAdminResAudit', '成果审核', 'el-icon-document-checked', 34, 2, 1, 0),
                                                                                                            ('schAdmin/res/statistics', '/schAdmin/res/statistics', NULL, 'schAdminResStatistics', '成果统计', 'el-icon-s-data', 34, 3, 1, 0);

-- 通知管理
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('schAdmin/notice/list', '/schAdmin/notice/list', NULL, 'schAdminNotice', '通知管理', 'el-icon-bell', 3, 3, 1, 0);

-- ============================================
-- 上级科研部门子菜单 (parent_id = 4)
-- ============================================

-- 项目审批管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/superAdmin/pro', '/superAdmin/pro/list', 'superAdminPro', '项目管理', 'el-icon-folder-opened', 4, 1, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
                                                                                                            ('superAdmin/pro/list', '/superAdmin/pro/list', NULL, 'superAdminProList', '项目列表', 'el-icon-tickets', 39, 1, 1, 0),
                                                                                                            ('superAdmin/pro/audit', '/superAdmin/pro/audit', NULL, 'superAdminProAudit', '立项审批', 'el-icon-edit-outline', 39, 2, 1, 0),
                                                                                                            ('superAdmin/pro/conclusion', '/superAdmin/pro/conclusion', NULL, 'superAdminProConclusion', '结题审批', 'el-icon-circle-check', 39, 3, 1, 0),
                                                                                                            ('superAdmin/pro/conclusionManage', '/superAdmin/pro/conclusionManage', NULL, 'superAdminProConclusionManage', '结题管理', 'el-icon-document-checked', 39, 4, 1, 0),
                                                                                                            ('superAdmin/pro/defense', '/superAdmin/pro/defense', NULL, 'superAdminProDefense', '答辩管理', 'el-icon-microphone', 39, 5, 1, 0),
                                                                                                            ('superAdmin/pro/defenseManage', '/superAdmin/pro/defenseManage', NULL, 'superAdminProDefenseManage', '答辩安排', 'el-icon-finished', 39, 6, 1, 0),
                                                                                                            ('superAdmin/pro/extensionAudit', '/superAdmin/pro/extensionAudit', NULL, 'superAdminProExtensionAudit', '延期审批', 'el-icon-time', 39, 7, 1, 0),
                                                                                                            ('superAdmin/pro/statistics', '/superAdmin/pro/statistics', NULL, 'superAdminProStatistics', '项目统计', 'el-icon-pie-chart', 39, 8, 1, 0);

-- 成果管理（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/superAdmin/res', '/superAdmin/res/list', 'superAdminRes', '成果管理', 'el-icon-medal', 4, 2, 0, 0);

INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
                                                                                                            ('superAdmin/res/list', '/superAdmin/res/list', NULL, 'superAdminResList', '成果列表', 'el-icon-trophy', 48, 1, 1, 0),
                                                                                                            ('superAdmin/res/audit', '/superAdmin/res/audit', NULL, 'superAdminResAudit', '成果审批', 'el-icon-document-checked', 48, 2, 1, 0);

-- 统计分析（二级菜单）
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    (NULL, '/superAdmin/statistics', '/superAdmin/pro/statistics', 'superAdminStatistics', '统计分析', 'el-icon-s-data', 4, 3, 0, 0);

-- 学校管理
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('superAdmin/school/list', '/superAdmin/school/list', NULL, 'superAdminSchool', '学校管理', 'el-icon-office-building', 4, 4, 1, 0);

-- 通知管理
INSERT INTO menu (component, path, redirect, name, title, icon, parent_id, sort_order, is_leaf, hidden) VALUES
    ('superAdmin/notice/list', '/superAdmin/notice/list', NULL, 'superAdminNotice', '通知管理', 'el-icon-bell', 4, 5, 1, 0);

-- ============================================
-- 角色菜单关联权限分配
-- ============================================

-- 1. 系统管理员（role_id=1）：拥有所有菜单权限
INSERT INTO role_menu (role_id, menu_id) SELECT 1, menu_id FROM menu;

-- 2. 教师（role_id=4）：拥有教师科研管理菜单权限
-- 包含：一级菜单本身 + 所有二级菜单 + 所有三级菜单
INSERT INTO role_menu (role_id, menu_id)
SELECT 4, menu_id FROM menu
WHERE menu_id = 2
   OR parent_id = 2
   OR parent_id IN (SELECT menu_id FROM menu WHERE parent_id = 2);

-- 3. 学校科研管理员（role_id=3）：拥有学校科研部门菜单权限
-- 包含：一级菜单本身 + 所有二级菜单 + 所有三级菜单
INSERT INTO role_menu (role_id, menu_id)
SELECT 3, menu_id FROM menu
WHERE menu_id = 3
   OR parent_id = 3
   OR parent_id IN (SELECT menu_id FROM menu WHERE parent_id = 3);

-- 4. 上级科研管理员（role_id=2）：拥有上级科研部门菜单权限
-- 包含：一级菜单本身 + 所有二级菜单 + 所有三级菜单
INSERT INTO role_menu (role_id, menu_id)
SELECT 2, menu_id FROM menu
WHERE menu_id = 4
   OR parent_id = 4
   OR parent_id IN (SELECT menu_id FROM menu WHERE parent_id = 4);