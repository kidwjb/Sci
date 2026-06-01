<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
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
            <el-input v-model="searchModel.username" placeholder="用户名" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-user"></i></template>
            </el-input>
            <el-input v-model="searchModel.card" placeholder="卡号" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-postcard"></i></template>
            </el-input>
            <el-select v-model="searchModel.userRoleId" placeholder="用户角色" filterable clearable class="search-item">
              <template slot="prepend"><i class="el-icon-menu"></i></template>
              <el-option v-for="item in roleList" :key="item.roleId" :label="item.roleDesc" :value="item.roleId" />
            </el-select>
            <el-select v-model="searchModel.userSchoolId" placeholder="所属部门" filterable clearable class="search-item">
              <template slot="prepend"><i class="el-icon-office-building"></i></template>
              <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolDesc" :value="item.schoolId" />
            </el-select>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getUserList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增用户
          </span>
        </el-col>
      </el-row>
    </el-card>
    <!--结果列表-->
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 用户列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="userList" stripe style="width: 100%" class="user-table" highlight-current-row>
        <el-table-column label="序号" width="60" align="center">
          <template slot-scope="scope">
            <span class="row-index">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="card" label="卡号" width="130" align="center">
          <template slot-scope="scope">
            <el-tag v-if="scope.row.card === null" type="warning">未分配</el-tag>
            <span v-else>{{ scope.row.card }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="username" label="用户名" width="120" align="center" />
        <el-table-column prop="userPhone" label="电话" width="140" align="center" />
        <el-table-column prop="userEmail" label="电子邮件" min-width="180" align="center" />
        <el-table-column prop="roleDesc" label="用户角色" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getRoleTagType(scope.row.roleDesc)" size="small" effect="dark">
              <i :class="getRoleIcon(scope.row.roleDesc)"></i> {{ scope.row.roleDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="schoolDesc" label="所属部门" width="120" align="center" />
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openRoleUI(scope.row.userId)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteUser(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <!-- 分页组件 -->
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5, 10, 20, 50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange"
                   @current-change="handleCurrentChange" />
    <!-- 用户信息增加对话框 -->
    <el-dialog v-drag :title="title" :visible.sync="dialogFormVisible" :close-on-click-modal="false" @close="clearForm"
               width="520px" class="custom-user-dialog">
      <div class="user-dialog-header">
        <div class="user-header-icon">
          <i :class="title === '新增用户' ? 'el-icon-plus' : 'el-icon-edit'" class="user-icon"></i>
        </div>
        <div class="user-header-info">
          <h3>{{ title }}</h3>
          <p>{{ title === '新增用户' ? '创建新的用户信息' : '修改用户信息' }}</p>
        </div>
      </div>
      <el-form ref="userFormRef" :model="userForm" :rules="rules" class="custom-form" status-icon>
        <el-form-item label="卡号" class="custom-form-item" v-if="userForm.userId == null || userForm.userId == undefined">
          <el-input v-model="userForm.card" prefix-icon="el-icon-postcard" placeholder="自动生成" :disabled="true" class="custom-input card-input" />
        </el-form-item>
        <el-form-item label="用户名" prop="username" class="custom-form-item">
          <el-input v-model="userForm.username" prefix-icon="el-icon-user" placeholder="请输入用户名" autocomplete="new-password" class="custom-input" />
        </el-form-item>
        <el-form-item v-if="userForm.userId == null || userForm.userId == undefined" label="密码"
                      prop="password" class="custom-form-item">
          <el-input v-model="userForm.password" prefix-icon="el-icon-lock" placeholder="请输入登陆密码" autocomplete="new-password" type="password" class="custom-input" />
        </el-form-item>
        <el-form-item label="用户角色" prop="userRoleId" class="custom-form-item">
          <el-select v-model="userForm.userRoleId" placeholder="请选择角色" filterable @change="onchange(userForm.userRoleId)" class="custom-select">
            <el-option v-for="item in roleList" :key="item.roleId" :label="item.roleDesc" :value="item.roleId" />
          </el-select>
        </el-form-item>
        <el-form-item label="电话" prop="userPhone" class="custom-form-item">
          <el-input v-model="userForm.userPhone" prefix-icon="el-icon-phone" placeholder="请输入电话号码" autocomplete="off" class="custom-input" />
        </el-form-item>
        <el-form-item label="电子邮件" prop="userEmail" class="custom-form-item">
          <el-input v-model="userForm.userEmail" prefix-icon="el-icon-message" placeholder="请输入电子邮箱" autocomplete="off" class="custom-input" />
        </el-form-item>
        <el-form-item label="所属部门" prop="userSchoolId" class="custom-form-item">
          <el-select v-model="userForm.userSchoolId" placeholder="请选择部门" filterable class="custom-select">
            <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolDesc" :value="item.schoolId" />
          </el-select>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer custom-footer">
        <el-button class="btn-cancel" @click="dialogFormVisible = false">
          <i class="el-icon-close"></i> 取消
        </el-button>
        <el-button type="primary" class="btn-confirm" @click="saveUser">
          <i class="el-icon-check"></i> 确定
        </el-button>
      </div>
    </el-dialog>
    <!-- 用户角色和部门编辑对话框 -->
    <el-dialog v-drag :title="title" :visible.sync="dialogRoleVisible" :close-on-click-modal="false"
               @close="clearRoleForm" width="520px" class="custom-role-edit-dialog">
      <div class="role-edit-header">
        <div class="role-edit-icon">
          <i class="el-icon-setting"></i>
        </div>
        <div class="role-edit-info">
          <h3>{{ title }}</h3>
          <p>修改用户角色和部门信息</p>
        </div>
      </div>
      <el-form ref="userRoleRef" :model="userForm" class="custom-form" status-icon>
        <el-form-item label="用户名" prop="username" class="custom-form-item">
          <el-input v-model="userForm.username" prefix-icon="el-icon-user" placeholder="用户名" :disabled="true" autocomplete="new-password" class="custom-input" />
        </el-form-item>
        <el-form-item label="用户角色" class="custom-form-item">
          <el-select v-model="userForm.userRoleId" placeholder="请选择角色" filterable @change="onRoleChange(userForm.userRoleId)" class="custom-select">
            <el-option v-for="item in roleList" :key="item.roleId" :label="item.roleDesc" :value="item.roleId" />
          </el-select>
        </el-form-item>
        <el-form-item label="所属部门" class="custom-form-item">
          <el-select v-model="userForm.userSchoolId" placeholder="请选择部门" filterable class="custom-select">
            <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolDesc" :value="item.schoolId" />
          </el-select>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer custom-footer">
        <el-button class="btn-cancel" @click="dialogRoleVisible = false">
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
import userApi from '@/api/userManage' // @代表src目录
import roleApi from '@/api/roleManage'
import schoolApi from '@/api/schoolManage'
export default {
  data() {
    // 检查email是否合规
    var checkEmail = (rule, value, callback) => {
      var reg = /^[a-zA-Z0-9]+([-_.][a-zA-Z0-9]+)*@[a-zA-Z0-9]+([-_.][a-zA-Z0-9]+)*\.[a-z]{2,}$/ // 检查Email合规的正则表达式
      if (!reg.test(value)) {
        return callback(new Error('邮箱格式错误'))
      }
      callback()
    }
    var isPhone = (rule, value, callback) => { // 检查是否为电话号码
      var regNum = /^\+?[0-9][0-9]*$/ // 正整数（可以以0打头）
      if (!regNum.test(value)) {
        return callback(new Error('请输入正整数'))
      }
      if (value.length !== 11) {
        return callback(new Error('请输入11位正整数'))
      }
      callback()
    }
    return {
      formLabelWidth: '130px',
      userForm: {
      },
      dialogFormVisible: false,
      dialogRoleVisible: false,
      title: '',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      userList: [],
      rules: {
        username: [
          { required: true, message: '请输入用户名', trigger: 'blur' },
          { min: 2, max: 30, message: '长度在 2 到 30 个字符', trigger: 'blur' }
        ],
        password: [
          { required: true, message: '请输入登陆密码', trigger: 'blur' },
          { min: 6, max: 20, message: '长度在 6 到 20 个字符', trigger: 'blur' }
        ],
        userPhone: [
          { required: true, message: '请输入电话', trigger: 'blur' },
          { validator: isPhone, trigger: 'blur' }
        ],
        userEmail: [
          { required: true, message: '请输入电子邮件', trigger: 'blur' },
          { validator: checkEmail, trigger: 'blur' }
        ],
        userRoleId: [
          { required: true, message: '请选择一个值', trigger: 'blur' }
        ],
        userSchoolId: [
          { required: true, message: '请选择一个值', trigger: 'blur' }
        ]
      },
      roleList: [],
      schoolList: []
    }
  },
  created() { // 构造函数
    this.getUserList()
    this.getAllRoleExceptAdmin()
    this.getAllSchoolList()
  },
  methods: {
    onchange(roleId) {
      if (roleId === 2) {
        this.getCollege()
        this.userForm.userSchoolId = 1
      } else {
        this.getAllSchoolExceptCollege()
        this.userForm.userSchoolId = 2
      }
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getUserList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getUserList()
    },
    getUserList() {
      userApi.getUserList(this.searchModel).then(response => { // then是回调函数
        this.userList = response.data.rows
        this.total = response.data.total
      })
    },
    openEditUI() {
      this.title = '新增用户'
      this.userForm = {
        card: this.generateCardNumber()
      }
      this.dialogFormVisible = true
    },
    generateCardNumber() {
      const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
      const letterCount = Math.random() > 0.5 ? 1 : 2
      let cardNumber = ''
      for (let i = 0; i < letterCount; i++) {
        cardNumber += letters.charAt(Math.floor(Math.random() * letters.length))
      }
      for (let i = 0; i < 3; i++) {
        cardNumber += Math.floor(Math.random() * 10)
      }
      return cardNumber
    },
    openRoleUI(id) {
      this.title = '用户编辑'
      userApi.getUserById(id).then(response => {
        this.userForm = response.data
        this.checkAndLoadSchoolOptions()
      })
    },
    checkAndLoadSchoolOptions() {
      const selectedRole = this.roleList.find(role => role.roleId === this.userForm.userRoleId)
      const isTopResearchAdmin = selectedRole && selectedRole.roleDesc && selectedRole.roleDesc.includes('上级科研管理员')

      if (isTopResearchAdmin) {
        this.getCollege()
      } else {
        this.getAllSchoolExceptCollege()
      }
      this.dialogRoleVisible = true
    },
    onRoleChange(roleId) {
      this.userForm.userRoleId = roleId
      const selectedRole = this.roleList.find(role => role.roleId === roleId)
      const isTopResearchAdmin = selectedRole && selectedRole.roleDesc && selectedRole.roleDesc.includes('上级科研管理员')

      if (isTopResearchAdmin) {
        this.getCollege()
        this.userForm.userSchoolId = 1
      } else {
        this.getAllSchoolExceptCollege()
        this.userForm.userSchoolId = 2
      }
    },
    clearForm() {
      this.userForm = {}
      this.$refs.userFormRef.clearValidate() // 清除表单验证信息
      this.getAllSchoolList()
    },
    clearRoleForm() {
      this.userForm = {}
      this.getAllSchoolList()
      this.getAllRoleExceptAdmin()
    },
    saveRole() {
      userApi.saveUser(this.userForm).then(response => {
        this.$message({
          message: response.message,
          type: 'success'
        })
        this.dialogRoleVisible = false
        this.getUserList()
      })
    },
    saveUser() {
      // 先触发表单验证
      this.$refs.userFormRef.validate((valid) => {
        if (valid) {
          // 提交给后台
          userApi.saveUser(this.userForm).then(response => {
            // 成功提示
            this.$message({
              message: response.message,
              type: 'success'
            })
            // 关闭对话框
            this.dialogFormVisible = false
            // 刷新表格
            this.getUserList()
          })
        } else {
          console.log('提交信息有错误！')
          return false
        }
      })
    },
    deleteUser(user) {
      this.$confirm(`您确认删除${user.username}用户吗？`, '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => { // 确定
        userApi.deleteUserById(user.userId).then(response => {
          this.$message({
            type: 'success',
            message: response.message
          })
          this.getUserList()
        })
      }).catch(() => { // 取消
        this.$message({
          type: 'info',
          message: '已取消删除'
        })
      })
    },
    getAllRoleExceptAdmin() {
      roleApi.getAllRoleExceptAdmin().then(response => {
        this.roleList = response.data
      })
    },
    getAllSchoolList() {
      schoolApi.getAllSchoolList().then(response => {
        this.schoolList = response.data
      })
    },
    getAllSchoolExceptCollege() {
      schoolApi.getAllSchoolExceptCollege().then(response => {
        this.schoolList = response.data
      })
    },
    getCollege() {
      schoolApi.getCollege().then(response => {
        this.schoolList = response.data
      })
    },
    getRoleTagType(roleDesc) {
      const role = roleDesc || ''
      if (role.includes('上级科研管理员')) {
        return 'purple'
      } else if (role.includes('学校科研管理员')) {
        return 'primary'
      } else if (role.includes('教师')) {
        return 'success'
      } else if (role.includes('管理员')) {
        return 'danger'
      }
      return 'info'
    },
    getRoleIcon(roleDesc) {
      const role = roleDesc || ''
      if (role.includes('上级科研管理员')) {
        return 'el-icon-s-order'
      } else if (role.includes('学校科研管理员')) {
        return 'el-icon-s-school'
      } else if (role.includes('教师')) {
        return 'el-icon-reading'
      } else if (role.includes('管理员')) {
        return 'el-icon-s-tools'
      }
      return 'el-icon-user'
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
  width: '%90'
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
  flex-wrap: wrap;
}

.search-item {
  flex: 1;
  min-width: 150px;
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

.btn-add-text.btn-add-blue {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3);
}

.btn-add-text.btn-add-blue:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.btn-add-text {
  display: inline-block;
  padding: 10px 20px;
  background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%);
  color: #fff;
  border-radius: 20px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 500;
  margin-left: 10px;
  box-shadow: 0 2px 8px rgba(103, 194, 58, 0.3);
  transition: all 0.3s ease;
  vertical-align: middle;
}

.btn-add-text:hover {
  background: linear-gradient(135deg, #85ce61 0%, #67C23A 100%);
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.4);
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

.user-table {
  border-radius: 8px;
  overflow: hidden;
}

.user-table th {
  background-color: #f5f7fa !important;
  color: #606266;
  font-weight: 600;
}

.user-table tr:hover > td {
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

/* 分页样式 */
.el-pagination {
  text-align: right;
  padding: 20px 10px;
  background: #fff;
  border-radius: 8px;
}

/* 对话框样式 */
.el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  color: #fff;
  padding: 15px 20px;
}

.el-dialog__title {
  color: #fff !important;
}

.el-dialog__close {
  color: #fff !important;
}

/* 自定义紫色标签样式 */
.el-tag.el-tag--purple {
  background-color: #9c27b0;
  border-color: #9c27b0;
  color: #fff;
}

.el-tag.el-tag--purple.is-hit {
  border-color: #9c27b0;
}

.el-tag.el-tag--purple.is-underline:hover {
  text-decoration: underline;
}

.el-tag--purple .el-tag__close {
  color: #fff;
}

.el-tag--purple .el-tag__close:hover {
  background-color: #7b1fa2;
  color: #fff;
}

/* 美化用户新增/编辑对话框 */
.custom-user-dialog .el-dialog__header,
.custom-role-edit-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 20px 25px;
  position: relative;
}

.custom-user-dialog .el-dialog__header::after,
.custom-role-edit-dialog .el-dialog__header::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #E6A23C, #409EFF, #67C23A);
}

.user-dialog-header,
.role-edit-header {
  display: flex;
  align-items: center;
  padding: 20px 25px 15px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-bottom: 1px solid #e4e7ed;
  margin: -10px -30px 15px;
}

.user-header-icon,
.role-edit-icon {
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

.user-icon,
.role-edit-icon i {
  font-size: 28px;
  color: #fff;
}

.user-header-info h3,
.role-edit-info h3 {
  margin: 0 0 5px;
  font-size: 20px;
  font-weight: 600;
  color: #303133;
}

.user-header-info p,
.role-edit-info p {
  margin: 0;
  font-size: 13px;
  color: #909399;
}

.custom-form {
  padding: 0 10px;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.custom-form-item {
  margin-bottom: 20px;
  width: 100%;
  max-width: 300px;
}

.custom-form-item .el-form-item__label {
  font-weight: 600;
  color: #606266;
  font-size: 14px;
  padding-left: 10px;
  border-left: 3px solid #409EFF;
  margin-bottom: 8px;
  width: 100% !important;
  text-align: left;
}

.custom-form-item .el-form-item__content {
  margin-left: 0 !important;
}

.custom-input {
  width: 300px !important;
}

.custom-input .el-input__inner {
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  padding-left: 40px;
  height: 42px;
  line-height: 42px;
  transition: all 0.3s;
  width: 300px;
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

.custom-select {
  width: 300px !important;
}

.custom-select .el-input__inner {
  border-radius: 8px;
  border: 1px solid #dcdfe6;
  padding-left: 40px;
  height: 42px;
  line-height: 42px;
  transition: all 0.3s;
  width: 300px;
}

.custom-select .el-input__inner:hover {
  border-color: #409EFF;
}

.custom-select .el-input__inner:focus {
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
.custom-form-item.is-error .el-textarea__inner {
  border-color: #f56c6c;
}

.custom-form-item.is-success .el-input__inner,
.custom-form-item.is-success .el-textarea__inner {
  border-color: #67c23a;
}

/* 下拉框图标 */
.custom-select .el-input__prefix {
  left: 12px;
}

.custom-select .el-input__prefix i {
  font-size: 18px;
  color: #409EFF;
  line-height: 42px;
}

/* 卡号输入框样式（只读） */
.card-input .el-input__inner {
  background: linear-gradient(135deg, #f0f9ff 0%, #e6f2ff 100%);
  border-color: #409EFF;
  color: #409EFF;
  font-weight: 600;
  font-size: 15px;
  letter-spacing: 2px;
}

.card-input .el-input__inner:disabled {
  opacity: 1;
}

/* 自定义紫色标签样式 */
.el-tag.el-tag--purple {
  background-color: #9c27b0;
  border-color: #9c27b0;
  color: #fff;
}

.el-tag.el-tag--purple.is-hit {
  border-color: #9c27b0;
}

.el-tag--purple .el-tag__close {
  color: #fff;
}

.el-tag--purple .el-tag__close:hover {
  background-color: #7b1fa2;
  color: #fff;
}

/* 角色标签统一样式 */
.role-tag {
  padding: 0 12px;
  height: 26px;
  line-height: 24px;
  font-size: 12px;
  border-radius: 12px;
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

.role-tag i {
  font-size: 13px;
}

.role-tag.el-tag--primary {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-color: #409EFF;
}

.role-tag.el-tag--success {
  background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%);
  border-color: #67C23A;
}

.role-tag.el-tag--danger {
  background: linear-gradient(135deg, #F56C6C 0%, #f78989 100%);
  border-color: #F56C6C;
}

.role-tag.el-tag--warning {
  background: linear-gradient(135deg, #E6A23C 0%, #ebb563 100%);
  border-color: #E6A23C;
}

.role-tag.el-tag--info {
  background: linear-gradient(135deg, #909399 0%, #a6a9ad 100%);
  border-color: #909399;
}

.role-tag.el-tag--purple {
  background: linear-gradient(135deg, #9c27b0 0%, #ab47bc 100%);
  border-color: #9c27b0;
}
</style>
