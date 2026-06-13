package com.sys.service;

import com.sys.entity.Project;
import com.baomidou.mybatisplus.extension.service.IService;

import java.util.Map;

/**
 * <p>
 *  服务类
 * </p>
 *
 * @author xh
 * @since 2023-04-05
 */
public interface IProjectService extends IService<Project> {

    void addPro(Project pro);

    void updatePro(Project pro);

    Project getProById(Integer proId);

    void deleteProById(Integer proId);

    /** 获取上级部门数据统计（图表数据） */
    Map<String, Object> getSuperiorStatistics();
}
