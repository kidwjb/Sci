package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 中期检查实体类
 * 用于存储项目中期检查报告、检查结果和审核意见
 */
@TableName("midterm_check")
public class MidtermCheck implements Serializable {

    private static final long serialVersionUID = 1L;

    /**
     * 中期检查ID
     */
    @TableId(value = "check_id", type = IdType.AUTO)
    private Integer checkId;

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
     * 项目负责人ID
     */
    @TableField("user_id")
    private Integer userId;

    /**
     * 所属学院ID
     */
    @TableField("user_school_id")
    private Integer userSchoolId;

    /**
     * 项目负责人名称（非数据库字段）
     */
    @TableField(exist = false)
    private String userName;

    /**
     * 所属学院名称（非数据库字段）
     */
    @TableField(exist = false)
    private String schoolName;

    /**
     * 中期检查报告内容
     */
    @TableField("check_report")
    private String checkReport;

    /**
     * 检查结果（通过/不通过）
     */
    @TableField("check_result")
    private String checkResult;

    /**
     * 检查日期
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("check_date")
    private LocalDateTime checkDate;

    /**
     * 学院审核人ID
     */
    @TableField("school_auditor_id")
    private Integer schoolAuditorId;

    /**
     * 学院审核意见
     */
    @TableField("school_audit_comment")
    private String schoolAuditComment;

    /**
     * 学院审核时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("school_audit_time")
    private LocalDateTime schoolAuditTime;

    /**
     * 上级审核人ID
     */
    @TableField("superior_auditor_id")
    private Integer superiorAuditorId;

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

    public Integer getCheckId() {
        return checkId;
    }

    public void setCheckId(Integer checkId) {
        this.checkId = checkId;
    }

    public Integer getProId() {
        return proId;
    }

    public void setProId(Integer proId) {
        this.proId = proId;
    }

    public String getProName() {
        return proName;
    }

    public void setProName(String proName) {
        this.proName = proName;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getSchoolName() {
        return schoolName;
    }

    public void setSchoolName(String schoolName) {
        this.schoolName = schoolName;
    }

    public String getCheckReport() {
        return checkReport;
    }

    public void setCheckReport(String checkReport) {
        this.checkReport = checkReport;
    }

    public String getCheckResult() {
        return checkResult;
    }

    public void setCheckResult(String checkResult) {
        this.checkResult = checkResult;
    }

    public LocalDateTime getCheckDate() {
        return checkDate;
    }

    public void setCheckDate(LocalDateTime checkDate) {
        this.checkDate = checkDate;
    }

    public LocalDateTime getCreateTime() {
        return createTime;
    }

    public void setCreateTime(LocalDateTime createTime) {
        this.createTime = createTime;
    }

    public LocalDateTime getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(LocalDateTime updateTime) {
        this.updateTime = updateTime;
    }
}