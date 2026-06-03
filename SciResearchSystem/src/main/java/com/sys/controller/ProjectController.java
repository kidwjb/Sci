package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.sys.entity.Project;
import com.sys.mapper.ProjectMapper;
import com.sys.mapper.UserMapper;
import com.sys.service.IProjectService;
import com.common.utils.ExcelUtil;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * <p>
 *  前端控制器
 * </p>
 *
 * @author xh
 * @since 2023-04-05
 */
@Api(tags = {"项目接口"})  //Swagger文档注解
@RestController
@RequestMapping("/pro")
public class ProjectController {
    @Autowired
    private IProjectService projectService;

    @Resource
    private ProjectMapper projectMapper;
    @Resource
    private UserMapper userMapper;

    @ApiOperation("科研人员项目信息列表显示")  //Swagger文档注解
    @GetMapping("/sciList")
    public Result<Map<String, Object>> getSciProList(@RequestParam(value = "proName",required = false) String proName,
                                                  @RequestParam(value = "proChargeId",required = false) String proChargeId,
                                                  @RequestParam(value = "proSchoolId",required = false) String proSchoolId,
                                                  @RequestParam(value = "proSubject",required = false) String proSubject,
                                                  @RequestParam(value = "proStatusId",required = false) String proStatusId,
                                                  @RequestParam(value = "proStatusIds",required = false) String proStatusIds,
                                                  @RequestParam(value = "pageNo") Long pageNo,
                                                  @RequestParam(value = "pageSize") Long pageSize){
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Project::getProName, proName); //传入的字符串长度大于0再做拼接
        wrapper.eq(StringUtils.hasLength(proChargeId), Project::getProChargeId, proChargeId);
        wrapper.eq(StringUtils.hasLength(proSchoolId), Project::getProSchoolId, proSchoolId);
        wrapper.like(StringUtils.hasLength(proSubject),Project::getProSubject, proSubject);
        if (StringUtils.hasLength(proStatusIds)) {
            List<String> statusList = Arrays.asList(proStatusIds.split(","));
            wrapper.in(Project::getProStatusId, statusList);
        } else if (StringUtils.hasLength(proStatusId)) {
            wrapper.eq(Project::getProStatusId, proStatusId);
        }
        wrapper.orderByDesc(Project::getUpdateTime); // 根据修改时间倒序排序
        Page<Project> page = new Page<>(pageNo,pageSize);
        projectService.page(page,wrapper);
        page.getRecords().forEach(index->{
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });
        Map<String, Object> data = new HashMap<>();
        data.put("total",page.getTotal());
        data.put("rows",page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("管理员项目审核信息列表显示")  //Swagger文档注解
    @GetMapping("/auditList")
    public Result<Map<String, Object>> getProAuditList(@RequestParam(value = "proName",required = false) String proName,
                                                       @RequestParam(value = "proChargeId",required = false) String proChargeId,
                                                       @RequestParam(value = "proSchoolId",required = false) String proSchoolId,
                                                       @RequestParam(value = "proSubject",required = false) String proSubject,
                                                       @RequestParam(value = "proStatusId",required = false) String proStatusId,
                                                       @RequestParam(value = "pageNo") Long pageNo,
                                                       @RequestParam(value = "pageSize") Long pageSize){
        if(!StringUtils.hasLength(proStatusId)){
            proStatusId = "2";
        }
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Project::getProName, proName);
        wrapper.eq(StringUtils.hasLength(proChargeId), Project::getProChargeId, proChargeId);
        wrapper.eq(StringUtils.hasLength(proSchoolId), Project::getProSchoolId, proSchoolId);
        wrapper.like(StringUtils.hasLength(proSubject),Project::getProSubject, proSubject);
        wrapper.eq(Project::getProStatusId, proStatusId);
        wrapper.orderByAsc(Project::getSubmitTime);
        Page<Project> page = new Page<>(pageNo,pageSize);
        projectService.page(page,wrapper);
        page.getRecords().forEach(index->{
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });
        Map<String, Object> data = new HashMap<>();
        data.put("total",page.getTotal());
        data.put("rows",page.getRecords());
        if(StringUtils.hasLength(proSchoolId)){
            LambdaQueryWrapper<Project> countWrapper = new LambdaQueryWrapper<>();
            countWrapper.eq(Project::getProSchoolId, proSchoolId);
            countWrapper.ne(Project::getProStatusId, 1);
            countWrapper.apply("DATE(submit_time) = CURDATE()");
            data.put("todayCount", projectService.count(countWrapper));
            countWrapper = new LambdaQueryWrapper<>();
            countWrapper.eq(Project::getProSchoolId, proSchoolId);
            countWrapper.eq(Project::getProStatusId, 3);
            countWrapper.apply("DATE(submit_time) >= DATE_FORMAT(CURDATE(), '%Y-%m-01')");
            data.put("passedCount", projectService.count(countWrapper));
            countWrapper = new LambdaQueryWrapper<>();
            countWrapper.eq(Project::getProSchoolId, proSchoolId);
            countWrapper.eq(Project::getProStatusId, 1);
            countWrapper.apply("DATE(submit_time) >= DATE_FORMAT(CURDATE(), '%Y-%m-01')");
            data.put("rejectedCount", projectService.count(countWrapper));
        }else{
            data.put("todayCount", 0);
            data.put("passedCount", 0);
            data.put("rejectedCount", 0);
        }
        return Result.success(data);
    }

