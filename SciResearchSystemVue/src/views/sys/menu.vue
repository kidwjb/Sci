<!-- views/sys/menu.vue - 菜单管理 -->
<template>
  <div>
    <el-card id="search" class="search-card">
      <div class="search-title"><i class="el-icon-search"></i> 条件筛选</div>
      <el-row :gutter="20">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.title" placeholder="菜单标题" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-menu"></i></template>
            </el-input>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getMenuList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增菜单
          </span>
        </el-col>
      </el-row>
    </el-card>
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 菜单列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="menuList" row-key="menuId" :tree-props="{children: 'children', hasChildren: 'hasChildren'}" stripe style="width: 100%">
        <el-table-column prop="menuId" label="菜单ID" width="120" align="center" />
        <el-table-column prop="title" label="菜单标题" width="180" align="center" />
        <el-table-column prop="name" label="路由名称" width="180" align="center" />
        <el-table-column prop="path" label="路由路径" width="180" align="center" />
        <el-table-column prop="component" label="组件路径" min-width="180" align="center" />
        <el-table-column prop="icon" label="图标" width="100" align="center">
          <template slot-scope="scope"><i :class="scope.row.icon"></i></template>
        </el-table-column>
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteMenu(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="550px" class="menu-dialog" @close="clearForm">
      <div class="dialog-content">
        <el-form ref="menuFormRef" :model="menuForm" :rules="rules" label-width="100px" class="menu-form">
          <div class="form-section">
            <div class="section-title"><i class="el-icon-document"></i> 基本信息</div>
            <el-form-item label="菜单标题" prop="title">
              <el-input v-model="menuForm.title" placeholder="请输入菜单标题" prefix-icon="el-icon-edit" clearable />
            </el-form-item>
            <el-form-item label="路由名称" prop="name">
              <el-input v-model="menuForm.name" placeholder="请输入路由名称" prefix-icon="el-icon-set-up" clearable />
            </el-form-item>
            <el-form-item label="路由路径" prop="path">
              <el-input v-model="menuForm.path" placeholder="请输入路由路径" prefix-icon="el-icon-location" clearable />
            </el-form-item>
            <el-form-item label="组件路径" prop="component">
              <el-input v-model="menuForm.component" placeholder="请输入组件路径" prefix-icon="el-icon-folder-opened" clearable />
            </el-form-item>
          </div>
          <div class="form-section">
            <div class="section-title"><i class="el-icon-s-tools"></i> 辅助信息</div>
            <el-form-item label="父菜单">
              <el-select v-model="menuForm.parentId" placeholder="请选择父菜单" class="full-width" clearable>
                <el-option label="顶级菜单" :value="0"><span><i class="el-icon-house"></i> 顶级菜单</span></el-option>
                <el-option v-for="m in flatMenuList" :key="m.menuId" :label="m.title" :value="m.menuId">
                  <span><i :class="m.icon || 'el-icon-menu'"></i> {{ m.title }}</span>
                </el-option>
              </el-select>
            </el-form-item>
            <el-form-item label="菜单图标">
              <el-input v-model="menuForm.icon" placeholder="请输入图标类名，如 el-icon-menu" prefix-icon="el-icon-picture-outline-round" clearable>
                <template slot="append"><i :class="menuForm.icon" v-if="menuForm.icon" class="icon-preview"></i></template>
              </el-input>
            </el-form-item>
            <el-form-item label="排序">
              <el-input-number v-model="menuForm.sortOrder" :min="0" :max="9999" controls-position="right" class="full-width" />
            </el-form-item>
          </div>
        </el-form>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogFormVisible=false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="saveMenu">确定</el-button>
      </div>
    </el-dialog>
  </div>
</template>
<script>
import menuApi from '@/api/menuManage'
export default {
  data() {
    return {
      menuList: [], flatMenuList: [], total: 0, title: '', dialogFormVisible: false,
      searchModel: { pageNo: 1, pageSize: 100 },
      menuForm: { parentId: 0, sortOrder: 0 },
      rules: { title: [{required:true,message:'请输入菜单标题',trigger:'blur'}], name: [{required:true,message:'请输入路由名称',trigger:'blur'}], path: [{required:true,message:'请输入路由路径',trigger:'blur'}] }
    }
  },
  created() { this.getMenuList() },
  methods: {
    getMenuList() { menuApi.getAllMenu().then(response => { this.menuList = response.data; this.flatMenuList = this.flattenMenu(response.data) }) },
    flattenMenu(list) { let result = []; list.forEach(m => { result.push(m); if(m.children) result = result.concat(this.flattenMenu(m.children)) }); return result },
    openEditUI(row) { this.title = row ? '编辑菜单' : '新增菜单'; this.menuForm = row ? {...row} : {parentId:0,sortOrder:0}; this.dialogFormVisible = true },
    saveMenu() { this.$refs.menuFormRef.validate(valid => { if(valid) { menuApi.saveMenu(this.menuForm).then(() => { this.$message.success('保存成功'); this.dialogFormVisible=false; this.getMenuList() }) } }) },
    deleteMenu(row) { this.$confirm('确认删除?').then(() => { menuApi.deleteMenu(row.menuId).then(() => { this.$message.success('删除成功'); this.getMenuList() }) }) },
    clearForm() { this.menuForm = {parentId:0,sortOrder:0}; this.$refs.menuFormRef.clearValidate() }
  }
}
</script>
<style scoped>
.menu-dialog .dialog-content {
  padding: 10px 20px;
  background: #f8f9fb;
  border-radius: 8px;
  margin: 0 -10px;
}

.menu-form {
  margin-top: 0;
}

.form-section {
  background: #fff;
  border-radius: 6px;
  padding: 15px 10px;
  margin-bottom: 15px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
  transition: all 0.3s ease;
}

.form-section:last-child {
  margin-bottom: 0;
}

.form-section:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.section-title {
  font-size: 14px;
  font-weight: 600;
  color: #409eff;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 2px solid #ecf5ff;
  display: flex;
  align-items: center;
  gap: 8px;
}

.section-title i {
  font-size: 16px;
}

.menu-form .el-form-item {
  margin-bottom: 18px;
}

.menu-form .el-form-item:last-child {
  margin-bottom: 0;
}

.menu-form .el-input /deep/ .el-input__inner {
  border-radius: 4px;
  transition: all 0.3s;
}

.menu-form .el-input /deep/ .el-input__inner:focus {
  border-color: #409eff;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.menu-form .el-select /deep/ .el-input__inner {
  border-radius: 4px;
}

.full-width {
  width: 100%;
}

.icon-preview {
  color: #409eff;
  font-size: 16px;
  margin: 0 5px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
  margin-top: 10px;
}

.dialog-footer .el-button {
  padding: 10px 24px;
  border-radius: 4px;
  transition: all 0.3s;
}

.dialog-footer .el-button:first-child:hover {
  background: #f4f4f5;
  border-color: #dcdfe6;
  color: #606266;
}

.dialog-footer .el-button:last-child {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.dialog-footer .el-button:last-child:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409eff 100%);
  transform: translateY(-1px);
  box-shadow: 0 6px 16px rgba(64, 158, 255, 0.5);
}

/deep/ .el-dialog__header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 25px;
  border-radius: 12px 12px 0 0;
}

/deep/ .el-dialog__title {
  color: #fff;
  font-weight: 600;
  font-size: 18px;
  letter-spacing: 1px;
}

/deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff;
  font-size: 20px;
}

/deep/ .el-dialog__headerbtn:hover .el-dialog__close {
  color: #ffd04b;
}

/deep/ .el-dialog__body {
  padding: 25px 30px 15px;
}

/deep/ .el-dialog__footer {
  padding: 15px 25px 20px;
  background: #fafafa;
  border-radius: 0 0 12px 12px;
}

/deep/ .el-form-item__label {
  font-weight: 500;
  color: #606266;
}
</style>
