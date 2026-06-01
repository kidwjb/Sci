<template>
  <div>
    <!--搜索框-->
    <el-card id="search" class="search-card">
      <div class="search-title">
        <i class="el-icon-search"></i> 条件筛选
      </div>
      <el-row :gutter="20">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.roleName" placeholder="角色名称" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-user"></i></template>
            </el-input>
            <el-input v-model="searchModel.roleDesc" placeholder="角色描述" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-document"></i></template>
            </el-input>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getRoleList" class="btn-search">查询</el-button>
          <span class="btn-add-text" @click="openEditUI(null)">
            <i class="el-icon-plus"></i> 新增角色
          </span>
        </el-col>
      </el-row>
    </el-card>
    <!--结果列表-->
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-user-solid"></i> 角色列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="roleList" stripe style="width: 100%" class="role-table" highlight-current-row>
        <el-table-column label="序号" width="120" align="center">
          <template slot-scope="scope">
            <span class="row-index">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="roleName" label="角色名称" width="240" align="center">
          <template slot-scope="scope">
            <el-tag type="primary" effect="plain">{{ scope.row.roleName }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="roleDesc" label="角色描述" min-width="240" align="center" />
        <el-table-column label="菜单权限" width="240" align="center">
          <template slot-scope="scope">
            <el-button type="warning" size="mini" icon="el-icon-key" @click="openEditMenuUI(scope.row.roleId)">分配</el-button>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row.roleId)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteRole(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <!-- 分页组件 -->
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5, 10, 20, 50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange"
                   @current-change="handleCurrentChange" />
    <!-- 菜单权限分配对话框 -->
    <el-dialog v-drag :title="menuTitle" :visible.sync="dialogMenuFormVisible" :close-on-click-modal="false" @close="clearMenuForm"
               width="550px" class="custom-menu-dialog">
      <div class="menu-dialog-header">
        <div class="menu-header-icon">
          <i class="el-icon-key"></i>
        </div>
        <div class="menu-header-info">
          <h3>{{ roleForm.roleDesc || '角色菜单权限' }}</h3>
          <p>为角色分配系统菜单访问权限</p>
        </div>
      </div>
      <div class="menu-tree-container">
        <div class="menu-tree-header">
          <i class="el-icon-menu"></i>
          <span>菜单权限列表</span>
          <span class="tree-hint">（勾选需要的菜单权限）</span>
        </div>
        <el-tree ref="menuRef" :data="menuList" :props="menuProps" show-checkbox style="width: 100%"
                 node-key="menuId" :default-expanded="false" :default-checked-keys="[]" class="custom-menu-tree">
            <span slot-scope="{ node, data }" class="custom-tree-node">
              <span class="node-icon">
                <i v-if="data.children && data.children.length" class="el-icon-folder-opened"></i>
                <i v-else class="el-icon-document"></i>
              </span>
              <span class="node-label">{{ node.label }}</span>
            </span>
        </el-tree>
      </div>
      <div class="menu-dialog-footer">
        <el-button class="btn-menu-cancel" @click="dialogMenuFormVisible = false">
          <i class="el-icon-close"></i> 取消
        </el-button>
        <el-button type="primary" class="btn-menu-confirm" @click="saveMenu">
          <i class="el-icon-check"></i> 保存权限
        </el-button>
      </div>
    </el-dialog>
    <!-- 角色信息编辑对话框 -->
    <el-dialog v-drag :title="title" :visible.sync="dialogFormVisible" :close-on-click-modal="false" @close="clearForm"
               width="520px" class="custom-role-dialog">
      <div class="dialog-header-content">
        <div class="dialog-icon-wrapper">
          <i :class="title === '新增角色' ? 'el-icon-plus' : 'el-icon-edit'" class="dialog-header-icon"></i>
        </div>
        <div class="dialog-header-text">
          <h3>{{ title }}</h3>
          <p>{{ title === '新增角色' ? '创建新的角色信息' : '修改角色信息' }}</p>
        </div>
      </div>
      <el-form ref="roleFormRef" :model="roleForm" :rules="rules" class="custom-form" status-icon>
        <el-form-item label="角色名称" prop="roleName" class="custom-form-item">
          <el-input v-model="roleForm.roleName" :prefix-icon="'el-icon-user'" placeholder="请输入角色名称"
                    autocomplete="off" class="custom-input" />
        </el-form-item>
        <el-form-item label="角色描述" prop="roleDesc" class="custom-form-item">
          <el-input v-model="roleForm.roleDesc" :prefix-icon="'el-icon-document'" placeholder="请输入角色描述"
                    autocomplete="off" class="custom-input" type="textarea" :rows="3" resize="none" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer custom-footer">
        <el-button class="btn-cancel" @click="dialogFormVisible = false">
          <i class="el-icon-close"></i> 取消
        </el-button>
        <el-button type="primary" class="btn-confirm" @click="saveRole">
          <i class="el-icon-check"></i> 确定
        </el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import roleApi from '@/api/roleManage' // @代表src目录
import menuApi from '@/api/menuManage' // @代表src目录
import '@/views/directives'
export default {
  data() {
    return {
      formLabelWidth: '150px',
      roleForm: {},
      dialogMenuFormVisible: false, // 控制对话框默认不可见，当点击新增按钮后改为可见
      dialogFormVisible: false,
      title: '',
      menuTitle: '菜单权限分配',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      roleList: [],
      rules: {
        roleName: [
          { required: true, message: '请输入角色名称', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        roleDesc: [
          { required: true, message: '请输入角色描述', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ]
      },
      menuProps: {
        children: 'children',
        label: 'title'
      },
      menuList: []
    }
  },
  created() { // 构造函数
    this.getRoleList()
    this.getAllMenu()
  },
  methods: {
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getRoleList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getRoleList()
    },
    getRoleList() {
      roleApi.getRoleList(this.searchModel).then(response => { // then是回调函数
        this.roleList = response.data.rows
        this.total = response.data.total
      })
    },
    openEditMenuUI(id) {
      // 根据ID查询角色数据
      roleApi.getRoleById(id).then(response => {
        this.roleForm = response.data
        this.$refs.menuRef.setCheckedKeys(response.data.menuIdList) // 回显用户的权限菜单
      })
      this.dialogMenuFormVisible = true
    },
    openEditUI(id) {
      if (id == null) {
        this.title = '新增角色'
      } else {
        this.title = '用户编辑'
        // 根据ID查询角色数据
        roleApi.getRoleById(id).then(response => {
          this.roleForm = response.data
        })
      }
      this.dialogFormVisible = true
    },
    clearForm() {
      this.roleForm = {}
      this.$refs.roleFormRef.clearValidate() // 清除表单验证信息
    },
    clearMenuForm() {
      this.$refs.menuRef.setCheckedKeys([]) // 菜单记录置空
    },
    saveMenu() {
      const checkedKeys = this.$refs.menuRef.getCheckedKeys() // 返回目前被选中的节点的 key 所组成的数组
      const halfCheckedKeys = this.$refs.menuRef.getHalfCheckedKeys() // 返回目前半选中的节点所组成的数组
      this.roleForm.menuIdList = checkedKeys.concat(halfCheckedKeys) // 拼接
      roleApi.saveRole(this.roleForm).then(response => {
        // 成功提示
        this.$message({
          message: response.message,
          type: 'success'
        })
        // 关闭对话框
        this.dialogMenuFormVisible = false
      })
    },
    saveRole() {
      // 先触发表单验证
      this.$refs.roleFormRef.validate((valid) => {
        if (valid) {
          // 提交给后台
          roleApi.saveRole(this.roleForm).then(response => {
            // 成功提示
            this.$message({
              message: response.message,
              type: 'success'
            })
            // 关闭对话框
            this.dialogFormVisible = false
            // 刷新表格
            this.getRoleList()
          })
        } else {
          console.log('提交信息有错误！')
          return false
        }
      })
    },
    deleteRole(role) {
      this.$confirm(`您确认删除${role.roleName}角色吗？`, '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => { // 确定
        roleApi.deleteRoleById(role.roleId).then(response => {
          this.$message({
            type: 'success',
            message: response.message
          })
          this.getRoleList()
        })
      }).catch(() => { // 取消
        this.$message({
          type: 'info',
          message: '已取消删除'
        })
      })
    },
    getAllMenu() {
      menuApi.getAllMenu().then(response => {
        this.menuList = response.data
      })
    }
  }
}
</script>

<style>
#search .el-input {
  width: 200px;
  margin-right: 10px;
}

.el-dialog .el-input {
  width: '%50'
}

/* 美化样式 */
.search-card {
  margin-bottom: 20px;
  border-radius: 12px;
  transition: all 0.3s;
}

.search-card:hover {
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.search-title {
  font-size: 15px;
  font-weight: 600;
  color: #409EFF;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 2px solid #ecf5ff;
}

.search-title i {
  margin-right: 5px;
}

.search-inputs {
  display: flex;
  gap: 10px;
}

.search-item {
  flex: 1;
}

.btn-search {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  padding: 12px 25px;
  font-weight: 500;
  border-radius: 20px;
}

.btn-search:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
}

.btn-add {
  background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%);
  border: none;
  box-shadow: 0 2px 8px rgba(103, 194, 58, 0.3);
}

