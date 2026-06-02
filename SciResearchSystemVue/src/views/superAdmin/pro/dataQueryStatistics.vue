<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <h2><i class="el-icon-folder-opened" /> 数据查询统计</h2>
    </div>

    <!-- 统计概览卡片 -->
    <el-row :gutter="20" class="statistics-cards">
      <el-col :span="6">
        <el-card class="stat-card stat-total">
          <div class="stat-icon"><i class="el-icon-document" /></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.total }}</div>
            <div class="stat-label">项目总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card stat-pending">
          <div class="stat-icon"><i class="el-icon-time" /></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.pending }}</div>
            <div class="stat-label">待审核</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card stat-progress">
          <div class="stat-icon"><i class="el-icon-loading" /></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.inProgress }}</div>
            <div class="stat-label">进行中</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card stat-completed">
          <div class="stat-icon"><i class="el-icon-circle-check" /></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.completed }}</div>
            <div class="stat-label">已完成</div>
          </div>
        </el-card>
      </el-col>
    </el-row>



    <!-- 结果列表 -->
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-tickets" /> 项目列表</span>
        <el-button type="primary" icon="el-icon-download" size="small" @click="exportExcel">导出Excel</el-button>
      </div>
      <div class="table-wrapper">
        <el-table v-loading="loading" :data="projectList" stripe border highlight-current-row>
          <el-table-column type="index" label="序号" width="70" align="center" />
          <el-table-column prop="proName" label="项目名称" min-width="250" align="center" show-overflow-tooltip>
            <template slot-scope="scope">
              <el-tooltip :content="scope.row.proName" placement="top" :open-delay="300">
                <span class="pro-name-cell">{{ scope.row.proName }}</span>
              </el-tooltip>
            </template>
          </el-table-column>
          <el-table-column prop="proChargeName" label="负责人" width="180" align="center" />
          <el-table-column prop="schoolDesc" label="所属学校" width="150" align="center" />
          <el-table-column prop="proSubject" label="学科" width="100" align="center" />
          <el-table-column prop="proLevel" label="项目层次" width="100" align="center" />
          <el-table-column prop="budget" label="预算(元)" width="120" align="center">
            <template slot-scope="scope">
              <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="statusDesc" label="状态" width="250" align="center">
            <template slot-scope="scope">
              <el-tag :type="getStatusType(scope.row.proStatusId)" effect="dark" size="small">
                <i :class="getStatusIcon(scope.row.proStatusId)" /> {{ scope.row.statusDesc }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="startDate" label="开始日期" width="120" align="center" />
          <el-table-column prop="endDate" label="结束日期" width="120" align="center" />
          <el-table-column label="操作" width="100" align="center" fixed="right">
            <template slot-scope="scope">
              <el-button type="text" size="small" icon="el-icon-view" @click="viewDetail(scope.row)">查看</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <!-- 分页组件 -->
      <div class="pagination-wrapper">
        <el-pagination
          :current-page="searchModel.pageNo"
          :page-sizes="[10, 20, 50, 100]"
          :page-size="searchModel.pageSize"
          layout="total, sizes, prev, pager, next, jumper"
          :total="total"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </el-card>

    <!-- 详情弹窗 -->
    <el-dialog :title="dialogTitle" :visible.sync="dialogVisible" width="900px" class="project-detail-dialog" :close-on-click-modal="false" @closed="dialogVisible = false">
      <div v-if="projectDetail.proId" class="detail-wrapper">
        <el-tabs tab-position="left" class="detail-tabs">
          <el-tab-pane label="基本信息">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-info" />项目基本信息</div>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目名称</span><span class="info-value highlight">{{ projectDetail.proName }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目负责人</span><span class="info-value">{{ projectDetail.proChargeName || '暂无' }}</span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">所属学校</span><span class="info-value">{{ projectDetail.schoolDesc || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目状态</span><span class="info-value"><el-tag :type="getStatusType(projectDetail.proStatusId)" size="small" effect="dark">{{ projectDetail.statusDesc || '暂无' }}</el-tag></span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目层次</span><span class="info-value">{{ projectDetail.proLevel || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">学科分类</span><span class="info-value">{{ projectDetail.proSubject || '暂无' }}</span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目类别</span><span class="info-value">{{ projectDetail.proCategory || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目编号</span><span class="info-value mono">#{{ projectDetail.proId }}</span></div>
                  </el-col>
                </el-row>
              </el-card>

              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-coin" />经费信息</div>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">项目预算</span><span class="info-value budget">{{ formatBudget(projectDetail.budget) }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">实际经费</span><span class="info-value">{{ projectDetail.actualFund ? '¥' + projectDetail.actualFund.toLocaleString() : '暂无' }}</span></div>
                  </el-col>
                </el-row>
              </el-card>

              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-calendar" />时间信息</div>
                <el-row :gutter="20">
                  <el-col :span="8">
                    <div class="info-row"><span class="info-label">开始日期</span><span class="info-value">{{ projectDetail.startDate || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="8">
                    <div class="info-row"><span class="info-label">结束日期</span><span class="info-value">{{ projectDetail.endDate || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="8">
                    <div class="info-row"><span class="info-label">提交时间</span><span class="info-value">{{ formatDateTime(projectDetail.submitTime) }}</span></div>
                  </el-col>
                </el-row>
              </el-card>
            </div>
          </el-tab-pane>

          <el-tab-pane label="项目详情">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-notebook-2" />立项目的</div>
                <div class="text-content">{{ projectDetail.purpose || '暂无' }}</div>
              </el-card>
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-trophy" />预期成果</div>
                <div class="text-content">{{ projectDetail.expectedResult || '暂无' }}</div>
              </el-card>
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-data-analysis" />方案分析</div>
                <div class="text-content">{{ projectDetail.schemeAnalysis || '暂无' }}</div>
              </el-card>
              <el-card v-if="projectDetail.members" class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-user" />项目成员</div>
                <div class="text-content">{{ projectDetail.members }}</div>
              </el-card>
            </div>
          </el-tab-pane>

          <el-tab-pane label="附件材料">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-document" />申报材料</div>
                <div class="file-item">
                  <i class="el-icon-file-text" />
                  <span class="file-name">项目申报书</span>
                  <el-button v-if="projectDetail.proProposalUrl" type="text" size="small" @click="openUrl(projectDetail.proProposalUrl)"><i class="el-icon-view" />查看</el-button>
                  <span v-else class="no-file">暂无附件</span>
                </div>
              </el-card>
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-zoom-in" />中期检查</div>
                <div class="file-item">
                  <i class="el-icon-document" />
                  <span class="file-name">中期检查报告</span>
                  <el-button v-if="projectDetail.interInspectUrl" type="text" size="small" @click="openUrl(projectDetail.interInspectUrl)"><i class="el-icon-view" />查看</el-button>
                  <span v-else class="no-file">暂无附件</span>
                </div>
              </el-card>
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-finished" />结项材料</div>
                <div class="file-item">
                  <i class="el-icon-document-checked" />
                  <span class="file-name">项目结项书</span>
                  <el-button v-if="projectDetail.proEndfileUrl" type="text" size="small" @click="openUrl(projectDetail.proEndfileUrl)"><i class="el-icon-view" />查看</el-button>
                  <span v-else class="no-file">暂无附件</span>
                </div>
              </el-card>
            </div>
          </el-tab-pane>

          <el-tab-pane v-if="projectDetail.rejectReason" label="驳回原因">
            <div class="tab-content">
              <el-card class="info-section reject-card" shadow="hover">
                <div slot="header" class="section-header reject-header"><i class="el-icon-warning" />驳回原因</div>
                <div class="reject-content">{{ projectDetail.rejectReason }}</div>
              </el-card>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>
      <div v-else class="loading-state"><i class="el-icon-loading" />加载中...</div>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="dialogVisible = false">关 闭</el-button></div>
    </el-dialog>
  </div>
</template>

<script>
import { getAllProList, getExcelFile } from '@/api/proManage'
import { getAllSchool } from '@/api/schoolManage'
import proApi from '@/api/proManage'

export default {
  name: 'SuperAdminDataQueryStatistics',
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        proChargeId: '',
        proSchoolId: '',
        proSubject: '',
        proStatusId: '',
        dateRange: [],
        pageNo: 1,
        pageSize: 10
      },
      projectList: [],
      statusList: [],
      schoolList: [],
      total: 0,
      dialogVisible: false,
      currentProjectId: null,
      dialogTitle: '项目详情',
      projectDetail: {},
      statistics: {
        total: 128,
        pending: 15,
        inProgress: 68,
        completed: 45
      }
    }
  },
  created() {
    this.getAllSchool()
    this.getProjectList()
  },
  methods: {
    getAllSchool() { getAllSchool().then(res => { this.schoolList = res.data }) },
    getProjectList() {
      this.loading = true
      getAllProList(this.searchModel.pageNo, this.searchModel.pageSize).then(res => {
        const data = res.data
        this.projectList = data.rows
        this.total = data.total
        if (data.statistics) {
          this.statistics = data.statistics
        }
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    handleSizeChange(size) { this.searchModel.pageSize = size; this.getProjectList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo = pageNo; this.getProjectList() },
    getStatusType(statusId) {
      const map = { 1: 'info', 2: 'warning', 3: 'danger', 4: 'success', 5: 'primary', 6: 'warning', 7: 'primary', 8: 'success', 9: 'success', 10: 'warning', 11: 'danger', 12: 'primary', 13: 'warning', 14: 'danger', 15: 'primary', 16: 'success' }
      return map[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const map = {
        1: 'el-icon-time',
        2: 'el-icon-refresh',
        3: 'el-icon-loading',
        4: 'el-icon-circle-check'
      }
      return map[statusId] || 'el-icon-question'
    },
    formatBudget(budget) {
      if (!budget) return '¥0'
      return '¥' + budget.toLocaleString()
    },
    viewDetail(row) {
      this.currentProjectId = row.proId
      this.dialogTitle = '项目详情 - ' + row.proName
      this.projectDetail = {}
      proApi.getProById(row.proId).then(res => {
        this.projectDetail = res.data || {}
      })
      this.dialogVisible = true
    },
    formatDateTime(dt) {
      if (!dt) return '暂无'
      if (typeof dt === 'string') return dt.substring(0, 19).replace('T', ' ')
      return dt
    },
    openUrl(url) {
      if (url) window.open(url, '_blank')
    },
    exportExcel() {
      this.$message.info('数据导出功能开发中')
    }
  }
}
</script>

<style scoped>
.pro-list-container {
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.page-header h2 {
  margin: 0;
  font-size: 20px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
}

.page-header h2 i {
  margin-right: 10px;
  color: #409EFF;
}

.statistics-cards {
  margin-bottom: 20px;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 12px 15px;
  border-radius: 6px;
  transition: all 0.3s;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.stat-icon {
  font-size: 28px;
  margin-right: 12px;
  opacity: 0.7;
}

.stat-info {
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.stat-value {
  font-size: 20px;
  font-weight: 600;
  line-height: 1.2;
}

.stat-label {
  font-size: 12px;
  color: #909399;
  line-height: 1.2;
  margin-top: 2px;
}

.stat-total { background: #e8f4f8; color: #5a9aad; }
.stat-pending { background: #fdf2e9; color: #c4935a; }
.stat-progress { background: #e8f5e9; color: #5a9a6a; }
.stat-completed { background: #e3f2fd; color: #5a7a9a; }

.table-card {
  border-radius: 10px;
}

/* 详情弹窗 */
.project-detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  padding: 15px 20px;
}

.project-detail-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 17px;
  font-weight: 600;
}

.project-detail-dialog >>> .el-dialog__close {
  color: #fff;
}

.project-detail-dialog >>> .el-dialog__body {
  padding: 0;
}

.detail-wrapper {
  max-height: 60vh;
  overflow-y: auto;
}

.detail-tabs {
  min-height: 500px;
}

.detail-tabs >>> .el-tabs__header {
  background: #f5f7fa;
  border-right: 1px solid #e4e7ed;
  min-width: 120px;
}

.detail-tabs >>> .el-tabs__item {
  padding: 0 20px;
  height: 45px;
  line-height: 45px;
  font-size: 14px;
}

.detail-tabs >>> .el-tabs__item.is-active {
  color: #409eff;
  font-weight: 600;
}

.detail-tabs >>> .el-tabs__active-bar {
  background-color: #409eff;
}

.detail-tabs >>> .el-tabs__nav-wrap::after {
  display: none;
}

.tab-content {
  padding: 15px 20px;
}

.info-section {
  margin-bottom: 15px;
  border-radius: 8px;
}

.info-section:last-child {
  margin-bottom: 0;
}

.info-section >>> .el-card__header {
  padding: 10px 15px;
  background: linear-gradient(135deg, #f5f7fa 0%, #ecf5ff 100%);
  border-bottom: 1px solid #ebeef5;
}

.section-header {
  display: flex;
  align-items: center;
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.section-header i {
  margin-right: 8px;
  color: #409eff;
  font-size: 15px;
}

.info-row {
  display: flex;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px dashed #f0f0f0;
}

.info-row:last-child {
  border-bottom: none;
}

.info-label {
  min-width: 80px;
  font-size: 13px;
  color: #909399;
  flex-shrink: 0;
}

.info-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.info-value.highlight {
  color: #409eff;
  font-weight: 600;
}

.info-value.mono {
  font-family: 'Courier New', monospace;
  color: #606266;
}

.info-value.budget {
  color: #67c23a;
  font-weight: 700;
  font-size: 15px;
}

.text-content {
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
  padding: 8px 0;
  white-space: pre-wrap;
  word-break: break-all;
}

.file-item {
  display: flex;
  align-items: center;
  padding: 10px 12px;
  background: #f5f7fa;
  border-radius: 4px;
  margin-bottom: 8px;
}

.file-item:last-child {
  margin-bottom: 0;
}

.file-item i {
  margin-right: 10px;
  color: #409eff;
  font-size: 16px;
}

.file-name {
  flex: 1;
  font-size: 14px;
  color: #606266;
}

.no-file {
  color: #c0c4cc;
  font-size: 13px;
}

.reject-card >>> .el-card__header {
  background: linear-gradient(135deg, #fdf6ec 0%, #fef0e6 100%);
}

.reject-header i {
  color: #e6a23c;
}

.reject-content {
  font-size: 14px;
  color: #f56c6c;
  line-height: 1.8;
  padding: 10px 12px;
  background: #fef0f0;
  border-radius: 4px;
  border: 1px solid #fde2e2;
}

.loading-state {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 300px;
  color: #909399;
  font-size: 14px;
}

.loading-state i {
  margin-right: 8px;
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

.table-wrapper .el-table {
  margin: 0 auto;
}

.pro-name-cell {
  color: #409EFF;
  cursor: pointer;
  font-weight: 500;
}

.budget-value {
  color: #67C23A;
  font-weight: 600;
}

.pagination-wrapper {
  margin-top: 20px;
  text-align: right;
}

:deep(.el-collapse-item__header) {
  font-weight: 600;
  font-size: 15px;
  color: #409EFF;
}

:deep(.el-table th) {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

:deep(.el-table--striped .el-table__body tr.el-table__row--striped td) {
  background: #fafafa;
}

:deep(.el-tag) {
  border-radius: 4px;
}

:deep(.el-tag i) {
  margin-right: 5px;
}

@media (max-width: 1200px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
  }

  .status-flow {
    flex-wrap: wrap;
    gap: 15px;
  }

  .flow-line {
    display: none;
  }
}
</style>
