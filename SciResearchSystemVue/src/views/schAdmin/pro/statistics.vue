<template>
  <div class="statistics-container">
    <el-row :gutter="20" class="stat-cards">
      <el-col :span="6">
        <el-card class="stat-card total" shadow="hover">
          <div class="stat-icon"><i class="el-icon-folder-opened"></i></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.total }}</div>
            <div class="stat-label">项目总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card progress" shadow="hover">
          <div class="stat-icon"><i class="el-icon-time"></i></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.inProgress }}</div>
            <div class="stat-label">进行中</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card completed" shadow="hover">
          <div class="stat-icon"><i class="el-icon-circle-check"></i></div>
          <div class="stat-info">
            <div class="stat-value">{{ statistics.completed }}</div>
            <div class="stat-label">已完成</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card budget" shadow="hover">
          <div class="stat-icon"><i class="el-icon-coin"></i></div>
          <div class="stat-info">
            <div class="stat-value">¥ {{ formatMoney(statistics.totalBudget) }}</div>
            <div class="stat-label">总经费(万元)</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20">
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-pie-chart"></i> 项目类别分布</span>
          </div>
          <div id="proTypeChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-data-line"></i> 项目状态分布</span>
          </div>
          <div id="proStatusChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="chart-row">
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-bar-chart"></i> 项目层次统计</span>
          </div>
          <div id="proLevelChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-trend-charts"></i> 项目申报趋势</span>
          </div>
          <div id="proTrendChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="chart-row">
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-money"></i> 经费使用统计</span>
          </div>
          <div id="budgetChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-office-building"></i> 学院项目分布</span>
          </div>
          <div id="schoolChart" style="width:100%; height:320px" />
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script>
import * as echarts from 'echarts'