.btn-add:hover {
  background: linear-gradient(135deg, #85ce61 0%, #67C23A 100%);
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.4);
}

.btn-add-text {
  display: inline-block;
  padding: 10px 20px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  color: #fff;
  border-radius: 20px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 500;
  margin-left: 10px;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3);
  transition: all 0.3s ease;
  vertical-align: middle;
}

.btn-add-text:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
  transform: translateY(-1px);
}

.btn-add-text i {
  margin-right: 5px;
}

.table-card {
  border-radius: 12px;
  margin-bottom: 20px;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.table-header i {
  color: #409EFF;
  margin-right: 5px;
}

.table-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.role-table {
  border-radius: 8px;
  overflow: hidden;
}

.role-table th {
  background-color: #f5f7fa !important;
  color: #606266;
  font-weight: 600;
}

.role-table tr:hover > td {
  background-color: #ecf5ff !important;
}

.row-index {
  display: inline-block;
  width: 24px;
  height: 24px;
  line-height: 24px;
  background: #409EFF;
  color: #fff;
  border-radius: 50%;
  font-size: 12px;
  text-align: center;
}

/* 角色名称标签居中 */
.el-tag {
  text-align: center;
}

/* 分页样式 */
.el-pagination {
  text-align: right;
  padding: 20px 10px;
  background: #fff;
  border-radius: 8px;
}

/* 美化菜单权限分配对话框 */
.custom-menu-dialog .el-dialog__header {
  background: linear-gradient(135deg, #E6A23C 0%, #ebb563 100%);
  padding: 20px 25px;
  position: relative;
}

.custom-menu-dialog .el-dialog__header::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #409EFF, #E6A23C, #67C23A);
}

.custom-menu-dialog .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
}

