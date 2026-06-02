package com.sys.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.sys.entity.CreditRecord;
import java.util.Map;

public interface ICreditRecordService extends IService<CreditRecord> {

    Map<String, Object> getUserCreditList(Integer userId, Long pageNo, Long pageSize);

    Map<String, Object> getCurrentScore(Integer userId);
}