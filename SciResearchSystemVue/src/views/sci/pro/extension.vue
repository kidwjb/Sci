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
    <el-dialog title="延期详情" :visible.sync="detailDialogVisible" width="650px" class="detail-dialog" top="8vh">
      <div class="detail-container">
        <div class="detail-header">
          <div class="header-icon">
            <i class="el-icon-time"></i>
          </div>
          <div class="header-info">
            <h3>{{ detailForm.proName }}</h3>
            <span class="apply-time">申请时间：{{ detailForm.applyTime }}</span>
          </div>
          <div class="header-status">
            <el-tag :type="getStatusType(detailForm.extensionStatusId)" size="large" effect="dark">
              <i class="el-icon-check" v-if="detailForm.extensionStatusId === 26"></i>
              <i class="el-icon-refresh" v-else-if="detailForm.extensionStatusId === 25"></i>
              <i class="el-icon-close" v-else-if="detailForm.extensionStatusId === 27"></i>
              {{ detailForm.statusName }}
            </el-tag>
          </div>
        </div>

        <div class="detail-content">
          <el-card shadow="never" class="info-card">
            <div class="card-title"><i class="el-icon-document"></i> 延期信息</div>
            <div class="date-compare">
              <div class="date-item original">
                <div class="date-label">原结束日期</div>
                <div class="date-value">{{ detailForm.originalEndDate }}</div>
              </div>
              <div class="date-arrow">
                <i class="el-icon-d-arrow-right"></i>
              </div>
              <div class="date-item new">
                <div class="date-label">申请延期至</div>
                <div class="date-value">{{ detailForm.newEndDate }}</div>
              </div>
            </div>
          </el-card>

          <el-card shadow="never" class="info-card">
            <div class="card-title"><i class="el-icon-edit-outline"></i> 延期原因</div>
            <div class="reason-box">
              <p>{{ detailForm.extensionReason }}</p>
            </div>
          </el-card>

          <el-card shadow="never" class="info-card">
            <div class="card-title"><i class="el-icon-s-check"></i> 审核意见</div>
            <div class="audit-section">
              <div class="audit-item" :class="{ school: !detailForm.schoolAuditComment }">
                <div class="audit-header">
                  <div class="audit-icon">
                    <i class="el-icon-office-building"></i>
                  </div>
                  <div class="audit-title">
                    <span class="audit-name">学院审核意见</span>
                    <span v-if="detailForm.schoolAuditTime" class="audit-time">{{ detailForm.schoolAuditTime }}</span>
                  </div>
                  <div class="audit-status">
                    <el-tag v-if="detailForm.schoolAuditComment" size="mini" type="success">已审核</el-tag>
                    <el-tag v-else size="mini" type="info">待审核</el-tag>
                  </div>
                </div>
                <div class="audit-body">
                  <div v-if="detailForm.schoolAuditComment" class="audit-content-text">{{ detailForm.schoolAuditComment }}</div>
                  <div v-else class="audit-content-empty">暂未审核，请耐心等待</div>
                </div>
              </div>
              <div class="audit-item" :class="{ superior: !detailForm.superiorAuditComment }">
                <div class="audit-header">
                  <div class="audit-icon">
                    <i class="el-icon-s-management"></i>
                  </div>
                  <div class="audit-title">
                    <span class="audit-name">上级审核意见</span>
                    <span v-if="detailForm.superiorAuditTime" class="audit-time">{{ detailForm.superiorAuditTime }}</span>
                  </div>
                  <div class="audit-status">
                    <el-tag v-if="detailForm.superiorAuditComment" size="mini" type="success">已审核</el-tag>
                    <el-tag v-else size="mini" type="info">待审核</el-tag>
                  </div>
                </div>
                <div class="audit-body">
                  <div v-if="detailForm.superiorAuditComment" class="audit-content-text">{{ detailForm.superiorAuditComment }}</div>
                  <div v-else class="audit-content-empty">暂未审核，请耐心等待</div>
                </div>
              </div>
            </div>
          </el-card>
        </div>
      </div>
      <div slot="footer" class="dialog-footer-custom">
        <el-button class="btn-close" size="medium" @click="detailDialogVisible = false">
          <i class="el-icon-close"></i> 关 闭
        </el-button>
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

.detail-container {
  background: #f5f7fa;
}

.detail-header {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-radius: 8px;
  margin-bottom: 16px;
}

.detail-header .header-icon {
  width: 56px;
  height: 56px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.detail-header .header-icon i {
  font-size: 28px;
  color: #fff;
}

.detail-header .header-info {
  flex: 1;
}

.detail-header .header-info h3 {
  margin: 0 0 6px 0;
  font-size: 18px;
  color: #fff;
  font-weight: 600;
}

.detail-header .header-info .apply-time {
  font-size: 13px;
  color: rgba(255, 255, 255, 0.85);
}

.detail-header .header-status {
  flex-shrink: 0;
}

.detail-header .header-status /deep/ .el-tag {
  border: none !important;
}

.detail-content {
  padding: 0 4px 8px;
}

.detail-content .info-card {
  margin-bottom: 12px;
  border: none !important;
  border-radius: 8px;
}

.detail-content .info-card /deep/ .el-card__header {
  padding: 12px 16px;
  background: #fff;
  border-bottom: 1px solid #ebeef5;
}

.detail-content .info-card /deep/ .el-card__body {
  padding: 16px;
}

.detail-content .card-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 8px;
}

