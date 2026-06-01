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

    <!-- 图表区域 -->
    <el-row :gutter="20" class="chart-row">
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-data-analysis" /> 各学校项目数量</span>
          </div>
          <div id="proSchoolChart" style="width:100%; height:280px" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-pie-chart" /> 项目状态分布</span>
          </div>
          <div id="proStatusChart" style="width:100%; height:280px" />
        </el-card>
      </el-col>
    </el-row>
    <el-row :gutter="20" class="chart-row">
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-data-board" /> 项目层次分布</span>
          </div>
          <div id="proLevelChart" style="width:100%; height:280px" />
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="chart-card" shadow="hover">
          <div slot="header" class="chart-header">
            <span><i class="el-icon-trend-charts" /> 年度项目趋势</span>
          </div>
          <div id="proTrendChart" style="width:100%; height:280px" />
        </el-card>
      </el-col>
    </el-row>

    <!-- 搜索和筛选区域 -->
    <el-card class="search-card">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" class="search-form">
            <el-row :gutter="16">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item-full">
                  <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" class="input-width" @keyup.enter.native="getProjectList" />
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="负责人ID" class="form-item-full">
                  <el-input v-model="searchModel.proChargeId" placeholder="请输入负责人ID" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="所属学院" class="form-item-full">
                  <el-select v-model="searchModel.proSchoolId" placeholder="请选择学校" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" class="second-row">
              <el-col :span="8">
                <el-form-item label="项目状态" class="form-item-full">
                  <el-select v-model="searchModel.proStatusId" placeholder="请选择状态" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="日期范围" class="form-item-full">
                  <el-date-picker v-model="searchModel.dateRange" type="daterange" range-separator="至" start-placeholder="开始日期" end-placeholder="结束日期" value-format="yyyy-MM-dd" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="form-item-full button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getProjectList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="handleReset">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!-- 结果列表 -->
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-tickets" /> 项目列表</span>
        <el-button type="primary" icon="el-icon-download" size="small" @click="exportExcel">导出Excel</el-button>
      </div>
      <div class="table-wrapper">
        <el-table v-loading="loading" :data="projectList" stripe border highlight-current-row>
          <el-table-column type="index" label="序号" width="70" align="center" />
          <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip>
            <template slot-scope="scope">
              <el-tooltip :content="scope.row.proName" placement="top" :open-delay="300">
                <span class="pro-name-cell">{{ scope.row.proName }}</span>
              </el-tooltip>
            </template>
          </el-table-column>
          <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
          <el-table-column prop="schoolDesc" label="所属学校" width="150" align="center" />
          <el-table-column prop="proSubject" label="学科" width="100" align="center" />
          <el-table-column prop="proLevel" label="项目层次" width="100" align="center" />
          <el-table-column prop="budget" label="预算(元)" width="120" align="center">
            <template slot-scope="scope">
              <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="statusDesc" label="状态" width="130" align="center">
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
    <el-dialog :title="dialogTitle" :visible.sync="dialogVisible" width="70%" top="5vh" :close-on-click-modal="false">
      <project-detail v-if="dialogVisible" :project-id="currentProjectId" />
    </el-dialog>
  </div>
</template>

<script>
import * as echarts from 'echarts'
import { getList, getAllStatus, getExcelFile } from '@/api/proManage'
import { getAllSchool } from '@/api/schoolManage'

