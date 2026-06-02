<template>
  <div class="credit-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="circle circle-1"></div>
      <div class="circle circle-2"></div>
      <div class="circle circle-3"></div>
    </div>

    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-medal"></i> 信用积分中心</h2>
        <p class="subtitle">查看您的信用评分及变动记录</p>
      </div>
      <div class="header-decoration">
        <i class="el-icon-star-on"></i>
      </div>
    </div>

    <!-- 信用分展示卡片 -->
    <el-card class="score-card" shadow="hover">
      <div class="score-display">
        <div class="score-circle" :style="{ borderColor: getScoreColor(currentScore), boxShadow: '0 8px 24px ' + getScoreColor(currentScore) + '40' }">
          <div class="score-value" :style="{ color: getScoreColor(currentScore) }">
            <span class="score-number">{{ currentScore }}</span>
          </div>
          <div class="score-label">当前信用分</div>
        </div>
        <div class="score-info">
          <div class="score-grade" :class="getGradeClass(currentScore)">
            {{ getGradeText(currentScore) }}
          </div>
          <div class="score-tips">{{ getScoreTips(currentScore) }}</div>
          <div class="score-bar">
            <div class="score-bar-bg">
              <div class="score-bar-fill" :style="{ width: currentScore + '%', backgroundColor: getScoreColor(currentScore) }"></div>
            </div>
            <span class="score-bar-text">信用进度 {{ currentScore }}%</span>
          </div>
        </div>
      </div>
      <el-divider></el-divider>
      <el-row :gutter="24">
        <el-col :span="8">
          <div class="stat-item">
            <div class="stat-icon" style="background: linear-gradient(135deg, #409EFF 0%, #3A8EE6 100%);">
              <i class="el-icon-top"></i>
            </div>
            <div class="stat-content">
              <div class="stat-label">初始化分</div>
              <div class="stat-value">100</div>
            </div>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="stat-item">
            <div class="stat-icon" style="background: linear-gradient(135deg, #67C23A 0%, #5BAF3A 100%);">
              <i class="el-icon-circle-plus"></i>
            </div>
            <div class="stat-content">
              <div class="stat-label">加分次数</div>
              <div class="stat-value success">{{ statistics.add }}</div>
            </div>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="stat-item">
            <div class="stat-icon" style="background: linear-gradient(135deg, #409EFF 0%, #66B1FF 100%);">
              <i class="el-icon-remove"></i>
            </div>
            <div class="stat-content">
              <div class="stat-label">扣分次数</div>
              <div class="stat-value danger">{{ statistics.deduct }}</div>
            </div>
          </div>
        </el-col>
      </el-row>
    </el-card>

    <!-- 信用记录明细 -->
    <el-card class="record-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 信用记录明细</span>
        <span class="record-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="creditList" stripe border highlight-current-row class="credit-table" v-loading="loading" element-loading-text="加载中..." empty-text="暂无信用记录">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="operateTime" label="操作时间" width="170" align="center" />
        <el-table-column prop="creditType" label="类型" width="110" align="center">
          <template slot-scope="scope">
            <el-tag :type="scope.row.creditScore > 0 ? 'success' : 'danger'" size="small" effect="dark">
              <i :class="scope.row.creditScore > 0 ? 'el-icon-top' : 'el-icon-bottom'"></i>
              {{ scope.row.creditType }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="分值变化" width="120" align="center">
          <template slot-scope="scope">
            <span class="score-change" :class="scope.row.creditScore > 0 ? 'positive' : 'negative'">
              <i :class="scope.row.creditScore > 0 ? 'el-icon-top' : 'el-icon-bottom'"></i>
              {{ Math.abs(scope.row.creditScore) }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="currentScore" label="剩余分值" width="100" align="center">
          <template slot-scope="scope">
            <el-tag type="info" size="small">{{ scope.row.currentScore }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="creditReason" label="原因" min-width="180" align="center" show-overflow-tooltip />
        <el-table-column prop="proName" label="关联项目" width="160" show-overflow-tooltip align="center" />
        <el-table-column prop="operatorName" label="操作人" width="100" align="center" />
      </el-table>
    </el-card>

    <!-- 分页组件 -->
    <div class="pagination-wrapper">
      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[5, 10, 20]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
        background
      />
    </div>
  </div>
</template>

<script>
import creditApi from '@/api/creditManage'

export default {
  data() {
    return {
      searchModel: {
        userId: this.$store.state.user.userId,
        pageNo: 1,
        pageSize: 10
      },
      creditList: [],
      currentScore: 100,
      statistics: {
        add: 0,
        deduct: 0
      },
      total: 0
    }
  },
  mounted() {
    this.getCreditList()
    this.getCurrentScore()
  },
  methods: {
    getCreditList() {
      creditApi.getUserCreditList(this.searchModel).then(res => {
        this.creditList = res.data.rows
        this.total = res.data.total
        this.statistics.add = this.creditList.filter(c => c.creditScore > 0).length
        this.statistics.deduct = this.creditList.filter(c => c.creditScore < 0).length
      })
    },
    getCurrentScore() {
      creditApi.getCurrentScore(this.$store.state.user.userId).then(res => {
        this.currentScore = res.data.currentScore || 100
      })
    },
    getScoreColor(score) {
      if (score >= 80) return '#67C23A'
      if (score >= 60) return '#E6A23C'
      return '#F56C6C'
    },
    getGradeText(score) {
      if (score >= 90) return '信用优秀'
      if (score >= 80) return '信用良好'
      if (score >= 70) return '信用中等'
      if (score >= 60) return '信用及格'
      return '信用不及格'
    },
    getGradeClass(score) {
      if (score >= 80) return 'grade-excellent'
      if (score >= 60) return 'grade-warning'
      return 'grade-danger'
    },
    getScoreTips(score) {
      if (score >= 90) return '继续保持，您的信用表现非常优秀！'
      if (score >= 80) return '表现良好，建议继续保持'
      if (score >= 60) return '信用一般，请注意维护'
      return '信用较差，需要立即改善'
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getCreditList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getCreditList()
    }
  }
}
</script>

<style scoped>
.credit-container {
  padding: 20px;
  background: linear-gradient(135deg, #f0f5ff 0%, #e8f4ff 100%);
  min-height: calc(100vh - 84px);
  position: relative;
  overflow: hidden;
}

.bg-decoration {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  pointer-events: none;
  overflow: hidden;
}

.bg-decoration .circle {
  position: absolute;
  border-radius: 50%;
  opacity: 0.1;
  animation: float 20s infinite ease-in-out;
}

.bg-decoration .circle-1 {
  width: 300px;
  height: 300px;
  background: linear-gradient(135deg, #409EFF, #3A8EE6);
  top: -100px;
  right: -100px;
  animation-delay: 0s;
}

.bg-decoration .circle-2 {
  width: 200px;
  height: 200px;
  background: linear-gradient(135deg, #67C23A, #5BAF3A);
  bottom: 20%;
  left: -50px;
  animation-delay: -5s;
}

.bg-decoration .circle-3 {
  width: 150px;
  height: 150px;
  background: linear-gradient(135deg, #409EFF, #66B1FF);
  bottom: -50px;
  right: 20%;
  animation-delay: -10s;
}

@keyframes float {
  0%, 100% {
    transform: translate(0, 0) rotate(0deg);
  }
  25% {
    transform: translate(20px, 20px) rotate(5deg);
  }
  50% {
    transform: translate(0, 40px) rotate(0deg);
  }
  75% {
    transform: translate(-20px, 20px) rotate(-5deg);
  }
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #3A8EE6 100%);
  border-radius: 12px;
  color: white;
  box-shadow: 0 8px 20px rgba(64, 158, 255, 0.35);
  position: relative;
  overflow: hidden;
}

.page-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%23ffffff' fill-opacity='0.1'%3E%3Cpath d='M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E");
  opacity: 0.5;
}

.header-content {
  position: relative;
  z-index: 1;
}

.header-decoration {
  position: absolute;
  right: 20px;
  top: 50%;
  transform: translateY(-50%);
  font-size: 60px;
  opacity: 0.2;
  z-index: 1;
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

.score-card {
  margin-bottom: 16px;
  border-radius: 12px;
  border: none;
  transition: all 0.3s ease;
}

.score-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 32px rgba(64, 158, 255, 0.15);
}

.score-display {
  display: flex;
  align-items: center;
  gap: 40px;
  padding: 20px 0;
}

.score-circle {
  width: 150px;
  height: 150px;
  border-radius: 50%;
  border: 6px solid;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: white;
  transition: all 0.3s ease;
  position: relative;
}

.score-circle::before {
  content: '';
  position: absolute;
  inset: -12px;
  border-radius: 50%;
  background: inherit;
  opacity: 0.1;
  filter: blur(8px);
}

.score-circle:hover {
  transform: scale(1.08);
}

.score-value {
  font-weight: bold;
  line-height: 1;
}

.score-number {
  font-size: 48px;
  background: linear-gradient(135deg, currentColor, currentColor);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.score-label {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}

.score-info {
  flex: 1;
}

.score-grade {
  font-size: 28px;
  font-weight: bold;
  margin-bottom: 8px;
}

.score-tips {
  font-size: 14px;
  color: #606266;
  margin-bottom: 16px;
}

.score-bar {
  margin-top: 12px;
}

.score-bar-bg {
  height: 8px;
  background: #ebeef5;
  border-radius: 4px;
  overflow: hidden;
}

.score-bar-fill {
  height: 100%;
  border-radius: 4px;
  transition: width 0.6s ease;
  position: relative;
}

.score-bar-fill::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
  animation: shimmer 2s infinite;
}

@keyframes shimmer {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}

.score-bar-text {
  display: block;
  margin-top: 6px;
  font-size: 12px;
  color: #909399;
}

.grade-excellent {
  color: #67c23a;
}

.grade-warning {
  color: #e6a23c;
}

.grade-danger {
  color: #f56c6c;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 8px 0;
  transition: transform 0.2s ease;
}

.stat-item:hover {
  transform: translateX(4px);
}

.stat-icon {
  width: 52px;
  height: 52px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 22px;
  box-shadow: 0 6px 12px rgba(0, 0, 0, 0.15);
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}

.stat-icon::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
  animation: iconShine 3s infinite;
}

@keyframes iconShine {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.stat-item:hover .stat-icon {
  transform: scale(1.1);
}

.stat-content {
  flex: 1;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 4px;
}

.stat-value {
  font-size: 24px;
  font-weight: bold;
  color: #303133;
}

.stat-value.success {
  color: #67c23a;
}

.stat-value.danger {
  color: #f56c6c;
}

.record-card {
  border-radius: 12px;
  transition: all 0.3s ease;
  border: 1px solid #ebeef5;
}

.record-card:hover {
  box-shadow: 0 8px 24px rgba(64, 158, 255, 0.12);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 6px;
  color: #409EFF;
}

.record-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
  padding: 4px 12px;
  background: #f4f4f5;
  border-radius: 12px;
}

.credit-table {
  font-size: 13px;
  border-radius: 8px;
  overflow: hidden;
}

.credit-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
  font-size: 14px;
}

.credit-table /deep/ .el-table__header th .cell {
  padding: 12px 8px;
}

.credit-table /deep/ .el-table__body td {
  padding: 12px 8px;
}

.credit-table /deep/ .el-table__body tr:hover > td {
  background-color: #ecf5ff !important;
}

.credit-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.score-change {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-weight: bold;
  font-size: 15px;
  padding: 4px 10px;
  border-radius: 6px;
  transition: all 0.2s ease;
}

.score-change.positive {
  color: #67c23a;
  background: rgba(103, 194, 58, 0.1);
}

.score-change.negative {
  color: #f56c6c;
  background: rgba(245, 108, 108, 0.1);
}

.score-change:hover {
  transform: scale(1.05);
}

.score-change.positive:hover {
  background: rgba(103, 194, 58, 0.2);
}

.score-change.negative:hover {
  background: rgba(245, 108, 108, 0.2);
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

@media (max-width: 768px) {
  .credit-container {
    padding: 12px;
  }

  .score-display {
    flex-direction: column;
    text-align: center;
  }
}
</style>
