package com.sys.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.sys.entity.Defense;

/**
 * 结题答辩Service接口
 */
public interface IDefenseService extends IService<Defense> {

    String getProNameByProId(Integer proId);

    String getPublisherNameById(Integer publisherId);

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);
}