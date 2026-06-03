<template>
  <div class="results-list-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-collection"></i>
        <h2>成果统计</h2>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-total">
          <span class="stat-value">{{ statistics.total }}</span>
          <span class="stat-label">成果总数</span>
        </div>
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ statistics.pending }}</span>
          <span class="stat-label">待审核</span>
        </div>
        <div class="stat-item stat-progress">
          <span class="stat-value">{{ statistics.inProgress }}</span>
          <span class="stat-label">进行中</span>
        </div>
        <div class="stat-item stat-completed">
          <span class="stat-value">{{ statistics.completed }}</span>
          <span class="stat-label">已完成</span>
        </div>
      </div>
    </div>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-tickets"></i> 成果列表</span>
        <el-button type="primary" icon="el-icon-download" size="small" class="export-btn" @click="getExcel">导出Excel</el-button>
      </div>
      <div class="table-wrapper">
        <el-table :data="resultsList" stripe border v-loading="loading">
          <el-table-column type="index" label="序号" width="80" align="center" />
          <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center">
            <template slot-scope="scope">
              <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                <span class="result-name-cell">{{ scope.row.resultsName }}</span>
              </el-tooltip>
            </template>
          </el-table-column>
          <el-table-column prop="resultsChargeName" label="负责人" width="120" align="center" />
          <el-table-column prop="schoolDesc" label="所属学院" width="140" align="center" show-overflow-tooltip />
          <el-table-column prop="resultsSubject" label="成果学科" width="130" align="center">
            <template slot-scope="scope">
              <el-tag type="info" size="small" effect="plain">{{ scope.row.resultsSubject }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="typeDesc" label="成果类别" width="130" align="center">
            <template slot-scope="scope">
              <el-tag type="primary" size="small" effect="plain">{{ scope.row.typeDesc }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="statusDesc" label="成果状态" width="200" align="center">
            <template slot-scope="scope">
              <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small" effect="dark">
                <i :class="getStatusIcon(scope.row.resultsStatusId)" /> {{ scope.row.statusDesc }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="updateTime" label="更新时间" width="160" align="center" />
          <el-table-column label="操作" width="100" align="center" fixed="right">
            <template slot-scope="scope">
              <el-button type="text" size="small" icon="el-icon-view" @click="openEditUI(scope.row.resultsId)">查看</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <div class="pagination-wrapper">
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
      </div>
    </el-card>

    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="850px" class="results-detail-dialog" :close-on-click-modal="false" @closed="clearForm">
      <div v-if="resultsForm.resultsId" class="detail-wrapper">
        <el-tabs tab-position="left" class="detail-tabs">
          <el-tab-pane label="基本信息">
            <div class="tab-content">
              <el-card class="info-section" shadow="hover">
                <div slot="header" class="section-header"><i class="el-icon-info" />基本信息</div>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-user"></i> 成果名称</div>
                      <div class="info-value highlight">{{ resultsForm.resultsName }}</div>
                    </div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-user"></i> 负责人</div>
                      <div class="info-value">{{ resultsForm.resultsChargeName || '暂无' }}</div>
                    </div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-office-building"></i> 所属学院</div>
                      <div class="info-value">{{ resultsForm.schoolDesc || '暂无' }}</div>
                    </div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-s-order"></i> 成果状态</div>
                      <div class="info-value"><el-tag :type="getStatusType(resultsForm.resultsStatusId)" size="small" effect="dark">{{ resultsForm.statusDesc || '暂无' }}</el-tag></div>
                    </div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                      <div class="info-value">{{ resultsForm.resultsSubject || '暂无' }}</div>
                    </div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-collection"></i> 成果类别</div>
                      <div class="info-value"><el-tag type="primary" size="small" effect="plain">{{ resultsForm.typeDesc || '暂无' }}</el-tag></div>
                    </div>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-document"></i> 成果编号</div>
                      <div class="info-value mono">#{{ resultsForm.resultsId }}</div>
                    </div>
                  </el-col>
                  <el-col :span="12">
                    <div class="info-item">
                      <div class="info-label"><i class="el-icon-time"></i> 提交时间</div>
                      <div class="info-value">{{ formatTime(resultsForm.submitTime) }}</div>
                    </div>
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
                  <div class="file-icon"><i class="el-icon-document"></i></div>
                  <div class="file-info">
                    <span class="file-name">成果证明文件</span>
                    <span class="file-tip">点击查看证明材料</span>
                  </div>
                  <el-button type="primary" size="small" icon="el-icon-view" @click="openUrl(resultsForm.resultsUrl)">查看</el-button>
                </div>
                <div v-else class="no-file-tip"><i class="el-icon-warning" />暂无附件</div>
              </el-card>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>
      <div v-else class="loading-state"><i class="el-icon-loading" />加载中...</div>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogFormVisible = false">关闭</el-button>
      </div>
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
      const map = { 22: 'info', 23: 'warning', 24: 'primary', 25: 'danger', 26: 'success', 27: 'danger' }
      return map[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        22: 'el-icon-edit',
        23: 'el-icon-time',
        24: 'el-icon-s-promotion',
        25: 'el-icon-circle-close',
        26: 'el-icon-circle-check',
        27: 'el-icon-circle-close'
      }
      return iconMap[statusId] || 'el-icon-info'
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
    async getExcel() {
      try {
        const response = await resultsApi.getExcelFile()
        const blob = new Blob([response], { type: 'application/vnd.ms-excel' })
        const url = window.URL.createObjectURL(blob)
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', '成果列表.xlsx')
        document.body.appendChild(link)
        link.click()
        link.remove()
        window.URL.revokeObjectURL(url)
        this.$message.success('导出成功')
      } catch (error) {
        console.error('导出失败', error)
        this.$message.error('导出失败')
      }
    }
  }
}
</script>

<style scoped>
.results-list-container {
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

.stat-total { background: #ecf5ff; }
.stat-pending { background: #fdf6ec; }
.stat-progress { background: #f0f9eb; }
.stat-completed { background: #e1f3d8; }

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 24px;
  font-weight: 600;
  color: #303133;
  line-height: 1;
}

.stat-label {
  font-size: 12px;
  color: #606266;
  margin-top: 4px;
}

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

.export-btn {
  background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
  color: #606266;
  border: none;
  box-shadow: 0 2px 8px rgba(168, 237, 234, 0.4);
  transition: all 0.3s ease;
}

.export-btn:hover {
  background: linear-gradient(135deg, #fed6e3 0%, #a8edea 100%);
  box-shadow: 0 4px 12px rgba(254, 214, 227, 0.5);
  transform: translateY(-1px);
}

.export-btn:active {
  transform: translateY(0);
  box-shadow: 0 2px 4px rgba(168, 237, 234, 0.3);
}

.table-wrapper {
  overflow-x: auto;
}

.result-name-cell {
  color: #409eff;
  cursor: pointer;
}

.result-name-cell:hover {
  color: #66b1ff;
}

.pagination-wrapper {
  margin-top: 16px;
  text-align: right;
}

.pagination {
  margin-top: 0;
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

.time-text {
  color: #909399;
  font-size: 13px;
}

/* 详情弹窗样式 */
.results-detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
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

.info-item {
  display: flex;
  flex-direction: column;
  padding: 10px 0;
  border-bottom: 1px dashed #f0f0f0;
}

.info-item:last-child {
  border-bottom: none;
}

.info-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 4px;
  display: flex;
  align-items: center;
}

.info-label i {
  margin-right: 5px;
  color: #409eff;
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
  padding: 15px;
  background: #f5f7fa;
  border-radius: 8px;
  margin-bottom: 10px;
}

.file-item:last-child {
  margin-bottom: 0;
}

.file-icon {
  width: 45px;
  height: 45px;
  background: linear-gradient(135deg, #409eff, #66b1ff);
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 15px;
  font-size: 20px;
  color: #fff;
}

.file-info {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.file-name {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.file-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}

.no-file-tip {
  padding: 30px;
  text-align: center;
  color: #c0c4cc;
  font-size: 14px;
  background: #f5f7fa;
  border-radius: 8px;
}

.no-file-tip i {
  margin-right: 5px;
  font-size: 16px;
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

.dialog-footer {
  text-align: center;
  padding: 15px 20px;
}

.dialog-footer .el-button {
  padding: 10px 30px;
}
</style>
