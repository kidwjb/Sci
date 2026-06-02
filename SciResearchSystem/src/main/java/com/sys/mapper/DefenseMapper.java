package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.Defense;
import org.apache.ibatis.annotations.Mapper;

/**
 * 结题答辩Mapper接口
 */
@Mapper
public interface DefenseMapper extends BaseMapper<Defense> {

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);

    String getProNameByProId(Integer proId);

    String getPublisherNameById(Integer publisherId);
}