<template>
  <div>
    <!--搜索框-->
    <el-card class="search-card">
      <div class="search-bar">
        <div class="search-inputs">
          <el-input v-model="searchModel.proName" placeholder="项目名称" clearable class="search-item">
            <template slot="prepend"><i class="el-icon-document"></i></template>
          </el-input>
          <el-select v-model="searchModel.statusId" placeholder="审核状态" filterable clearable class="search-item">
            <template slot="prepend"><i class="el-icon-s-order"></i></template>
            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
          </el-select>
        </div>
        <div class="search-buttons">
          <el-button type="primary" icon="el-icon-search" @click="getExtensionList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
          <el-button type="success" icon="el-icon-plus" @click="openAddDialog">申请延期</el-button>
        </div>
      </div>
    </el-card>

    <!--延期列表-->
    <el-card class="table-card">
      <div slot="header" class="card-header">
        <span><i class="el-icon-time" /> 延期管理</span>
        <span class="total-count">共 {{ total }} 条记录</span>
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
    <el-dialog title="申请延期" :visible.sync="addDialogVisible" width="600px" class="detail-dialog" @close="clearForm">
      <el-form ref="extensionFormRef" :model="extensionForm" :rules="rules" label-width="110px">
        <el-form-item label="选择项目" prop="proId">
          <el-select v-model="extensionForm.proId" placeholder="请选择项目" filterable class="full-width" @change="onProChange">
            <el-option v-for="item in proList" :key="item.proId" :label="item.proName" :value="item.proId" />
          </el-select>
        </el-form-item>
        <el-form-item label="原结束日期">
          <el-input v-model="extensionForm.originalEndDate" disabled class="disabled-input" />
        </el-form-item>
        <el-form-item label="申请延期至" prop="newEndDate">
          <el-date-picker v-model="extensionForm.newEndDate" type="date" placeholder="选择延期日期" value-format="yyyy-MM-dd" class="full-width" :disabled-date="disabledDate" />
        </el-form-item>
        <el-form-item label="延期原因" prop="extensionReason">
          <el-input v-model="extensionForm.extensionReason" type="textarea" :rows="4" placeholder="请详细说明延期原因" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="addDialogVisible = false">取 消</el-button>
        <el-button type="primary" :loading="submitLoading" @click="submitExtension">提 交</el-button>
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
        originalEndDate: '',
        newEndDate: '',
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
    this.getProList()
    this.getStatusList()
  },
  methods: {
    getExtensionList() {
      extensionApi.getSciExtensionList(this.searchModel).then(res => {
        this.extensionList = res.data.rows
        this.total = res.data.total
      })
    },
    getProList() {
      proApi.getSciProList({ userId: this.$store.state.user.userId, pageNo: 1, pageSize: 100 }).then(res => {
        this.proList = res.data.rows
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
      const pro = this.proList.find(p => p.proId === proId)
      if (pro) {
        this.extensionForm.originalEndDate = pro.endDate
      }
    },
    disabledDate(date) {
      if (!this.extensionForm.originalEndDate) return false
      const minDate = new Date(this.extensionForm.originalEndDate)
      const maxDate = new Date(this.extensionForm.originalEndDate)
      maxDate.setFullYear(maxDate.getFullYear() + 1)
      return date < minDate || date > maxDate
    },
    openAddDialog() {
      this.addDialogVisible = true
    },
    submitExtension() {
      this.$refs.extensionFormRef.validate(valid => {
        if (valid) {
          this.submitLoading = true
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
        originalEndDate: '',
        newEndDate: '',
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

<style>
.search-card {
  margin-bottom: 15px;
}

.search-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 15px;
}

.search-inputs {
  display: flex;
  gap: 10px;
  flex: 1;
  flex-wrap: nowrap;
}

.search-buttons {
  display: flex;
  gap: 8px;
  flex-shrink: 0;
}

.search-item {
  width: 180px;
}

.search-card /deep/ .el-input__inner,
.search-card /deep/ .el-select .el-input__inner,
.search-card /deep/ .el-button {
  border-radius: 20px;
}

.table-card {
  margin-bottom: 15px;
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
  margin-right: 8px;
  color: #409eff;
}

.total-count {
  font-size: 13px;
  color: #909399;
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
  text-align: center;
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

.detail-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 15px 20px;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
}

.detail-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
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

.dialog-footer {
  text-align: center;
}

.dialog-footer /deep/ .el-button {
  min-width: 100px;
  padding: 12px 30px;
}
</style>
