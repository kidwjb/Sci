<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-time"></i> 延期管理</h2>
        <p class="subtitle">管理您的项目延期申请</p>
      </div>
    </div>

    <!--搜索框-->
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
                <el-form-item label="审核状态" class="form-item">
                  <el-select v-model="searchModel.statusId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getExtensionList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!--延期列表-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-time" /> 延期管理</span>
        <div>
          <span class="total-count">共 {{ total }} 条记录</span>
          <el-button type="primary" icon="el-icon-plus" size="small" class="add-btn" @click="openAddDialog">申请延期</el-button>
        </div>
      </div>
      <el-table :data="extensionList" stripe border highlight-current-row class="pro-table">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="originalEndDate" label="原结束日期" width="120" align="center" />
        <el-table-column prop="newEndDate" label="申请延期至" width="120" align="center">
          <template slot-scope="scope">
            <el-tag type="warning" size="small">{{ scope.row.newEndDate }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="extensionDays" label="延期天数" width="90" align="center">
          <template slot-scope="scope">{{ scope.row.extensionDays || '-' }} 天</template>
        </el-table-column>
        <el-table-column prop="extensionReason" label="延期原因" min-width="150" show-overflow-tooltip align="center" />
        <el-table-column prop="statusName" label="审核状态" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.extensionStatusId)">{{ scope.row.statusName }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="applyTime" label="申请时间" width="160" align="center" />
        <el-table-column label="操作" width="100" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-view" size="mini" @click="viewDetail(scope.row)">详情</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!--分页-->
    <el-pagination
      :current-page="searchModel.pageNo"
      :page-sizes="[5, 10, 20, 50]"
      :page-size="searchModel.pageSize"
      layout="total, sizes, prev, pager, next, jumper"
      :total="total"
      @size-change="handleSizeChange"
      @current-change="handleCurrentChange"
    />

    <!--申请延期对话框-->
    <el-dialog title="申请延期" :visible.sync="addDialogVisible" width="750px" class="detail-dialog add-dialog" @close="clearForm">
      <div class="add-dialog-content">
          <div class="dialog-info-banner">
            <i class="el-icon-time"></i>
            <span>请填写延期申请信息</span>
          </div>
        <el-form ref="extensionFormRef" :model="extensionForm" :rules="rules" label-width="110px" class="extension-form">
          <el-row :gutter="24">
            <el-col :span="12">
              <el-form-item label="选择项目" prop="proId">
                <el-select v-model="extensionForm.proId" placeholder="请选择需要延期的项目" filterable class="full-width" @change="onProChange">
                  <el-option v-for="item in proList" :key="item.proId" :label="item.proName" :value="item.proId" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="原结束日期">
                <el-input v-model="extensionForm.originalEndDate" disabled class="disabled-input">
                  <template slot="prefix"><i class="el-icon-calendar"></i></template>
                </el-input>
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="24">
            <el-col :span="12">
              <el-form-item label="申请延期至" prop="newEndDate">
                <el-date-picker v-model="extensionForm.newEndDate" type="date" placeholder="选择延期日期" value-format="yyyy-MM-dd" class="full-width" :disabled-date="disabledDate" />
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item label="延期原因" prop="extensionReason">
            <el-input v-model="extensionForm.extensionReason" type="textarea" :rows="4" placeholder="请详细说明延期原因（如：研究进度受阻、外部条件变化等），以便审核人员了解情况" maxlength="500" show-word-limit />
          </el-form-item>
        </el-form>
      </div>
      <div slot="footer" class="dialog-footer-custom">
        <el-button class="btn-cancel" @click="addDialogVisible = false">
          <i class="el-icon-close"></i> 取 消
        </el-button>
        <el-button type="primary" class="btn-submit" :loading="submitLoading" @click="submitExtension">
          <i class="el-icon-check"></i> 提 交
        </el-button>
      </div>
    </el-dialog>

    <!--延期详情对话框-->
    <el-dialog title="延期详情" :visible.sync="detailDialogVisible" width="600px" class="detail-dialog">
      <el-descriptions :column="2" border class="detail-descriptions">
        <el-descriptions-item label="项目名称" :span="2">{{ detailForm.proName }}</el-descriptions-item>
        <el-descriptions-item label="原结束日期">{{ detailForm.originalEndDate }}</el-descriptions-item>
        <el-descriptions-item label="申请延期至">
          <el-tag type="warning" size="small">{{ detailForm.newEndDate }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="审核状态">
          <el-tag :type="getStatusType(detailForm.extensionStatusId)">{{ detailForm.statusName }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="申请时间" :span="2">{{ detailForm.applyTime }}</el-descriptions-item>
        <el-descriptions-item label="延期原因" :span="2">
          <div class="reason-content">{{ detailForm.extensionReason }}</div>
        </el-descriptions-item>
        <el-descriptions-item v-if="detailForm.schoolAuditComment" label="学院审核意见" :span="2">
          <div class="audit-content">{{ detailForm.schoolAuditComment }}</div>
        </el-descriptions-item>
        <el-descriptions-item v-if="detailForm.superiorAuditComment" label="上级审核意见" :span="2">
          <div class="audit-content">{{ detailForm.superiorAuditComment }}</div>
        </el-descriptions-item>
      </el-descriptions>
      <div slot="footer" class="dialog-footer">
        <el-button @click="detailDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import extensionApi from '@/api/extensionManage'
import proApi from '@/api/proManage'
import statusApi from '@/api/statusManage'

export default {
  data() {
    return {
      searchModel: {
        userId: this.$store.state.user.userId,
        proName: '',
        statusId: null,
        pageNo: 1,
        pageSize: 10
      },
      extensionList: [],
      proList: [],
      statusList: [],
      total: 0,
      addDialogVisible: false,
      detailDialogVisible: false,
      submitLoading: false,
      extensionForm: {
        proId: null,
        proName: '',
        originalEndDate: '',
        newEndDate: '',
        extensionDays: 0,
        extensionReason: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId
      },
      detailForm: {},
      rules: {
        proId: [{ required: true, message: '请选择项目', trigger: 'change' }],
        newEndDate: [{ required: true, message: '请选择延期日期', trigger: 'change' }],
        extensionReason: [{ required: true, message: '请输入延期原因', trigger: 'blur' }]
      }
    }
  },
  mounted() {
    this.getExtensionList()
    this.getStatusList()
  },
  methods: {
    getExtensionList() {
      extensionApi.getSciExtensionList(this.searchModel).then(res => {
        this.extensionList = res.data.rows
        this.extensionList.forEach(item => {
          if (item.originalEndDate && item.newEndDate) {
            const start = new Date(item.originalEndDate)
            const end = new Date(item.newEndDate)
            item.extensionDays = Math.ceil((end - start) / (1000 * 60 * 60 * 24))
          }
        })
        this.total = res.data.total
      })
    },
    getProListForSelect() {
      proApi.getSciProList({
        proChargeId: this.$store.state.user.userId,
        pageNo: 1,
        pageSize: 500
      }).then(res => {
        this.proList = res.data.rows || []
      })
    },
    getStatusList() {
      statusApi.getStatusList().then(res => {
        this.statusList = res.data.filter(s => s.statusType === 'project' && s.statusName.includes('延期'))
      })
    },
    resetSearch() {
      this.searchModel = {
        userId: this.$store.state.user.userId,
        proName: '',
        statusId: null,
        pageNo: 1,
        pageSize: this.searchModel.pageSize
      }
      this.getExtensionList()
    },
    onProChange(proId) {
      if (!proId) return
      proApi.getProById(proId).then(res => {
        const pro = res.data
        this.extensionForm.proName = pro.proName
        this.extensionForm.originalEndDate = pro.endDate || ''
      })
    },
    disabledDate(date) {
      if (!this.extensionForm.originalEndDate) return false
      const minDate = new Date(this.extensionForm.originalEndDate)
      const maxDate = new Date(this.extensionForm.originalEndDate)
      maxDate.setFullYear(maxDate.getFullYear() + 1)
      return date < minDate || date > maxDate
    },
    openAddDialog() {
      this.clearForm()
      this.getProListForSelect()
      this.addDialogVisible = true
    },
    submitExtension() {
      this.$refs.extensionFormRef.validate(valid => {
        if (valid) {
          this.submitLoading = true
          if (this.extensionForm.originalEndDate && this.extensionForm.newEndDate) {
            const start = new Date(this.extensionForm.originalEndDate)
            const end = new Date(this.extensionForm.newEndDate)
            const diffTime = end - start
            this.extensionForm.extensionDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24))
          }
          extensionApi.addExtension(this.extensionForm).then(() => {
            this.$message.success('延期申请提交成功')
            this.addDialogVisible = false
            this.getExtensionList()
            this.clearForm()
          }).finally(() => {
            this.submitLoading = false
          })
        }
      })
    },
    viewDetail(row) {
      extensionApi.getExtensionById(row.extensionId).then(res => {
        this.detailForm = res.data
        this.detailDialogVisible = true
      })
    },
    clearForm() {
      this.extensionForm = {
        proId: null,
        proName: '',
        originalEndDate: '',
        newEndDate: '',
        extensionDays: 0,
        extensionReason: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId
      }
      this.$refs.extensionFormRef && this.$refs.extensionFormRef.resetFields()
    },
    getStatusType(statusId) {
      const typeMap = {
        25: 'warning',
        26: 'success',
        27: 'danger',
        '待审核': 'info',
        '审核中': 'warning',
        '已通过': 'success',
        '未通过': 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.searchModel.pageNo = 1
      this.getExtensionList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getExtensionList()
    }
  }
}
</script>

<style scoped>
.pro-list-container {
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
  margin-bottom: 15px;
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

.card-header > div {
  display: flex;
  align-items: center;
  gap: 12px;
}

.add-btn {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%) !important;
  border: none !important;
  border-radius: 20px !important;
  font-weight: 500 !important;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3) !important;
  transition: all 0.3s ease !important;
}

