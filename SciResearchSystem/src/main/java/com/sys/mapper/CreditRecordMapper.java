package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.CreditRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

/**
 * 信用记录Mapper接口
 */
@Mapper
public interface CreditRecordMapper extends BaseMapper<CreditRecord> {

    @Select("SELECT username FROM user WHERE user_id = #{userId}")
    String getUserNameByUserId(Integer userId);

    @Select("SELECT pro_name FROM project WHERE pro_id = #{proId}")
    String getProNameByProId(Integer proId);
}