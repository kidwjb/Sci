package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Conclusion;
import com.sys.entity.Project;
import com.sys.mapper.ConclusionMapper;
import com.sys.mapper.ProjectMapper;
import com.sys.service.IConclusionService;
import com.sys.service.IProjectService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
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

    @Autowired
    private ProjectMapper projectMapper;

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

    @ApiOperation("根据项目ID查询结题详情（含项目完整信息+结题意见）")
    @GetMapping("/detail/{proId}")
    public Result<Map<String, Object>> getConclusionDetail(@PathVariable("proId") Integer proId) {
        Map<String, Object> detail = new HashMap<>();

        // 1. 获取项目基本信息
        Project project = projectService.getProById(proId);
        if (project != null) {
            detail.put("proId", project.getProId());
            detail.put("proName", project.getProName());
            detail.put("proChargeName", projectMapper.getChargeNameByProId(proId));
            detail.put("schoolDesc", projectMapper.getSchoolDescByProId(proId));
            detail.put("statusDesc", projectMapper.getProStatusDescByProId(proId));
            detail.put("budget", project.getBudget());
            detail.put("actualFund", project.getActualFund());
            detail.put("interInspectUrl", project.getInterInspectUrl());
            detail.put("proEndfileUrl", project.getProEndfileUrl());
            detail.put("startDate", project.getStartDate());
            detail.put("endDate", project.getEndDate());
            detail.put("proLevel", project.getProLevel());
            detail.put("proCategory", project.getProCategory());
            detail.put("proSubject", project.getProSubject());
        }

        // 2. 获取结题意见信息
        Conclusion conclusion = conclusionService.getConclusionByProId(proId);
        if (conclusion != null) {
            detail.put("conclusionType", conclusion.getConclusionType());
            detail.put("conclusionResult", conclusion.getConclusionResult());
            detail.put("conclusionOpinion", conclusion.getConclusionOpinion());
            detail.put("conclusionScore", conclusion.getConclusionScore());
            detail.put("conclusionDate", conclusion.getConclusionDate());
            detail.put("conclusionStatus", conclusion.getConclusionStatus());
        } else {
            // 无结题意见时，从项目状态推算
            if (project != null && project.getProStatusId() == 17) {
                detail.put("conclusionStatus", "待上级结题审核");
            } else if (project != null && project.getProStatusId() == 16) {
                detail.put("conclusionStatus", "待校级结题审核");
            } else if (project != null && project.getProStatusId() == 19) {
                detail.put("conclusionStatus", "已结题");
            }
        }

        // 3. 构建审核历史
        detail.put("auditHistory", buildConclusionAuditHistory(proId, project));

        return Result.success(detail);
    }

    /**
     * 拼装结题审核历史时间线
     */
    private List<Map<String, String>> buildConclusionAuditHistory(Integer proId, Project project) {
        List<Map<String, String>> list = new ArrayList<>();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

        // 1. 提交结题申请
        Map<String, String> submit = new HashMap<>();
        List<Conclusion> opinions = conclusionMapper.getAllOpinionsByProId(proId);
        LocalDateTime submitTime = opinions.isEmpty() ? null : opinions.get(0).getUpdateTime();
        submit.put("auditTime", submitTime != null ? submitTime.format(fmt) : "");
        submit.put("auditType", "conclusion_submit");
        submit.put("auditorName", project != null ? projectMapper.getChargeNameByProId(proId) : "申请人");
        submit.put("auditOpinion", "提交结题申请");
        list.add(submit);

        // 2. 各条结题审核意见
        for (Conclusion c : opinions) {
            Map<String, String> item = new HashMap<>();
            item.put("auditTime", c.getAuditTime() != null ? c.getAuditTime().format(fmt) : 
                    (c.getUpdateTime() != null ? c.getUpdateTime().format(fmt) : ""));
            item.put("auditType", "conclusion_opinion");
            if (c.getAuditorId() != null) {
                item.put("auditorName", projectMapper.getUserNameById(c.getAuditorId()));
            } else {
                item.put("auditorName", "审核人");
            }
            String type = c.getConclusionType() != null ? c.getConclusionType() : "";
            String result = c.getConclusionResult() != null ? c.getConclusionResult() : "";
            String opinion = c.getConclusionOpinion() != null ? c.getConclusionOpinion() : "";
            item.put("auditOpinion", (type + " " + result + " " + opinion).trim());
            list.add(item);
        }

        return list;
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

    @ApiOperation("正式结题（通过）")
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
                project.setProStatusId(19);
                projectService.updatePro(project);
            }
        }
        return Result.success("结题成功");
    }

    @ApiOperation("驳回结题（上级审核不通过）")
    @PutMapping("/reject/{proId}")
    public Result<?> rejectConclusion(@PathVariable("proId") Integer proId,
                                      @RequestParam(value = "reason", required = false) String reason) {
        Conclusion conclusion = conclusionService.getConclusionByProId(proId);
        if (conclusion != null) {
            conclusion.setConclusionStatus("未结项");
            conclusion.setConclusionResult("不合格");
            conclusion.setConclusionType("上级意见");
            conclusion.setConclusionOpinion(reason != null ? reason : "结题审核不通过");
            conclusion.setUpdateTime(LocalDateTime.now());
            conclusionService.updateById(conclusion);
        }

        Project project = projectService.getProById(proId);
        if (project != null) {
            project.setProStatusId(20);
            projectService.updatePro(project);
        }
        return Result.success("已驳回结题申请");
    }

    @ApiOperation("根据ID查询结题信息")
    @GetMapping("/{id}")
    public Result<Conclusion> getConclusionById(@PathVariable("id") Integer conclusionId) {
        Conclusion conclusion = conclusionService.getById(conclusionId);
        return Result.success(conclusion);
    }
}