.add-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4) !important;
}

.add-btn i {
  margin-right: 4px;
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
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.pro-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.pro-table /deep/ .el-table__body td {
  text-align: center !important;
}

.pro-table /deep/ .el-table__body td .cell {
  text-align: center !important;
}

.pro-table /deep/ .el-table .cell {
  text-align: center;
  display: flex !important;
  justify-content: center;
  align-items: center;
}

.full-width {
  width: 100%;
}

.disabled-input /deep/ .el-input__inner {
  background-color: #f5f7fa;
  color: #606266;
}

.add-dialog /deep/ .el-dialog__body {
  padding: 0;
  background: linear-gradient(180deg, #f5f7fa 0%, #fff 30%);
}

.dialog-info-banner {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  padding: 16px 24px;
  margin: 20px 24px 0;
  background: linear-gradient(135deg, #e6f4ff 0%, #bae0ff 100%);
  border: 1px solid #91caff;
  border-radius: 8px;
  font-size: 14px;
  font-weight: 500;
  color: #409eff;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.15);
}

.dialog-info-banner i {
  font-size: 18px;
  color: #409eff;
}

.add-dialog-content {
  padding-bottom: 8px;
}

.dialog-content {
  padding: 24px 30px;
}

.dialog-header-icon {
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 20px;
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.3);
}

.dialog-header-icon i {
  font-size: 28px;
  color: #fff;
}

.extension-form {
  background: #fff;
  padding: 28px;
  border-radius: 12px;
  box-shadow: 0 2px 16px rgba(0, 0, 0, 0.06);
  border: 1px solid #e8f4ff;
}

.extension-form /deep/ .el-form-item {
  margin-bottom: 22px;
}

.extension-form /deep/ .el-form-item__label {
  font-weight: 500;
  color: #303133;
  font-size: 14px;
  padding-right: 8px;
}

.form-item-row /deep/ .el-form-item__content {
  display: flex;
  align-items: center;
}

.extension-form /deep/ .el-input__wrapper,
.extension-form /deep/ .el-select .el-input__wrapper {
  border-radius: 8px;
  transition: all 0.3s ease;
  border-color: #dcdfe6;
}

.extension-form /deep/ .el-input__wrapper:hover,
.extension-form /deep/ .el-select .el-input__wrapper:hover {
  border-color: #409EFF;
}

.extension-form /deep/ .el-input__wrapper.is-focus,
.extension-form /deep/ .el-select .el-input__wrapper.is-focus {
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1) !important;
  border-color: #409EFF;
}

.extension-form /deep/ .el-textarea__inner {
  border-radius: 8px;
  resize: none;
  transition: all 0.3s ease;
  border-color: #dcdfe6;
}

.extension-form /deep/ .el-textarea__inner:hover {
  border-color: #409EFF;
}

.extension-form /deep/ .el-textarea__inner:focus {
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1) !important;
  border-color: #409EFF;
}

