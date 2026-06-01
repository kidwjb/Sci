package com.sys.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.sys.entity.Menu;
import com.sys.mapper.MenuMapper;
import com.sys.service.IMenuService;
import com.common.vo.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.annotation.Resource;
import java.util.List;

@Api(tags = {"菜单接口"})
@RestController
@RequestMapping("/menu")
public class MenuController {
    @Autowired
    private IMenuService menuService;

    @Resource
    private MenuMapper menuMapper;

    @ApiOperation("查询所有菜单数据")
    @GetMapping("/all")
    public Result<List<Menu>> getAllMenu(){
        List<Menu> menuList = menuService.getAllMenu();
        return Result.success(menuList);
    }

    @ApiOperation("菜单列表(分页)")
    @GetMapping("/list")
    public Result<List<Menu>> getMenuList(){
        LambdaQueryWrapper<Menu> wrapper = new LambdaQueryWrapper<>();
        wrapper.orderByAsc(Menu::getSortOrder);
        List<Menu> menuList = menuMapper.selectList(wrapper);
        return Result.success(menuList);
    }

    @ApiOperation("新增菜单")
    @PostMapping
    public Result<?> addMenu(@RequestBody Menu menu){
        menuMapper.insert(menu);
        return Result.success("新增菜单成功");
    }

    @ApiOperation("修改菜单")
    @PutMapping
    public Result<?> updateMenu(@RequestBody Menu menu){
        menuMapper.updateById(menu);
        return Result.success("修改菜单成功");
    }

    @ApiOperation("删除菜单")
    @DeleteMapping("/{id}")
    public Result<?> deleteMenu(@PathVariable("id") Integer menuId){
        menuMapper.deleteById(menuId);
        return Result.success("删除菜单成功");
    }
}