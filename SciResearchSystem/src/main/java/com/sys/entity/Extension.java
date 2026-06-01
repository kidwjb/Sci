package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 延期申请实体类
 * 用于存储项目延期申请信息，包含校级和上级审批结果
 */
@Data
@TableName("extension_request")
public class Extension implements Serializable {

    private static final long serialVersionUID = 1L;

    /**
     * 延期申请ID
     */
    @TableId(value = "extension_id", type = IdType.AUTO)
    private Integer extensionId;

    /**
     * 项目ID
     */
    @TableField("pro_id")
    private Integer proId;

    /**
     * 项目名称（非数据库字段）
     */
    @TableField(exist = false)
    private String proName;

    /**
     * 申请人ID
     */
    @TableField("user_id")
    private Integer userId;

    /**
     * 所属学院ID
     */
    @TableField("user_school_id")
    private Integer userSchoolId;

    /**
     * 申请人名称（非数据库字段）
     */
    @TableField(exist = false)
    private String userName;

    /**
     * 所属学校/学院名称
     */
    private String schoolName;

    /**
     * 原结束日期
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("original_end_date")
    private LocalDateTime originalEndDate;

    /**
     * 申请延期至
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("new_end_date")
    private LocalDateTime newEndDate;

    /**
     * 延期原因
     */
    @TableField("extension_reason")
    private String extensionReason;

    /**
     * 校级审批状态ID
     */
    @TableField("school_status_id")
    private Integer schoolStatusId;

    /**
     * 校级审批状态名称
     */
    private String schoolStatusName;

    /**
     * 校级审核意见
     */
    @TableField("school_audit_comment")
    private String schoolAuditComment;

    /**
     * 校级审核时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("school_audit_time")
    private LocalDateTime schoolAuditTime;

    /**
     * 上级审批状态ID
     */
    @TableField("superior_status_id")
    private Integer superiorStatusId;

    /**
     * 上级审批状态名称
     */
    private String superiorStatusName;

    /**
     * 上级审核意见
     */
    @TableField("superior_audit_comment")
    private String superiorAuditComment;

    /**
     * 上级审核时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("superior_audit_time")
    private LocalDateTime superiorAuditTime;

    /**
     * 申请时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("apply_time")
    private LocalDateTime applyTime;

    /**
     * 创建时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("update_time")
    private LocalDateTime createTime;

    /**
     * 更新时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("update_time")
    private LocalDateTime updateTime;
}