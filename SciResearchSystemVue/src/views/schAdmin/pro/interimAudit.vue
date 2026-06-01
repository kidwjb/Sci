<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="audit-container">
    <!-- 统计卡片区域 -->
    <el-row :gutter="20" class="stat-cards">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card pending">
          <div class="stat-icon">
            <i class="el-icon-document-copy" />
          </div>
          <div class="stat-content">
            <div class="stat-value">{{ total }}</div>
            <div class="stat-label">待审核项目</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card today">
          <div class="stat-icon">
            <i class="el-icon-date" />
          </div>
          <div class="stat-content">
            <div class="stat-value">{{ todayCount }}</div>
            <div class="stat-label">今日提交</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card passed">
          <div class="stat-icon">
            <i class="el-icon-circle-check" />
          </div>
          <div class="stat-content">
            <div class="stat-value">{{ passedCount }}</div>
            <div class="stat-label">本月通过</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card rejected">
          <div class="stat-icon">
            <i class="el-icon-circle-close" />
          </div>
          <div class="stat-content">
            <div class="stat-value">{{ rejectedCount }}</div>
            <div class="stat-label">本月驳回</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 搜索筛选区域 -->
    <el-card class="search-card" shadow="never">
      <el-row :gutter="15" class="search-row">
        <el-col :span="8">
          <span class="search-label">项目名称</span>
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-search" />
        </el-col>
        <el-col :span="8">
          <span class="search-label">负责人</span>
          <el-select v-model="searchModel.proChargeId" placeholder="请选择负责人" filterable clearable>
            <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
          </el-select>
        </el-col>
        <el-col :span="8">
          <span class="search-label">项目学科</span>
          <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable prefix-icon="el-icon-notebook-2" />
        </el-col>
      </el-row>
      <el-row :gutter="15" class="search-row button-row">
        <el-col :span="8">
          <span class="search-label">成果类别</span>
          <el-select v-model="searchModel.resultsTypeId" placeholder="请选择成果类别" filterable clearable>
            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
          </el-select>
        </el-col>
        <el-col :span="16">
          <div class="button-group">
            <el-button type="primary" icon="el-icon-search" @click="getProAuditList">查询</el-button>
            <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
          </div>
        </el-col>
      </el-row>
    </el-card>

    <!-- 批量操作栏 -->
    <el-card class="table-toolbar" shadow="never" v-if="selectedProjects.length > 0">
      <div class="selection-info">
        <span>已选择 <el-tag type="primary">{{ selectedProjects.length }}</el-tag> 项</span>
        <el-button type="success" size="small" icon="el-icon-check" @click="batchPass">批量通过</el-button>
        <el-button type="danger" size="small" icon="el-icon-close" @click="batchReject">批量驳回</el-button>
        <el-button type="text" icon="el-icon-delete" @click="clearSelection">清空选择</el-button>
      </div>
    </el-card>

    <!-- 结果列表 -->
    <el-card class="table-card" shadow="never">
      <div slot="header" class="table-header">
        <span><i class="el-icon-document" /> 中期检查列表</span>
      </div>
      <el-table :data="proList" stripe border v-loading="loading" @selection-change="handleSelectionChange">
        <el-table-column type="selection" width="50" align="center" />
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip />
        <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属单位" width="140" align="center" show-overflow-tooltip />
        <el-table-column prop="proSubject" label="学科" width="120" align="center" />
        <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" align="center" />
        <el-table-column prop="statusDesc" label="状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="light">
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="budget" label="预算(元)" width="110" align="center">
          <template slot-scope="scope">
            <span class="budget-text">{{ formatBudget(scope.row.budget) }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="submitTime" label="提交时间" width="160" align="center" />
        <el-table-column label="操作" width="200" fixed="right" align="center">
          <template slot-scope="scope">
            <el-button type="text" size="small" icon="el-icon-view" @click="openDetailDialog(scope.row)">详情</el-button>
            <el-divider direction="vertical" />
            <el-button type="text" size="small" icon="el-icon-check" class="pass-btn" @click="pass(scope.row)">通过</el-button>
            <el-button type="text" size="small" icon="el-icon-close" class="reject-btn" @click="openRejectDialog(scope.row)">驳回</el-button>
          </template>
        </el-table-column>
      </el-table>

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
    </el-card>

    <!-- 项目详情对话框 -->
    <el-dialog :title="dialogTitle" :visible.sync="dialogFormVisible" width="900px" :close-on-click-modal="false" @close="clearForm" class="detail-dialog">
      <el-tabs v-model="activeTab" type="border-card">
        <el-tab-pane label="基本信息" name="basic">
          <el-descriptions :column="2" border size="small">
            <el-descriptions-item label="项目名称">{{ proForm.proName }}</el-descriptions-item>
            <el-descriptions-item label="项目负责人">
              <el-tag size="small" type="info">{{ proForm.proChargeName }}</el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="所属单位">{{ proForm.schoolDesc }}</el-descriptions-item>
            <el-descriptions-item label="项目学科">{{ proForm.proSubject }}</el-descriptions-item>
            <el-descriptions-item label="成果类别">{{ proForm.resultsTypeDesc }}</el-descriptions-item>
            <el-descriptions-item label="项目状态">
              <el-tag :type="getStatusType(proForm.proStatusId)" size="small">{{ proForm.statusDesc }}</el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="项目成员">{{ proForm.members }}</el-descriptions-item>
            <el-descriptions-item label="项目预算">
              <span class="budget-text">{{ formatBudget(proForm.budget) }}</span> 元
            </el-descriptions-item>
            <el-descriptions-item label="提交时间" :span="2">{{ proForm.submitTime }}</el-descriptions-item>
          </el-descriptions>
        </el-tab-pane>
        <el-tab-pane label="项目详情" name="detail">
          <div class="detail-section">
            <h4><i class="el-icon-aim" /> 预期目标</h4>
            <el-input type="textarea" v-model="proForm.purpose" :rows="3" readonly />
          </div>
          <div class="detail-section">
            <h4><i class="el-icon-document" /> 预期结果</h4>
            <el-input type="textarea" v-model="proForm.expectedResult" :rows="3" readonly />
          </div>
          <div class="detail-section">
            <h4><i class="el-icon-data-analysis" /> 方案分析</h4>
            <el-input type="textarea" v-model="proForm.schemeAnalysis" :rows="4" readonly />
          </div>
        </el-tab-pane>
        <el-tab-pane label="中期检查报告" name="interim">
          <div class="file-section">
            <h4><i class="el-icon-paperclip" /> 中期检查报告</h4>
            <div class="file-item" v-if="proForm.interInspectUrl">
              <i class="el-icon-document" />
              <span class="file-name">{{ getFileName(proForm.interInspectUrl) }}</span>
              <el-button type="primary" size="small" icon="el-icon-download" @click="download(proForm.interInspectUrl)">下载</el-button>
            </div>
            <el-empty v-else description="暂无中期检查报告" :image-size="60" />
          </div>
        </el-tab-pane>
        <el-tab-pane label="审核历史" name="history">
          <el-timeline v-if="auditHistory.length > 0">
            <el-timeline-item v-for="(item, index) in auditHistory" :key="index" :timestamp="item.auditTime" :type="item.auditType === 'pass' ? 'success' : 'danger'" hollow>
              <el-card shadow="never">
                <h5>{{ item.auditType === 'pass' ? '审核通过' : '审核驳回' }}</h5>
                <p class="audit-info">审核人：{{ item.auditorName }}</p>
                <p class="audit-info">审核意见：{{ item.auditOpinion || '无' }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
          <el-empty v-else description="暂无审核记录" :image-size="60" />
        </el-tab-pane>
      </el-tabs>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible = false">关 闭</el-button>
      </div>
    </el-dialog>

    <!-- 驳回原因对话框 -->
    <el-dialog title="驳回项目" :visible.sync="rejectDialogVisible" width="500px" :close-on-click-modal="false">
      <el-form :model="rejectForm" :rules="rejectRules" ref="rejectFormRef" label-width="100px">
        <el-form-item label="项目名称">
          <span class="reject-project-name">{{ rejectForm.proName }}</span>
        </el-form-item>
        <el-form-item label="驳回原因" prop="rejectReason">
          <el-input type="textarea" v-model="rejectForm.rejectReason" :rows="4" placeholder="请输入驳回原因，以便教师修改" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="rejectDialogVisible = false">取 消</el-button>
        <el-button type="danger" @click="confirmReject">确认驳回</el-button>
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
export default {
  data() {
    return {
      formLabelWidth: '100px',
      proForm: {},
      dialogFormVisible: false,
      dialogTitle: '项目详情',
      activeTab: 'basic',
      total: 0,
      loading: false,
      selectedProjects: [],
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: [],
      todayCount: 0,
      passedCount: 0,
      rejectedCount: 0,
      auditHistory: [],
      rejectDialogVisible: false,
      rejectForm: {
        proId: null,
        proName: '',
        rejectReason: ''
      },
      rejectRules: {
        rejectReason: [{ required: true, message: '请输入驳回原因', trigger: 'blur' }]
      }
    }
  },
  created() {
    this.searchModel.proStatusId = 5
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
        this.searchModel.proSchoolId = response.data.userSchoolId
        this.getProAuditList()
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getProAuditList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getProAuditList()
    },
    handleSelectionChange(selection) {
      this.selectedProjects = selection
    },
    clearSelection() {
      this.selectedProjects = []
      this.$refs.proTable && this.$refs.proTable.clearSelection()
    },
    getProAuditList() {
      this.loading = true
      proApi.getProAuditList(this.searchModel).then(response => {
        this.proList = response.data.rows
        this.total = response.data.total
        this.todayCount = response.data.todayCount || 0
        this.passedCount = response.data.passedCount || 0
        this.rejectedCount = response.data.rejectedCount || 0
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    openDetailDialog(row) {
      this.dialogTitle = '项目详情 - ' + row.proName
      proApi.getProById(row.proId).then(response => {
        this.proForm = response.data
        this.auditHistory = response.data.auditHistory || []
      })
      this.activeTab = 'basic'
      this.dialogFormVisible = true
    },
    clearForm() {
      this.proForm = {}
      this.auditHistory = []
    },
    pass(row) {
      this.$confirm('确认通过该项目中期检查?', '审核确认', {
        confirmButtonText: '确认通过',
        cancelButtonText: '取消',
        type: 'success'
      }).then(() => {
        const form = {
          proId: row.proId,
          proStatusId: 6,
          submitTimeString: this.getCurrentDateTime()
        }
        proApi.updatePro(form).then(() => {
          this.$message.success('中期检查已通过')
          this.getProAuditList()
        })
      }).catch(() => {})
    },
    openRejectDialog(row) {
      this.rejectForm = {
        proId: row.proId,
        proName: row.proName,
        rejectReason: ''
      }
      this.rejectDialogVisible = true
    },
    confirmReject() {
      this.$refs.rejectFormRef.validate(valid => {
        if (valid) {
          const form = {
            proId: this.rejectForm.proId,
            proStatusId: 4,
            submitTimeString: '',
            rejectReason: this.rejectForm.rejectReason
          }
          proApi.updatePro(form).then(() => {
            this.$message.success('已驳回')
            this.rejectDialogVisible = false
            this.getProAuditList()
          })
        }
      })
    },
    batchPass() {
      if (this.selectedProjects.length === 0) return
      this.$confirm(`确认批量通过选中的 ${this.selectedProjects.length} 个项目?`, '批量审核', {
        confirmButtonText: '确认通过',
        cancelButtonText: '取消',
        type: 'success'
      }).then(() => {
        const promises = this.selectedProjects.map(item => {
          return proApi.updatePro({
            proId: item.proId,
            proStatusId: 6,
            submitTimeString: this.getCurrentDateTime()
          })
        })
        Promise.all(promises).then(() => {
          this.$message.success('批量通过成功')
          this.clearSelection()
          this.getProAuditList()
        })
      }).catch(() => {})
    },
    batchReject() {
      if (this.selectedProjects.length === 0) return
      this.$prompt('请输入驳回原因', '批量驳回', {
        confirmButtonText: '确认驳回',
        cancelButtonText: '取消',
        inputPlaceholder: '请输入驳回原因',
        inputValidator: val => !!val || '请输入驳回原因'
      }).then(({ value }) => {
        const promises = this.selectedProjects.map(item => {
          return proApi.updatePro({
            proId: item.proId,
            proStatusId: 4,
            submitTimeString: '',
            rejectReason: value
          })
        })
        Promise.all(promises).then(() => {
          this.$message.success('批量驳回成功')
          this.clearSelection()
          this.getProAuditList()
        })
      }).catch(() => {})
    },
    resetSearch() {
      this.searchModel = {
        pageNo: 1,
        pageSize: 10,
        proStatusId: 5,
        proSchoolId: this.searchModel.proSchoolId
      }
      this.getProAuditList()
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
      this.$message.success('下载成功')
    },
    getCurrentDateTime() {
      const today = new Date()
      const year = today.getFullYear()
      const month = ('0' + (today.getMonth() + 1)).slice(-2)
      const day = ('0' + today.getDate()).slice(-2)
      const hours = ('0' + today.getHours()).slice(-2)
      const minutes = ('0' + today.getMinutes()).slice(-2)
      const seconds = ('0' + today.getSeconds()).slice(-2)
      return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
    },
    getStatusType(statusId) {
      const types = {
        1: 'info',
        2: 'warning',
        3: 'success',
        4: 'primary',
        5: 'danger',
        6: 'success'
      }
      return types[statusId] || 'info'
    },
    formatBudget(value) {
      if (!value) return '0'
      return Number(value).toLocaleString()
    },
    getFileName(url) {
      if (!url) return ''
      return url.split('/').pop() || '中期检查报告'
    }
  }
}
</script>

<style scoped>
.audit-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.stat-cards {
  margin-bottom: 20px;
}
.stat-card {
  display: flex;
  align-items: center;
  padding: 20px;
  border-radius: 8px;
  transition: transform 0.3s;
}
.stat-card:hover {
  transform: translateY(-2px);
}
.stat-icon {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 16px;
  font-size: 28px;
  color: #fff;
}
.stat-card.pending .stat-icon { background: linear-gradient(135deg, #f6d365, #fda085); }
.stat-card.today .stat-icon { background: linear-gradient(135deg, #84fab0, #8fd3f4); }
.stat-card.passed .stat-icon { background: linear-gradient(135deg, #a8edea, #fed6e3); }
.stat-card.rejected .stat-icon { background: linear-gradient(135deg, #ff9a9e, #fecfef); }

.stat-content {
  flex: 1;
}
.stat-value {
  font-size: 28px;
  font-weight: 600;
  color: #303133;
}
.stat-label {
  font-size: 14px;
  color: #909399;
  margin-top: 4px;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}
.search-row {
  margin-bottom: 15px;
  align-items: center;
}
.search-row:last-child {
  margin-bottom: 0;
}
.search-label {
  display: inline-block;
  width: 80px;
  color: #606266;
  font-size: 14px;
  font-weight: 600;
  text-align: right;
  padding-right: 12px;
  box-sizing: border-box;
}
.search-row .el-col {
  display: flex;
  align-items: center;
}
.search-row .el-input,
.search-row .el-select {
  flex: 1;
}
.button-group {
  display: flex;
  gap: 40px;
  margin-left: 460px;
}

.table-toolbar {
  margin-bottom: 16px;
  border-radius: 8px;
  background: #ecf5ff;
  border: 1px solid #d9ecff;
}
.selection-info {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 8px 0;
}

.table-card {
  border-radius: 8px;
}
.table-header {
  font-size: 16px;
  font-weight: 600;
}
.table-header i {
  margin-right: 8px;
  color: #409eff;
}
.budget-text {
  color: #67c23a;
  font-weight: 500;
}
.pass-btn {
  color: #67c23a !important;
}
.pass-btn:hover {
  color: #85ce61 !important;
}
.reject-btn {
  color: #f56c6c !important;
}
.reject-btn:hover {
  color: #f78989 !important;
}

.pagination-wrapper {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

.detail-section {
  margin-bottom: 20px;
}
.detail-section h4 {
  color: #409eff;
  margin-bottom: 10px;
  font-size: 14px;
}
.detail-section h4 i {
  margin-right: 6px;
}
.detail-section >>> .el-textarea {
  background-color: #fafafa;
}

.file-section h4 {
  color: #409eff;
  margin-bottom: 16px;
  font-size: 14px;
}
.file-section h4 i {
  margin-right: 6px;
}
.file-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
}
.file-item i {
  font-size: 24px;
  color: #409eff;
}
.file-name {
  flex: 1;
  color: #606266;
}

.reject-project-name {
  color: #f56c6c;
  font-weight: 500;
}

.audit-info {
  margin: 6px 0;
  color: #606266;
  font-size: 13px;
}
.audit-info:last-child {
  margin-bottom: 0;
}
</style>
