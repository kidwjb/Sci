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
 * 信用记录实体类
 * 用于存储项目违约记录和科研信用扣分信息
 */
@Data
@TableName("credit_score")
public class CreditRecord implements Serializable {

    private static final long serialVersionUID = 1L;

    @TableId(value = "credit_id", type = IdType.AUTO)
    private Integer creditId;

    @TableField("user_id")
    private Integer userId;

    @TableField(exist = false)
    private String userName;

    @TableField("user_school_id")
    private Integer userSchoolId;

    @TableField("credit_type")
    private String creditType;

    @TableField("credit_score")
    private Integer creditScore;

    @TableField("current_score")
    private Integer currentScore;

    @TableField("credit_reason")
    private String creditReason;

    @TableField("related_pro_id")
    private Integer relatedProId;

    @TableField(exist = false)
    private String proName;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @TableField("operate_time")
    private LocalDateTime operateTime;

    @TableField("deleted")
    private Integer deleted;
}