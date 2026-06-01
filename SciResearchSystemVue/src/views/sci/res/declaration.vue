<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="declaration-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-tickets"></i> 科研成果申报</h2>
        <p class="subtitle">管理您的科研成果，提交审核材料</p>
      </div>
      <el-button type="primary" size="medium" icon="el-icon-plus" @click="openEditUI(null)">
        新增成果
      </el-button>
    </div>

    <!-- 搜索区域 -->
    <el-card class="search-card" shadow="hover">
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="成果名称">
          <el-input v-model="searchModel.resultsName" placeholder="请输入成果名称" clearable size="small" prefix-icon="el-icon-search" style="width: 180px;"/>
        </el-form-item>
        <el-form-item label="所属学科">
          <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small" prefix-icon="el-icon-reading" style="width: 160px;"/>
        </el-form-item>
        <el-form-item label="成果类别">
          <el-select v-model="searchModel.typeId" placeholder="请选择" filterable clearable size="small" style="width: 150px;">
            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
              :value="item.resultsTypeId" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" size="small" @click="getSciResultsList">查询</el-button>
          <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 成果列表 -->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-list"></i> 成果列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="resultsList" stripe style="width: 100%" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="60" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center" />
        <el-table-column prop="resultsChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属单位" width="140" align="center" />
        <el-table-column prop="resultsSubject" label="学科" width="120" align="center" />
        <el-table-column prop="typeDesc" label="类别" width="110" align="center" />
        <el-table-column prop="statusDesc" label="状态" width="140" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small" effect="dark">
              <i :class="getStatusIcon(scope.row.resultsStatusId)"></i>
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="160" fixed="right" align="center">
          <template slot-scope="scope">
            <el-tooltip content="提交审核" placement="top" v-if="scope.row.resultsStatusId == 10">
              <el-button type="success" icon="el-icon-check" circle size="mini" @click="pass(scope.row.resultsId)" />
            </el-tooltip>
            <el-tooltip content="编辑" placement="top" v-if="scope.row.resultsStatusId == 10">
              <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row.resultsId)" />
            </el-tooltip>
            <el-tooltip content="查看详情" placement="top" v-if="scope.row.resultsStatusId != 10">
              <el-button type="primary" icon="el-icon-view" circle size="mini" @click="openEditUI(scope.row.resultsId)" />
            </el-tooltip>
            <el-tooltip content="删除" placement="top">
              <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteResults(scope.row)" />
            </el-tooltip>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 分页组件 -->
    <div class="pagination-wrapper">
      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[5, 10, 20, 50]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
        background
      />
    </div>

    <!-- 成果信息编辑对话框 -->
    <el-dialog
      v-drag
      :title="title"
      :visible.sync="dialogFormVisible"
      :close-on-click-modal="false"
      @close="clearForm"
      width="650px"
      class="edit-dialog"
    >
      <el-form ref="resultsFormRef" :model="resultsForm" :rules="rules" label-width="100px" size="small">
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="成果名称" prop="resultsName">
              <el-input v-model="resultsForm.resultsName" placeholder="请输入成果名称" maxlength="30" show-word-limit />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="成果类别" prop="typeId">
              <el-select v-model="resultsForm.typeId" placeholder="请选择" filterable style="width: 100%;">
                <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
                  :value="item.resultsTypeId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="成果学科">
              <el-input v-model="resultsForm.resultsSubject" placeholder="请输入学科" maxlength="20" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20" v-if="resultsForm.resultsStatusId && resultsForm.resultsStatusId != 10">
          <el-col :span="24">
            <el-form-item label="成果状态">
              <el-select v-model="resultsForm.resultsStatusId" placeholder="请选择" filterable style="width: 100%;">
                <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc"
                  :value="item.statusId" />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="成果描述" prop="resultsDesc">
              <el-input v-model="resultsForm.resultsDesc" type="textarea" :rows="4" placeholder="请详细描述您的科研成果..." maxlength="500" show-word-limit />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="证明文件">
              <el-input v-model="resultsForm.resultsUrl" placeholder="上传成果证明材料（支持压缩包格式）" readonly>
                <template slot="append">
                  <el-upload
                    :action="'http://' + serverIp + ':9999/files/upload'"
                    :show-file-list="false"
                    :on-success="handleFileUploadSuccess"
                    v-if="resultsForm.resultsStatusId == 10 || resultsForm.resultsStatusId == null"
                  >
                    <el-button type="primary" icon="el-icon-upload2">上传</el-button>
                  </el-upload>
                </template>
              </el-input>
              <div class="upload-tip">支持 PDF、Word、图片等格式，单个文件不超过 50MB</div>
              <el-button v-if="resultsForm.resultsUrl" type="text" icon="el-icon-download" @click="download(resultsForm.resultsUrl)" style="margin-top: 8px;">
                下载已上传文件
              </el-button>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible = false">取消</el-button>
        <el-button type="primary" v-if="resultsForm.resultsStatusId == 10 || resultsForm.resultsStatusId == null" @click="saveResults">
          保存
        </el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import resultsApi from '@/api/resultsManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import userApi from '@/api/userManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
