package com.sys.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.io.Serializable;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

/**
 * 结题答辩实体类
 * 用于存储结题答辩安排、专家组信息和答辩结果
 */
@Data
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

    @TableField(exist = false)
    private String publisherName;

    /**
     * 所属学院名称（非数据库字段）
     */
    @TableField(exist = false)
    private String schoolName;

    /**
     * 项目负责人（非数据库字段）
     */
    @TableField(exist = false)
    private String proLeader;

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
}