package com.sys.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.sys.entity.Extension;
import com.sys.mapper.ExtensionMapper;
import com.sys.service.IExtensionService;
import org.springframework.stereotype.Service;

/**
 * 延期申请Service实现类
 */
@Service
public class ExtensionServiceImpl extends ServiceImpl<ExtensionMapper, Extension> implements IExtensionService {

}