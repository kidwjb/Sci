package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Status;
import com.sys.mapper.StatusMapper;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.web.bind.annotation.*;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Api(tags = {"状态接口"})
@RestController
@RequestMapping("/status")
public class StatusController {
    @Resource
    StatusMapper statusMapper;

    @ApiOperation("返回所有项目状态")
    @GetMapping("/allPro")
    public Result<List<Status>> getAllProStatus(){
        List<Status> allProStatus = statusMapper.getAllProStatus();
        return Result.success(allProStatus);
    }

    @ApiOperation("返回除草稿外的项目状态")
    @GetMapping("/proExceptDraft")
    public Result<List<Status>> getProStatusExceptDraft(){
        List<Status> proStatusExceptDraft = statusMapper.getProStatusExceptDraft();
        return Result.success(proStatusExceptDraft);
    }

    @ApiOperation("返回所有成果状态")
    @GetMapping("/allRes")
    public Result<List<Status>> getAllResStatus(){
        List<Status> allResStatus = statusMapper.getAllResStatus();
        return Result.success(allResStatus);
    }

    @ApiOperation("返回除草稿外的成果状态")
    @GetMapping("/resExceptDraft")
    public Result<List<Status>> getResStatusExceptDraft(){
        List<Status> resStatusExceptDraft = statusMapper.getResStatusExceptDraft();
        return Result.success(resStatusExceptDraft);
    }

    @ApiOperation("状态列表(分页)")
    @GetMapping("/list")
    public Result<Map<String, Object>> getStatusList(
            @RequestParam(value = "pageNo", defaultValue = "1") Long pageNo,
            @RequestParam(value = "pageSize", defaultValue = "10") Long pageSize,
            @RequestParam(value = "statusType", required = false) String statusType) {
        Page<Status> page = new Page<>(pageNo, pageSize);
        LambdaQueryWrapper<Status> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(statusType != null && !statusType.isEmpty(), Status::getStatusType, statusType);
        statusMapper.selectPage(page, wrapper);
        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("新增状态")
    @PostMapping
    public Result<?> addStatus(@RequestBody Status status) {
        statusMapper.insert(status);
        return Result.success("新增状态成功");
    }

    @ApiOperation("修改状态")
    @PutMapping
    public Result<?> updateStatus(@RequestBody Status status) {
        statusMapper.updateById(status);
        return Result.success("修改状态成功");
    }

    @ApiOperation("删除状态")
    @DeleteMapping("/{id}")
    public Result<?> deleteStatus(@PathVariable("id") Integer statusId) {
        statusMapper.deleteById(statusId);
        return Result.success("删除状态成功");
    }
}