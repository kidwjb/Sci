package com.sys.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.sys.entity.Conclusion;

/**
 * 结题管理Service接口
 */
public interface IConclusionService extends IService<Conclusion> {

    Conclusion getConclusionByProId(Integer proId);
}