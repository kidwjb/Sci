package com.sys.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.sys.entity.Defense;
import com.sys.mapper.DefenseMapper;
import com.sys.service.IDefenseService;
import org.springframework.stereotype.Service;

/**
 * 结题答辩Service实现类
 */
@Service
public class DefenseServiceImpl extends ServiceImpl<DefenseMapper, Defense> implements IDefenseService {

    @Override
    public String getProNameByProId(Integer proId) {
        return this.baseMapper.getProNameByProId(proId);
    }

    @Override
    public String getPublisherNameById(Integer publisherId) {
        return this.baseMapper.getPublisherNameById(publisherId);
    }

    @Override
    public String getSchoolNameByProId(Integer proId) {
        return this.baseMapper.selectSchoolNameByProId(proId);
    }

    @Override
    public String getUserNameByProId(Integer proId) {
        return this.baseMapper.selectUserNameByProId(proId);
    }
}