.menu-dialog-header {
  display: flex;
  align-items: center;
  padding: 18px 20px;
  background: linear-gradient(135deg, #fdf6ec 0%, #fef0e6 100%);
  border-bottom: 1px solid #f5e1d0;
  margin: -10px -30px 15px;
}

.menu-header-icon {
  width: 52px;
  height: 52px;
  border-radius: 10px;
  background: linear-gradient(135deg, #E6A23C 0%, #ebb563 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 16px;
  box-shadow: 0 4px 12px rgba(230, 162, 60, 0.35);
}

.menu-header-icon i {
  font-size: 26px;
  color: #fff;
}

.menu-header-info h3 {
  margin: 0 0 4px;
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.menu-header-info p {
  margin: 0;
  font-size: 13px;
  color: #909399;
}

.menu-tree-container {
  padding: 0 15px;
}

.menu-tree-header {
  display: flex;
  align-items: center;
  padding: 12px 15px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-radius: 8px 8px 0 0;
  border: 1px solid #dcdfe6;
  border-bottom: none;
  font-weight: 600;
  color: #606266;
}

.menu-tree-header i {
  margin-right: 8px;
  color: #409EFF;
  font-size: 18px;
}

.tree-hint {
  font-size: 12px;
  color: #909399;
  font-weight: normal;
  margin-left: 5px;
}

.custom-menu-tree {
  border: 1px solid #dcdfe6;
  border-top: none;
  border-radius: 0 0 8px 8px;
  padding: 15px;
  background: #fff;
  max-height: 350px;
  overflow-y: auto;
}

.custom-menu-tree::-webkit-scrollbar {
  width: 8px;
}

.custom-menu-tree::-webkit-scrollbar-track {
  background: #f1f1f1;
  border-radius: 4px;
}

.custom-menu-tree::-webkit-scrollbar-thumb {
  background: #c1c1c1;
  border-radius: 4px;
}

.custom-menu-tree::-webkit-scrollbar-thumb:hover {
  background: #a8a8a8;
}

.custom-tree-node {
  display: flex;
  align-items: center;
  flex: 1;
  padding: 5px 0;
}

.node-icon {
  margin-right: 10px;
  display: flex;
  align-items: center;
}

.node-icon i {
  font-size: 16px;
  color: #409EFF;
}

.node-label {
  font-size: 14px;
  color: #606266;
}

/* 树节点悬停样式 */
.custom-menu-tree .el-tree-node__content:hover {
  background-color: #ecf5ff;
  border-radius: 4px;
}

/* 选中节点样式 */
.custom-menu-tree .el-tree-node:focus > .el-tree-node__content {
  background-color: #ecf5ff;
}

.menu-dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 15px;
  padding: 18px 25px 20px;
  background: linear-gradient(135deg, #fafafa 0%, #f5f5f5 100%);
  border-top: 1px solid #e4e7ed;
  margin: 15px -30px -10px;
}

.btn-menu-cancel {
  padding: 11px 26px;
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  color: #606266;
  background: #fff;
  font-weight: 500;
  transition: all 0.3s;
}

.btn-menu-cancel:hover {
  border-color: #E6A23C;
  color: #E6A23C;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(230, 162, 60, 0.15);
}

.btn-menu-cancel i {
  margin-right: 6px;
}

.btn-menu-confirm {
  padding: 11px 26px;
  border-radius: 8px;
  background: linear-gradient(135deg, #E6A23C 0%, #ebb563 100%);
  border: none;
  font-weight: 500;
  box-shadow: 0 4px 12px rgba(230, 162, 60, 0.3);
  transition: all 0.3s;
}

.btn-menu-confirm:hover {
  background: linear-gradient(135deg, #ebb563 0%, #E6A23C 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 16px rgba(230, 162, 60, 0.4);
}

.btn-menu-confirm i {
  margin-right: 6px;
}

/* 树节点展开/收缩图标颜色 */
.custom-menu-tree .el-tree-node__expand-icon {
  color: #909399;
}

.custom-menu-tree .el-tree-node__expand-icon.is-leaf {
  color: transparent;
}

/* 复选框样式 */
.custom-menu-tree .el-checkbox__input.is-checked .el-checkbox__inner {
  background-color: #E6A23C;
  border-color: #E6A23C;
}

.custom-menu-tree .el-checkbox__input.is-checked + .el-checkbox__label {
  color: #E6A23C;
}

/* 美化角色编辑对话框 */
.custom-role-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 20px 25px;
  position: relative;
}

.custom-role-dialog .el-dialog__header::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #E6A23C, #409EFF, #67C23A);
}

.dialog-header-content {
  display: flex;
  align-items: center;
  padding: 20px 25px 15px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-bottom: 1px solid #e4e7ed;
  margin: -10px -30px 15px;
}

.dialog-icon-wrapper {
  width: 56px;
  height: 56px;
  border-radius: 12px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 18px;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.35);
  animation: iconPulse 2s ease-in-out infinite;
}

@keyframes iconPulse {
  0%, 100% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
}

.dialog-header-icon {
  font-size: 28px;
  color: #fff;
}

.dialog-header-text h3 {
  margin: 0 0 5px;
  font-size: 20px;
  font-weight: 600;
  color: #303133;
}

.dialog-header-text p {
  margin: 0;
  font-size: 13px;
  color: #909399;
}

.custom-form {
  padding: 0 10px;
}

.custom-form-item {
  margin-bottom: 22px;
}

.custom-form-item .el-form-item__label {
  font-weight: 600;
  color: #606266;
  font-size: 14px;
  padding-left: 10px;
  border-left: 3px solid #409EFF;
  margin-bottom: 8px;
}

.custom-input .el-input__inner {
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  padding-left: 40px;
  height: 42px;
  line-height: 42px;
  transition: all 0.3s;
}

.custom-input .el-input__inner:hover {
  border-color: #409EFF;
}

.custom-input .el-input__inner:focus {
  border-color: #409EFF;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.custom-input .el-input__prefix {
  left: 12px;
}

.custom-input .el-input__prefix i {
  font-size: 18px;
  color: #409EFF;
}

.custom-input textarea.el-textarea__inner {
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  padding: 12px 15px 12px 40px;
  transition: all 0.3s;
  font-family: inherit;
}

.custom-input textarea.el-textarea__inner:hover {
  border-color: #409EFF;
}

.custom-input textarea.el-textarea__inner:focus {
  border-color: #409EFF;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.custom-footer {
  display: flex;
  justify-content: flex-end;
  gap: 15px;
  padding: 15px 25px 20px;
  background: linear-gradient(135deg, #fafafa 0%, #f5f5f5 100%);
  border-top: 1px solid #e4e7ed;
  margin: 10px -30px -10px;
}

.btn-cancel {
  padding: 12px 28px;
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  color: #606266;
  background: #fff;
  font-weight: 500;
  transition: all 0.3s;
}

.btn-cancel:hover {
  border-color: #409EFF;
  color: #409EFF;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.15);
}

.btn-cancel i {
  margin-right: 6px;
}

.btn-confirm {
  padding: 12px 28px;
  border-radius: 8px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  font-weight: 500;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
  transition: all 0.3s;
}

.btn-confirm:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 16px rgba(64, 158, 255, 0.4);
}

.btn-confirm i {
  margin-right: 6px;
}

/* 验证错误样式 */
.custom-form-item.is-error .el-input__inner,
.custom-form-item.is-error textarea.el-textarea__inner {
  border-color: #f56c6c;
}

.custom-form-item.is-success .el-input__inner,
.custom-form-item.is-success textarea.el-textarea__inner {
  border-color: #67c23a;
}
</style>
