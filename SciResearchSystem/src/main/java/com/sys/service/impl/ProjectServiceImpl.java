package com.sys.service.impl;

import com.sys.entity.Project;
import com.sys.mapper.ProjectMapper;
import com.sys.mapper.UserMapper;
import com.sys.service.IProjectService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.Map;

/**
 * <p>
 *  服务实现类
 * </p>
 *
 * @author xh
 * @since 2023-04-05
 */
@Service
public class ProjectServiceImpl extends ServiceImpl<ProjectMapper, Project> implements IProjectService {
    @Resource
    ProjectMapper projectMapper;

    @Resource
    UserMapper userMapper;

    @Override
    public void addPro(Project pro) {
    }

    @Override
    public void updatePro(Project pro) {
        this.baseMapper.updateById(pro);
    }

    @Override
    public Project getProById(Integer proId) {
        Project pro = this.baseMapper.selectById(proId);
        pro.setSchoolDesc(projectMapper.getSchoolDescByProId(proId));
        pro.setProChargeName(projectMapper.getChargeNameByProId(proId));
        pro.setStatusDesc(projectMapper.getProStatusDescByProId(proId));
        return pro;
    }

    @Override
    public void deleteProById(Integer proId) {

    }

    @Override
    public Map<String, Object> getSuperiorStatistics() {
        Map<String, Object> result = new HashMap<>();
        result.put("schoolProjectCount", projectMapper.getSchoolProjectCount());
        result.put("proLevelDistribution", projectMapper.getProLevelDistribution());
        result.put("proSubmitTrend", projectMapper.getProSubmitTrend());
        result.put("proCategoryBudget", projectMapper.getProCategoryBudget());
        return result;
    }
}