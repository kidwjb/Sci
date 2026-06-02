package com.sys.mapper;

import com.sys.entity.Project;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * <p>
 *  Mapper 接口
 * </p>
 *
 * @author xh
 * @since 2023-04-05
 */
public interface ProjectMapper extends BaseMapper<Project> {
    public String getSchoolDescByProId(Integer proId);

    public String getChargeNameByProId(Integer proId);

    public String getProStatusDescByProId(Integer proId);

    @Select("select * from project where pro_status_id = 9")
    public List<Project> getPassedProList();

    @Select("SELECT * FROM `project` \n" +
            "WHERE pro_status_id >=4 and pro_status_id <=9")
    public List<Project> getDeclarationProList();

    @Select("SELECT results_type_desc FROM results_type WHERE results_type_id = (SELECT results_type_id FROM project WHERE pro_id = #{proId})")
    String getResultsTypeDescByProId(Integer proId);
}