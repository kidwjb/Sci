package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Defense;
import com.sys.entity.Project;
import com.sys.service.IDefenseService;
import com.sys.service.IProjectService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 结题答辩Controller
 */
@Api(tags = {"答辩接口"})
@RestController
@RequestMapping("/defense")
public class DefenseController {

    @Autowired
    private IDefenseService defenseService;

    @Autowired
    private IProjectService projectService;

    @ApiOperation("科研人员答辩安排列表显示")
    @GetMapping("/sciList")
    public Result<Map<String, Object>> getSciDefenseList(
            @RequestParam(value = "userId") Integer userId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Project> proWrapper = new LambdaQueryWrapper<>();
        proWrapper.eq(Project::getProChargeId, userId);
        List<Project> projectList = projectService.list(proWrapper);
        List<Integer> proIds = projectList.stream().map(Project::getProId).collect(Collectors.toList());

        LambdaQueryWrapper<Defense> wrapper = new LambdaQueryWrapper<>();
        if (!proIds.isEmpty()) {
            wrapper.in(Defense::getProId, proIds);
        } else {
            wrapper.eq(Defense::getDefenseId, -1);
        }
        wrapper.orderByDesc(Defense::getUpdateTime);

        Page<Defense> page = new Page<>(pageNo, pageSize);
        defenseService.page(page, wrapper);

        page.getRecords().forEach(defense -> {
            defense.setProName(defenseService.getProNameByProId(defense.getProId()));
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("答辩安排列表显示")
    @GetMapping("/list")
    public Result<Map<String, Object>> getDefenseList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "defenseDate", required = false) String defenseDate,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Defense> wrapper = new LambdaQueryWrapper<>();
        wrapper.orderByDesc(Defense::getUpdateTime);

        Page<Defense> page = new Page<>(pageNo, pageSize);
        defenseService.page(page, wrapper);

        page.getRecords().forEach(defense -> {
            if (defense.getProName() == null) {
                defense.setProName(defenseService.getProNameByProId(defense.getProId()));
            }
            if (defense.getPublisherName() == null && defense.getPublisherId() != null) {
                defense.setPublisherName(defenseService.getPublisherNameById(defense.getPublisherId()));
            }
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("根据答辩ID查询")
    @GetMapping("/{id}")
    public Result<Defense> getDefenseById(@PathVariable("id") Integer defenseId) {
        Defense defense = defenseService.getById(defenseId);
        if (defense != null && defense.getProName() == null) {
            defense.setProName(defenseService.getProNameByProId(defense.getProId()));
        }
        return Result.success(defense);
    }

    @ApiOperation("新增答辩安排")
    @PostMapping("/add")
    public Result<?> addDefense(@RequestBody Defense defense) {
        defenseService.save(defense);
        return Result.success("新增答辩安排成功");
    }

    @ApiOperation("修改答辩安排")
    @PutMapping("/update")
    public Result<?> updateDefense(@RequestBody Defense defense) {
        defenseService.updateById(defense);
        return Result.success("修改答辩安排成功");
    }

    @ApiOperation("删除答辩安排")
    @DeleteMapping("/{id}")
    public Result<?> deleteDefense(@PathVariable("id") Integer defenseId) {
        defenseService.removeById(defenseId);
        return Result.success("删除答辩安排成功");
    }

    @ApiOperation("录入答辩结果")
    @PutMapping("/result")
    public Result<?> addDefenseResult(@RequestBody Defense defense) {
        Defense existing = defenseService.getById(defense.getDefenseId());
        if (existing != null) {
            if (defense.getDefenseResult() != null) {
                existing.setDefenseResult(defense.getDefenseResult());
            }
            if (defense.getDefenseComment() != null) {
                existing.setDefenseComment(defense.getDefenseComment());
            }
            defenseService.updateById(existing);
        }
        return Result.success("录入答辩结果成功");
    }
}