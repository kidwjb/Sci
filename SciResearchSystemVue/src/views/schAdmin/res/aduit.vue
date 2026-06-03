<template>
  <div class="audit-container">
    <div class="page-header">
      <div class="header-content">
        <h2 class="page-title">
          <i class="el-icon-s-check" />
          科研成果审核
        </h2>
        <p class="page-desc">审核教师提交的科研成果申请，通过后将上报至上级管理部门</p>
      </div>
    </div>

    <el-row :gutter="20" class="stats-row">
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-pending">
          <div class="stat-icon">
            <i class="el-icon-time" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ pendingCount }}</span>
            <span class="stat-label">待审核</span>
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="6">
      <div class="stat-card stat-approved">
        <div class="stat-icon">
          <i class="el-icon-circle-check" />
        </div>
        <div class="stat-info">
          <span class="stat-value">{{ approvedCount }}</span>
          <span class="stat-label">已通过</span>
        </div>
      </div>
      </el-col>
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-rejected">
          <div class="stat-icon">
            <i class="el-icon-circle-close" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ rejectedCount }}</span>
            <span class="stat-label">已驳回</span>
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-total">
          <div class="stat-icon">
            <i class="el-icon-data-line" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ total }}</span>
            <span class="stat-label">总计</span>
          </div>
        </div>
      </el-col>
    </el-row>

    <el-card class="search-card" shadow="hover">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="成果名称" class="form-item">
                  <el-input v-model="searchModel.resultsName" placeholder="请输入成果名称" clearable size="small" style="width: 100%;" prefix-icon="el-icon-document"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item">
                  <el-select v-model="searchModel.typeId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果学科" class="form-item">
                  <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="负责人" class="form-item">
                  <el-input v-model="searchModel.resultsChargeName" placeholder="请输入负责人" clearable size="small" style="width: 100%;" prefix-icon="el-icon-user"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="审核状态" class="form-item">
                  <el-select v-model="searchModel.resultsStatusId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option label="待审核" :value="23" />
                    <el-option label="已通过" :value="24" />
                    <el-option label="已驳回" :value="27" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getAuditList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 成果审核列表</span>
      </div>
      <el-table :data="resultsList" stripe border highlight-current-row class="results-table" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="resultsName" label="成果名称" min-width="180" align="center" show-overflow-tooltip>
          <template slot-scope="scope">
            <div class="result-name">
              <i class="el-icon-trophy" />
              <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                <span class="name-text">{{ scope.row.resultsName }}</span>
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="resultsChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="120" align="center" show-overflow-tooltip />
        <el-table-column prop="resultsSubject" label="学科" width="100" align="center" />
        <el-table-column prop="typeDesc" label="类别" width="100" align="center" />
        <el-table-column prop="statusDesc" label="状态" width="140" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" effect="dark" size="small" class="status-tag">
              <i :class="getStatusIcon(scope.row.resultsStatusId)" /> {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="submitTime" label="提交时间" width="160" align="center" />
        <el-table-column label="操作" width="200" fixed="right" align="center">
          <template slot-scope="scope">
            <div class="action-buttons">
              <el-tooltip content="查看详情" placement="top">
                <el-button type="info" icon="el-icon-view" circle size="mini" @click="viewResults(scope.row)" />
              </el-tooltip>
              <el-tooltip content="审核通过" placement="top" :disabled="!(scope.row.resultsStatusId == 23)">
                <el-button type="success" icon="el-icon-check" circle size="mini"
                           :disabled="!(scope.row.resultsStatusId == 23)"
                           @click="openAuditDialog(scope.row, 'approve')" />
              </el-tooltip>
              <el-tooltip content="驳回" placement="top" :disabled="!(scope.row.resultsStatusId == 23)">
                <el-button type="danger" icon="el-icon-close" circle size="mini"
                           :disabled="!(scope.row.resultsStatusId == 23)"
                           @click="openAuditDialog(scope.row, 'reject')" />
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <div v-if="resultsList.length === 0 && !loading" class="empty-state">
        <i class="el-icon-folder-opened" />
        <p>暂无数据</p>
      </div>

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

    <el-dialog :visible.sync="viewDialogVisible" title="成果详情" width="800px" class="view-dialog" :close-on-click-modal="false" center>
      <div class="view-content">
        <div class="view-header">
          <div class="view-title">
            <i class="el-icon-trophy" />
            <span>{{ viewForm.resultsName || '未命名成果' }}</span>
          </div>
          <el-tag :type="getStatusType(viewForm.resultsStatusId)" effect="dark" size="small" class="view-status-tag">
            <i :class="getStatusIcon(viewForm.resultsStatusId)" /> {{ viewForm.statusDesc }}
          </el-tag>
        </div>

        <div class="view-section">
          <div class="info-row">
            <div class="info-item">
              <span class="info-label"><i class="el-icon-user" /> 负责人</span>
              <span class="info-value">{{ viewForm.resultsChargeName || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="info-label"><i class="el-icon-office-building" /> 所属学院</span>
              <span class="info-value">{{ viewForm.schoolDesc || '-' }}</span>
            </div>
          </div>
          <div class="info-row">
            <div class="info-item">
              <span class="info-label"><i class="el-icon-reading" /> 学科</span>
              <span class="info-value">{{ viewForm.resultsSubject || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="info-label"><i class="el-icon-collection-tag" /> 类别</span>
              <span class="info-value">{{ viewForm.typeDesc || '-' }}</span>
            </div>
          </div>
          <div class="info-row single">
            <div class="info-item">
              <span class="info-label"><i class="el-icon-time" /> 提交时间</span>
              <span class="info-value">{{ viewForm.submitTime || '-' }}</span>
            </div>
          </div>
        </div>

        <div class="view-section">
          <div class="section-title">
            <i class="el-icon-document" /> 成果描述
          </div>
          <div class="view-desc">{{ viewForm.resultsDesc || '暂无描述' }}</div>
        </div>

        <div class="view-section" v-if="viewForm.resultsUrl">
          <div class="section-title">
            <i class="el-icon-paperclip" /> 证明文件
          </div>
          <div class="file-item">
            <i class="el-icon-files" />
            <span class="file-name">{{ getFileName(viewForm.resultsUrl) }}</span>
            <el-button type="primary" size="small" icon="el-icon-download" @click="downloadFile(viewForm.resultsUrl)">下载</el-button>
          </div>
        </div>

        <div class="view-section" v-if="viewForm.auditOpinion">
          <div class="section-title">
            <i class="el-icon-edit-outline" /> 审核意见
          </div>
          <div class="view-desc audit-opinion">{{ viewForm.auditOpinion }}</div>
        </div>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" icon="el-icon-check" @click="viewDialogVisible = false">确 定</el-button>
      </div>
    </el-dialog>

    <el-dialog :visible.sync="auditDialogVisible" :title="auditType === 'approve' ? '审核通过' : '审核驳回'" width="600px" class="audit-dialog" :close-on-click-modal="false">
      <div class="audit-content">
        <div class="audit-info">
          <div class="audit-item">
            <span class="audit-label">成果名称：</span>
            <span class="audit-value">{{ auditForm.resultsName }}</span>
          </div>
          <div class="audit-item">
            <span class="audit-label">负责人：</span>
            <span class="audit-value">{{ auditForm.resultsChargeName }}</span>
          </div>
          <div class="audit-item">
            <span class="audit-label">所属学院：</span>
            <span class="audit-value">{{ auditForm.schoolDesc }}</span>
          </div>
        </div>

        <el-form :model="auditForm" :rules="auditRules" ref="auditFormRef" label-width="100px" class="audit-form">
          <el-form-item :label="auditType === 'approve' ? '审核意见' : '驳回原因'" prop="auditOpinion">
            <el-input
              v-model="auditForm.auditOpinion"
              type="textarea"
              :rows="4"
              :placeholder="auditType === 'approve' ? '请输入审核通过的意见（选填）' : '请输入驳回原因（必填）'"
              maxlength="200"
              show-word-limit
            />
          </el-form-item>
        </el-form>

        <div class="audit-tip" :type="auditType === 'approve' ? 'success' : 'warning'">
          <i :class="auditType === 'approve' ? 'el-icon-info' : 'el-icon-warning'" />
          <span v-if="auditType === 'approve'">确认后该成果将上报至上级科研管理部门进行最终审核</span>
          <span v-else>确认后该成果将被驳回，申请人可修改后重新提交</span>
        </div>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button @click="auditDialogVisible = false">取消</el-button>
        <el-button :type="auditType === 'approve' ? 'success' : 'danger'" icon="el-icon-check" @click="submitAudit">确认{{ auditType === 'approve' ? '通过' : '驳回' }}</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import resultsApi from '@/api/resultsManage'
import { serverIp } from '@/serverConfig'

export default {
  data() {
    return {
      serverIp: serverIp,
      total: 0,
      loading: false,
      pendingCount: 0,
      approvedCount: 0,
      rejectedCount: 0,
      viewDialogVisible: false,
      viewForm: {},
      auditDialogVisible: false,
      auditType: 'approve',
      auditForm: {},
      auditRules: {
        auditOpinion: [
          { validator: this.validateAuditOpinion, trigger: 'blur' }
        ]
      },
      searchModel: {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsChargeName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: 23
      },
      resultsList: [],
      resultsTypeList: []
    }
  },
  created() {
    this.getAuditList()
  },
  methods: {
    validateAuditOpinion(rule, value, callback) {
      if (this.auditType === 'reject' && !value) {
        callback(new Error('请输入驳回原因'))
      } else {
        callback()
      }
    },
    async getAuditList() {
      this.loading = true
      try {
        const response = await resultsApi.getResultsAuditList(this.searchModel)
        console.log('完整响应:', response)
        if (response.data) {
          const data = response.data
          this.resultsList = data.records || data.rows || (Array.isArray(data) ? data : [])
          this.total = data.total || this.resultsList.length
          this.updateCounts()
        } else {
          console.log('数据为空:', response.data)
          this.resultsList = []
          this.total = 0
          this.updateCounts()
        }
      } catch (error) {
        this.$message.error('获取列表失败: ' + error.message)
      } finally {
        this.loading = false
      }
    },
    updateCounts() {
      this.pendingCount = this.resultsList.filter(item => item.resultsStatusId === 23).length
      this.approvedCount = this.resultsList.filter(item => item.resultsStatusId === 24).length
      this.rejectedCount = this.resultsList.filter(item => item.resultsStatusId === 27).length
    },
    async getResultsTypeList() {
      try {
        const response = await resultsApi.getResultsTypeList()
        if (response.code === 20000) {
          this.resultsTypeList = response.data.data
        }
      } catch (error) {
        console.error('获取成果类型列表失败', error)
      }
    },
    resetSearch() {
      this.searchModel = {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsChargeName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: 23
      }
      this.getAuditList()
    },
    handleSizeChange(val) {
      this.searchModel.pageSize = val
      this.getAuditList()
    },
    handleCurrentChange(val) {
      this.searchModel.pageNo = val
      this.getAuditList()
    },
    viewResults(row) {
      this.viewForm = { ...row }
      this.viewDialogVisible = true
    },
    openAuditDialog(row, type) {
      this.auditForm = { ...row }
      this.auditType = type
      this.auditDialogVisible = true
      this.$nextTick(() => {
        this.$refs.auditFormRef && this.$refs.auditFormRef.clearValidate()
      })
    },
    submitAudit() {
      this.$refs.auditFormRef.validate(async (valid) => {
        if (!valid) return
        try {
          const statusId = this.auditType === 'approve' ? 24 : 27
          const response = await resultsApi.auditResults({
            resultsId: this.auditForm.resultsId,
            resultsStatusId: statusId,
            auditOpinion: this.auditForm.auditOpinion || (this.auditType === 'approve' ? '审核通过' : '驳回申请')
          })
          if (response.data.code === 200) {
            this.$message.success(this.auditType === 'approve' ? '审核通过成功' : '驳回成功')
            this.auditDialogVisible = false
            this.getAuditList()
          } else {
            this.$message.error(response.data.msg || '操作失败')
          }
        } catch (error) {
          this.$message.error('操作失败: ' + error.message)
        }
      })
    },
    getStatusType(statusId) {
      const typeMap = {
        23: 'warning',
        24: 'success',
        27: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        23: 'el-icon-time',
        24: 'el-icon-circle-check',
        27: 'el-icon-circle-close'
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    getFileName(url) {
      if (!url) return ''
      return url.substring(url.lastIndexOf('/') + 1)
    },
    downloadFile(url) {
      if (!url) return
      const link = document.createElement('a')
      link.href = 'http://' + this.serverIp + ':9999' + url
      link.download = this.getFileName(url)
      link.click()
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

.page-header {
  background: linear-gradient(135deg, #409eff 0%, #0079fe 100%);
  color: white;
  padding: 25px 30px;
  border-radius: 10px;
  margin-bottom: 20px;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

.header-content {
  display: flex;
  flex-direction: column;
}

.page-title {
  margin: 0 0 8px 0;
  font-size: 24px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 10px;
}

.page-desc {
  margin: 0;
  font-size: 14px;
  opacity: 0.9;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
  background: white;
  border-radius: 10px;
  padding: 20px;
  display: flex;
  align-items: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: transform 0.3s, box-shadow 0.3s;
}

.stat-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.12);
}

.stat-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  margin-right: 15px;
}

.stat-pending .stat-icon {
  background: linear-gradient(135deg, #f6d365 0%, #fda085 100%);
  color: white;
}

.stat-approved .stat-icon {
  background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
  color: white;
}

.stat-rejected .stat-icon {
  background: linear-gradient(135deg, #eb3349 0%, #f45c43 100%);
  color: white;
}

.stat-total .stat-icon {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  color: white;
}

.stat-info {
  display: flex;
  flex-direction: column;
}

.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: #303133;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-top: 4px;
}

.search-card,
.table-card {
  margin-bottom: 20px;
  border-radius: 10px;
}

.card-header {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 8px;
}

.results-table {
  margin-top: 10px;
}

.result-name {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: #409eff;
}

.name-text {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.status-tag {
  border-radius: 15px;
}

.action-buttons {
  display: flex;
  justify-content: center;
  gap: 8px;
}

.empty-state {
  text-align: center;
  padding: 50px 0;
  color: #909399;
}

.empty-state i {
  font-size: 48px;
  margin-bottom: 15px;
}

.empty-state p {
  margin: 0;
  font-size: 14px;
}

.pagination-wrapper {
  margin-top: 20px;
  text-align: right;
}

.view-dialog .view-content {
  padding: 10px 0;
}

.view-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-bottom: 15px;
  border-bottom: 1px solid #ebeef5;
  margin-bottom: 20px;
}

.view-title {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 10px;
}

.view-title i {
  color: #409eff;
}

.view-section {
  margin-bottom: 20px;
}

.section-title {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.section-title i {
  color: #409eff;
}

.view-section .info-row {
  display: flex;
  margin-bottom: 15px;
}

.view-section .info-row.single {
  justify-content: flex-start;
}

.info-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.info-label {
  font-size: 13px;
  color: #909399;
  display: flex;
  align-items: center;
  gap: 5px;
}

.info-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.view-desc {
  padding: 12px 15px;
  background-color: #f5f7fa;
  border-radius: 6px;
  font-size: 14px;
  color: #606266;
  line-height: 1.6;
}

.view-desc.audit-opinion {
  border-left: 3px solid #409eff;
}

.file-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 15px;
  background-color: #f5f7fa;
  border-radius: 6px;
}

.file-name {
  flex: 1;
  font-size: 14px;
  color: #606266;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.audit-dialog .audit-content {
  padding: 10px 0;
}

.audit-info {
  background-color: #f5f7fa;
  border-radius: 8px;
  padding: 15px 20px;
  margin-bottom: 20px;
}

.audit-item {
  display: flex;
  margin-bottom: 8px;
}

.audit-item:last-child {
  margin-bottom: 0;
}

.audit-label {
  font-size: 14px;
  color: #909399;
  width: 90px;
}

.audit-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.audit-form {
  margin-bottom: 15px;
}

.audit-tip {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 15px;
  border-radius: 6px;
  font-size: 13px;
}

.audit-tip.success {
  background-color: #f0f9eb;
  color: #67c23a;
  border: 1px solid #c2e7b0;
}

.audit-tip.warning {
  background-color: #fdf6ec;
  color: #e6a23c;
  border: 1px solid #f5dab1;
}
</style>