export default {
  name: 'SchProStatistics',
  data() {
    return {
      statistics: {
        total: 45,
        inProgress: 20,
        completed: 15,
        totalBudget: 5000000
      }
    }
  },
  mounted() {
    this.initTypeChart()
    this.initStatusChart()
    this.initLevelChart()
    this.initTrendChart()
    this.initBudgetChart()
    this.initSchoolChart()
  },
  methods: {
    formatMoney(value) {
      if (!value) return '0'
      return (value / 10000).toFixed(2)
    },
    initTypeChart() {
      const chart = echarts.init(document.getElementById('proTypeChart'))
      const option = {
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        legend: { orient: 'vertical', right: '5%', top: 'center' },
        series: [{
          type: 'pie',
          radius: ['40%', '70%'],
          center: ['40%', '50%'],
          avoidLabelOverlap: false,
          itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 },
          label: { show: false },
          emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
          data: [
            { value: 15, name: '省科技攻关', itemStyle: { color: '#409eff' } },
            { value: 10, name: '市科技计划', itemStyle: { color: '#67c23a' } },
            { value: 20, name: '校级项目', itemStyle: { color: '#e6a23c' } }
          ]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    },
    initStatusChart() {
      const chart = echarts.init(document.getElementById('proStatusChart'))
      const option = {
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        legend: { orient: 'vertical', right: '5%', top: 'center' },
        series: [{
          type: 'pie',
          radius: ['40%', '70%'],
          center: ['40%', '50%'],
          roseType: 'radius',
          itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 },
          label: { show: false },
          data: [
            { value: 5, name: '待审核', itemStyle: { color: '#909399' } },
            { value: 20, name: '进行中', itemStyle: { color: '#409eff' } },
            { value: 15, name: '已完成', itemStyle: { color: '#67c23a' } },
            { value: 5, name: '已延期', itemStyle: { color: '#e6a23c' } }
          ]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    },
    initLevelChart() {
      const chart = echarts.init(document.getElementById('proLevelChart'))
      const option = {
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
        grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
        xAxis: { type: 'category', data: ['校级', '市级', '省部级', '国家级'], axisLabel: { color: '#606266' }, axisLine: { lineStyle: { color: '#dcdfe6' } } },
        yAxis: { type: 'value', axisLabel: { color: '#606266' }, axisLine: { lineStyle: { color: '#dcdfe6' } }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        series: [{
          type: 'bar',
          barWidth: '50%',
          itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [{ offset: 0, color: '#66b1ff' }, { offset: 1, color: '#409eff' }]), borderRadius: [4, 4, 0, 0] },
          data: [20, 10, 8, 2]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    },
    initTrendChart() {
      const chart = echarts.init(document.getElementById('proTrendChart'))
      const option = {
        tooltip: { trigger: 'axis' },
        grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
        xAxis: { type: 'category', data: ['1月', '2月', '3月', '4月', '5月', '6月'], axisLabel: { color: '#606266' }, axisLine: { lineStyle: { color: '#dcdfe6' } } },
        yAxis: { type: 'value', axisLabel: { color: '#606266' }, axisLine: { lineStyle: { color: '#dcdfe6' } }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        series: [{
          type: 'line',
          smooth: true,
          symbol: 'circle',
          symbolSize: 8,
          lineStyle: { color: '#67c23a', width: 3 },
          itemStyle: { color: '#67c23a' },
          areaStyle: { color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [{ offset: 0, color: 'rgba(103, 194, 58, 0.3)' }, { offset: 1, color: 'rgba(103, 194, 58, 0.05)' }]) },
          data: [5, 8, 12, 10, 15, 18]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    },
    initBudgetChart() {
      const chart = echarts.init(document.getElementById('budgetChart'))
      const option = {
        tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, formatter: '{b}: ¥{c}' },
        legend: { data: ['已使用', '剩余'], top: '5%', textStyle: { color: '#606266' } },
        grid: { left: '3%', right: '4%', bottom: '3%', top: '25%', containLabel: true },
        xAxis: { type: 'category', data: ['校级', '市级', '省部级', '国家级'], axisLabel: { color: '#606266' }, axisLine: { lineStyle: { color: '#dcdfe6' } } },
        yAxis: { type: 'value', axisLabel: { color: '#606266', formatter: '{value}万' }, axisLine: { lineStyle: { color: '#dcdfe6' } }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        series: [{
          name: '已使用',
          type: 'bar',
          barWidth: '30%',
          itemStyle: { color: '#409eff', borderRadius: [4, 4, 0, 0] },
          data: [15, 25, 40, 80]
        }, {
          name: '剩余',
          type: 'bar',
          barWidth: '30%',
          itemStyle: { color: '#e6a23c', borderRadius: [4, 4, 0, 0] },
          data: [5, 15, 20, 40]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    },
    initSchoolChart() {
      const chart = echarts.init(document.getElementById('schoolChart'))
      const option = {
        tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
        series: [{
          type: 'pie',
          radius: ['35%', '65%'],
          center: ['50%', '50%'],
          avoidLabelOverlap: true,
          itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 },
          label: { formatter: '{b}\n{c}项', color: '#606266' },
          emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } },
          data: [
            { value: 12, name: '计算机学院', itemStyle: { color: '#409eff' } },
            { value: 8, name: '电子信息学院', itemStyle: { color: '#67c23a' } },
            { value: 10, name: '机械工程学院', itemStyle: { color: '#e6a23c' } },
            { value: 6, name: '材料学院', itemStyle: { color: '#f56c6c' } },
            { value: 9, name: '经济管理学院', itemStyle: { color: '#909399' } }
          ]
        }]
      }
      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    }
  }
}
</script>

<style scoped>
.statistics-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.stat-cards {
  margin-bottom: 20px;
}

.stat-card {
  border-radius: 12px;
  display: flex;
  align-items: center;
  padding: 10px 0;
}

.stat-icon {
  width: 70px;
  height: 70px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 20px;
}

.stat-icon i {
  font-size: 32px;
  color: #fff;
}

.stat-card.total .stat-icon {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
}

.stat-card.progress .stat-icon {
  background: linear-gradient(135deg, #e6a23c 0%, #f5c76c 100%);
}

.stat-card.completed .stat-icon {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
}

.stat-card.budget .stat-icon {
  background: linear-gradient(135deg, #f56c6c 0%, #fab6b6 100%);
}

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 28px;
  font-weight: 600;
  color: #303133;
  line-height: 1.2;
}

.stat-label {
  font-size: 14px;
  color: #909399;
  margin-top: 5px;
}

.chart-row {
  margin-top: 20px;
}

.chart-card {
  border-radius: 12px;
}

.chart-header {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.chart-header i {
  margin-right: 8px;
  color: #409eff;
}
</style>
