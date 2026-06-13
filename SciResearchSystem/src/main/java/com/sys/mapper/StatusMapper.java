package com.sys.mapper;

import com.sys.entity.Status;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * <p>
 *  Mapper 接口
 * </p>
 *
 * @author xh
 * @since 2023-04-05
 */
public interface StatusMapper extends BaseMapper<Status> {
    @Select("select * from status where status_type = 'project'")
    public List<Status> getAllProStatus();

    @Select("select * from status where status_type = 'result'")
    public List<Status> getAllResStatus();

    @Select("select * from status where status_type = 'project' and status_id != 1")
    List<Status> getProStatusExceptDraft();

    @Select("select status_desc from status where status_type = 'project' and status_id != 1")
    List<String> getProStatusDescExceptDraft();

    @Select("select * from status where status_type = 'result' and status_id != 22")
    List<Status> getResStatusExceptDraft();

    @Select("select status_desc from status where status_type = 'result' and status_id != 22")
    List<String> getResStatusDescExceptDraft();
}