.detail-content .card-title i {
  color: #409EFF;
  font-size: 16px;
}

.date-compare {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  padding: 20px;
}

.date-compare .date-item {
  flex: 1;
  text-align: center;
  padding: 16px 20px;
  border-radius: 10px;
  position: relative;
}

.date-compare .date-item.original {
  background: linear-gradient(135deg, #fdf6ec 0%, #fef0e6 100%);
  border: 1px solid #f5dab1;
}

.date-compare .date-item.new {
  background: linear-gradient(135deg, #ecf5ff 0%, #e6f2ff 100%);
  border: 1px solid #b3d8fd;
}

.date-compare .date-item .date-label {
  font-size: 12px;
  color: #909399;
  margin-bottom: 8px;
  text-transform: uppercase;
  letter-spacing: 1px;
}

.date-compare .date-item .date-value {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.date-compare .date-item.new .date-value {
  color: #409EFF;
}

.date-compare .date-arrow {
  font-size: 24px;
  color: #909399;
}

.date-compare .date-item.original::before {
  content: '';
  position: absolute;
  left: -8px;
  top: 50%;
  transform: translateY(-50%);
  width: 0;
  height: 0;
  border-top: 6px solid transparent;
  border-bottom: 6px solid transparent;
  border-right: 8px solid #f5dab1;
}

.date-compare .date-item.new::before {
  content: '';
  position: absolute;
  right: -8px;
  top: 50%;
  transform: translateY(-50%);
  width: 0;
  height: 0;
  border-top: 6px solid transparent;
  border-bottom: 6px solid transparent;
  border-left: 8px solid #b3d8fd;
}

.detail-content .reason-box {
  padding: 20px;
  background: linear-gradient(135deg, #f5f7fa 0%, #ecf0f9 100%);
  border-radius: 10px;
  color: #606266;
  line-height: 2;
  font-size: 14px;
  border: 1px solid #e4e7ed;
}

.detail-content .reason-box p {
  margin: 0;
  text-indent: 2em;
}

.audit-section {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.audit-section .audit-item {
  background: #fff;
  border-radius: 10px;
  border: 1px solid #ebeef5;
  overflow: hidden;
  transition: all 0.3s ease;
}

.audit-section .audit-item:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.audit-section .audit-item.school {
  border-left: 4px solid #67c23a;
}

.audit-section .audit-item.superior {
  border-left: 4px solid #409EFF;
}

.audit-section .audit-item {
  border-left: 4px solid #909399;
}

.audit-section .audit-header {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 16px;
  background: linear-gradient(135deg, #fafafa 0%, #f5f5f5 100%);
  border-bottom: 1px solid #ebeef5;
}

.audit-section .audit-icon {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
}

.audit-section .audit-item.school .audit-icon {
  background: linear-gradient(135deg, #e1f3d8 0%, #d4edbc 100%);
  color: #67c23a;
}

.audit-section .audit-item.superior .audit-icon {
  background: linear-gradient(135deg, #d9ecff 0%, #c6e2ff 100%);
  color: #409EFF;
}

.audit-section .audit-item .audit-icon {
  background: linear-gradient(135deg, #f5f7fa 0%, #e4e7ed 100%);
  color: #909399;
}

.audit-section .audit-title {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.audit-section .audit-name {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.audit-section .audit-time {
  font-size: 12px;
  color: #909399;
}

.audit-section .audit-status {
  flex-shrink: 0;
}

.audit-section .audit-body {
  padding: 16px;
}

.audit-section .audit-content-text {
  padding: 14px 16px;
  background: #fafafa;
  border-radius: 8px;
  color: #606266;
  line-height: 1.8;
  font-size: 14px;
  position: relative;
}

.audit-section .audit-content-text::before {
  content: '"';
  position: absolute;
  left: 8px;
  top: 4px;
  font-size: 28px;
  color: #c0c4cc;
  font-family: serif;
}

.audit-section .audit-item.school .audit-content-text::before {
  color: #67c23a;
  opacity: 0.3;
}

.audit-section .audit-item.superior .audit-content-text::before {
  color: #409EFF;
  opacity: 0.3;
}

.audit-section .audit-item.school .audit-content-empty {
  border-left: 3px solid #67c23a;
}

.audit-section .audit-item.superior .audit-content-empty {
  border-left: 3px solid #409EFF;
}

.audit-section .audit-item .audit-content-empty {
  border-left: 3px solid #909399;
}

.audit-section .audit-content-empty {
  padding: 14px 16px;
  background: #f5f7fa;
  border-radius: 8px;
  color: #909399;
  line-height: 1.8;
  font-size: 14px;
  text-align: center;
  font-style: italic;
}

.audit-section .audit-item.school .audit-content-empty {
  border-left: 3px solid #e1f3d8;
}

.audit-section .audit-item.superior .audit-content-empty {
  border-left: 3px solid #d9ecff;
}

.dialog-footer-custom /deep/ .btn-close {
  min-width: 100px;
  padding: 10px 24px;
  border-radius: 20px !important;
  background: #fff !important;
  border: 1px solid #dcdfe6 !important;
  color: #606266 !important;
}

.dialog-footer-custom /deep/ .btn-close:hover {
  border-color: #409EFF !important;
  color: #409EFF !important;
  background: #ecf5ff !important;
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
