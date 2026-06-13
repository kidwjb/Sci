package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.io.Serializable;
import java.sql.Date;
import java.time.LocalDateTime;

/**
 * 延期申请实体类
 */
@Data
@TableName("extension_request")
public class Extension implements Serializable {

    private static final long serialVersionUID = 1L;

    @TableId(value = "extension_id", type = IdType.AUTO)
    private Integer extensionId;

    @TableField("pro_id")
    private Integer proId;

    @TableField(exist = false)
    private String proName;

    @TableField("user_id")
    private Integer userId;

    @TableField("user_school_id")
    private Integer userSchoolId;

    @TableField(exist = false)
    private String userName;

    @TableField(exist = false)
    private String schoolName;

    @TableField(exist = false)
    private String statusName;

    @TableField(exist = false)
    private String proProposalUrl;

    @TableField(exist = false)
    private String interInspectUrl;

    @TableField(exist = false)
    private String proEndfileUrl;

    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("original_end_date")
    private Date originalEndDate;

    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("new_end_date")
    private Date newEndDate;

    @TableField("extension_reason")
    private String extensionReason;

    @TableField("extension_status_id")
    private Integer extensionStatusId;

    @TableField("school_audit_comment")
    private String schoolAuditComment;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("school_audit_time")
    private LocalDateTime schoolAuditTime;

    @TableField("school_auditor_id")
    private Integer schoolAuditorId;

    @TableField("superior_audit_comment")
    private String superiorAuditComment;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("superior_audit_time")
    private LocalDateTime superiorAuditTime;

    @TableField("superior_auditor_id")
    private Integer superiorAuditorId;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("apply_time")
    private LocalDateTime applyTime;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("update_time")
    private LocalDateTime updateTime;
}