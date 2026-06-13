package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.Defense;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

/**
 * 结题答辩Mapper接口
 */
@Mapper
public interface DefenseMapper extends BaseMapper<Defense> {

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);

    String getProNameByProId(Integer proId);

    String getPublisherNameById(Integer publisherId);

    /** 根据项目ID查询所属学院名称 */
    @Select("SELECT s.school_name FROM project p, school s WHERE p.user_school_id = s.school_id AND p.pro_id = #{proId}")
    String selectSchoolNameByProId(Integer proId);

    /** 根据项目ID查询项目负责人姓名 */
    @Select("SELECT u.username FROM project p, user u WHERE p.user_id = u.user_id AND p.pro_id = #{proId}")
    String selectUserNameByProId(Integer proId);
}