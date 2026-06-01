package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.MidtermCheck;
import org.apache.ibatis.annotations.Mapper;

/**
 * 中期检查Mapper接口
 */
@Mapper
public interface MidtermCheckMapper extends BaseMapper<MidtermCheck> {

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);

    String getProNameByProId(Integer proId);
}