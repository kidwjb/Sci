package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Conclusion;
import com.sys.entity.Project;
import com.sys.mapper.ConclusionMapper;
import com.sys.service.IConclusionService;
import com.sys.service.IProjectService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

/**
 * 结题管理Controller
 */
@Api(tags = {"结题接口"})
@RestController
@RequestMapping("/conclusion")
public class ConclusionController {

    @Autowired
    private IConclusionService conclusionService;

    @Autowired
    private IProjectService projectService;

    @Autowired
    private ConclusionMapper conclusionMapper;

    @ApiOperation("分页查询结题列表")
    @GetMapping("/list")
    public Result<Map<String, Object>> getConclusionList(
            @RequestParam(value = "proId", required = false) Integer proId,
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "conclusionStatus", required = false) String conclusionStatus,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Conclusion> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(proId != null, Conclusion::getProId, proId);
        wrapper.like(org.springframework.util.StringUtils.hasLength(proName), Conclusion::getProName, proName);
        wrapper.eq(org.springframework.util.StringUtils.hasLength(conclusionStatus), Conclusion::getConclusionStatus, conclusionStatus);
        wrapper.orderByDesc(Conclusion::getUpdateTime);

        Page<Conclusion> page = new Page<>(pageNo, pageSize);
        conclusionService.page(page, wrapper);

        page.getRecords().forEach(conclusion -> {
            if (conclusion.getSchoolName() == null) {
                conclusion.setSchoolName(conclusionMapper.getSchoolNameByProId(conclusion.getProId()));
            }
            if (conclusion.getUserName() == null) {
                conclusion.setUserName(conclusionMapper.getUserNameByProId(conclusion.getProId()));
            }
            if (conclusion.getProName() == null) {
                conclusion.setProName(conclusionMapper.getProNameByProId(conclusion.getProId()));
            }
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("根据项目ID查询结题信息")
    @GetMapping("/byPro/{proId}")
    public Result<Conclusion> getConclusionByProId(@PathVariable("proId") Integer proId) {
        Conclusion conclusion = conclusionService.getConclusionByProId(proId);
        return Result.success(conclusion);
    }

    @ApiOperation("添加结题意见")
    @PostMapping("/add")
    public Result<?> addConclusion(@RequestBody Conclusion conclusion) {
        conclusion.setCreateTime(LocalDateTime.now());
        conclusion.setUpdateTime(LocalDateTime.now());
        if (conclusion.getProName() == null) {
            conclusion.setProName(conclusionMapper.getProNameByProId(conclusion.getProId()));
        }
        if (conclusion.getSchoolName() == null) {
            conclusion.setSchoolName(conclusionMapper.getSchoolNameByProId(conclusion.getProId()));
        }
        if (conclusion.getUserName() == null) {
            conclusion.setUserName(conclusionMapper.getUserNameByProId(conclusion.getProId()));
        }
        conclusionService.save(conclusion);
        return Result.success("添加成功");
    }

    @ApiOperation("修改结题信息")
    @PutMapping("/update")
    public Result<?> updateConclusion(@RequestBody Conclusion conclusion) {
        conclusion.setUpdateTime(LocalDateTime.now());
        conclusionService.updateById(conclusion);
        return Result.success("修改成功");
    }

    @ApiOperation("删除结题信息")
    @DeleteMapping("/{id}")
    public Result<?> deleteConclusion(@PathVariable("id") Integer conclusionId) {
        conclusionService.removeById(conclusionId);
        return Result.success("删除成功");
    }

    @ApiOperation("正式结题")
    @PutMapping("/finalize/{proId}")
    public Result<?> finalizeProject(@PathVariable("proId") Integer proId) {
        Conclusion conclusion = conclusionService.getConclusionByProId(proId);
        if (conclusion != null) {
            conclusion.setConclusionStatus("已结项");
            conclusion.setConclusionDate(LocalDateTime.now());
            conclusion.setUpdateTime(LocalDateTime.now());
            conclusionService.updateById(conclusion);

            Project project = projectService.getProById(proId);
            if (project != null) {
                project.setProStatusId(11);
                projectService.updatePro(project);
            }
        }
        return Result.success("结题成功");
    }

    @ApiOperation("根据ID查询结题信息")
    @GetMapping("/{id}")
    public Result<Conclusion> getConclusionById(@PathVariable("id") Integer conclusionId) {
        Conclusion conclusion = conclusionService.getById(conclusionId);
        return Result.success(conclusion);
    }
}