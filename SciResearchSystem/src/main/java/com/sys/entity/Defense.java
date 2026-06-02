package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;

import java.io.Serializable;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

/**
 * 结题答辩实体类
 * 用于存储结题答辩安排、专家组信息和答辩结果
 */
@TableName("defense")
public class Defense implements Serializable {

    private static final long serialVersionUID = 1L;

    /**
     * 答辩ID
     */
    @TableId(value = "defense_id", type = IdType.AUTO)
    private Integer defenseId;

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
     * 答辩日期
     */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @TableField("defense_date")
    private LocalDate defenseDate;

    /**
     * 答辩时间
     */
    @JsonFormat(pattern = "HH:mm")
    @TableField("defense_time")
    private LocalTime defenseTime;

    /**
     * 答辩地点
     */
    @TableField("defense_location")
    private String defenseLocation;

    /**
     * 答辩委员会成员
     */
    @TableField("defense_committee")
    private String defenseCommittee;

    /**
     * 答辩须知
     */
    @TableField("defense_notice")
    private String defenseNotice;

    /**
     * 答辩结果
     */
    @TableField("defense_result")
    private String defenseResult;

    /**
     * 答辩评语
     */
    @TableField("defense_comment")
    private String defenseComment;

    /**
     * 发布人ID
     */
    @TableField("publisher_id")
    private Integer publisherId;

    /**
     * 发布时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("publish_time")
    private LocalDateTime publishTime;

    /**
     * 更新时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("update_time")
    private LocalDateTime updateTime;

    /**
     * 删除标志
     */
    @TableField("deleted")
    private Integer deleted;

    public Integer getDefenseId() {
        return defenseId;
    }

    public void setDefenseId(Integer defenseId) {
        this.defenseId = defenseId;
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

    public LocalDate getDefenseDate() {
        return defenseDate;
    }

    public void setDefenseDate(LocalDate defenseDate) {
        this.defenseDate = defenseDate;
    }

    public LocalTime getDefenseTime() {
        return defenseTime;
    }

    public void setDefenseTime(LocalTime defenseTime) {
        this.defenseTime = defenseTime;
    }

    public String getDefenseLocation() {
        return defenseLocation;
    }

    public void setDefenseLocation(String defenseLocation) {
        this.defenseLocation = defenseLocation;
    }

    public String getDefenseCommittee() {
        return defenseCommittee;
    }

    public void setDefenseCommittee(String defenseCommittee) {
        this.defenseCommittee = defenseCommittee;
    }

    public String getDefenseNotice() {
        return defenseNotice;
    }

    public void setDefenseNotice(String defenseNotice) {
        this.defenseNotice = defenseNotice;
    }

    public String getDefenseResult() {
        return defenseResult;
    }

    public void setDefenseResult(String defenseResult) {
        this.defenseResult = defenseResult;
    }

    public String getDefenseComment() {
        return defenseComment;
    }

    public void setDefenseComment(String defenseComment) {
        this.defenseComment = defenseComment;
    }

    public Integer getPublisherId() {
        return publisherId;
    }

    public void setPublisherId(Integer publisherId) {
        this.publisherId = publisherId;
    }

    public LocalDateTime getPublishTime() {
        return publishTime;
    }

    public void setPublishTime(LocalDateTime publishTime) {
        this.publishTime = publishTime;
    }

    public LocalDateTime getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(LocalDateTime updateTime) {
        this.updateTime = updateTime;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }
}