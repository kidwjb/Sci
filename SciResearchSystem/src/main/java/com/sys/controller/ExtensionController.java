package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Extension;
import com.sys.mapper.ExtensionMapper;
import com.sys.service.IExtensionService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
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

    @ApiOperation("分页查询延期申请列表(上级审批)")
    @GetMapping("/list")
    public Result<Map<String, Object>> getExtensionList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "userName", required = false) String userName,
            @RequestParam(value = "statusId", required = false) Integer statusId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Extension> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Extension::getProName, proName);
        wrapper.like(StringUtils.hasLength(userName), Extension::getUserName, userName);
        wrapper.eq(statusId != null, Extension::getExtensionStatusId, statusId);
        wrapper.orderByDesc(Extension::getApplyTime);

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        page.getRecords().forEach(extension -> {
            if (extension.getSchoolName() == null) {
                extension.setSchoolName(extensionMapper.getSchoolNameByProId(extension.getProId()));
            }
            if (extension.getProName() == null) {
                extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
            }
            if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
                extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
            }
        });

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
        LambdaQueryWrapper<Extension> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Extension::getProName, proName);
        wrapper.like(StringUtils.hasLength(userName), Extension::getUserName, userName);
        wrapper.eq(statusId != null, Extension::getExtensionStatusId, statusId);
        wrapper.orderByDesc(Extension::getApplyTime);

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        page.getRecords().forEach(extension -> {
            if (extension.getSchoolName() == null) {
                extension.setSchoolName(extensionMapper.getSchoolNameByProId(extension.getProId()));
            }
            if (extension.getProName() == null) {
                extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
            }
            if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
                extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
            }
        });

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
        LambdaQueryWrapper<Extension> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(userId != null, Extension::getUserId, userId);
        wrapper.like(StringUtils.hasLength(proName), Extension::getProName, proName);
        wrapper.eq(statusId != null, Extension::getExtensionStatusId, statusId);
        wrapper.orderByDesc(Extension::getApplyTime);

        Page<Extension> page = new Page<>(pageNo, pageSize);
        extensionService.page(page, wrapper);

        page.getRecords().forEach(extension -> {
            if (extension.getSchoolName() == null) {
                extension.setSchoolName(extensionMapper.getSchoolNameByProId(extension.getProId()));
            }
            if (extension.getProName() == null) {
                extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
            }
            if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
                extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
            }
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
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
    public Result<Extension> getExtensionByProId(@PathVariable("proId") Integer proId) {
        LambdaQueryWrapper<Extension> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Extension::getProId, proId);
        Extension extension = extensionService.getOne(wrapper);
        if (extension != null && extension.getProName() == null) {
            extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
        }
        if (extension != null && extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
            extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
        }
        return Result.success(extension);
    }

    @ApiOperation("根据ID查询延期详情")
    @GetMapping("/{id}")
    public Result<Extension> getExtensionById(@PathVariable("id") Integer extensionId) {
        Extension extension = extensionService.getById(extensionId);
        if (extension != null) {
            extension.setProName(extensionMapper.getProNameByProId(extension.getProId()));
            if (extension.getStatusName() == null && extension.getExtensionStatusId() != null) {
                extension.setStatusName(extensionMapper.getStatusNameByStatusId(extension.getExtensionStatusId()));
            }
        }
        return Result.success(extension);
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