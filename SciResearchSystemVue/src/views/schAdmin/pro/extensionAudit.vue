<template>
  <div class="extension-audit-container">
    <el-card class="search-card">
      <div class="search-header">
        <i class="el-icon-search"></i>
        <span>筛选查询</span>
      </div>
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-office-building" />
        </el-form-item>
        <el-form-item label="申请人">
          <el-input v-model="searchModel.userName" placeholder="请输入申请人" clearable prefix-icon="el-icon-user" />
        </el-form-item>
        <el-form-item label="审核状态">
          <el-select v-model="searchModel.statusId" placeholder="请选择状态" filterable clearable>
            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" @click="getExtensionList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-time"></i> 延期审核列表</span>
        <span class="total-count">共 {{ total }} 条申请</span>
      </div>
      <el-table :data="extensionList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="userName" label="申请人" width="100" align="center" />
        <el-table-column prop="schoolName" label="所属学院" width="130" align="center" />
        <el-table-column label="延期时间" width="220" align="center">
          <template slot-scope="scope">
            <div class="date-range">
              <span class="original-date">
                <i class="el-icon-date"></i> {{ scope.row.originalEndDate }}
              </span>
              <i class="el-icon-arrow-right arrow-icon"></i>
              <span class="new-date">
                <i class="el-icon-calendar"></i> {{ scope.row.newEndDate }}
              </span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="extensionReason" label="延期原因" min-width="150" show-overflow-tooltip align="center">
          <template slot-scope="scope">
            <el-tooltip :content="scope.row.extensionReason" placement="top">
              <span class="reason-text">{{ scope.row.extensionReason }}</span>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column prop="statusName" label="审核状态" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.extensionStatusId)" size="small" effect="plain">
              {{ scope.row.statusName }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button v-if="canSchoolAudit(scope.row)" type="primary" size="small" icon="el-icon-edit" @click="openAuditDialog(scope.row)">审核</el-button>
            <el-button type="info" size="small" icon="el-icon-view" @click="viewDetail(scope.row)">查看详情</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[5, 10, 20, 50]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        class="pagination"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>

    <el-dialog title="延期审核" :visible.sync="auditDialogVisible" width="600px" class="audit-dialog" :close-on-click-modal="false">
      <el-card class="project-info-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>项目基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ auditForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="申请人">{{ auditForm.userName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ auditForm.schoolName }}</el-descriptions-item>
          <el-descriptions-item label="原结束日期">
            <span class="original-text">{{ auditForm.originalEndDate }}</span>
          </el-descriptions-item>
        </el-descriptions>
        <div class="extension-preview">
          <div class="preview-label">
            <i class="el-icon-warning"></i> 申请延期至：
          </div>
          <div class="preview-value">{{ auditForm.newEndDate }}</div>
        </div>
      </el-card>

      <el-card class="audit-form-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-edit-outline"></i>
          <span>审核信息</span>
        </div>
        <el-form ref="auditFormRef" :model="auditForm" :rules="rules" label-width="100px">
          <el-form-item label="审核结果" prop="extensionStatusId">
            <el-radio-group v-model="auditForm.extensionStatusId">
              <el-radio :label="26">
                <span class="radio-label pass"><i class="el-icon-circle-check"></i> 通过</span>
              </el-radio>
              <el-radio :label="27">
                <span class="radio-label reject"><i class="el-icon-circle-close"></i> 不通过</span>
              </el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="审核意见" prop="schoolAuditComment">
            <el-input v-model="auditForm.schoolAuditComment" type="textarea" :rows="4" placeholder="请输入审核意见..." maxlength="300" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="auditDialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitSchoolAudit">提交审核</el-button>
      </div>
    </el-dialog>

    <el-dialog title="延期详情" :visible.sync="detailDialogVisible" width="700px" class="detail-dialog">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-document"></i>
          <span>项目信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ detailInfo.proName }}</el-descriptions-item>
          <el-descriptions-item label="申请人">{{ detailInfo.userName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ detailInfo.schoolName }}</el-descriptions-item>
          <el-descriptions-item label="项目预算">¥ {{ detailInfo.budget | formatMoney }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-time"></i>
          <span>延期信息</span>
        </div>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="原结束日期">
            <span class="original-text"><i class="el-icon-date"></i> {{ detailInfo.originalEndDate }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="申请延期至">
            <span class="new-text"><i class="el-icon-calendar"></i> {{ detailInfo.newEndDate }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="延期时长">
            <el-tag type="warning" size="small">{{ calculateDuration(detailInfo.originalEndDate, detailInfo.newEndDate) }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="延期原因">{{ detailInfo.extensionReason }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-circle-check"></i>
          <span>审核结果</span>
        </div>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="审核状态">
            <el-tag :type="getStatusType(detailInfo.extensionStatusId)" size="small">{{ detailInfo.statusName }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="审核意见" v-if="detailInfo.schoolAuditComment">{{ detailInfo.schoolAuditComment }}</el-descriptions-item>
          <el-descriptions-item label="审核时间" v-if="detailInfo.schoolAuditTime">{{ formatTime(detailInfo.schoolAuditTime) }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
    </el-dialog>
  </div>
</template>

<script>
import extensionApi from '@/api/extensionManage'
import statusApi from '@/api/statusManage'

export default {
  filters: {
    formatMoney(value) {
      if (!value) return '0.00'
      return Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2 })
    }
  },
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        userName: '',
        statusId: null,
        pageNo: 1,
        pageSize: 10
      },
      extensionList: [],
      statusList: [],
      total: 0,
      auditDialogVisible: false,
      detailDialogVisible: false,
      auditForm: {
        extensionId: null,
        proName: '',
        userName: '',
        schoolName: '',
        originalEndDate: '',
        newEndDate: '',
        extensionStatusId: 26,
        schoolAuditComment: '',
        schoolAuditorId: this.$store.state.user.userId
      },
      detailInfo: {},
      rules: {
        extensionStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }],
        schoolAuditComment: [{ required: true, message: '请输入审核意见', trigger: 'blur' }]
      }
    }
  },
  mounted() {
    this.getExtensionList()
    this.getStatusList()
  },
  methods: {
    getExtensionList() {
      this.loading = true
      extensionApi.getSchoolExtensionList(this.searchModel).then(res => {
        this.extensionList = res.data.rows
        this.total = res.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    getStatusList() {
      statusApi.getStatusList().then(res => {
        this.statusList = res.data.filter(s => s.statusType === 'project' && s.statusName.includes('延期'))
      })
    },
    resetSearch() {
      this.searchModel.proName = ''
      this.searchModel.userName = ''
      this.searchModel.statusId = null
      this.searchModel.pageNo = 1
      this.getExtensionList()
    },
    getStatusType(statusId) {
      const typeMap = {
        25: 'warning',
        26: 'success',
        27: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    canSchoolAudit(row) {
      return row.extensionStatusId === 25
    },
    formatTime(time) {
      if (!time) return '-'
      return time.substring(0, 16)
    },
    calculateDuration(start, end) {
      if (!start || !end) return '-'
      const startDate = new Date(start)
      const endDate = new Date(end)
      const diff = Math.ceil((endDate - startDate) / (1000 * 60 * 60 * 24))
      if (diff <= 0) return '-'
      if (diff <= 30) return `${diff} 天`
      const months = Math.floor(diff / 30)
      const days = diff % 30
      return `${months} 个月 ${days} 天`
    },
    openAuditDialog(row) {
      this.auditForm.extensionId = row.extensionId
      this.auditForm.proName = row.proName
      this.auditForm.userName = row.userName
      this.auditForm.schoolName = row.schoolName
      this.auditForm.originalEndDate = row.originalEndDate
      this.auditForm.newEndDate = row.newEndDate
      this.auditForm.extensionStatusId = 26
      this.auditForm.schoolAuditComment = ''
      this.auditDialogVisible = true
    },
    submitSchoolAudit() {
      this.$refs.auditFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交审核...' })
          extensionApi.schoolAudit(this.auditForm).then(() => {
            loading.close()
            this.$message.success('审核成功')
            this.auditDialogVisible = false
            this.getExtensionList()
          }).catch(() => {
            loading.close()
          })
        }
      })
    },
    viewDetail(row) {
      this.detailInfo = { ...row }
      this.detailDialogVisible = true
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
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
.extension-audit-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 8px;
}

.search-header {
  font-size: 16px;
  font-weight: 600;
  color: #409eff;
  margin-bottom: 20px;
  padding-bottom: 10px;
  border-bottom: 1px solid #ebeef5;
}

.search-header i {
  margin-right: 8px;
}

.search-form {
  margin-top: 10px;
}

.search-form >>> .el-form-item {
  margin-bottom: 0;
}

.search-form >>> .el-input {
  width: 200px;
}

.table-card {
  border-radius: 8px;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.table-header i {
  margin-right: 8px;
  color: #e6a23c;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.date-range {
  display: flex;
  align-items: center;
  justify-content: center;
}

.original-date {
  color: #909399;
  font-size: 13px;
}

.new-date {
  color: #409eff;
  font-weight: 500;
}

.arrow-icon {
  margin: 0 8px;
  color: #67c23a;
}

.reason-text {
  color: #606266;
  font-size: 13px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.audit-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
  padding: 15px 20px;
}

.audit-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.audit-dialog >>> .el-dialog__close {
  color: #fff;
}

.detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #909399 0%, #a6a9ad 100%);
  color: #fff;
  padding: 15px 20px;
}

.detail-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.detail-dialog >>> .el-dialog__close {
  color: #fff;
}

.project-info-card,
.audit-form-card,
.detail-card {
  margin-bottom: 15px;
  border-radius: 8px;
}

.card-header {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 8px;
  color: #409eff;
}

.extension-preview {
  margin-top: 15px;
  padding: 12px;
  background: #ecf5ff;
  border-radius: 4px;
  border: 1px solid #b3d8ff;
}

.preview-label {
  color: #606266;
  font-size: 13px;
  margin-bottom: 5px;
}

.preview-label i {
  margin-right: 4px;
}

.preview-value {
  font-size: 18px;
  font-weight: 600;
  color: #409eff;
}

.radio-label {
  font-size: 14px;
  padding-left: 5px;
}

.radio-label i {
  margin-right: 4px;
}

.radio-label.pass {
  color: #67c23a;
}

.radio-label.reject {
  color: #f56c6c;
}

.dialog-footer {
  text-align: right;
}

.original-text {
  color: #909399;
}

.original-text i {
  margin-right: 4px;
}

.new-text {
  color: #409eff;
  font-weight: 500;
}

.new-text i {
  margin-right: 4px;
}

.table-card >>> .el-table th {
  background-color: #fafafa;
  color: #606266;
  font-weight: 600;
}

.table-card >>> .el-table tr:hover > td {
  background-color: #ecf5ff;
}
</style>