export default {
  name: 'SuperAdminDataQueryStatistics',
  components: {
    ProjectDetail: () => import('@/views/schAdmin/pro/audit.vue')
  },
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
      statistics: {
        total: 128,
        pending: 15,
        inProgress: 68,
        completed: 45
      }
    }
  },
  created() {
    this.getAllStatus()
    this.getAllSchool()
    this.getProjectList()
  },
  mounted() {
    this.initCharts()
  },
  methods: {
    getAllStatus() { getAllStatus().then(res => { this.statusList = res.data }) },
    getAllSchool() { getAllSchool().then(res => { this.schoolList = res.data }) },
    getProjectList() {
      this.loading = true
      getList(this.searchModel).then(res => {
        this.projectList = res.data.records
        this.total = res.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    handleSizeChange(size) { this.searchModel.pageSize = size; this.getProjectList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo = pageNo; this.getProjectList() },
    handleReset() {
      this.searchModel = {
        proName: '',
        proChargeId: '',
        proSchoolId: '',
        proSubject: '',
        proStatusId: '',
        dateRange: [],
        pageNo: 1,
        pageSize: 10
      }
      this.getProjectList()
    },
    getStatusType(statusId) {
      const map = { 1: 'info', 2: 'warning', 3: 'success', 4: 'danger' }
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
    getStatusTagType(statusId) {
      return this.getStatusType(statusId)
    },
    formatBudget(budget) {
      if (!budget) return '¥0'
      return '¥' + budget.toLocaleString()
    },
    viewDetail(row) {
      this.currentProjectId = row.proId
      this.dialogVisible = true
    },
    async exportExcel() {
      try {
        const excelModel = {
          proChargeId: this.searchModel.proChargeId,
          proSchoolId: this.searchModel.proSchoolId,
          proStatusId: this.searchModel.proStatusId,
          proName: this.searchModel.proName
        }
        const response = await getExcelFile(excelModel)
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', '项目数据统计.xlsx')
        document.body.appendChild(link)
        link.click()
        link.remove()
        this.$message.success('导出成功')
      } catch (error) {
        console.error('导出失败', error)
        this.$message.error('导出失败')
      }
    },
    initCharts() {
      this.initSchoolChart()
      this.initStatusChart()
      this.initLevelChart()
      this.initTrendChart()
    },
    initSchoolChart() {
      const chart = echarts.init(document.getElementById('proSchoolChart'))
      const option = {
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(50, 50, 50, 0.9)', borderColor: '#409EFF', textStyle: { color: '#fff' } },
        grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
        xAxis: { type: 'category', data: ['计算机学院', '电子工程学院', '机械学院', '经管学院'], axisLine: { lineStyle: { color: '#dcdfe6' } }, axisLabel: { color: '#606266' } },
        yAxis: { type: 'value', axisLine: { lineStyle: { color: '#dcdfe6' } }, axisLabel: { color: '#606266' }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        series: [{ data: [25, 18, 12, 15], type: 'bar', barWidth: '40%', itemStyle: { color: '#409EFF', borderRadius: [4, 4, 0, 0] }, emphasis: { itemStyle: { shadowBlur: 10, shadowColor: 'rgba(64, 158, 255, 0.3)' } } }]
      }
      chart.setOption(option)
    },
    initStatusChart() {
      const chart = echarts.init(document.getElementById('proStatusChart'))
      const option = {
        tooltip: { trigger: 'item', backgroundColor: 'rgba(50, 50, 50, 0.9)', borderColor: '#409EFF', textStyle: { color: '#fff' } },
        legend: { bottom: 10, textStyle: { color: '#606266' } },
        series: [{ type: 'pie', radius: ['45%', '70%'], center: ['50%', '45%'], avoidLabelOverlap: false, itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 }, label: { show: true, color: '#606266' }, emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } }, data: [{ value: 10, name: '审核中' }, { value: 30, name: '进行中' }, { value: 25, name: '已完成' }] }]
      }
      chart.setOption(option)
    },
    initLevelChart() {
      const chart = echarts.init(document.getElementById('proLevelChart'))
      const option = {
        tooltip: { trigger: 'item', backgroundColor: 'rgba(50, 50, 50, 0.9)', borderColor: '#409EFF', textStyle: { color: '#fff' } },
        legend: { bottom: 10, textStyle: { color: '#606266' } },
        series: [{ type: 'pie', radius: ['40%', '70%'], center: ['50%', '45%'], itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 }, label: { show: true, color: '#606266' }, emphasis: { label: { show: true, fontSize: 14, fontWeight: 'bold' } }, data: [{ value: 20, name: '国家级' }, { value: 35, name: '省级' }, { value: 45, name: '市级' }, { value: 30, name: '校级' }] }]
      }
      chart.setOption(option)
    },
    initTrendChart() {
      const chart = echarts.init(document.getElementById('proTrendChart'))
      const option = {
        tooltip: { trigger: 'axis', backgroundColor: 'rgba(50, 50, 50, 0.9)', borderColor: '#409EFF', textStyle: { color: '#fff' } },
        grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
        xAxis: { type: 'category', data: ['2021', '2022', '2023', '2024', '2025'], axisLine: { lineStyle: { color: '#dcdfe6' } }, axisLabel: { color: '#606266' } },
        yAxis: { type: 'value', axisLine: { lineStyle: { color: '#dcdfe6' } }, axisLabel: { color: '#606266' }, splitLine: { lineStyle: { color: '#f0f0f0' } } },
        series: [{ data: [15, 22, 35, 48, 60], type: 'line', smooth: true, areaStyle: { color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: 'rgba(64, 158, 255, 0.3)' }, { offset: 1, color: 'rgba(64, 158, 255, 0.05)' }] } }, lineStyle: { width: 3, color: '#409EFF' }, itemStyle: { borderWidth: 3, color: '#409EFF' } }]
      }
      chart.setOption(option)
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

.chart-row {
  margin-bottom: 20px;
}

.chart-card {
  border-radius: 10px;
}

.chart-header {
  display: flex;
  align-items: center;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.chart-header i {
  margin-right: 8px;
  color: #409EFF;
}

.search-card {
  margin-bottom: 20px;
  border-radius: 10px;
}

.search-form {
  padding: 10px 0;
}

.search-form .el-form-item {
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

.form-item-full >>> .el-form-item__label {
  min-width: 80px;
  text-align: justify;
  padding-right: 8px;
}

.form-item-full >>> .el-form-item__content {
  flex: 1;
  line-height: normal;
}

.input-width {
  width: 100%;
}

.button-col {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.button-item {
  flex: 1;
  padding-left: 90px;
}

.button-item >>> .el-form-item__content {
  display: flex;
  justify-content: space-between;
  gap: 15px;
}

.button-item >>> .el-button {
  padding: 10px 20px;
  font-size: 14px;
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
