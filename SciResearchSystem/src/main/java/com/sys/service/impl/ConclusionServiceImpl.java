package com.sys.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.sys.entity.Conclusion;
import com.sys.mapper.ConclusionMapper;
import com.sys.service.IConclusionService;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

/**
 * 结题管理Service实现类
 */
@Service
public class ConclusionServiceImpl extends ServiceImpl<ConclusionMapper, Conclusion> implements IConclusionService {

    @Override
    public Conclusion getConclusionByProId(Integer proId) {
        LambdaQueryWrapper<Conclusion> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Conclusion::getProId, proId);
        Conclusion conclusion = this.getOne(wrapper);
        if (conclusion != null) {
            conclusion.setSchoolName(baseMapper.getSchoolNameByProId(proId));
            conclusion.setUserName(baseMapper.getUserNameByProId(proId));
            conclusion.setProName(baseMapper.getProNameByProId(proId));
        }
        return conclusion;
    }
}