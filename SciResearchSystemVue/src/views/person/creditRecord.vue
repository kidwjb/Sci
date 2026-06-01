<template>
  <div class="credit-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-medal"></i> 信用积分中心</h2>
        <p class="subtitle">查看您的信用评分及变动记录</p>
      </div>
    </div>

    <!-- 信用分展示卡片 -->
    <el-card class="score-card" shadow="hover">
      <div class="score-display">
        <div class="score-circle" :style="{ borderColor: getScoreColor(currentScore) }">
          <div class="score-value" :style="{ color: getScoreColor(currentScore) }">{{ currentScore }}</div>
          <div class="score-label">当前信用分</div>
        </div>
        <div class="score-info">
          <div class="score-grade" :class="getGradeClass(currentScore)">
            {{ getGradeText(currentScore) }}
          </div>
          <div class="score-tips">{{ getScoreTips(currentScore) }}</div>
        </div>
      </div>
      <el-divider></el-divider>
      <el-row :gutter="24">
        <el-col :span="8">
          <div class="stat-item">
            <div class="stat-icon" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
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
            <div class="stat-icon" style="background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);">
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
            <div class="stat-icon" style="background: linear-gradient(135deg, #eb3349 0%, #f45c43 100%);">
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
      <el-table :data="creditList" stripe v-loading="loading" element-loading-text="加载中..." empty-text="暂无信用记录">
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
        <el-table-column prop="creditReason" label="原因" min-width="180" show-overflow-tooltip />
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
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 8px;
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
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
  border-radius: 8px;
  border: none;
}

.score-display {
  display: flex;
  align-items: center;
  gap: 40px;
  padding: 20px 0;
}

.score-circle {
  width: 140px;
  height: 140px;
  border-radius: 50%;
  border: 6px solid;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: white;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  transition: transform 0.3s;
}

.score-circle:hover {
  transform: scale(1.05);
}

.score-value {
  font-size: 42px;
  font-weight: bold;
  line-height: 1;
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
}

.stat-icon {
  width: 48px;
  height: 48px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 20px;
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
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
  border-radius: 8px;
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
  color: #409eff;
}

.record-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.score-change {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-weight: bold;
  font-size: 15px;
}

.score-change.positive {
  color: #67c23a;
}

.score-change.negative {
  color: #f56c6c;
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
