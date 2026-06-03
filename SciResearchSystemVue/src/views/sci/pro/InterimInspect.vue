<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="interim-inspect-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-suitcase-1"></i> 中期检查管理</h2>
        <p class="subtitle">管理并审核您的科研项目中期检查</p>
      </div>
    </div>

    <!-- 搜索区域 -->
    <el-card class="search-card" shadow="hover">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item">
                  <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" style="width: 100%;" prefix-icon="el-icon-document"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目学科" class="form-item">
                  <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getSciProList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!-- 项目列表 -->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 项目列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            <span class="index-badge">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="150" align="center" show-overflow-tooltip />
        <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属单位" width="120" align="center" />
        <el-table-column prop="proSubject" label="学科" width="100" align="center" />
        <el-table-column prop="statusDesc" label="项目状态" width="200" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.statusDesc)" size="small">
              <i :class="getStatusIcon(scope.row.statusDesc)"></i>
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="members" label="项目成员" width="100" align="center" show-overflow-tooltip />
        <el-table-column prop="budget" label="预算(万元)" width="100" align="center">
          <template slot-scope="scope">
            <span class="budget-text">¥ {{ scope.row.budget }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="110" align="center" />
        <el-table-column label="操作" width="120" align="center" fixed="right">
          <template slot-scope="scope">
            <div class="action-buttons">
              <el-tooltip content="提交中期检查" placement="top">
                <el-button type="success" size="mini" circle icon="el-icon-check" @click="openFileUI(scope.row.proId)" class="action-btn" />
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 分页组件 -->
    <div class="pagination-wrapper">
      <el-pagination @size-change="handleSizeChange" @current-change="handleCurrentChange"
        :current-page="searchModel.pageNo" :page-sizes="[5, 10, 20, 50]" :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper" :total="total" background>
      </el-pagination>
    </div>
    <!-- 文件信息对话框 -->
    <el-dialog v-drag :title="fileTitle" :visible.sync="dialogFileFormVisible" :close-on-click-modal="false"
      @close="clearFileForm" width="600px" class="file-dialog">
      <div class="dialog-content">
        <el-form ref="proFileFormRef" :model="proForm" label-width="120px" size="small">
          <el-form-item label="项目名称：" prop="proName">
            <el-input v-model="proForm.proName" disabled />
          </el-form-item>
          <el-form-item label="中期检查报告：" prop="interInspectUrl">
            <div class="upload-wrapper">
              <el-input v-model="proForm.interInspectUrl" placeholder="请上传中期检查报告（PDF/Word）" readonly>
              </el-input>
              <div class="upload-actions">
                <el-upload :action="'http://' + serverIp + ':9999/files/upload'" :show-file-list="false"
                  :on-success="handleFileUploadInterInspectSuccess" :accept="'.pdf,.doc,.docx'" style="display:inline">
                  <el-button type="primary" icon="el-icon-upload2" size="small">上传报告</el-button>
                </el-upload>
                <el-button v-if="proForm.interInspectUrl" type="success" icon="el-icon-download" size="small"
                  @click="download(proForm.interInspectUrl)">下载报告</el-button>
              </div>
            </div>
            <div class="upload-tip">支持 PDF、Word 格式文件</div>
          </el-form-item>
        </el-form>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFileFormVisible = false" size="small">取消</el-button>
        <el-button type="primary" @click="pass(proForm.proId)" size="small" icon="el-icon-check">确认提交</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import proApi from '@/api/proManage'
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
      fileTitle: '中期检查报告',
      dialogFileFormVisible: false,
      formLabelWidth: '100px',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: [],
      proForm: {}
    }
  },
  created() { // 构造函数
    this.searchModel.proStatusId = 9 // 中期检查待审核/通过/结题申报中
    this.getUserInfo()
    this.getAllSchoolList()
    this.getAllResultsTypeList()
    this.getAllProStatusList()
    this.getAllUserList()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.proChargeId = response.data.userId
        this.getSciProList()
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getSciProList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getSciProList()
    },
    getSciProList() {
      proApi.getSciProList(this.searchModel).then(response => { // then是回调函数
        this.proList = response.data.rows
        this.total = response.data.total
      })
    },
    openFileUI(id) {
      // 根据ID查询项目
      proApi.getProById(id).then(response => {
        this.proForm = response.data
      })
      this.dialogFileFormVisible = true
    },
    clearFileForm() {
      this.proForm = {}
    },
    saveProFile() {
      // 提交给后台
      this.proForm.updateTimeString = this.getCurrentDateTime() // 修改时间
      proApi.savePro(this.proForm).then(response => {
        // 成功提示
        this.$message({
          message: response.message,
          type: 'success'
        })
        // 关闭对话框
        this.dialogFileFormVisible = false
        // 刷新表格
        this.getSciProList()
      })
    },
    pass(id) {
      this.proForm.proId = id
      this.proForm.proStatusId = 9 // 中期检查待审核
      this.proForm.submitTimeString = this.getCurrentDateTime() // 提交时间
      proApi.updatePro(this.proForm)
      // // 成功提示
      this.$message({
        message: '成功申报',
        type: 'success'
      })
      this.getSciProList()
      this.getSciProList()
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
    getAllProStatusList() {
      statusApi.getAllProStatusList().then(response => {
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
    handleFileUploadInterInspectSuccess(res) {
      this.proForm.interInspectUrl = res
      this.$message({
        type: 'success',
        message: '上传成功'
      })
      this.dialogFileFormVisible = false
      this.dialogFileFormVisible = true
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
    },
    resetSearch() {
      this.searchModel.proName = ''
      this.searchModel.proSubject = ''
      this.searchModel.resultsTypeId = ''
      this.getSciProList()
    },
    getStatusType(status) {
      const statusMap = {
        '校级申报通过': 'success',
        '中期检查申报中': 'warning',
        '中期检查通过': 'success',
        '结题申报中': 'warning',
        '已结题': 'info'
      }
      return statusMap[status] || ''
    },
    getStatusIcon(status) {
      const iconMap = {
        '校级申报通过': 'el-icon-success',
        '中期检查申报中': 'el-icon-time',
        '中期检查通过': 'el-icon-check',
        '结题申报中': 'el-icon-message',
        '已结题': 'el-icon-circle-check'
      }
      return iconMap[status] || 'el-icon-document'
    }
  }
}
</script>

<style scoped>
.interim-inspect-container {
  padding: 20px;
  background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 50%, #f5f7fa 100%);
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-radius: 8px;
  color: white;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

.page-header h2 {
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

.form-item {
  width: 100%;
}

.form-item /deep/ .el-input__wrapper {
  width: 100%;
}

.form-item /deep/ .el-select {
  width: 100%;
}

.form-item /deep/ .el-select .el-input__wrapper {
  width: 100%;
}

.button-col {
  display: flex;
  justify-content: flex-end;
  align-items: flex-start;
}

.button-item {
  margin-bottom: 0;
  white-space: nowrap;
}

.button-item /deep/ .el-form-item__content {
  text-align: right;
  padding-right: 20px;
}

.search-card /deep/ .el-collapse-item__header {
  font-weight: 600;
  color: #409EFF;
  font-size: 14px;
}

.search-card /deep/ .el-collapse-item__arrow {
  color: #409EFF;
}

.table-card {
  border-radius: 8px;
  margin-bottom: 16px;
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
  color: #409EFF;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.pro-table {
  font-size: 13px;
}

.pro-table /deep/ .el-table__header th {
  background-color: #f0f9ff;
  color: #606266;
  font-weight: 600;
}

.pro-table /deep/ .el-table__header th:first-child {
  background-color: #e0f2fe;
}

.pro-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.pro-table /deep/ .el-table__row:hover {
  background-color: #f0f9ff !important;
}

.index-badge {
  display: inline-block;
  padding: 2px 8px;
  background: linear-gradient(135deg, #ecf5ff 0%, #d0e8ff 100%);
  color: #409EFF;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 500;
}

.budget-text {
  color: #409EFF;
  font-weight: 600;
}

.action-buttons {
  display: flex;
  gap: 8px;
  justify-content: center;
}

.action-btn {
  transition: all 0.3s;
}

.action-btn:hover {
  transform: scale(1.1);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.pagination-wrapper /deep/ .el-pagination {
  padding: 8px 20px;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
}

.file-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.file-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 18px;
}

.file-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.file-dialog /deep/ .el-dialog__headerbtn:hover .el-dialog__close {
  color: #f56c6c !important;
}

.file-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f0f9ff;
}

.file-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.dialog-content {
  padding: 10px 0;
}

.upload-wrapper {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.upload-actions {
  display: flex;
  gap: 10px;
}

.upload-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 5px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

@media (max-width: 768px) {
  .interim-inspect-container {
    padding: 10px;
  }

  .action-buttons {
    flex-direction: column;
    gap: 5px;
  }

  .action-btn {
    margin: 0;
  }
}
</style>
