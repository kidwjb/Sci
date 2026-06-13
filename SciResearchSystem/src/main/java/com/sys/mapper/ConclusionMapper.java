package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.Conclusion;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

/**
 * 结题管理Mapper接口
 */
@Mapper
public interface ConclusionMapper extends BaseMapper<Conclusion> {

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);

    String getProNameByProId(Integer proId);

    /** 查询某项目的所有结题意见记录 */
    List<Conclusion> getAllOpinionsByProId(Integer proId);
}