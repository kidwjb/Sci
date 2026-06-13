package com.sys.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.sys.entity.Extension;
import org.apache.ibatis.annotations.Mapper;

/**
 * 延期申请Mapper接口
 */
@Mapper
public interface ExtensionMapper extends BaseMapper<Extension> {

    String getSchoolNameByProId(Integer proId);

    String getUserNameByProId(Integer proId);

    String getProNameByProId(Integer proId);

    String getStatusNameByStatusId(Integer statusId);

    String getProposalUrlByProId(Integer proId);

    String getMidtermReportUrlByProId(Integer proId);

    String getEndfileUrlByProId(Integer proId);
}