package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Extension;
import com.sys.mapper.ExtensionMapper;
import com.sys.mapper.ProjectMapper;
import com.sys.service.IExtensionService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 延期申请Controller
 */
@Api(tags = {"延期申请接口"})
@RestController
@RequestMapping("/extension")
public class ExtensionController {

    @Autowired
    private IExtensionService extensionService;

    @Autowired
    private ExtensionMapper extensionMapper;

    @Autowired
    private ProjectMapper projectMapper;

    @ApiOperation("分页查询延期申请列表(上级审批)")
    @GetMapping("/list")
    public Result<Map<String, Object>> getExtensionList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "userName", required = false) String userName,
            @RequestParam(value = "statusId", required = false) Integer statusId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        QueryWrapper<Extension> wrapper = new QueryWrapper<>();
        // proName/userName 不在 extension_request 表中，用子查询过滤
        if (StringUtils.hasLength(proName)) {
            wrapper.apply("pro_id IN (SELECT pro_id FROM project WHERE pro_name LIKE CONCAT('%',{0},'%'))", proName);
        }
        if (StringUtils.hasLength(userName)) {
            wrapper.apply("user_id IN (SELECT user_id FROM user WHERE username LIKE CONCAT('%',{0},'%'))", userName);
        }
        wrapper.eq(statusId != null, "extension_status_id", statusId);
        wrapper.orderByDesc("apply_time");

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        fillExtensionFields(page);
        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("学校延期审核列表")
    @GetMapping("/schoolList")
    public Result<Map<String, Object>> getSchoolExtensionList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "userName", required = false) String userName,
            @RequestParam(value = "statusId", required = false) Integer statusId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        QueryWrapper<Extension> wrapper = new QueryWrapper<>();
        if (StringUtils.hasLength(proName)) {
            wrapper.apply("pro_id IN (SELECT pro_id FROM project WHERE pro_name LIKE CONCAT('%',{0},'%'))", proName);
        }
        if (StringUtils.hasLength(userName)) {
            wrapper.apply("user_id IN (SELECT user_id FROM user WHERE username LIKE CONCAT('%',{0},'%'))", userName);
        }
        wrapper.eq(statusId != null, "extension_status_id", statusId);
        wrapper.orderByDesc("apply_time");

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        fillExtensionFields(page);
        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("科研人员延期申请列表")
    @GetMapping("/sciList")
    public Result<Map<String, Object>> getSciExtensionList(
            @RequestParam(value = "userId", required = false) Integer userId,
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "statusId", required = false) Integer statusId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        QueryWrapper<Extension> wrapper = new QueryWrapper<>();
        wrapper.eq(userId != null, "user_id", userId);
        if (StringUtils.hasLength(proName)) {
            wrapper.apply("pro_id IN (SELECT pro_id FROM project WHERE pro_name LIKE CONCAT('%',{0},'%'))", proName);
        }
        wrapper.eq(statusId != null, "extension_status_id", statusId);
        wrapper.orderByDesc("apply_time");

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        fillExtensionFields(page);

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    /**
     * 批量填充延期记录的关联字段（项目名、申请人、学院、状态名）
     */
    private void fillExtensionFields(Page<Extension> page) {
        page.getRecords().forEach(extension -> {
            if (extension.getProName() == null) {
                extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
            }
            if (extension.getUserName() == null) {
                extension.setUserName(extensionMapper.getUserNameByProId(extension.getProId()));
            }
            if (extension.getSchoolName() == null) {
                extension.setSchoolName(extensionMapper.getSchoolNameByProId(extension.getProId()));
            }
            if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
                extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
            }
        });
    }

    @ApiOperation("上级审核延期申请")
    @PostMapping("/superiorAudit")
    public Result<?> superiorAudit(@RequestBody Extension extension) {
        extension.setSuperiorAuditTime(LocalDateTime.now());
        extensionService.updateById(extension);
        return Result.success("审核成功");
    }

    @ApiOperation("根据项目ID查询延期申请")
    @GetMapping("/byPro/{proId}")
    public Result<Map<String, Object>> getExtensionByProId(@PathVariable("proId") Integer proId) {
        QueryWrapper<Extension> wrapper = new QueryWrapper<>();
        wrapper.eq("pro_id", proId);
        Extension extension = extensionService.getOne(wrapper);
        if (extension != null) {
            fillDetailFields(extension);
            Map<String, Object> result = buildExtensionDetailMap(extension);
            return Result.success(result);
        }
        return Result.success(null);
    }

    @ApiOperation("根据ID查询延期详情")
    @GetMapping("/{id}")
    public Result<Map<String, Object>> getExtensionById(@PathVariable("id") Integer extensionId) {
        Extension extension = extensionService.getById(extensionId);
        if (extension != null) {
            fillDetailFields(extension);
            Map<String, Object> result = buildExtensionDetailMap(extension);
            return Result.success(result);
        }
        return Result.success(null);
    }

    /**
     * 构建延期详情返回Map，包含实体字段和审核历史
     */
    private Map<String, Object> buildExtensionDetailMap(Extension extension) {
        Map<String, Object> result = new HashMap<>();
        result.put("extensionId", extension.getExtensionId());
        result.put("proId", extension.getProId());
        result.put("proName", extension.getProName());
        result.put("userId", extension.getUserId());
        result.put("userSchoolId", extension.getUserSchoolId());
        result.put("userName", extension.getUserName());
        result.put("schoolName", extension.getSchoolName());
        result.put("statusName", extension.getStatusName());
        result.put("proProposalUrl", extension.getProProposalUrl());
        result.put("interInspectUrl", extension.getInterInspectUrl());
        result.put("proEndfileUrl", extension.getProEndfileUrl());
        result.put("originalEndDate", extension.getOriginalEndDate());
        result.put("newEndDate", extension.getNewEndDate());
        result.put("extensionReason", extension.getExtensionReason());
        result.put("extensionStatusId", extension.getExtensionStatusId());
        result.put("schoolAuditComment", extension.getSchoolAuditComment());
        result.put("schoolAuditTime", extension.getSchoolAuditTime());
        result.put("schoolAuditorId", extension.getSchoolAuditorId());
        result.put("superiorAuditComment", extension.getSuperiorAuditComment());
        result.put("superiorAuditTime", extension.getSuperiorAuditTime());
        result.put("superiorAuditorId", extension.getSuperiorAuditorId());
        result.put("applyTime", extension.getApplyTime());
        result.put("updateTime", extension.getUpdateTime());
        result.put("auditHistory", buildExtensionAuditHistory(extension));
        return result;
    }

    /**
     * 拼装延期审核历史时间线
     */
    private List<Map<String, String>> buildExtensionAuditHistory(Extension e) {
        List<Map<String, String>> list = new ArrayList<>();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

        // 1. 提交延期申请
        Map<String, String> submit = new HashMap<>();
        submit.put("auditTime", e.getApplyTime() != null ? e.getApplyTime().format(fmt) : "");
        submit.put("auditType", "extension_submit");
        submit.put("auditorName", e.getUserName() != null ? e.getUserName() : "申请人");
        submit.put("auditOpinion", "延期原因：" + (e.getExtensionReason() != null ? e.getExtensionReason() : "无"));
        list.add(submit);

        // 2. 学校审核
        if (e.getSchoolAuditTime() != null) {
            Map<String, String> school = new HashMap<>();
            school.put("auditTime", e.getSchoolAuditTime().format(fmt));
            school.put("auditType", "school_audit");
            if (e.getSchoolAuditorId() != null) {
                school.put("auditorName", projectMapper.getUserNameById(e.getSchoolAuditorId()));
            } else {
                school.put("auditorName", "学校管理员");
            }
            school.put("auditOpinion", e.getSchoolAuditComment() != null ? e.getSchoolAuditComment() : "同意延期申请");
            list.add(school);
        }

        // 3. 上级审核
        if (e.getSuperiorAuditTime() != null) {
            Map<String, String> superior = new HashMap<>();
            superior.put("auditTime", e.getSuperiorAuditTime().format(fmt));
            superior.put("auditType", "superior_audit");
            if (e.getSuperiorAuditorId() != null) {
                superior.put("auditorName", projectMapper.getUserNameById(e.getSuperiorAuditorId()));
            } else {
                superior.put("auditorName", "上级管理员");
            }
            superior.put("auditOpinion", e.getSuperiorAuditComment() != null ? e.getSuperiorAuditComment() : "审核已完成");
            list.add(superior);
        }

        return list;
    }

    /**
     * 填充延期详情关联字段（项目名、申请人、学院、状态名、项目文件URL）
     */
    private void fillDetailFields(Extension extension) {
        if (extension.getProName() == null) {
            extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
        }
        if (extension.getUserName() == null) {
            extension.setUserName(extensionMapper.getUserNameByProId(extension.getProId()));
        }
        if (extension.getSchoolName() == null) {
            extension.setSchoolName(extensionMapper.getSchoolNameByProId(extension.getProId()));
        }
        if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
            extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
        }
        if (extension.getProProposalUrl() == null) {
            extension.setProProposalUrl(extensionMapper.getProposalUrlByProId(extension.getProId()));
        }
        if (extension.getInterInspectUrl() == null) {
            extension.setInterInspectUrl(extensionMapper.getMidtermReportUrlByProId(extension.getProId()));
        }
        if (extension.getProEndfileUrl() == null) {
            extension.setProEndfileUrl(extensionMapper.getEndfileUrlByProId(extension.getProId()));
        }
    }

    @ApiOperation("新增延期申请")
    @PostMapping
    public Result<?> addExtension(@RequestBody Extension extension) {
        extension.setApplyTime(LocalDateTime.now());
        extensionService.save(extension);
        return Result.success("添加成功");
    }

    @ApiOperation("修改延期申请")
    @PutMapping
    public Result<?> updateExtension(@RequestBody Extension extension) {
        extensionService.updateById(extension);
        return Result.success("修改成功");
    }

    @ApiOperation("删除延期申请")
    @DeleteMapping("/{id}")
    public Result<?> deleteExtension(@PathVariable("id") Integer extensionId) {
        extensionService.removeById(extensionId);
        return Result.success("删除成功");
    }

    @ApiOperation("学校审核延期申请")
    @PostMapping("/schoolAudit")
    public Result<?> schoolAudit(@RequestBody Extension extension) {
        extension.setSchoolAuditTime(LocalDateTime.now());
        extensionService.updateById(extension);
        return Result.success("审核成功");
    }
}