    @ApiOperation("管理员项目信息列表显示")  //Swagger文档注解
    @GetMapping("/list")
    public Result<Map<String, Object>> getProList(@RequestParam(value = "proName",required = false) String proName,
                                                  @RequestParam(value = "proChargeId",required = false) String proChargeId,
                                                  @RequestParam(value = "proSchoolId",required = false) String proSchoolId,
                                                  @RequestParam(value = "proSubject",required = false) String proSubject,
                                                  @RequestParam(value = "proStatusId",required = false) String proStatusId,
                                                  @RequestParam(value = "pageNo") Long pageNo,
                                                  @RequestParam(value = "pageSize") Long pageSize){
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Project::getProName, proName); //传入的字符串长度大于0再做拼接
        wrapper.eq(StringUtils.hasLength(proChargeId), Project::getProChargeId, proChargeId);
        wrapper.eq(StringUtils.hasLength(proSchoolId), Project::getProSchoolId, proSchoolId);
        wrapper.like(StringUtils.hasLength(proSubject),Project::getProSubject, proSubject);
        wrapper.eq(StringUtils.hasLength(proStatusId),Project::getProStatusId, proStatusId);
        wrapper.ne(Project::getProStatusId, 1); // 不带草稿
        wrapper.orderByDesc(Project::getUpdateTime); // 根据修改时间倒序排序
        Page<Project> page = new Page<>(pageNo,pageSize);
        projectService.page(page,wrapper);
        page.getRecords().forEach(index->{
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });
        Map<String, Object> data = new HashMap<>();
        data.put("total",page.getTotal());
        data.put("rows",page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("超级管理员全量项目列表（带统计）")
    @GetMapping("/allList")
    public Result<Map<String, Object>> getAllProjectList(
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.ne(Project::getProStatusId, 1);
        wrapper.orderByDesc(Project::getUpdateTime);
        Page<Project> page = new Page<>(pageNo, pageSize);
        projectService.page(page, wrapper);
        page.getRecords().forEach(index -> {
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });

        Map<String, Object> statistics = new HashMap<>();
        statistics.put("total", projectService.lambdaQuery().ne(Project::getProStatusId, 1).count());
        statistics.put("pending", projectService.lambdaQuery().eq(Project::getProStatusId, 2).count());
        statistics.put("draft", 0);
        statistics.put("inProgress", projectService.lambdaQuery().in(Project::getProStatusId, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15).count());
        statistics.put("completed", projectService.lambdaQuery().eq(Project::getProStatusId, 16).count());

        Map<String, Object> data = new HashMap<>();
        data.put("statistics", statistics);
        data.put("total", page.getTotal());
        data.put("rows", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("新增项目")  //Swagger文档注解
    @PostMapping
    public Result<?> addPro(@RequestBody Project pro){ //json转Request对象
        pro.setStartTime(LocalDateTime.now());
        if(StringUtils.hasLength(pro.getUpdateTimeString())){
            pro.setUpdateTimeFormString(pro.getUpdateTimeString());
        }
        if(StringUtils.hasLength(pro.getSubmitTimeString())){
            pro.setSubmitTimeFormString(pro.getSubmitTimeString());
        }else{
            pro.setSubmitTime(null);
        }
        projectMapper.insert(pro);
        return Result.success("新增项目成功");
    }

    @ApiOperation("更新项目")  //Swagger文档注解
    @PostMapping("/update")
    public Result<?> updatePro(@RequestBody Project pro){
        if(StringUtils.hasLength(pro.getUpdateTimeString())){
            pro.setUpdateTimeFormString(pro.getUpdateTimeString());
        }
        if(StringUtils.hasLength(pro.getSubmitTimeString())){
            pro.setSubmitTimeFormString(pro.getSubmitTimeString());
        }else{
            pro.setSubmitTime(null);
        }
        projectMapper.updateById(pro);
        return Result.success("更新项目成功");
    }

    @ApiOperation("根据项目id查询")  //Swagger文档注解
    @GetMapping("/{id}")
    public Result<Project> getProById(@PathVariable("id") Integer proId){
        Project pro = projectService.getProById(proId);
        return Result.success(pro);
    }

    @ApiOperation("根据项目id删除")  //Swagger文档注解
    @DeleteMapping("/{id}")
    public Result<Project> deleteProById(@PathVariable("id") Integer proId){
        projectMapper.deleteById(proId);
        return Result.success("删除项目成功");
    }

    @ApiOperation("导出Excel")  //Swagger文档注解
    @GetMapping("/exportExcel")
    @ResponseBody
    public void exportExcel(HttpServletResponse response,
                            @RequestParam(value = "proChargeId",required = false) String proChargeId,
                            @RequestParam(value = "proSchoolId",required = false) String proSchoolId,
                            @RequestParam(value = "proStatusId",required = false) String proStatusId) throws IOException {
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StringUtils.hasLength(proChargeId), Project::getProChargeId, proChargeId);
        wrapper.eq(StringUtils.hasLength(proSchoolId), Project::getProSchoolId, proSchoolId);
        wrapper.ne(StringUtils.hasLength(proStatusId),Project::getProStatusId, proStatusId); // 不带草稿
        wrapper.orderByAsc(Project::getProSchoolId); // 根据学院升序排序
        wrapper.orderByAsc(Project::getProChargeId); // 根据负责人升序排序
        wrapper.orderByDesc(Project::getUpdateTime); // 根据修改时间倒序排序
        List<Project> list = projectService.list(wrapper);
        for(Project pro:list){
            pro.setSchoolDesc(projectMapper.getSchoolDescByProId(pro.getProId()));
            pro.setProChargeName(projectMapper.getChargeNameByProId(pro.getProId()));
            pro.setStatusDesc(projectMapper.getProStatusDescByProId(pro.getProId()));
        }
        ExcelUtil.writeExcel("项目表",response, list, Project.class);
    }

    @ApiOperation("上级科研管理部门项目审批列表")
    @GetMapping("/superiorAuditList")
    public Result<Map<String, Object>> getSuperiorAuditList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "proSchoolId", required = false) Integer proSchoolId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(org.springframework.util.StringUtils.hasLength(proName), Project::getProName, proName);
        wrapper.eq(proSchoolId != null, Project::getProSchoolId, proSchoolId);
        wrapper.eq(Project::getProStatusId, 4);
        wrapper.orderByDesc(Project::getSubmitTime);

        Page<Project> page = new Page<>(pageNo, pageSize);
        projectService.page(page, wrapper);

        page.getRecords().forEach(index -> {
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("上级科研管理部门结题审核列表")
    @GetMapping("/superiorConclusionList")
    public Result<Map<String, Object>> getSuperiorConclusionList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "proSchoolId", required = false) Integer proSchoolId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Project::getProName, proName);
        wrapper.eq(proSchoolId != null, Project::getProSchoolId, proSchoolId);
        wrapper.eq(Project::getProStatusId, 17);
        wrapper.orderByDesc(Project::getUpdateTime);

        Page<Project> page = new Page<>(pageNo, pageSize);
        projectService.page(page, wrapper);

        page.getRecords().forEach(index -> {
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("通过项目立项（上级审批）")
    @PutMapping("/pass/{id}")
    public Result<?> passProject(@PathVariable("id") Integer proId) {
        Project project = projectService.getProById(proId);
        if (project != null) {
            project.setProStatusId(7);
            projectService.updatePro(project);
        }
        return Result.success("立项成功");
    }

    @ApiOperation("驳回项目（上级审批）")
    @PutMapping("/reject/{id}")
    public Result<?> rejectProject(@PathVariable("id") Integer proId,
                                   @RequestParam(value = "reason", required = false) String reason) {
        Project project = projectService.getProById(proId);
        if (project != null) {
            project.setProStatusId(10);
            projectService.updatePro(project);
        }
        return Result.success("驳回成功");
    }

    @ApiOperation("获取延期申请列表")
    @GetMapping("/extensionList")
    public Result<Map<String, Object>> getExtensionList(
            @RequestParam(value = "proName", required = false) String proName,
            @RequestParam(value = "userName", required = false) String userName,
            @RequestParam(value = "statusId", required = false) Integer statusId,
            @RequestParam(value = "pageNo") Long pageNo,
            @RequestParam(value = "pageSize") Long pageSize) {
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StringUtils.hasLength(proName), Project::getProName, proName);
        wrapper.eq(StringUtils.hasLength(String.valueOf(statusId)), Project::getProStatusId, statusId);
        wrapper.in(Project::getProStatusId, 24, 25, 26, 27);
        wrapper.orderByDesc(Project::getUpdateTime);

        Page<Project> page = new Page<>(pageNo, pageSize);
        projectService.page(page, wrapper);

        page.getRecords().forEach(index -> {
            index.setSchoolDesc(projectMapper.getSchoolDescByProId(index.getProId()));
            index.setProChargeName(projectMapper.getChargeNameByProId(index.getProId()));
            index.setStatusDesc(projectMapper.getProStatusDescByProId(index.getProId()));
        });

        Map<String, Object> data = new HashMap<>();
        data.put("total", page.getTotal());
        data.put("records", page.getRecords());
        return Result.success(data);
    }

    @ApiOperation("上级审核延期申请")
    @PostMapping("/superiorAudit")
    public Result<?> superiorAudit(@RequestBody Map<String, Object> auditForm) {
        Integer proId = (Integer) auditForm.get("proId");
        Integer extensionStatusId = (Integer) auditForm.get("extensionStatusId");

        Project project = projectService.getProById(proId);
        if (project != null) {
            if (extensionStatusId == 26) {
                project.setProStatusId(26);
            } else if (extensionStatusId == 27) {
                project.setProStatusId(27);
            }
            projectService.updatePro(project);
        }
        return Result.success("审核成功");
    }
}