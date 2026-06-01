package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;

import java.io.Serializable;
import java.time.LocalDateTime;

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
     * 答辩时间
     */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm")
    @TableField("defense_time")
    private LocalDateTime defenseTime;

    /**
     * 答辩地点
     */
    @TableField("defense_location")
    private String defenseLocation;

    /**
     * 答辩委员会成员
     */
    @TableField("defense_committee")
    private String expertGroup;

    /**
     * 答辩须知
     */
    @TableField("defense_notice")
    private String defenseNotice;

    /**
     * 答辩结果（通过/不通过）
     */
    @TableField("defense_result")
    private String defenseResult;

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

    public LocalDateTime getDefenseTime() {
        return defenseTime;
    }

    public void setDefenseTime(LocalDateTime defenseTime) {
        this.defenseTime = defenseTime;
    }

    public String getDefenseLocation() {
        return defenseLocation;
    }

    public void setDefenseLocation(String defenseLocation) {
        this.defenseLocation = defenseLocation;
    }

    public String getExpertGroup() {
        return expertGroup;
    }

    public void setExpertGroup(String expertGroup) {
        this.expertGroup = expertGroup;
    }

    public String getDefenseResult() {
        return defenseResult;
    }

    public void setDefenseResult(String defenseResult) {
        this.defenseResult = defenseResult;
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