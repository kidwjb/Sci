package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.common.utils.ExcelUtil;
import com.sys.entity.Defense;
import com.sys.entity.Project;
import com.sys.service.IDefenseService;
import com.sys.service.IProjectService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.*;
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
            defense.setSchoolName(defenseService.getSchoolNameByProId(defense.getProId()));
            defense.setProLeader(defenseService.getUserNameByProId(defense.getProId()));
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("答辩安排列表显示（支持高级筛选）")
    @GetMapping("/list")
    public Result<Map<String, Object>> getDefenseList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "schoolId", required = false) Integer schoolId,
            @RequestParam(value = "defenseDate", required = false) String defenseDate,
            @RequestParam(value = "defenseStatus", required = false) String defenseStatus,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {

        LambdaQueryWrapper<Defense> wrapper = new LambdaQueryWrapper<>();

        // 1. 项目名称模糊筛选：先查匹配的项目ID，再过滤
        if (StringUtils.hasLength(proName)) {
            LambdaQueryWrapper<Project> proWrapper = new LambdaQueryWrapper<>();
            proWrapper.like(Project::getProName, proName);
            List<Integer> proIds = projectService.list(proWrapper).stream()
                    .map(Project::getProId).collect(Collectors.toList());
            if (!proIds.isEmpty()) {
                wrapper.in(Defense::getProId, proIds);
            } else {
                wrapper.eq(Defense::getDefenseId, -1); // 无匹配项，返回空
            }
        }

        // 2. 学院筛选：通过项目表的user_school_id关联
        if (schoolId != null) {
            LambdaQueryWrapper<Project> proWrapper = new LambdaQueryWrapper<>();
            proWrapper.eq(Project::getProSchoolId, schoolId);
            List<Integer> proIds = projectService.list(proWrapper).stream()
                    .map(Project::getProId).collect(Collectors.toList());
            if (!proIds.isEmpty()) {
                wrapper.in(Defense::getProId, proIds);
            } else {
                wrapper.eq(Defense::getDefenseId, -1);
            }
        }

        // 3. 答辩日期筛选
        if (StringUtils.hasLength(defenseDate)) {
            wrapper.eq(Defense::getDefenseDate, LocalDate.parse(defenseDate));
        }

        // 4. 答辩状态筛选（前端传 pending / published / completed）
        if (StringUtils.hasLength(defenseStatus)) {
            switch (defenseStatus) {
                case "pending":
                    // 待发布：无答辩日期或时间，且无答辩结果
                    wrapper.and(w -> w.isNull(Defense::getDefenseDate).or().isNull(Defense::getDefenseTime));
                    wrapper.and(w -> w.isNull(Defense::getDefenseResult).or().eq(Defense::getDefenseResult, ""));
                    break;
                case "published":
                    // 已发布：有答辩日期和时间，但无答辩结果
                    wrapper.isNotNull(Defense::getDefenseDate)
                           .isNotNull(Defense::getDefenseTime);
                    wrapper.and(w -> w.isNull(Defense::getDefenseResult).or().eq(Defense::getDefenseResult, ""));
                    break;
                case "completed":
                    // 已完成：有答辩结果
                    wrapper.isNotNull(Defense::getDefenseResult)
                           .ne(Defense::getDefenseResult, "");
                    break;
            }
        }

        wrapper.orderByDesc(Defense::getUpdateTime);

        Page<Defense> page = new Page<>(pageNo, pageSize);
        defenseService.page(page, wrapper);

        // 填充关联字段
        page.getRecords().forEach(defense -> {
            if (defense.getProName() == null) {
                defense.setProName(defenseService.getProNameByProId(defense.getProId()));
            }
            defense.setSchoolName(defenseService.getSchoolNameByProId(defense.getProId()));
            defense.setProLeader(defenseService.getUserNameByProId(defense.getProId()));
            if (defense.getPublisherName() == null && defense.getPublisherId() != null) {
                defense.setPublisherName(defenseService.getPublisherNameById(defense.getPublisherId()));
            }
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("根据答辩ID查询")
    @GetMapping("/{id}")
    public Result<Defense> getDefenseById(@PathVariable("id") Integer defenseId) {
        Defense defense = defenseService.getById(defenseId);
        if (defense != null) {
            if (defense.getProName() == null) {
                defense.setProName(defenseService.getProNameByProId(defense.getProId()));
            }
            defense.setSchoolName(defenseService.getSchoolNameByProId(defense.getProId()));
            defense.setProLeader(defenseService.getUserNameByProId(defense.getProId()));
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

    @ApiOperation("导出答辩数据Excel")
    @GetMapping("/exportExcel")
    public void exportExcel(HttpServletResponse response,
                            @RequestParam(value = "proName", required = false) String proName,
                            @RequestParam(value = "schoolId", required = false) Integer schoolId,
                            @RequestParam(value = "defenseDate", required = false) String defenseDate,
                            @RequestParam(value = "defenseStatus", required = false) String defenseStatus) throws IOException {

        LambdaQueryWrapper<Defense> wrapper = new LambdaQueryWrapper<>();

        if (StringUtils.hasLength(proName)) {
            LambdaQueryWrapper<Project> proWrapper = new LambdaQueryWrapper<>();
            proWrapper.like(Project::getProName, proName);
            List<Integer> proIds = projectService.list(proWrapper).stream()
                    .map(Project::getProId).collect(Collectors.toList());
            if (!proIds.isEmpty()) {
                wrapper.in(Defense::getProId, proIds);
            } else {
                wrapper.eq(Defense::getDefenseId, -1);
            }
        }
        if (schoolId != null) {
            LambdaQueryWrapper<Project> proWrapper = new LambdaQueryWrapper<>();
            proWrapper.eq(Project::getProSchoolId, schoolId);
            List<Integer> proIds = projectService.list(proWrapper).stream()
                    .map(Project::getProId).collect(Collectors.toList());
            if (!proIds.isEmpty()) {
                wrapper.in(Defense::getProId, proIds);
            } else {
                wrapper.eq(Defense::getDefenseId, -1);
            }
        }
        if (StringUtils.hasLength(defenseDate)) {
            wrapper.eq(Defense::getDefenseDate, LocalDate.parse(defenseDate));
        }
        if (StringUtils.hasLength(defenseStatus)) {
            switch (defenseStatus) {
                case "pending":
                    wrapper.and(w -> w.isNull(Defense::getDefenseDate).or().isNull(Defense::getDefenseTime));
                    wrapper.and(w -> w.isNull(Defense::getDefenseResult).or().eq(Defense::getDefenseResult, ""));
                    break;
                case "published":
                    wrapper.isNotNull(Defense::getDefenseDate).isNotNull(Defense::getDefenseTime);
                    wrapper.and(w -> w.isNull(Defense::getDefenseResult).or().eq(Defense::getDefenseResult, ""));
                    break;
                case "completed":
                    wrapper.isNotNull(Defense::getDefenseResult).ne(Defense::getDefenseResult, "");
                    break;
            }
        }
        wrapper.orderByDesc(Defense::getUpdateTime);
        List<Defense> list = defenseService.list(wrapper);

        // 填充关联信息
        list.forEach(defense -> {
            defense.setProName(defenseService.getProNameByProId(defense.getProId()));
            defense.setSchoolName(defenseService.getSchoolNameByProId(defense.getProId()));
            defense.setProLeader(defenseService.getUserNameByProId(defense.getProId()));
        });

        // 自定义表头
        List<List<String>> headList = new ArrayList<>();
        headList.add(Collections.singletonList("序号"));
        headList.add(Collections.singletonList("项目名称"));
        headList.add(Collections.singletonList("所属学院"));
        headList.add(Collections.singletonList("项目负责人"));
        headList.add(Collections.singletonList("答辩日期"));
        headList.add(Collections.singletonList("答辩时间"));
        headList.add(Collections.singletonList("答辩地点"));
        headList.add(Collections.singletonList("答辩委员会"));
        headList.add(Collections.singletonList("答辩状态"));
        headList.add(Collections.singletonList("答辩结果"));

        // 构建数据行
        List<List<Object>> dataList = new ArrayList<>();
        int index = 1;
        for (Defense d : list) {
            List<Object> row = new ArrayList<>();
            row.add(index++);
            row.add(d.getProName() != null ? d.getProName() : "");
            row.add(d.getSchoolName() != null ? d.getSchoolName() : "");
            row.add(d.getProLeader() != null ? d.getProLeader() : "");
            row.add(d.getDefenseDate() != null ? d.getDefenseDate().toString() : "待定");
            row.add(d.getDefenseTime() != null ? d.getDefenseTime().toString() : "待定");
            row.add(d.getDefenseLocation() != null ? d.getDefenseLocation() : "待定");
            row.add(d.getDefenseCommittee() != null ? d.getDefenseCommittee() : "");
            // 答辩状态
            String statusText;
            if (d.getDefenseResult() != null && !d.getDefenseResult().isEmpty()) {
                statusText = "已完成";
            } else if (d.getDefenseDate() != null && d.getDefenseTime() != null) {
                statusText = "已发布";
            } else {
                statusText = "待发布";
            }
            row.add(statusText);
            row.add(d.getDefenseResult() != null ? d.getDefenseResult() : "待答辩");
            dataList.add(row);
        }

        ExcelUtil.writeExcelWithHead("答辩安排表", response, headList, dataList);
    }
}