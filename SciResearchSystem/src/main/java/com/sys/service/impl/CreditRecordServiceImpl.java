package com.sys.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.sys.entity.CreditRecord;
import com.sys.mapper.CreditRecordMapper;
import com.sys.service.ICreditRecordService;
import org.springframework.stereotype.Service;

/**
 * 信用记录Service实现类
 */
@Service
public class CreditRecordServiceImpl extends ServiceImpl<CreditRecordMapper, CreditRecord> implements ICreditRecordService {

}