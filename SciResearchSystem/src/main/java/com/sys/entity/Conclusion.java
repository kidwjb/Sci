package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 结题意见实体类
 * 用于存储项目结题意见和结论
 */
@TableName("conclusion_opinion")
public class Conclusion implements Serializable {

    private static final long serialVersionUID = 1L;

    /**
     * 意见ID
     */
    @TableId(value = "opinion_id", type = IdType.AUTO)
    private Integer conclusionId;

    /**
     * 项目ID
     */
    @TableField("pro_id")
    private Integer proId;

    /**
     * 用户ID
     */
    @TableField("user_id")
    private Integer userId;

    /**
     * 学院ID
     */
    @TableField("user_school_id")
    private Integer userSchoolId;

    /**
     * 评分
     */
    @TableField("conclusion_score")
    private Integer conclusionScore;

    /**
     * 审核人ID
     */
    @TableField("auditor_id")
    private Integer auditorId;

    /**
     * 审核时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("audit_time")
    private LocalDateTime auditTime;

    /**
     * 项目名称（非数据库字段）
     */
    @TableField(exist = false)
    private String proName;

    /**
     * 所属学院名称（非数据库字段）
     */
    @TableField(exist = false)
    private String schoolName;

    /**
     * 负责人名称（非数据库字段）
     */
    @TableField(exist = false)
    private String userName;

    /**
     * 意见类型（如：上级意见、最终意见）
     */
    private String conclusionType;

    /**
     * 结题结论（优秀/良好/合格/不合格）
     */
    private String conclusionResult;

    /**
     * 结题意见（对应数据库conclusion_content字段）
     */
    @TableField("conclusion_content")
    private String conclusionOpinion;

    /**
     * 结题状态（已结项/未结项，非数据库字段）
     */
    @TableField(exist = false)
    private String conclusionStatus;

    /**
     * 结题日期（非数据库字段）
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField(exist = false)
    private LocalDateTime conclusionDate;

    /**
     * 创建时间（非数据库字段，使用update_time）
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField(value = "update_time", exist = false)
    private LocalDateTime createTime;

    /**
     * 更新时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("update_time")
    private LocalDateTime updateTime;

    public Integer getConclusionId() {
        return conclusionId;
    }

    public void setConclusionId(Integer conclusionId) {
        this.conclusionId = conclusionId;
    }

    public Integer getProId() {
        return proId;
    }

    public void setProId(Integer proId) {
        this.proId = proId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getUserSchoolId() {
        return userSchoolId;
    }

    public void setUserSchoolId(Integer userSchoolId) {
        this.userSchoolId = userSchoolId;
    }

    public Integer getConclusionScore() {
        return conclusionScore;
    }

    public void setConclusionScore(Integer conclusionScore) {
        this.conclusionScore = conclusionScore;
    }

    public Integer getAuditorId() {
        return auditorId;
    }

    public void setAuditorId(Integer auditorId) {
        this.auditorId = auditorId;
    }

    public LocalDateTime getAuditTime() {
        return auditTime;
    }

    public void setAuditTime(LocalDateTime auditTime) {
        this.auditTime = auditTime;
    }

    public String getProName() {
        return proName;
    }

    public void setProName(String proName) {
        this.proName = proName;
    }

    public String getSchoolName() {
        return schoolName;
    }

    public void setSchoolName(String schoolName) {
        this.schoolName = schoolName;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getConclusionType() {
        return conclusionType;
    }

    public void setConclusionType(String conclusionType) {
        this.conclusionType = conclusionType;
    }

    public String getConclusionResult() {
        return conclusionResult;
    }

    public void setConclusionResult(String conclusionResult) {
        this.conclusionResult = conclusionResult;
    }

    public String getConclusionOpinion() {
        return conclusionOpinion;
    }

    public void setConclusionOpinion(String conclusionOpinion) {
        this.conclusionOpinion = conclusionOpinion;
    }

    public String getConclusionStatus() {
        return conclusionStatus;
    }

    public void setConclusionStatus(String conclusionStatus) {
        this.conclusionStatus = conclusionStatus;
    }

    public LocalDateTime getConclusionDate() {
        return conclusionDate;
    }

    public void setConclusionDate(LocalDateTime conclusionDate) {
        this.conclusionDate = conclusionDate;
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