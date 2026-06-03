<template>
  <div class="conclusion-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-document-checked"></i> 结题管理</h2>
        <p class="subtitle">管理科研项目结题申请与答辩</p>
      </div>
    </div>

    <!--搜索框-->
    <el-card class="search-card" shadow="hover">
      <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="项目名称" class="form-item">
              <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" style="width: 100%;" prefix-icon="el-icon-document"/>
            </el-form-item>
          </el-col>
          <el-col :span="12" class="button-col">
            <el-form-item class="button-item">
              <el-button type="primary" icon="el-icon-search" size="small" @click="getProList">查询</el-button>
              <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
    </el-card>

    <!--项目列表-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 项目列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="250" show-overflow-tooltip align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="130" align="center" />
        <el-table-column prop="statusDesc" label="项目状态" width="250" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="dark">
              <i :class="getStatusIcon(scope.row.proStatusId)"></i>
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="budget" label="项目预算(元)" width="120" align="center">
          <template slot-scope="scope">
            <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="endDate" label="结束日期" width="120" align="center" />
        <el-table-column label="操作" width="220" align="center" fixed="right">
          <template slot-scope="scope">
            <el-tooltip v-if="canSubmitConclusion(scope.row, 10)" content="申请结题" placement="top">
              <el-button type="success" icon="el-icon-document-checked" size="mini" circle @click="openConclusionDialog(scope.row)" />
            </el-tooltip>
            <el-tooltip v-if="canSubmitConclusion(scope.row, 20)" content="重新申请" placement="top">
              <el-button type="warning" icon="el-icon-refresh" size="mini" circle @click="openConclusionDialog(scope.row)" />
            </el-tooltip>
            <el-tooltip content="查看意见" placement="top">
              <el-button type="primary" icon="el-icon-view" size="mini" circle @click="viewConclusion(scope.row.proId)" />
            </el-tooltip>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!--分页-->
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

    <!--申请结题对话框-->
    <el-dialog title="" :visible.sync="conclusionDialogVisible" width="700px" class="conclusion-dialog" @close="resetConclusionForm" :close-on-click-modal="false" top="calc(50vh - 320px)">
      <div slot="title" class="dialog-title-custom">
        <i class="el-icon-document-checked"></i>
        <span>申请结题</span>
      </div>
      <div class="dialog-content">
        <el-card shadow="hover" class="form-card">
          <div slot="header" class="card-header-custom">
            <i class="el-icon-info"></i>
            <span>项目信息</span>
          </div>
          <el-form ref="conclusionFormRef" :model="conclusionForm" :rules="rules" label-width="100px" class="conclusion-form">
            <el-form-item label="项目名称">
              <el-input v-model="conclusionForm.proName" disabled class="disabled-input">
                <template slot="prefix"><i class="el-icon-suitcase-1"></i></template>
              </el-input>
            </el-form-item>
          </el-form>
        </el-card>

        <el-card shadow="hover" class="form-card">
          <div slot="header" class="card-header-custom">
            <i class="el-icon-upload2"></i>
            <span>结题材料</span>
          </div>
          <el-form ref="conclusionFormRef" :model="conclusionForm" :rules="rules" label-width="100px" class="conclusion-form">
            <el-form-item label="项目结项书" prop="proEndfileUrl">
              <div class="upload-wrapper">
                <el-upload
                  ref="uploadRef"
                  :action="uploadUrl"
                  :headers="{ token: token }"
                  :auto-upload="false"
                  :on-change="handleFileChange"
                  :on-remove="handleFileRemove"
                  :on-success="handleUploadSuccess"
                  :on-error="handleUploadError"
                  :before-upload="beforeUpload"
                  :file-list="fileList"
                  :limit="1"
                  accept=".pdf,.doc,.docx,.zip"
                  class="upload-demo"
                >
                  <el-button size="small" type="primary" icon="el-icon-upload2" class="upload-btn">
                    选择文件
                  </el-button>
                </el-upload>
                <div class="upload-tip">
                  <i class="el-icon-question"></i>
                  支持 pdf、word、zip 格式，文件大小不超过 100MB
                </div>
              </div>
            </el-form-item>
          </el-form>
        </el-card>

        <div class="tip-box">
          <div class="tip-title"><i class="el-icon-info"></i> 温馨提示</div>
          <ul class="tip-list">
            <li><i class="el-icon-document"></i> 结题材料包括：论文、结题报告、专利、文献检索报告等</li>
            <li><i class="el-icon-warning"></i> 请确保上传的结项书内容完整、真实有效</li>
          </ul>
        </div>
      </div>
      <div slot="footer" class="dialog-footer-custom">
        <el-button icon="el-icon-close" size="small" @click="conclusionDialogVisible = false">取 消</el-button>
        <el-button type="primary" icon="el-icon-check" size="small" :loading="submitLoading" @click="submitConclusion">
          提交申请
        </el-button>
      </div>
    </el-dialog>

    <!--结题意见对话框-->
    <el-dialog title="结题意见" :visible.sync="opinionDialogVisible" width="850px" class="detail-dialog">
      <el-table v-if="opinionList.length > 0" :data="opinionList" stripe border class="pro-table">
        <el-table-column prop="conclusionType" label="意见类型" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="scope.row.conclusionType === '学校审核意见' ? 'success' : 'warning'">{{ scope.row.conclusionType }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="conclusionResult" label="结论" width="100" align="center">
          <template slot-scope="scope">
            <el-tag :type="getResultType(scope.row.conclusionResult)">{{ scope.row.conclusionResult || '待审核' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="conclusionScore" label="评分" width="80" align="center">
          <template slot-scope="scope">{{ scope.row.conclusionScore || '-' }}</template>
        </el-table-column>
        <el-table-column prop="conclusionContent" label="意见内容" min-width="200" show-overflow-tooltip />
        <el-table-column prop="auditorName" label="审核人" width="100" align="center" />
        <el-table-column prop="auditTime" label="审核时间" width="160" align="center" />
      </el-table>
      <el-empty v-else description="暂无结题意见" />
      <div slot="footer" class="dialog-footer">
        <el-button @click="opinionDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import conclusionApi from '@/api/conclusionManage'
import statusApi from '@/api/statusManage'
import { serverIp } from '@/serverConfig'

export default {
  data() {
    return {
      searchModel: {
        proName: '',
        proChargeId: this.$store.state.user.userId,
        pageNo: 1,
        pageSize: 10
      },
      schoolList: [],
      conclusionStatusIds: [10, 16, 17, 18, 19, 20],
      proList: [],
      statusList: [],
      total: 0,
      conclusionDialogVisible: false,
      opinionDialogVisible: false,
      submitLoading: false,
      conclusionForm: {
        proId: null,
        proName: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId,
        proEndfileUrl: ''
      },
      opinionList: [],
      fileList: [],
      uploadLoading: false,
      loading: false,
      rules: {
        proEndfileUrl: [{ required: true, message: '请上传项目结项书', trigger: 'change' }]
      },
      uploadUrl: `http://${serverIp}/files/upload`,
      token: localStorage.getItem('token')
    }
  },
  mounted() {
    this.getProList()
    this.getStatusList()
  },
  methods: {
    getProList() {
      proApi.getSciProList(this.searchModel).then(res => {
        this.proList = res.data.rows.filter(item => this.conclusionStatusIds.includes(item.proStatusId))
        this.total = this.proList.length
      })
    },
    getStatusList() {
      statusApi.getStatusList().then(res => {
        this.statusList = res.data.filter(s => s.statusType === 'project')
      })
    },
    resetSearch() {
      this.searchModel = {
        proName: '',
        pageNo: 1,
        pageSize: this.searchModel.pageSize
      }
      this.getProList()
    },
    getStatusType(statusId) {
      const typeMap = {
        8: 'info',        // 执行中
        16: 'warning',    // 结题待审核
        17: 'success',    // 结题校级通过
        18: 'warning',    // 结题答辩待审核
        19: 'success',    // 已结题
        20: 'danger',     // 结题不通过
        21: 'info'        // 已终止
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        8: 'el-icon-video-play',     // 执行中
        16: 'el-icon-time',          // 结题待审核
        17: 'el-icon-circle-check',  // 结题校级通过
        18: 'el-icon-mic',           // 结题答辩待审核
        19: 'el-icon-finished',      // 已结题
        20: 'el-icon-close',         // 结题不通过
        21: 'el-icon-minus'          // 已终止
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    getResultType(result) {
      const typeMap = {
        '通过': 'success',
        '不通过': 'danger',
        '优秀': 'success',
        '良好': 'warning',
        '合格': 'info',
        '待审核': 'info'
      }
      return typeMap[result] || 'info'
    },
    formatBudget(value) {
      if (!value) return '-'
      return Number(value).toLocaleString('zh-CN')
    },
    canSubmitConclusion(pro, status) {
      return pro.proStatusId === status
    },
    openConclusionDialog(pro) {
      this.conclusionForm.proId = pro.proId
      this.conclusionForm.proName = pro.proName
      this.conclusionDialogVisible = true
    },
    resetConclusionForm() {
      this.conclusionForm = {
        proId: null,
        proName: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId,
        proEndfileUrl: ''
      }
      this.fileList = []
      this.$refs.conclusionFormRef && this.$refs.conclusionFormRef.resetFields()
    },
    handleUploadSuccess(res) {
      this.conclusionForm.proEndfileUrl = res.data
      proApi.updatePro({
        proId: this.conclusionForm.proId,
        proEndfileUrl: this.conclusionForm.proEndfileUrl,
        proStatusId: 16
      }).then(() => {
        this.$message.success('结题申请提交成功')
        this.conclusionDialogVisible = false
        this.fileList = []
        this.getProList()
      }).finally(() => {
        this.submitLoading = false
      })
    },
    handleUploadError() {
      this.$message.error('文件上传失败，请重试')
      this.submitLoading = false
    },
    handleFileChange(file, files) {
      this.fileList = files.slice(-1)
    },
    handleFileRemove(file, files) {
      this.fileList = files
      this.conclusionForm.proEndfileUrl = ''
    },
    beforeUpload(file) {
      const isLt100M = file.size / 1024 / 1024 < 100
      if (!isLt100M) {
        this.$message.error('文件大小不能超过100MB')
        return false
      }
      const fileName = file.name.toLowerCase()
      const isAllowed = fileName.endsWith('.pdf') || fileName.endsWith('.doc') || fileName.endsWith('.docx') || fileName.endsWith('.zip')
      if (!isAllowed) {
        this.$message.error('只能上传pdf、word、zip格式的文件')
        return false
      }
    },
    submitConclusion() {
      this.$refs.conclusionFormRef.validate(valid => {
        if (valid) {
          if (this.fileList.length === 0) {
            this.$message.error('请上传项目结项书')
            return
          }
          this.submitLoading = true
          this.$refs.uploadRef.submit()
        }
      })
    },
    viewConclusion(proId) {
      conclusionApi.getConclusionByProId(proId).then(res => {
        this.opinionList = res.data.rows || []
        this.opinionDialogVisible = true
      })
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.searchModel.pageNo = 1
      this.getProList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getProList()
    }
  }
}
</script>

<style scoped>
.conclusion-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background-color: #409EFF;
  border-radius: 8px;
  color: white;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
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
}

.table-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.table-card /deep/ .el-card__header {
  padding: 12px 20px;
  background-color: #f5f7fa;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header span:first-child {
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

.pro-table {
  font-size: 13px;
}

.pro-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.pro-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.budget-value {
  font-weight: 600;
  color: #f56c6c;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.dialog-title-custom {
  display: flex;
  align-items: center;
  font-size: 18px;
  font-weight: 600;
  color: #fff;
}

.dialog-title-custom i {
  margin-right: 10px;
  font-size: 22px;
}

.conclusion-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.conclusion-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
  top: 18px;
  right: 20px;
}

.conclusion-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.conclusion-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.dialog-content {
  max-height: 60vh;
  overflow-y: auto;
}

.form-card {
  margin-bottom: 16px;
  border-radius: 8px;
  border: none;
}

.form-card:last-of-type {
  margin-bottom: 16px;
}

.card-header-custom {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
}

.card-header-custom i {
  margin-right: 8px;
  color: #409EFF;
  font-size: 18px;
}

.conclusion-form {
  margin-top: 10px;
}

.conclusion-form /deep/ .el-form-item__label {
  font-weight: 500;
  color: #606266;
}

.disabled-input /deep/ .el-input__inner {
  background-color: #f0f2f5;
  color: #909399;
  border-color: #dcdfe6;
}

.disabled-input /deep/ .el-input__prefix {
  color: #67c23a;
}

.upload-wrapper {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.upload-btn {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
}

.upload-btn:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #8ec5fc 100%);
}

.upload-tip {
  font-size: 12px;
  color: #909399;
  display: flex;
  align-items: center;
  gap: 4px;
}

.upload-tip i {
  color: #409EFF;
}

.conclusion-textarea /deep/ .el-textarea__inner {
  border-radius: 8px;
  padding: 12px 15px;
}

.tip-box {
  background: linear-gradient(135deg, #ecf5ff 0%, #f0f9ff 100%);
  border: 1px solid #b3d8fd;
  border-radius: 8px;
  padding: 16px 20px;
}

.tip-title {
  font-size: 14px;
  font-weight: 600;
  color: #409EFF;
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.tip-title i {
  font-size: 16px;
}

.tip-list {
  list-style: none;
  padding: 0;
  margin: 0;
}

.tip-list li {
  font-size: 13px;
  color: #606266;
  padding: 6px 0;
  display: flex;
  align-items: flex-start;
  gap: 8px;
  line-height: 1.5;
}

.tip-list li i {
  color: #409EFF;
  margin-top: 2px;
  flex-shrink: 0;
}

.dialog-footer-custom {
  text-align: right;
  padding: 12px 20px;
  background-color: #fff;
  border-top: 1px solid #ebeef5;
}

.dialog-footer-custom /deep/ .el-button {
  padding: 9px 20px;
  border-radius: 6px;
}

.dialog-footer-custom /deep/ .el-button--primary {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
}

.dialog-footer-custom /deep/ .el-button--primary:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #8ec5fc 100%);
}
</style>
