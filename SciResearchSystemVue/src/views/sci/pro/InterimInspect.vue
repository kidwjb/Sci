<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="interim-inspect-container">
    <!--搜索框-->
    <el-card class="search-card" shadow="hover">
      <div class="search-header">
        <i class="el-icon-search search-icon"></i>
        <span class="search-title">查询条件</span>
      </div>
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称" class="search-form-item">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" class="search-input">
            <i slot="prefix" class="el-icon-edit"></i>
          </el-input>
        </el-form-item>
        <el-form-item label="项目学科" class="search-form-item">
          <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable size="small" class="search-input">
            <i slot="prefix" class="el-icon-collection"></i>
          </el-input>
        </el-form-item>
        <el-form-item label="成果类别" class="search-form-item">
          <el-select v-model="searchModel.resultsTypeId" placeholder="请选择" filterable clearable size="small" class="search-select">
            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
              :value="item.resultsTypeId" />
          </el-select>
        </el-form-item>
        <el-form-item class="search-button-group">
          <el-button type="primary" icon="el-icon-search" @click="getSciProList" size="small" class="search-btn">
            查询
          </el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch" size="small" class="reset-btn">
            重置
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>
    <!--结果列表-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="table-header">
        <div class="header-left">
          <i class="el-icon-document"></i>
          <span>项目列表</span>
        </div>
        <div class="header-right">
          <span class="total-text">共 <span class="highlight">{{ total }}</span> 条记录</span>
        </div>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            <span class="index-badge">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="150" align="center" show-overflow-tooltip />
        <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属单位" width="120" align="center" />
        <el-table-column prop="proSubject" label="学科" width="100" align="center" />
        <el-table-column prop="resultsTypeDesc" label="成果类别" width="110" align="center">
          <template slot-scope="scope">
            <el-tag type="info" size="small">{{ scope.row.resultsTypeDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="statusDesc" label="项目状态" width="130" align="center">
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
        <el-table-column label="操作" width="180" fixed="right" align="center">
          <template slot-scope="scope">
            <el-button type="success" size="mini" icon="el-icon-check" @click="pass(scope.row.proId)"
              class="action-btn">
              提交
            </el-button>
            <el-button type="primary" size="mini" icon="el-icon-upload2" @click="openFileUI(scope.row.proId)"
              class="action-btn">
              上传报告
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <!-- 分页组件 -->
    <div class="pagination-container">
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
              <el-input v-model="proForm.interInspectUrl" placeholder="请上传中期检查报告" readonly>
              </el-input>
              <div class="upload-actions">
                <el-upload :action="'http://' + serverIp + ':9999/files/upload'" :show-file-list="false"
                  :on-success="handleFileUploadInterInspectSuccess" style="display:inline">
                  <el-button type="primary" icon="el-icon-upload2" size="small">上传文件</el-button>
                </el-upload>
                <el-button v-if="proForm.interInspectUrl" type="success" icon="el-icon-download" size="small"
                  @click="download(proForm.interInspectUrl)">下载</el-button>
              </div>
            </div>
            <div class="upload-tip">支持 PDF、Word 格式文件</div>
          </el-form-item>
        </el-form>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFileFormVisible = false" size="small">取消</el-button>
        <el-button type="primary" @click="saveProFile" size="small" icon="el-icon-check">确认提交</el-button>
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
    this.searchModel.proStatusId = 4 // 校级申报通过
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
      this.proForm.proStatusId = 5 // 中期检查申报中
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
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 8px;
}

.search-card /deep/ .el-card__body {
  padding: 20px;
}

.search-header {
  display: flex;
  align-items: center;
  margin-bottom: 20px;
  padding-bottom: 15px;
  border-bottom: 1px solid #ebeef5;
}

.search-icon {
  font-size: 18px;
  color: #409eff;
  margin-right: 8px;
}

.search-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.search-item {
  display: flex;
  align-items: center;
  margin-bottom: 20px;
}

.search-item label {
  width: 100px;
  font-size: 15px;
  color: #606266;
  flex-shrink: 0;
  font-weight: 500;
}

.search-input /deep/ .el-input__inner {
  height: 40px;
  font-size: 15px;
}

.search-select /deep/ .el-input__inner {
  height: 40px;
  font-size: 15px;
}

.search-form {
  margin-top: 5px;
}

.search-form /deep/ .el-form-item {
  margin-right: 14px;
  margin-bottom: 14px;
}

.search-form /deep/ .el-form-item__label {
  font-size: 14px;
  font-weight: 500;
  color: #606266;
  padding: 0 8px 0 0;
  line-height: 36px;
}

.search-form /deep/ .el-form-item__content {
  font-size: 14px;
  line-height: 36px;
}

.search-form-item /deep/ .el-input {
  width: 200px;
  font-size: 14px;
}

.search-form-item /deep/ .el-input__inner {
  height: 36px;
  font-size: 14px;
  line-height: 36px;
}

.search-form-item /deep/ .el-select {
  width: 200px;
  font-size: 14px;
}

.search-form-item /deep/ .el-select .el-input__inner {
  height: 36px;
  font-size: 14px;
  line-height: 36px;
}

.search-button-group {
  margin-left: 14px;
}

.search-button-group /deep/ .el-form-item__content {
  display: flex;
  gap: 14px;
}

.search-actions {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
}

.search-btn {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.3);
}

.search-btn:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409eff 100%);
  box-shadow: 0 4px 16px rgba(64, 158, 255, 0.4);
}

.table-card {
  border-radius: 8px;
  margin-bottom: 20px;
}

.table-card /deep/ .el-card__header {
  padding: 15px 20px;
  background: linear-gradient(135deg, #f5f7fa 0%, #e4e7ed 100%);
  border-bottom: 1px solid #ebeef5;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-left {
  display: flex;
  align-items: center;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.header-left i {
  margin-right: 8px;
  color: #409eff;
  font-size: 18px;
}

.header-right {
  font-size: 14px;
  color: #909399;
}

.highlight {
  color: #409eff;
  font-weight: 600;
  font-size: 16px;
}

.pro-table {
  border-radius: 4px;
}

.pro-table /deep/ .el-table__header {
  font-weight: 600;
}

.pro-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-size: 14px;
}

.pro-table /deep/ .el-table__row {
  transition: all 0.3s;
}

.pro-table /deep/ .el-table__row:hover {
  background-color: #f0f9ff;
}

.index-badge {
  display: inline-block;
  padding: 2px 8px;
  background: #ecf5ff;
  color: #409eff;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 500;
}

.budget-text {
  color: #67c23a;
  font-weight: 600;
}

.action-btn {
  margin: 0 3px;
}

.pagination-container {
  display: flex;
  justify-content: flex-end;
  padding: 20px 0;
}

.pagination-container /deep/ .el-pagination {
  padding: 8px 20px;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.05);
}

.file-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  padding: 20px;
}

.file-dialog /deep/ .el-dialog__title {
  color: white;
  font-size: 18px;
  font-weight: 600;
}

.file-dialog /deep/ .el-dialog__close {
  color: white;
}

.file-dialog /deep/ .el-dialog__close:hover {
  color: #f56c6c;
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

  .search-item {
    flex-direction: column;
    align-items: flex-start;
  }

  .search-item label {
    margin-bottom: 5px;
  }

  .search-actions {
    flex-direction: column;
  }

  .search-btn {
    width: 100%;
  }

  .action-btn {
    display: block;
    margin: 5px 0;
  }
}
</style>
