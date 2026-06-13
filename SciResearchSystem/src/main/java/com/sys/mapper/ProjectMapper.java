package com.sys.mapper;

import com.sys.entity.Project;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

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

    // ===== 上级部门统计接口 =====

    /** 各学校项目统计（柱状图） */
    public List<Map<String, Object>> getSchoolProjectCount();

    /** 项目层次分布（饼图） */
    public List<Map<String, Object>> getProLevelDistribution();

    /** 近6个月项目申报趋势（折线图） */
    public List<Map<String, Object>> getProSubmitTrend();

    /** 按项目类别统计预算与实际经费（分组柱状图） */
    public List<Map<String, Object>> getProCategoryBudget();

    /** 按用户ID查询用户名 */
    String getUserNameById(Integer userId);
}