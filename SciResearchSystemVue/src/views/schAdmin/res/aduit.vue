<template>
  <div class="audit-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-s-check"></i>
        <h2>科研成果审核</h2>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ pendingCount }}</span>
          <span class="stat-label">待审核</span>
        </div>
        <div class="stat-item stat-approved">
          <span class="stat-value">{{ approvedCount }}</span>
          <span class="stat-label">已通过</span>
        </div>
        <div class="stat-item stat-rejected">
          <span class="stat-value">{{ rejectedCount }}</span>
          <span class="stat-label">已驳回</span>
        </div>
        <div class="stat-item stat-total">
          <span class="stat-value">{{ total }}</span>
          <span class="stat-label">总计</span>
        </div>
      </div>
    </div>

    <el-card class="search-card">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" class="search-form">
            <el-row :gutter="16">
              <el-col :span="8">
                <el-form-item label="成果名称" class="form-item-full">
                  <el-input v-model="searchModel.resultsName" placeholder="请输入成果名称" clearable size="small"
                            class="input-width"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item-full">
                  <el-select v-model="searchModel.typeId" placeholder="请选择" filterable clearable size="small"
                             class="input-width">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
                               :value="item.resultsTypeId"/>
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果学科" class="form-item-full">
                  <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small"
                            class="input-width"/>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" class="second-row">
              <el-col :span="8">
                <el-form-item label="负责人" class="form-item-full">
                  <el-input v-model="searchModel.resultsChargeName" placeholder="请输入负责人" clearable size="small"
                            class="input-width"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="审核状态" class="form-item-full">
                  <el-select v-model="searchModel.resultsStatusId" placeholder="请选择" filterable clearable
                             size="small" class="input-width">
                    <el-option label="待审核" :value="23"/>
                    <el-option label="待上级审核" :value="24"/>
                    <el-option label="校级驳回" :value="25"/>
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="form-item-full button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getAuditList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-tickets"></i> 成果审核列表</span>
      </div>
      <div class="table-wrapper">
        <el-table :data="resultsList" stripe border highlight-current-row v-loading="loading">
          <el-table-column type="index" label="序号" width="80" align="center"/>
          <el-table-column prop="resultsName" label="成果名称" min-width="180" align="center" show-overflow-tooltip>
            <template slot-scope="scope">
              <div class="result-name">
                <i class="el-icon-trophy"/>
                <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                  <span class="name-text">{{ scope.row.resultsName }}</span>
                </el-tooltip>
              </div>
            </template>
          </el-table-column>
          <el-table-column prop="resultsChargeName" label="负责人" width="180" align="center"/>
          <el-table-column prop="schoolDesc" label="所属学院" width="180" align="center" show-overflow-tooltip/>
          <el-table-column prop="resultsSubject" label="学科" width="180" align="center"/>
          <el-table-column prop="typeDesc" label="类别" width="180" align="center"/>
          <el-table-column prop="statusDesc" label="状态" width="200" align="center">
            <template slot-scope="scope">
              <el-tag :type="getStatusType(scope.row.resultsStatusId)" effect="dark" size="small" class="status-tag">
                <i :class="getStatusIcon(scope.row.resultsStatusId)"/> {{ scope.row.statusDesc }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="submitTime" label="提交时间" width="160" align="center"/>
          <el-table-column label="操作" width="200" fixed="right" align="center">
            <template slot-scope="scope">
              <div class="action-buttons">
                <el-tooltip content="查看详情" placement="top">
                  <el-button type="info" icon="el-icon-view" circle size="mini" @click="viewResults(scope.row)"/>
                </el-tooltip>
                <el-tooltip content="审核通过" placement="top" :disabled="!(scope.row.resultsStatusId == 23)">
                  <el-button type="success" icon="el-icon-check" circle size="mini"
                             :disabled="!(scope.row.resultsStatusId == 23)"
                             @click="openAuditDialog(scope.row, 'approve')"/>
                </el-tooltip>
                <el-tooltip content="驳回" placement="top" :disabled="!(scope.row.resultsStatusId == 23)">
                  <el-button type="danger" icon="el-icon-close" circle size="mini"
                             :disabled="!(scope.row.resultsStatusId == 23)"
                             @click="openAuditDialog(scope.row, 'reject')"/>
                </el-tooltip>
              </div>
            </template>
          </el-table-column>
        </el-table>

        <div v-if="resultsList.length === 0 && !loading" class="empty-state">
          <i class="el-icon-folder-opened"/>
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
      </div>
    </el-card>

    <el-dialog :visible.sync="viewDialogVisible" title="成果详情" width="1000px" class="view-dialog"
               :close-on-click-modal="false" center>
      <div class="view-content">
        <div class="view-header">
          <div class="header-icon">
            <i class="el-icon-trophy"/>
          </div>
          <div class="header-info">
            <h3 class="view-title">{{ viewForm.resultsName || '未命名成果' }}</h3>
            <div class="header-tags">
              <el-tag :type="getStatusType(viewForm.resultsStatusId)" effect="dark" size="small">
                <i :class="getStatusIcon(viewForm.resultsStatusId)"/> {{ viewForm.statusDesc }}
              </el-tag>
              <el-tag type="primary" effect="plain" size="small">{{ viewForm.typeDesc || '-' }}</el-tag>
            </div>
          </div>
        </div>

        <div class="view-section">
          <div class="section-title">
            <i class="el-icon-info"/> 基本信息
          </div>
          <el-row :gutter="20" class="info-grid">
            <el-col :span="8">
              <div class="info-card">
                <div class="info-icon-wrap primary">
                  <i class="el-icon-user"/>
                </div>
                <div class="info-content">
                  <label>负责人</label>
                  <span>{{ viewForm.resultsChargeName || '-' }}</span>
                </div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="info-card">
                <div class="info-icon-wrap success">
                  <i class="el-icon-office-building"/>
                </div>
                <div class="info-content">
                  <label>所属学院</label>
                  <span>{{ viewForm.schoolDesc || '-' }}</span>
                </div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="info-card">
                <div class="info-icon-wrap warning">
                  <i class="el-icon-reading"/>
                </div>
                <div class="info-content">
                  <label>学科</label>
                  <span>{{ viewForm.resultsSubject || '-' }}</span>
                </div>
              </div>
            </el-col>
          </el-row>
        </div>

        <div class="view-section">
          <div class="section-title">
            <i class="el-icon-time"/> 时间信息
          </div>
          <el-row :gutter="20" class="info-grid">
            <el-col :span="12">
              <div class="info-card">
                <div class="info-icon-wrap info">
                  <i class="el-icon-time"/>
                </div>
                <div class="info-content">
                  <label>提交时间</label>
                  <span>{{ viewForm.submitTime || '-' }}</span>
                </div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-card">
                <div class="info-icon-wrap">
                  <i class="el-icon-clock"/>
                </div>
                <div class="info-content">
                  <label>更新时间</label>
                  <span>{{ viewForm.updateTime || '-' }}</span>
                </div>
              </div>
            </el-col>
          </el-row>
        </div>

        <div class="view-section">
          <div class="section-title">
            <i class="el-icon-document"/> 成果描述
          </div>
          <div class="desc-box">{{ viewForm.resultsDesc || '暂无描述' }}</div>
        </div>

        <div class="view-section" v-if="viewForm.resultsUrl">
          <div class="section-title">
            <i class="el-icon-paperclip"/> 证明文件
          </div>
          <div class="file-box">
            <div class="file-info">
              <div class="file-icon">
                <i class="el-icon-document"/>
              </div>
              <div class="file-detail">
                <span class="file-name">{{ getFileName(viewForm.resultsUrl) }}</span>
                <span class="file-tip">点击下载查看</span>
              </div>
            </div>
            <el-button type="success" icon="el-icon-download" size="small" @click="downloadFile(viewForm.resultsUrl)"
                       class="download-btn">
              下载
            </el-button>
          </div>
        </div>

        <div class="view-section" v-if="viewForm.auditOpinion">
          <div class="section-title">
            <i class="el-icon-edit-outline"/> 审核意见
          </div>
          <div class="audit-box">
            <i class="el-icon-chat-dot-square"/>
            <span>{{ viewForm.auditOpinion }}</span>
          </div>
        </div>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" icon="el-icon-check" @click="viewDialogVisible = false">确 定</el-button>
      </div>
    </el-dialog>

    <el-dialog :visible.sync="auditDialogVisible" :title="auditType === 'approve' ? '审核通过' : '审核驳回'"
               width="800px" class="audit-dialog" :close-on-click-modal="false">
      <div class="audit-content">
        <div class="audit-header" :class="auditType">
          <div class="audit-header-icon">
            <i :class="auditType === 'approve' ? 'el-icon-circle-check' : 'el-icon-circle-close'"/>
          </div>
          <div class="audit-header-info">
            <span class="audit-header-title">{{ auditType === 'approve' ? '确认审核通过' : '确认驳回申请' }}</span>
            <span class="audit-header-tip">{{
                auditType === 'approve' ? '成果将上报至上级科研管理部门' : '申请人可修改后重新提交'
              }}</span>
          </div>
        </div>

        <div class="audit-info">
          <div class="info-row">
            <div class="info-item">
              <label><i class="el-icon-trophy"/> 成果名称</label>
              <span>{{ auditForm.resultsName }}</span>
            </div>
          </div>
          <el-row :gutter="16">
            <el-col :span="12">
              <div class="info-item">
                <label><i class="el-icon-user"/> 负责人</label>
                <span>{{ auditForm.resultsChargeName }}</span>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <label><i class="el-icon-office-building"/> 所属学院</label>
                <span>{{ auditForm.schoolDesc }}</span>
              </div>
            </el-col>
          </el-row>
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

        <div class="audit-tip" :class="auditType">
          <i :class="auditType === 'approve' ? 'el-icon-info' : 'el-icon-warning'"/>
          <span v-if="auditType === 'approve'">确认后该成果将上报至上级科研管理部门进行最终审核</span>
          <span v-else>确认后该成果将被驳回，申请人可修改后重新提交</span>
        </div>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button @click="auditDialogVisible = false" size="small">取消</el-button>
        <el-button :type="auditType === 'approve' ? 'success' : 'danger'" icon="el-icon-check" @click="submitAudit"
                   size="small">
          确认{{ auditType === 'approve' ? '通过' : '驳回' }}
        </el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import resultsApi from '@/api/resultsManage'
import {serverIp} from '@/serverConfig'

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
          {validator: this.validateAuditOpinion, trigger: 'blur'}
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
      this.approvedCount = this.resultsList.filter(item => item.resultsStatusId === 24 || item.resultsStatusId === 26).length
      this.rejectedCount = this.resultsList.filter(item => item.resultsStatusId === 25 || item.resultsStatusId === 27).length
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
      this.viewForm = {...row}
      this.viewDialogVisible = true
    },
    openAuditDialog(row, type) {
      this.auditForm = {...row}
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
          const statusId = this.auditType === 'approve' ? 24 : 25
          const auditData = {
            resultsId: this.auditForm.resultsId,
            resultsStatusId: statusId,
            auditOpinion: this.auditForm.auditOpinion || (this.auditType === 'approve' ? '审核通过' : '驳回申请')
          }
          const response = await resultsApi.auditResults(auditData)
          console.log('审核响应:', response)
          const code = response?.data?.code || response?.code
          const message = response?.data?.msg || response?.data?.message || response?.msg || response?.message || '操作完成'
          if (code === 200 || code === 20000) {
            this.$message.success(this.auditType === 'approve' ? '审核通过成功' : '驳回成功')
            this.auditDialogVisible = false
            this.getAuditList()
          } else {
            this.$message.error(message || '操作失败')
          }
        } catch (error) {
          console.error('审核错误:', error)
          this.$message.error('操作失败: ' + (error.message || error || '未知错误'))
        }
      })
    },
    getCurrentDateTime() {
      const now = new Date()
      const year = now.getFullYear()
      const month = String(now.getMonth() + 1).padStart(2, '0')
      const day = String(now.getDate()).padStart(2, '0')
      const hours = String(now.getHours()).padStart(2, '0')
      const minutes = String(now.getMinutes()).padStart(2, '0')
      const seconds = String(now.getSeconds()).padStart(2, '0')
      return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
    },
    getStatusType(statusId) {
      const typeMap = {
        22: 'info',
        23: 'warning',
        24: 'primary',
        25: 'danger',
        26: 'success',
        27: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        22: 'el-icon-edit-outline',
        23: 'el-icon-time',
        24: 'el-icon-s-promotion',
        25: 'el-icon-circle-close',
        26: 'el-icon-circle-check',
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
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #ecf5ff 0%, #d9ecff 100%);
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.header-left i {
  font-size: 28px;
  color: #409eff;
}

.header-left h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #1a5f7a;
}

.header-stats {
  display: flex;
  gap: 20px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 12px 20px;
  border-radius: 8px;
  min-width: 80px;
  transition: transform 0.3s;
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #409EFF;
}

.stat-label {
  font-size: 12px;
  color: #606266;
  margin-top: 4px;
}

.stat-pending {
  background: #fdf6ec;
}

.stat-approved {
  background: #f0f9eb;
}

.stat-rejected {
  background: #fef0f0;
}

.stat-total {
  background: #ecf5ff;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-form {
  padding: 10px 0;
}

.search-form /deep/ .el-form-item {
  margin-bottom: 0;
  width: 100%;
}

.second-row {
  margin-top: 20px !important;
}

.form-item-full {
  width: 100%;
  display: flex;
  align-items: center;
}

.form-item-full /deep/ .el-form-item__label {
  min-width: 80px;
  text-align: justify;
  padding-right: 8px;
}

.form-item-full /deep/ .el-form-item__content {
  flex: 1;
  line-height: normal;
}

.input-width {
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

.button-item /deep/ .el-button {
  padding: 10px 20px;
  font-size: 14px;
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

.table-header > span {
  display: flex;
  align-items: center;
}

.table-header > span i {
  margin-right: 8px;
  color: #409EFF;
}

.table-wrapper {
  text-align: center;
}

.table-wrapper /deep/ .el-table {
  margin: 0 auto;
}

.pro-name-cell {
  color: #409EFF;
  cursor: pointer;
  font-weight: 500;
}

.status-tag {
  border-radius: 4px;
}

.status-tag /deep/ i {
  margin-right: 5px;
}

.pagination-wrapper {
  margin-top: 16px;
  text-align: right;
}

/deep/ .el-collapse-item__header {
  font-weight: 600;
  font-size: 15px;
  color: #409EFF;
}

/deep/ .el-table th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

/deep/ .el-table--striped .el-table__body tr.el-table__row--striped td {
  background: #fafafa;
}

/deep/ .el-tag {
  border-radius: 4px;
}

/deep/ .el-tag i {
  margin-right: 5px;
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

/* 详情弹窗样式 */
.view-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.view-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 18px;
}

.view-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.view-dialog /deep/ .el-dialog__headerbtn:hover .el-dialog__close {
  color: #f56c6c !important;
}

.view-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.view-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.view-content {
  max-height: 60vh;
  overflow-y: auto;
}

.view-header {
  display: flex;
  align-items: center;
  padding: 20px;
  background: white;
  border-radius: 8px;
  margin-bottom: 16px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.view-header .header-icon {
  width: 50px;
  height: 50px;
  background: linear-gradient(135deg, #409EFF, #66b1ff);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 16px;
  font-size: 24px;
  color: white;
}

.view-header .header-info {
  flex: 1;
}

.view-header .view-title {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
  margin: 0 0 8px 0;
  line-height: 1.4;
}

.view-header .header-tags {
  display: flex;
  gap: 10px;
}

.view-section {
  background: white;
  border-radius: 8px;
  padding: 16px;
  margin-bottom: 16px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.view-section:last-child {
  margin-bottom: 0;
}

.view-section .section-title {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 12px;
  background-color: #ecf5ff;
  padding: 10px 12px;
  border-radius: 6px;
}

.view-section .section-title i {
  margin-right: 8px;
  color: #409EFF;
}

.info-grid {
  margin: 0 !important;
}

.info-grid .el-col {
  margin-bottom: 12px;
}

.info-card {
  display: flex;
  align-items: center;
  padding: 14px 16px;
  background: #f5f7fa;
  border-radius: 8px;
  border-left: 4px solid #409EFF;
  transition: all 0.3s;
}

.info-card:hover {
  transform: translateX(3px);
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.15);
}

.info-icon-wrap {
  width: 40px;
  height: 40px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 14px;
  font-size: 18px;
}

.info-icon-wrap.primary {
  background: linear-gradient(135deg, #ecf5ff, #d0e8ff);
  color: #409EFF;
}

.info-icon-wrap.success {
  background: linear-gradient(135deg, #f0fdf4, #dcfce7);
  color: #67c23a;
}

.info-icon-wrap.warning {
  background: linear-gradient(135deg, #fffbeb, #fef3c7);
  color: #e6a23c;
}

.info-icon-wrap.info {
  background: linear-gradient(135deg, #ecf5ff, #dbeafe);
  color: #3b82f6;
}

.info-content {
  flex: 1;
  min-width: 0;
}

.info-content label {
  display: block;
  font-size: 12px;
  color: #909399;
  margin-bottom: 4px;
  font-weight: 500;
}

.info-content span {
  display: block;
  font-size: 14px;
  color: #303133;
  font-weight: 500;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.desc-box {
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
}

.file-box {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px;
  background: #f5f7fa;
  border-radius: 8px;
}

.file-info {
  display: flex;
  align-items: center;
}

.file-icon {
  width: 44px;
  height: 44px;
  background: linear-gradient(135deg, #409EFF, #66b1ff);
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 20px;
  margin-right: 12px;
}

.file-detail {
  display: flex;
  flex-direction: column;
}

.file-detail .file-name {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.file-detail .file-tip {
  font-size: 12px;
  color: #909399;
}

.download-btn {
  transition: all 0.3s;
}

.download-btn:hover {
  transform: scale(1.05);
}

.audit-box {
  display: flex;
  align-items: flex-start;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  border-left: 4px solid #409EFF;
}

.audit-box i {
  margin-right: 10px;
  font-size: 18px;
  color: #409EFF;
  margin-top: 2px;
}

.audit-box span {
  font-size: 14px;
  color: #606266;
  line-height: 1.6;
}

/* 审核弹窗样式 */
.audit-dialog /deep/ .el-dialog__header {
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.audit-dialog /deep/ .el-dialog__title {
  font-weight: 600;
  font-size: 18px;
}

.audit-dialog.approve /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
}

.audit-dialog.approve /deep/ .el-dialog__title,
.audit-dialog.approve /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
}

.audit-dialog.reject /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #f56c6c 0%, #f78989 100%);
}

.audit-dialog.reject /deep/ .el-dialog__title,
.audit-dialog.reject /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
}

.audit-dialog /deep/ .el-dialog__headerbtn:hover .el-dialog__close {
  color: #fff !important;
  opacity: 0.8;
}

.audit-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.audit-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.audit-content {
  max-height: 50vh;
  overflow-y: auto;
}

.audit-header {
  display: flex;
  align-items: center;
  padding: 16px;
  border-radius: 8px;
  margin-bottom: 16px;
}

.audit-header.approve {
  background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
  border: 1px solid #bbf7d0;
}

.audit-header.reject {
  background: linear-gradient(135deg, #fef2f2 0%, #fee2e2 100%);
  border: 1px solid #fecaca;
}

.audit-header-icon {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 14px;
  font-size: 22px;
}

.audit-header.approve .audit-header-icon {
  background: #67c23a;
  color: white;
}

.audit-header.reject .audit-header-icon {
  background: #f56c6c;
  color: white;
}

.audit-header-info {
  display: flex;
  flex-direction: column;
}

.audit-header-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 4px;
}

.audit-header-tip {
  font-size: 13px;
  color: #606266;
}

.audit-info {
  background: white;
  border-radius: 8px;
  padding: 16px;
  margin-bottom: 16px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.audit-info .info-row {
  margin-bottom: 12px;
}

.audit-info .info-row:last-child {
  margin-bottom: 0;
}

.audit-info .info-item {
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  border-left: 3px solid #409EFF;
}

.audit-info .info-item label {
  display: flex;
  align-items: center;
  font-size: 12px;
  color: #909399;
  margin-bottom: 4px;
  font-weight: 500;
}

.audit-info .info-item label i {
  margin-right: 6px;
  color: #409EFF;
}

.audit-info .info-item span {
  display: block;
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.audit-form {
  background: white;
  padding: 16px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  margin-bottom: 16px;
}

.audit-tip {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 14px;
  border-radius: 6px;
  font-size: 13px;
}

.audit-tip.approve {
  background: #f0fdf4;
  color: #67c23a;
  border: 1px solid #bbf7d0;
}

.audit-tip.reject {
  background: #fef2f2;
  color: #f56c6c;
  border: 1px solid #fecaca;
}

.audit-tip i {
  font-size: 16px;
}

.dialog-footer {
  text-align: right;
  padding: 12px 20px;
  background: white;
  border-top: 1px solid #ebeef5;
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

.view-dialog /deep/ .el-dialog__header {
background: linear-gradient(135deg, #409eff 0%, #0079fe 100%);
padding: 18px 20px;
border-radius: 8px 8px 0 0;
}

.view-dialog /deep/ .el-dialog__title {
color: #fff !important;
font-weight: 600;
font-size: 18px;
}

.view-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
color: #fff !important;
font-size: 20px;
}

.view-dialog /deep/ .el-dialog__headerbtn:hover .el-dialog__close {
color: #f56c6c !important;
}

.view-dialog /deep/ .el-dialog__body {
padding: 20px;
background-color: #f5f7fa;
}

.view-dialog /deep/ .el-dialog {
border-radius: 12px;
overflow: hidden;
}

.view-content {
max-height: 60vh;
overflow-y: auto;
}

.view-header {
display: flex;
align-items: center;
padding: 20px;
background: white;
border-radius: 8px;
margin-bottom: 16px;
box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.view-header .header-icon {
width: 50px;
height: 50px;
background: linear-gradient(135deg, #409EFF, #66b1ff);
border-radius: 10px;
display: flex;
align-items: center;
justify-content: center;
margin-right: 16px;
font-size: 24px;
color: white;
}

.view-header .header-info {
flex: 1;
}

.view-header .view-title {
font-size: 18px;
font-weight: 600;
color: #303133;
margin: 0 0 8px 0;
line-height: 1.4;
}

.view-header .header-tags {
display: flex;
gap: 10px;
}

.view-section {
padding: 16px;
background: white;
border-radius: 8px;
margin-bottom: 16px;
box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
}

.view-section:last-child {
margin-bottom: 0;
}

.view-section .section-title {
display: flex;
align-items: center;
font-size: 15px;
font-weight: 600;
color: #303133;
margin-bottom: 12px;
background-color: #ecf5ff;
padding: 10px 12px;
border-radius: 6px;
}

.view-section .section-title i {
margin-right: 8px;
color: #409EFF;
font-size: 18px;
}

.info-grid {
margin: 0 !important;
}

.info-grid .el-col {
margin-bottom: 12px;
}

.info-card {
display: flex;
align-items: center;
padding: 14px 16px;
background: #f5f7fa;
border-radius: 8px;
border-left: 4px solid #409EFF;
transition: all 0.3s;
}

.info-card:hover {
transform: translateX(3px);
box-shadow: 0 2px 8px rgba(64, 158, 255, 0.15);
}

.info-icon-wrap {
width: 42px;
height: 42px;
border-radius: 10px;
display: flex;
align-items: center;
justify-content: center;
margin-right: 14px;
font-size: 20px;
background: #f0f9ff;
color: #409EFF;
}

.info-icon-wrap.primary {
background: linear-gradient(135deg, #ecf5ff 0%, #d0e8ff 100%);
color: #409EFF;
}

.info-icon-wrap.success {
background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
color: #67c23a;
}

.info-icon-wrap.warning {
background: linear-gradient(135deg, #fffbeb 0%, #fef3c7 100%);
color: #e6a23c;
}

.info-icon-wrap.info {
background: linear-gradient(135deg, #ecf5ff 0%, #dbeafe 100%);
color: #3b82f6;
}

.info-content {
flex: 1;
min-width: 0;
}

.info-content label {
display: block;
font-size: 12px;
color: #909399;
margin-bottom: 4px;
font-weight: 500;
}

.info-content span {
display: block;
font-size: 14px;
color: #303133;
font-weight: 500;
white-space: nowrap;
overflow: hidden;
text-overflow: ellipsis;
}

.desc-box {
padding: 18px 20px;
background: white;
border-radius: 10px;
font-size: 14px;
color: #606266;
line-height: 1.8;
max-height: 150px;
overflow-y: auto;
box-shadow: 0 2px 12px rgba(64, 158, 255, 0.08);
border: 1px solid #ebeef5;
}

.desc-box::-webkit-scrollbar {
width: 6px;
}

.desc-box::-webkit-scrollbar-thumb {
background: #c0c4cc;
border-radius: 3px;
}

.file-box {
display: flex;
align-items: center;
justify-content: space-between;
padding: 16px 20px;
background: white;
border-radius: 10px;
box-shadow: 0 2px 12px rgba(64, 158, 255, 0.08);
border: 1px solid #ebeef5;
}

.file-info {
display: flex;
align-items: center;
}

.file-icon {
width: 50px;
height: 50px;
background: linear-gradient(135deg, #f0f9ff 0%, #d0e8ff 100%);
border-radius: 10px;
display: flex;
align-items: center;
justify-content: center;
color: #409EFF;
font-size: 24px;
margin-right: 16px;
}

.file-detail {
display: flex;
flex-direction: column;
}

.file-detail .file-name {
font-size: 14px;
color: #303133;
font-weight: 500;
margin-bottom: 4px;
}

.file-detail .file-tip {
font-size: 12px;
color: #909399;
}

.download-btn {
transition: all 0.3s ease;
}

.download-btn:hover {
transform: scale(1.05);
box-shadow: 0 4px 12px rgba(67, 196, 58, 0.3);
}

.audit-box {
display: flex;
align-items: flex-start;
padding: 16px 20px;
background: white;
border-radius: 10px;
box-shadow: 0 2px 12px rgba(64, 158, 255, 0.08);
border: 1px solid #ebeef5;
border-left: 4px solid #409EFF;
}

.audit-box i {
margin-right: 12px;
font-size: 20px;
color: #409EFF;
margin-top: 2px;
}

.audit-box span {
font-size: 14px;
color: #606266;
line-height: 1.6;
}

.audit-dialog /deep/ .el-dialog__header {
padding: 18px 20px;
border-radius: 8px 8px 0 0;
}

.audit-dialog /deep/ .el-dialog__title {
font-weight: 600;
font-size: 18px;
}

.audit-dialog.approve /deep/ .el-dialog__header {
background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
}

.audit-dialog.approve /deep/ .el-dialog__title,
.audit-dialog.approve /deep/ .el-dialog__headerbtn .el-dialog__close {
color: #fff !important;
}

.audit-dialog.reject /deep/ .el-dialog__header {
background: linear-gradient(135deg, #f56c6c 0%, #f78989 100%);
}

.audit-dialog.reject /deep/ .el-dialog__title,
.audit-dialog.reject /deep/ .el-dialog__headerbtn .el-dialog__close {
color: #fff !important;
}

.audit-dialog /deep/ .el-dialog__headerbtn:hover .el-dialog__close {
color: #fff !important;
opacity: 0.8;
}

.audit-dialog /deep/ .el-dialog__body {
padding: 20px;
background: linear-gradient(180deg, #f8fbff 0%, #eef4ff 100%);
max-height: 50vh;
overflow-y: auto;
}

.audit-dialog /deep/ .el-dialog {
max-height: 65vh;
overflow: hidden;
display: flex;
flex-direction: column;
}

.audit-dialog /deep/ .el-dialog__footer {
padding: 16px 20px;
background: white;
border-top: 1px solid #ebeef5;
}

.audit-content {
padding: 0;
}

.audit-header {
display: flex;
align-items: center;
padding: 20px;
border-radius: 10px;
margin-bottom: 20px;
}

.audit-header.approve {
background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
border: 1px solid #bbf7d0;
}

.audit-header.reject {
background: linear-gradient(135deg, #fef2f2 0%, #fee2e2 100%);
border: 1px solid #fecaca;
}

.audit-header-icon {
width: 50px;
height: 50px;
border-radius: 50%;
display: flex;
align-items: center;
justify-content: center;
margin-right: 16px;
font-size: 26px;
}

.audit-header.approve .audit-header-icon {
background: #67c23a;
color: white;
}

.audit-header.reject .audit-header-icon {
background: #f56c6c;
color: white;
}

.audit-header-info {
display: flex;
flex-direction: column;
}

.audit-header-title {
font-size: 16px;
font-weight: 600;
color: #303133;
margin-bottom: 4px;
}

.audit-header-tip {
font-size: 13px;
color: #909399;
}

.audit-info {
background: white;
border-radius: 10px;
padding: 18px 20px;
margin-bottom: 20px;
box-shadow: 0 2px 12px rgba(64, 158, 255, 0.08);
border: 1px solid #ebeef5;
}

.audit-info .info-row {
margin-bottom: 12px;
}

.audit-info .info-row:last-child {
margin-bottom: 0;
}

.audit-info .info-item {
padding: 12px 14px;
background: #f5f7fa;
border-radius: 8px;
}

.audit-info .info-item label {
display: flex;
align-items: center;
font-size: 12px;
color: #909399;
margin-bottom: 4px;
font-weight: 500;
}

.audit-info .info-item label i {
margin-right: 6px;
color: #409EFF;
}

.audit-info .info-item span {
display: block;
font-size: 14px;
color: #303133;
font-weight: 500;
}

.audit-form {
margin-bottom: 16px;
}

.audit-tip {
display: flex;
align-items: center;
gap: 10px;
padding: 14px 16px;
border-radius: 8px;
font-size: 13px;
margin-top: 16px;
}

.audit-tip.approve {
background: #f0fdf4;
color: #67c23a;
border: 1px solid #bbf7d0;
}

.audit-tip.reject {
background: #fef2f2;
color: #f56c6c;
border: 1px solid #fecaca;
}

.audit-tip i {
font-size: 18px;
}
</style>