.disabled-input /deep/ .el-input__inner {
  background-color: #f5f7fa;
  color: #909399;
  border-color: #e4e7ed;
}

.detail-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 18px;
}

.detail-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.detail-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.detail-descriptions /deep/ .el-descriptions-item__label {
  background-color: #f5f7fa;
  font-weight: 500;
  color: #606266;
}

.detail-descriptions /deep/ .el-descriptions-item__content {
  color: #303133;
}

.reason-content,
.audit-content {
  padding: 8px 12px;
  background-color: #f5f7fa;
  border-radius: 4px;
  line-height: 1.6;
}

.dialog-footer-custom {
  display: flex;
  justify-content: center;
  gap: 16px;
  padding: 20px 24px;
  background: linear-gradient(180deg, #fff 0%, #ecf5ff 100%);
  border-top: 1px solid #ecf5ff;
}

.dialog-footer-custom /deep/ .el-button {
  min-width: 120px;
  padding: 12px 28px;
  border-radius: 24px !important;
  font-weight: 500;
  font-size: 14px;
  transition: all 0.3s ease;
}

.dialog-footer-custom /deep/ .btn-cancel {
  background: #fff !important;
  border: 1px solid #dcdfe6 !important;
  color: #606266 !important;
}

.dialog-footer-custom /deep/ .btn-cancel:hover {
  border-color: #409EFF !important;
  color: #409EFF !important;
  background: #ecf5ff !important;
}

.dialog-footer-custom /deep/ .btn-submit {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%) !important;
  border: none !important;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3) !important;
}

.dialog-footer-custom /deep/ .btn-submit:hover {
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4) !important;
  transform: translateY(-2px);
}

.dialog-footer-custom /deep/ .el-button i {
  margin-right: 6px;
}

@media (max-width: 768px) {
  .pro-list-container {
    padding: 12px;
  }

  .search-card /deep/ .el-form--inline .el-form-item {
    display: block;
    margin-bottom: 10px;
  }

  .detail-dialog /deep/ .el-dialog {
    width: 95% !important;
  }
}
</style>
