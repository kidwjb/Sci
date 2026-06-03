<template>
  <div class="defense-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-mic"></i> 我的答辩安排</h2>
        <p class="subtitle">查看和管理您的答辩安排信息</p>
      </div>
    </div>

    <el-card class="main-card" shadow="hover">
          <div slot="label">
            <i class="el-icon-calendar"></i> 我的答辩安排
          </div>
          <!--答辩安排表格-->
          <div class="tab-content">
            <div class="card-header">
              <span><i class="el-icon-mic" /> 我的答辩安排</span>
              <span class="total-count">共 {{ total }} 条记录</span>
            </div>
            <el-table :data="defenseList" stripe border highlight-current-row class="pro-table">
              <el-table-column label="序号" width="70" align="center">
                <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
              <el-table-column prop="defenseDate" label="答辩日期" width="120" align="center">
                <template slot-scope="scope">
                  <i class="el-icon-calendar" /> {{ scope.row.defenseDate }}
                </template>
              </el-table-column>
              <el-table-column prop="defenseTime" label="答辩时间" width="100" align="center">
                <template slot-scope="scope">
                  <el-tag type="warning" size="small">{{ scope.row.defenseTime }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="defenseLocation" label="答辩地点" width="150" align="center">
                <template slot-scope="scope">
                  <i class="el-icon-location" /> {{ scope.row.defenseLocation }}
                </template>
              </el-table-column>
              <el-table-column prop="defenseCommittee" label="答辩委员会" min-width="150" show-overflow-tooltip align="center" />
              <el-table-column prop="defenseResult" label="答辩结果" width="100" align="center">
                <template slot-scope="scope">
                  <el-tag v-if="scope.row.defenseResult" :type="getResultType(scope.row.defenseResult)">
                    <i :class="getResultIcon(scope.row.defenseResult)" /> {{ scope.row.defenseResult }}
                  </el-tag>
                  <el-tag v-else type="info" size="small">
                    <i class="el-icon-time" /> 待答辩
                  </el-tag>
                </template>
              </el-table-column>
              <el-table-column label="操作" width="100" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="primary" icon="el-icon-view" size="mini" @click="viewDetail(scope.row)">详情</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="searchModel.pageNo"
              :page-sizes="[5, 10, 20, 50]"
              :page-size="searchModel.pageSize"
              layout="total, sizes, prev, pager, next, jumper"
              :total="total"
              @size-change="handleSizeChange"
              @current-change="handleCurrentChange"
              class="table-pagination"
            />
          </div>
    </el-card>

    <!--答辩详情对话框-->
    <el-dialog
      title="答辩详情"
      :visible.sync="detailDialogVisible"
      width="750px"
      class="detail-dialog"
      :close-on-click-modal="false"
      center
      custom-class="defense-detail-dialog"
    >
      <!--顶部装饰条-->
      <div class="dialog-header-banner">
        <div class="banner-bg-pattern"></div>
        <div class="banner-content">
          <div class="banner-icon">
            <i class="el-icon-mic"></i>
            <div class="icon-pulse"></div>
          </div>
          <div class="banner-text">
            <h3>答辩详情</h3>
            <p>请提前15分钟到达答辩地点做好准备</p>
          </div>
          <div class="banner-badge" v-if="!detailForm.defenseResult">
            <span class="badge-pulse"></span>
            <span class="badge-text">待答辩</span>
          </div>
          <div class="banner-badge success" v-else>
            <i :class="getResultIcon(detailForm.defenseResult)"></i>
            <span>{{ detailForm.defenseResult }}</span>
          </div>
        </div>
      </div>

      <div class="dialog-body-content">
        <!--项目信息卡片-->
        <div class="info-card project-card">
          <div class="card-icon">
            <i class="el-icon-folder-opened"></i>
          </div>
          <div class="card-content">
            <span class="label">项目名称</span>
            <span class="value project-name">{{ detailForm.proName }}</span>
          </div>
          <div class="card-decoration"></div>
        </div>

        <!--答辩基本信息-->
        <div class="info-grid">
          <div class="info-item">
            <div class="item-icon date-icon">
              <i class="el-icon-calendar"></i>
            </div>
            <div class="item-content">
              <span class="item-label">答辩日期</span>
              <span class="item-value">{{ detailForm.defenseDate }}</span>
            </div>
          </div>
          <div class="info-item">
            <div class="item-icon time-icon">
              <i class="el-icon-time"></i>
            </div>
            <div class="item-content">
              <span class="item-label">答辩时间</span>
              <el-tag type="warning" size="small" effect="dark" class="time-tag">{{ detailForm.defenseTime }}</el-tag>
            </div>
          </div>
          <div class="info-item">
            <div class="item-icon location-icon">
              <i class="el-icon-location"></i>
            </div>
            <div class="item-content">
              <span class="item-label">答辩地点</span>
              <span class="item-value location-text">{{ detailForm.defenseLocation }}</span>
            </div>
          </div>
          <div class="info-item">
            <div class="item-icon status-icon" :class="{ 'has-result': detailForm.defenseResult }">
              <i :class="detailForm.defenseResult ? 'el-icon-circle-check' : 'el-icon-time'"></i>
            </div>
            <div class="item-content">
              <span class="item-label">答辩状态</span>
              <el-tag v-if="detailForm.defenseResult" :type="getResultType(detailForm.defenseResult)" effect="dark" size="small">
                <i :class="getResultIcon(detailForm.defenseResult)"></i> {{ detailForm.defenseResult }}
              </el-tag>
              <el-tag v-else type="info" size="small" effect="plain">待答辩</el-tag>
            </div>
          </div>
        </div>

        <!--答辩委员会-->
        <div class="info-section committee-section">
          <div class="section-header">
            <div class="section-icon"><i class="el-icon-user-solid"></i></div>
            <span class="section-title">答辩委员会</span>
          </div>
          <div class="committee-content">
            <i class="el-icon-info"></i>
            {{ detailForm.defenseCommittee || '暂未安排委员会成员' }}
          </div>
        </div>

        <!--答辩须知-->
        <div class="info-section notice-section" v-if="detailForm.defenseNotice">
          <div class="section-header">
            <div class="section-icon notice-icon"><i class="el-icon-warning"></i></div>
            <span class="section-title">答辩须知</span>
          </div>
          <div class="notice-box">
            <ul class="notice-list">
              <li v-for="(item, index) in formatNotice(detailForm.defenseNotice)" :key="index">
                <i class="el-icon-document"></i>{{ item }}
              </li>
            </ul>
          </div>
        </div>

        <!--答辩评语-->
        <div class="info-section comment-section" v-if="detailForm.defenseComment">
          <div class="section-header">
            <div class="section-icon comment-icon"><i class="el-icon-chat-dot-square"></i></div>
            <span class="section-title">答辩评语</span>
          </div>
          <div class="comment-box">
            <div class="comment-quote">
              <i class="el-icon-caret-left"></i>
              <p>{{ detailForm.defenseComment }}</p>
              <i class="el-icon-caret-right"></i>
            </div>
          </div>
        </div>
      </div>

      <div slot="footer" class="dialog-footer">
        <div class="footer-decoration"></div>
        <el-button type="primary" icon="el-icon-check" class="confirm-btn" round @click="detailDialogVisible = false">
          <span>我已知晓</span>
        </el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import defenseApi from '@/api/defenseManage'
import { serverIp } from '@/serverConfig'

export default {
  data() {
    return {
      activeTab: 'schedule',
      searchModel: {
        userId: this.$store.state.user.userId,
        pageNo: 1,
        pageSize: 10
      },
      defenseList: [],
      total: 0,
      detailDialogVisible: false,
      detailForm: {}
    }
  },
  mounted() {
    this.getDefenseList()
  },
  methods: {
    getDefenseList() {
      defenseApi.getSciDefenseList(this.searchModel).then(res => {
        this.defenseList = res.data.rows
        this.total = res.data.total
      })
    },
    viewDetail(row) {
      this.detailForm = { ...row }
      this.detailDialogVisible = true
    },
    formatNotice(notice) {
      if (!notice) return []
      return notice.split(/[;；]|\n/).filter(item => item.trim())
    },
    getResultType(result) {
      const typeMap = {
        '优秀': 'success',
        '通过': 'success',
        '良好': 'warning',
        '合格': 'info',
        '不通过': 'danger'
      }
      return typeMap[result] || 'info'
    },
    getResultIcon(result) {
      const iconMap = {
        '优秀': 'el-icon-star-on',
        '通过': 'el-icon-circle-check',
        '良好': 'el-icon-circle-check',
        '合格': 'el-icon-check',
        '不通过': 'el-icon-circle-close'
      }
      return iconMap[result] || 'el-icon-question'
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.searchModel.pageNo = 1
      this.getDefenseList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getDefenseList()
    }
  }
}
</script>

<style scoped>
.defense-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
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

.main-card {
    border-radius: 8px;
  }

  .defense-tabs {
    border-radius: 8px;
    overflow: hidden;
  }

  .defense-tabs /deep/ .el-tabs__header {
    background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
    margin: 0;
  }

  .defense-tabs /deep/ .el-tabs__item {
    height: 50px;
    line-height: 50px;
    font-size: 14px;
    color: rgba(255, 255, 255, 0.7);
    border: none;
    background: transparent;
  }

  .defense-tabs /deep/ .el-tabs__item:hover {
    color: #fff;
  }

  .defense-tabs /deep/ .el-tabs__item.is-active {
    color: #fff;
    background: rgba(255, 255, 255, 0.2);
    border: none;
  }

  .defense-tabs /deep/ .el-tabs__nav-wrap::after {
    display: none;
  }

  .defense-tabs /deep/ .el-tabs__content {
    padding: 0;
  }

  .defense-tabs /deep/ .el-tabs__header .el-tabs__item i {
    margin-right: 6px;
  }

  .tab-content {
    padding: 16px 20px;
  }

  .table-card {
    margin-bottom: 16px;
    border-radius: 8px;
  }

  .table-card /deep/ .el-card__header {
    padding: 12px 20px;
    background-color: #f5f7fa;
  }

  .table-card /deep/ .el-card__header {
    padding: 12px 20px;
    background-color: #f5f7fa;
  }

  .card-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    font-size: 15px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 16px;
  }

  .card-header span:first-child {
    font-size: 15px;
    font-weight: 600;
    color: #303133;
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .card-header i {
    margin-right: 8px;
    color: #409EFF;
  }

  .total-count {
    font-size: 13px;
    color: #909399;
  }

  .table-pagination {
    margin-top: 16px;
    text-align: right;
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

.pro-table /deep/ .el-tag {
  display: inline-flex;
  align-items: center;
}

.pro-table /deep/ .el-tag i {
  margin-right: 4px;
}

.detail-dialog /deep/ .el-dialog {
  border-radius: 16px;
  overflow: hidden;
  box-shadow: 0 8px 40px rgba(64, 158, 255, 0.25);
  margin-top: 70px !important;
  margin-right: 250px !important;
}

.detail-dialog /deep/ .el-dialog__header {
  padding: 0;
  background: transparent;
}

.detail-dialog /deep/ .el-dialog__title {
  display: none;
}

.detail-dialog /deep/ .el-dialog__close {
  color: white;
  font-size: 18px;
  top: 16px;
  right: 20px;
}

.detail-dialog /deep/ .el-dialog__close:hover {
  color: #f56c6c;
  transform: scale(1.1);
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 0;
}

.dialog-header-banner {
  position: relative;
  padding: 18px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 50%, #79bbff 100%);
  color: white;
  overflow: hidden;
}

.banner-bg-pattern {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-image: radial-gradient(circle at 20% 80%, rgba(255,255,255,0.1) 0%, transparent 50%),
                    radial-gradient(circle at 80% 20%, rgba(255,255,255,0.1) 0%, transparent 50%);
}

.banner-content {
  position: relative;
  display: flex;
  align-items: center;
  z-index: 1;
}

.banner-icon {
  position: relative;
  width: 48px;
  height: 48px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 16px;
}

.banner-icon i {
  font-size: 22px;
}

.icon-pulse {
  position: absolute;
  top: -4px;
  left: -4px;
  right: -4px;
  bottom: -4px;
  border: 2px solid rgba(255, 255, 255, 0.4);
  border-radius: 50%;
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { transform: scale(1); opacity: 1; }
  50% { transform: scale(1.15); opacity: 0.5; }
}

.banner-text {
  flex: 1;
}

.banner-text h3 {
  margin: 0 0 4px 0;
  font-size: 17px;
  font-weight: 600;
  letter-spacing: 1px;
}

.banner-text p {
  margin: 0;
  font-size: 12px;
  opacity: 0.9;
}

.banner-badge {
  position: relative;
  display: flex;
  align-items: center;
  padding: 6px 12px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  font-size: 12px;
  font-weight: 500;
}

.badge-pulse {
  width: 8px;
  height: 8px;
  background: #fff;
  border-radius: 50%;
  margin-right: 8px;
  animation: blink 1.5s ease-in-out infinite;
}

@keyframes blink {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.3; }
}

.banner-badge.success {
  background: rgba(103, 194, 58, 0.9);
  animation: successPulse 2s ease-in-out infinite;
}

.banner-badge.success i {
  margin-right: 6px;
}

@keyframes successPulse {
  0%, 100% { box-shadow: 0 0 0 0 rgba(103, 194, 58, 0.4); }
  50% { box-shadow: 0 0 0 8px rgba(103, 194, 58, 0); }
}

.dialog-body-content {
  padding: 16px 24px;
}

.info-card {
  position: relative;
  display: flex;
  align-items: center;
  padding: 14px 16px;
  background: linear-gradient(135deg, #f0f9ff 0%, #e6f3ff 100%);
  border-radius: 10px;
  margin-bottom: 14px;
  border: 1px solid #b3d8fd;
  overflow: hidden;
}

.card-decoration {
  position: absolute;
  top: 0;
  right: 0;
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, transparent 50%, rgba(64, 158, 255, 0.1) 50%);
  border-radius: 0 10px 0 80px;
}

.info-card .card-icon {
  width: 38px;
  height: 38px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
  box-shadow: 0 3px 10px rgba(64, 158, 255, 0.3);
}

.info-card .card-icon i {
  font-size: 22px;
  color: white;
}

.info-card .card-content {
  display: flex;
  flex-direction: column;
  flex: 1;
}

.info-card .card-content .label {
  font-size: 12px;
  color: #909399;
  margin-bottom: 4px;
}

.info-card .card-content .project-name {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  line-height: 1.4;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
  margin-bottom: 14px;
}

.info-item {
  display: flex;
  align-items: center;
  padding: 10px 12px;
  background: #fafafa;
  border-radius: 8px;
  border: 1px solid #ebeef5;
  transition: all 0.3s ease;
}

.info-item:hover {
  background: #f5f7fa;
  border-color: #c0d9f6;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
}

.item-icon {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 10px;
}

.item-icon i {
  font-size: 15px;
  color: white;
}

.date-icon { background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%); }
.time-icon { background: linear-gradient(135deg, #E6A23C 0%, #f0b560 100%); }
.location-icon { background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%); }
.status-icon { background: linear-gradient(135deg, #909399 0%, #a6a9ad 100%); }
.status-icon.has-result { background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%); }

.item-content {
  display: flex;
  flex-direction: column;
  flex: 1;
}

.item-label {
  font-size: 12px;
  color: #909399;
  margin-bottom: 4px;
}

.item-value {
  font-size: 14px;
  font-weight: 500;
  color: #303133;
}

.location-text {
  color: #409EFF;
  font-weight: 600;
}

.time-tag {
  font-weight: 600;
}

.info-section {
  margin-bottom: 12px;
  border-radius: 10px;
  overflow: hidden;
  border: 1px solid #ebeef5;
}

.section-header {
  display: flex;
  align-items: center;
  padding: 10px 14px;
  background: #f5f7fa;
}

.section-icon {
  width: 24px;
  height: 24px;
  background: #409EFF;
  border-radius: 5px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 8px;
}

.section-icon i {
  font-size: 12px;
  color: white;
}

.notice-icon { background: linear-gradient(135deg, #E6A23C 0%, #f0b560 100%); }
.comment-icon { background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%); }

.section-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.committee-content {
  padding: 10px 14px;
  background: white;
  font-size: 13px;
  color: #606266;
  line-height: 1.5;
  display: flex;
  align-items: flex-start;
  gap: 8px;
}

.committee-content i {
  color: #409EFF;
  font-size: 14px;
  margin-top: 2px;
}

.notice-box {
  padding: 10px 14px;
  background: #fdf6ec;
}

.notice-list {
  margin: 0;
  padding: 0;
  list-style: none;
}

.notice-list li {
  padding: 4px 0;
  font-size: 13px;
  color: #e6a23c;
  display: flex;
  align-items: flex-start;
  gap: 8px;
  border-bottom: 1px dashed #f5dab1;
}

.notice-list li:last-child {
  border-bottom: none;
}

.notice-list li i {
  color: #e6a23c;
  margin-top: 2px;
}

.comment-box {
  padding: 12px 16px;
  background: linear-gradient(135deg, #f0f9ff 0%, #e6f3ff 100%);
}

.comment-quote {
  display: flex;
  align-items: flex-start;
  gap: 8px;
}

.comment-quote i {
  font-size: 16px;
  color: #409EFF;
  opacity: 0.5;
  line-height: 1;
}

.comment-quote p {
  margin: 0;
  flex: 1;
  font-size: 13px;
  color: #409EFF;
  line-height: 1.6;
  font-style: italic;
}

.dialog-footer {
  position: relative;
  text-align: center;
  padding: 14px 24px;
  border-top: 1px solid #ebeef5;
  background: #fafafa;
}

.footer-decoration {
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%);
  width: 50px;
  height: 2px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-radius: 0 0 2px 2px;
}

.confirm-btn {
  padding: 10px 32px !important;
  font-size: 14px !important;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%) !important;
  border: none !important;
  box-shadow: 0 3px 12px rgba(64, 158, 255, 0.3) !important;
  transition: all 0.3s ease !important;
}

.confirm-btn:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%) !important;
  transform: translateY(-2px) !important;
  box-shadow: 0 6px 20px rgba(64, 158, 255, 0.45) !important;
}

.confirm-btn i {
  margin-right: 6px;
}

@media (max-width: 600px) {
    .info-grid {
      grid-template-columns: 1fr;
    }
  }
</style>
