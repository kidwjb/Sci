<template>
  <div class="results-list-container">
    <div class="page-header">
      <h2><i class="el-icon-collection" /> 成果数据查询</h2>
    </div>

    <el-row :gutter="20" class="statistics-cards">
      <el-col :span="6">
        <el-card class="stat-card stat-total">
          <div class="stat-icon"><i class="el-icon-document" /></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.total }}</div>
            <div class="stat-label">成果总数</div>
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

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-tickets" /> 成果列表</span>
        <el-button type="success" icon="el-icon-download" size="small" @click="getExcel">导出Excel</el-button>
      </div>
      <el-table :data="resultsList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="70" align="center" />
        <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center" />
        <el-table-column prop="resultsChargeName" label="负责人" width="120" align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="140" align="center" />
        <el-table-column prop="resultsSubject" label="成果学科" width="140" align="center" show-overflow-tooltip>
          <template slot-scope="scope">
            <el-tag type="info" size="small" effect="plain">{{ scope.row.resultsSubject }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="typeDesc" label="成果类别" width="130" align="center">
          <template slot-scope="scope">
            <el-tag type="primary" size="small" effect="plain">{{ scope.row.typeDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="statusDesc" label="成果状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small" effect="dark">{{ scope.row.statusDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="160" align="center">
          <template slot-scope="scope">
            <span class="time-text">{{ formatTime(scope.row.updateTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="text" size="small" icon="el-icon-view" @click="openEditUI(scope.row.resultsId)">查看</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[10, 20, 50, 100]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        class="pagination"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>

    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="850px" class="results-detail-dialog" :close-on-click-modal="false" @closed="clearForm">
      <div v-if="resultsForm.resultsId" class="detail-wrapper">
        <el-tabs tab-position="left" class="detail-tabs">
          <el-tab-pane label="基本信息">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-info" />成果基本信息</div>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">成果名称</span><span class="info-value highlight">{{ resultsForm.resultsName }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">负责人</span><span class="info-value">{{ resultsForm.resultsChargeName || '暂无' }}</span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">所属学院</span><span class="info-value">{{ resultsForm.schoolDesc || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">成果状态</span><span class="info-value"><el-tag :type="getStatusType(resultsForm.resultsStatusId)" size="small" effect="dark">{{ resultsForm.statusDesc || '暂无' }}</el-tag></span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">学科分类</span><span class="info-value">{{ resultsForm.resultsSubject || '暂无' }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">成果类别</span><span class="info-value"><el-tag type="primary" size="small" effect="plain">{{ resultsForm.typeDesc || '暂无' }}</el-tag></span></div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">成果编号</span><span class="info-value mono">#{{ resultsForm.resultsId }}</span></div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-row"><span class="info-label">提交时间</span><span class="info-value">{{ formatTime(resultsForm.submitTime) }}</span></div>
                  </el-col>
                </el-row>
              </el-card>
            </div>
          </el-tab-pane>

          <el-tab-pane label="成果描述">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-document" />成果详情描述</div>
                <div class="text-content">{{ resultsForm.resultsDesc || '暂无描述' }}</div>
              </el-card>
            </div>
          </el-tab-pane>

          <el-tab-pane label="附件材料">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-paperclip" />证明文件</div>
                <div class="file-item" v-if="resultsForm.resultsUrl">
                  <i class="el-icon-document" />
                  <span class="file-name">成果证明文件</span>
                  <el-button type="primary" size="small" icon="el-icon-view" @click="openUrl(resultsForm.resultsUrl)">查看文件</el-button>
                </div>
                <div v-else class="no-file-tip"><i class="el-icon-warning" />暂无附件</div>
              </el-card>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>
      <div v-else class="loading-state"><i class="el-icon-loading" />加载中...</div>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="dialogFormVisible = false">关 闭</el-button></div>
    </el-dialog>
  </div>
</template>

<script>
import resultsApi from '@/api/resultsManage'

export default {
  data() {
    return {
      loading: false,
      resultsForm: {},
      dialogFormVisible: false,
      title: '查看成果详情',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      resultsList: [],
      statistics: {
        total: 0,
        pending: 0,
        inProgress: 0,
        completed: 0
      }
    }
  },
  created() {
    this.getResultsList()
  },
  methods: {
    getResultsList() {
      this.loading = true
      resultsApi.getAllResultsList(this.searchModel.pageNo, this.searchModel.pageSize).then(res => {
        const data = res.data
        this.resultsList = data.rows
        this.total = data.total
        if (data.statistics) {
          this.statistics = data.statistics
        }
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getResultsList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getResultsList()
    },
    formatTime(time) {
      if (!time) return '暂无'
      return time.substring(0, 16)
    },
    getStatusType(statusId) {
      const map = { 11: 'warning', 12: 'primary', 13: 'success', 14: 'success' }
      return map[statusId] || 'info'
    },
    openEditUI(id) {
      this.title = '查看成果详情'
      resultsApi.getResultsById(id).then(response => {
        this.resultsForm = response.data || {}
      })
      this.dialogFormVisible = true
    },
    clearForm() {
      this.resultsForm = {}
    },
    openUrl(url) {
      if (url) window.open(url, '_blank')
    },
    getExcel() {
      this.$message.info('数据导出功能开发中')
    }
  }
}
</script>

<style scoped>
.results-list-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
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
  color: #67c23a;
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
  color: #409eff;
}

.time-text {
  color: #909399;
  font-size: 13px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.table-card >>> .el-table th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.table-card >>> .el-table--striped .el-table__body tr.el-table__row--striped td {
  background: #fafafa;
}

.table-card >>> .el-table tr:hover > td {
  background-color: #ecf5ff;
}

/* 详情弹窗 */
.results-detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  padding: 15px 20px;
}

.results-detail-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 17px;
  font-weight: 600;
}

.results-detail-dialog >>> .el-dialog__close {
  color: #fff;
}

.results-detail-dialog >>> .el-dialog__body {
  padding: 0;
}

.detail-wrapper {
  max-height: 60vh;
  overflow-y: auto;
}

.detail-tabs {
  min-height: 400px;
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
  color: #67c23a;
  font-weight: 600;
}

.detail-tabs >>> .el-tabs__active-bar {
  background-color: #67c23a;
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
  color: #67c23a;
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
  color: #67c23a;
  font-size: 16px;
}

.file-name {
  flex: 1;
  font-size: 14px;
  color: #606266;
}

.no-file-tip {
  padding: 20px;
  text-align: center;
  color: #c0c4cc;
  font-size: 14px;
}

.no-file-tip i {
  margin-right: 5px;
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
</style>
