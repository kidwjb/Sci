package com.sys.controller;

import com.sys.service.ICreditRecordService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@Api(tags = {"信用记录接口"})
@RestController
@RequestMapping("/credit")
public class CreditController {

    @Autowired
    private ICreditRecordService creditRecordService;

    @ApiOperation("获取用户信用记录列表")
    @GetMapping("/userList")
    public Result<Map<String, Object>> getUserCreditList(
            @RequestParam Long userId,
            @RequestParam Long pageNo,
            @RequestParam Long pageSize) {
        Map<String, Object> result = creditRecordService.getUserCreditList(
                userId.intValue(), pageNo, pageSize);
        return Result.success(result);
    }

    @ApiOperation("获取用户当前信用分")
    @GetMapping("/current/{userId}")
    public Result<Map<String, Object>> getCurrentScore(@PathVariable Integer userId) {
        Map<String, Object> result = creditRecordService.getCurrentScore(userId);
        return Result.success(result);
    }
}