import { serverIp } from '@/serverConfig'
export default {
  data() {
    return {
      serverIp: serverIp,
      formLabelWidth: '100px',
      resultsForm: {},
      dialogFormVisible: false, // 控制对话框默认不可见，当点击新增按钮后改为可见
      title: '',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      rules: {
        resultsName: [
          { required: true, message: '请输入成果名', trigger: 'blur' },
          { min: 3, max: 30, message: '长度在 3 到 30 个字符', trigger: 'blur' }
        ],
        resultsSubject: [
          { required: true, message: '请输入成果学科', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        typeId: [
          { required: true, message: '请选择一个', trigger: 'blur' }
        ]
      },
      resultsList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: []
    }
  },
  created() { // 构造函数
    this.searchModel.resultsStatusId = 10 // 成果草稿
    this.getUserInfo()
    this.getAllSchoolList()
    this.getAllResultsTypeList()
    this.getAllResStatusList()
    this.getAllUserList()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.resultsChargeId = response.data.userId
        this.getSciResultsList()
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getSciResultsList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getSciResultsList()
    },
    getSciResultsList() {
      resultsApi.getSciResultsList(this.searchModel).then(response => { // then是回调函数
        this.resultsList = response.data.rows
        this.total = response.data.total
      })
    },
    openEditUI(id) {
      if (id == null) {
        this.title = '新增成果'
      } else {
        this.title = '修改成果'
        // 根据ID查询成果
        resultsApi.getResultsById(id).then(response => {
          this.resultsForm = response.data
        })
      }
      this.dialogFormVisible = true
    },
    clearForm() {
      this.resultsForm = {}
      this.$refs.resultsFormRef.clearValidate() // 清除表单验证信息
    },
    saveResults() {
      // 先触发表单验证
      this.$refs.resultsFormRef.validate((valid) => {
        if (valid) {
          // 提交给后台
          this.resultsForm.resultsChargeId = this.searchModel.resultsChargeId
          this.resultsForm.resultsSchoolId = this.searchModel.resultsSchoolId
          this.resultsForm.resultsStatusId = 10 // 成果草稿
          this.resultsForm.updateTimeString = this.getCurrentDateTime() // 修改时间
          resultsApi.saveResults(this.resultsForm).then(response => {
            // 成功提示
            this.$message({
              message: response.message,
              type: 'success'
            })
            // 关闭对话框
            this.dialogFormVisible = false
            // 刷新表格
            this.getSciResultsList()
          })
        } else {
          console.log('提交信息有错误！')
          return false
        }
      })
    },
    deleteResults(results) {
      this.$confirm(`您确认删除${results.resultsName}成果吗？`, '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => { // 确定
        resultsApi.deleteResultsById(results.resultsId).then(response => {
          this.$message({
            type: 'success',
            message: response.message
          })
          this.getSciResultsList()
        })
      }).catch(() => { // 取消
        this.$message({
          type: 'info',
          message: '已取消删除'
        })
      })
    },
    pass(id) {
      this.resultsForm.resultsId = id
      this.resultsForm.resultsStatusId = 11 // 成果鉴定中
      this.resultsForm.submitTimeString = this.getCurrentDateTime() // 提交时间
      resultsApi.updateResults(this.resultsForm)
      // // 成功提示
      this.$message({
        message: '提交成功',
        type: 'success'
      })
      this.getSciResultsList()
      this.getSciResultsList()
    },
    getAllSchoolList() {
      schoolApi.getAllSchoolList().then(response => {
        this.schoolList = response.data
      })
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    getAllResStatusList() {
      statusApi.getAllResStatusList().then(response => {
        this.statusList = response.data
      })
    },
    getAllUserList() {
      userApi.getAllUserList().then(response => {
        this.userList = response.data
      })
    },
    download(url) {
      window.open(url)
      this.$message({
        type: 'success',
        message: '下载成功'
      })
    },
    handleFileUploadSuccess(res) {
      this.resultsForm.resultsUrl = res
      this.$message({
        type: 'success',
        message: '上传成功'
      })
      this.dialogFormVisible = false
      this.dialogFormVisible = true
    },
    getCurrentDateTime() { // 获取当前时间
      const today = new Date()
      const year = today.getFullYear()
      const month = ('0' + (today.getMonth() + 1)).slice(-2)
      const day = ('0' + today.getDate()).slice(-2)
      const hours = ('0' + today.getHours()).slice(-2)
      const minutes = ('0' + today.getMinutes()).slice(-2)
      const seconds = ('0' + today.getSeconds()).slice(-2)
      return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
    }
  }
}
</script>

<style scoped>
.declaration-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 8px;
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}

.page-header .header-content h2 {
  margin: 0 0 4px 0;
  font-size: 20px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 8px;
}

.page-header .subtitle {
  margin: 0;
  font-size: 13px;
  opacity: 0.9;
}

.page-header .el-button {
  background-color: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.3);
  color: white;
  transition: all 0.3s;
}

.page-header .el-button:hover {
  background-color: rgba(255, 255, 255, 0.3);
  border-color: rgba(255, 255, 255, 0.5);
  transform: translateY(-2px);
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-form {
  margin-bottom: 0;
}

.search-form /deep/ .el-form-item {
  margin-bottom: 0;
}

.table-card {
  border-radius: 8px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 6px;
  color: #409eff;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.edit-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 15px 20px;
}

.edit-dialog /deep/ .el-dialog__title {
  color: white;
  font-weight: 600;
}

.edit-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: white;
}

.upload-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
  line-height: 1.4;
}

/* 响应式调整 */
@media (max-width: 768px) {
  .declaration-container {
    padding: 12px;
  }

  .page-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }

  .search-card /deep/ .el-form--inline .el-form-item {
    display: block;
    margin-bottom: 10px;
  }
}
</style>
