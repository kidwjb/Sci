package com.sys.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.sys.entity.CreditRecord;
import com.sys.entity.Project;
import com.sys.entity.User;
import com.sys.mapper.CreditRecordMapper;
import com.sys.mapper.ProjectMapper;
import com.sys.mapper.UserMapper;
import com.sys.service.ICreditRecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.HashMap;
import java.util.Map;

@Service
public class CreditRecordServiceImpl extends ServiceImpl<CreditRecordMapper, CreditRecord> implements ICreditRecordService {

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private ProjectMapper projectMapper;

    @Override
    public Map<String, Object> getUserCreditList(Integer userId, Long pageNo, Long pageSize) {
        LambdaQueryWrapper<CreditRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(CreditRecord::getUserId, userId);
        wrapper.eq(CreditRecord::getDeleted, 0);
        wrapper.orderByDesc(CreditRecord::getOperateTime);

        Page<CreditRecord> page = new Page<>(pageNo, pageSize);
        Page<CreditRecord> resultPage = this.page(page, wrapper);

        for (CreditRecord record : resultPage.getRecords()) {
            if (record.getUserId() != null) {
                User operator = userMapper.selectById(record.getUserId());
                if (operator != null) {
                    record.setUserName(operator.getUsername());
                }
            }
            if (record.getRelatedProId() != null) {
                Project project = projectMapper.selectById(record.getRelatedProId());
                if (project != null) {
                    record.setProName(project.getProName());
                }
            }
        }

        Map<String, Object> result = new HashMap<>();
        result.put("rows", resultPage.getRecords());
        result.put("total", resultPage.getTotal());
        return result;
    }

    @Override
    public Map<String, Object> getCurrentScore(Integer userId) {
        LambdaQueryWrapper<CreditRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(CreditRecord::getUserId, userId);
        wrapper.eq(CreditRecord::getDeleted, 0);
        wrapper.orderByDesc(CreditRecord::getOperateTime);
        wrapper.last("LIMIT 1");

        CreditRecord latestRecord = this.getOne(wrapper);

        Map<String, Object> result = new HashMap<>();
        if (latestRecord != null && latestRecord.getCurrentScore() != null) {
            result.put("currentScore", latestRecord.getCurrentScore());
        } else {
            result.put("currentScore", 100);
        }
        return result;
    }
}