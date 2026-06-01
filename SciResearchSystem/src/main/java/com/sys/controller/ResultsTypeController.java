package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.ResultsType;
import com.sys.service.IResultsTypeService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Api(tags = {"成果类别接口"})
@RestController
@RequestMapping("/resType")
public class ResultsTypeController {
    @Autowired
    IResultsTypeService resultsTypeService;

    @ApiOperation("返回所有成果类别")
    @GetMapping("/all")
    public Result<List<ResultsType>> getAllResultsType(){
        List<ResultsType> resultsTypeList = resultsTypeService.list();
        return Result.success(resultsTypeList);
    }

    @ApiOperation("成果类别列表(分页)")
    @GetMapping("/list")
    public Result<Map<String, Object>> getResultsTypeList(
            @RequestParam(value = "pageNo", defaultValue = "1") Long pageNo,
            @RequestParam(value = "pageSize", defaultValue = "10") Long pageSize,
            @RequestParam(value = "resultsTypeName", required = false) String resultsTypeName) {
        Page<ResultsType> page = new Page<>(pageNo, pageSize);
        LambdaQueryWrapper<ResultsType> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(resultsTypeName != null && !resultsTypeName.isEmpty(), ResultsType::getResultsTypeName, resultsTypeName);
        resultsTypeService.page(page, wrapper);
        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("新增成果类别")
    @PostMapping
    public Result<?> addResultsType(@RequestBody ResultsType resultsType) {
        resultsTypeService.save(resultsType);
        return Result.success("新增成果类别成功");
    }

    @ApiOperation("修改成果类别")
    @PutMapping
    public Result<?> updateResultsType(@RequestBody ResultsType resultsType) {
        resultsTypeService.updateById(resultsType);
        return Result.success("修改成果类别成功");
    }

    @ApiOperation("删除成果类别")
    @DeleteMapping("/{id}")
    public Result<?> deleteResultsType(@PathVariable("id") Integer resultsTypeId) {
        resultsTypeService.removeById(resultsTypeId);
        return Result.success("删除成果类别成功");
    }
}