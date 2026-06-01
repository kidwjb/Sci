<template>
  <div class="results-manage-container">
    <el-card class="main-card">
      <div slot="header" class="card-header">
        <div class="header-left">
          <i class="el-icon-bangzhu"></i>
          <span>成果管理系统</span>
        </div>
        <div class="header-stats">
          <div class="stat-item">
            <div class="stat-value">{{ total }}</div>
            <div class="stat-label">总成果</div>
          </div>
          <div class="stat-item pending">
            <div class="stat-value">{{ auditCount }}</div>
            <div class="stat-label">待审核</div>
          </div>
        </div>
      </div>
      <el-tabs v-model="activeTab" class="custom-tabs" type="border-card">
        <el-tab-pane name="resultsList">
          <span slot="label"><i class="el-icon-document"></i> 成果列表</span>
          <el-card class="search-card">
            <el-form inline :model="searchModel" class="search-form">
              <el-form-item>
                <el-input v-model="searchModel.resultsName" placeholder="成果名称" clearable size="small" prefix-icon="el-icon-search" style="width: 180px;" />
              </el-form-item>
              <el-form-item>
                <el-select v-model="searchModel.resultsSchoolId" placeholder="所属学校" filterable clearable size="small" style="width: 160px;">
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-select v-model="searchModel.resultsStatusId" placeholder="成果状态" filterable clearable size="small" style="width: 140px;">
                  <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-select v-model="searchModel.resultsTypeId" placeholder="成果类型" filterable clearable size="small" style="width: 140px;">
                  <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" icon="el-icon-search" size="small" @click="getResultsList">查询</el-button>
                <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                <el-button type="success" icon="el-icon-download" size="small" @click="exportResults">导出</el-button>
              </el-form-item>
            </el-form>
          </el-card>
          <el-card class="table-card">
            <div slot="header" class="table-header">
              <span><i class="el-icon-tickets" /> 成果列表</span>
            </div>
            <div class="table-wrapper">
              <el-table v-loading="loading" :data="resultsList" stripe border highlight-current-row>
                <el-table-column label="序号" width="70" align="center">
                  <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
                </el-table-column>
                <el-table-column prop="resultsName" label="成果名称" min-width="180" align="center" show-overflow-tooltip>
                  <template slot-scope="scope">
                    <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                      <span class="pro-name-cell">{{ scope.row.resultsName }}</span>
                    </el-tooltip>
                  </template>
                </el-table-column>
                <el-table-column prop="userName" label="负责人" width="100" align="center" />
                <el-table-column prop="schoolDesc" label="所属学校" width="140" align="center" />
                <el-table-column prop="resultsSubject" label="学科" width="100" align="center" />
                <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" align="center" />
                <el-table-column prop="statusDesc" label="状态" width="120" align="center">
                  <template slot-scope="scope">
                    <el-tag :type="getStatusType(scope.row.statusDesc)" size="small" effect="dark">{{ scope.row.statusDesc }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="publishDate" label="发表日期" width="120" align="center" />
                <el-table-column label="操作" width="100" align="center" fixed="right">
                  <template slot-scope="scope">
                    <el-button type="text" size="small" icon="el-icon-view" @click="viewDetail(scope.row)">查看</el-button>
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
                @size-change="handleSizeChange"
                @current-change="handleCurrentChange"
              />
            </div>
          </el-card>
        </el-tab-pane>

        <el-tab-pane name="resultsAudit">
          <span slot="label">
            <el-badge :value="auditCount" :hidden="auditCount === 0" :max="99" type="warning">
              <i class="el-icon-edit-outline"></i> 待审核成果
            </el-badge>
          </span>
          <el-card class="search-card">
            <el-form inline :model="auditSearch" class="search-form">
              <el-form-item>
                <el-input v-model="auditSearch.resultsName" placeholder="成果名称" clearable size="small" prefix-icon="el-icon-search" style="width: 180px;" />
              </el-form-item>
              <el-form-item>
                <el-select v-model="auditSearch.resultsSchoolId" placeholder="所属学校" filterable clearable size="small" style="width: 160px;">
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" icon="el-icon-search" size="small" @click="getAuditList">查询</el-button>
              </el-form-item>
            </el-form>
          </el-card>
          <el-card class="table-card">
            <div slot="header" class="table-header">
              <span><i class="el-icon-edit-outline" /> 待审核成果</span>
            </div>
            <div class="table-wrapper">
              <el-table v-loading="loading" :data="auditList" stripe border highlight-current-row>
                <el-table-column label="序号" width="70" align="center">
                  <template slot-scope="scope">{{ (auditSearch.pageNo - 1) * auditSearch.pageSize + scope.$index + 1 }}</template>
                </el-table-column>
                <el-table-column prop="resultsName" label="成果名称" min-width="180" align="center" show-overflow-tooltip>
                  <template slot-scope="scope">
                    <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                      <span class="pro-name-cell">{{ scope.row.resultsName }}</span>
                    </el-tooltip>
                  </template>
                </el-table-column>
                <el-table-column prop="userName" label="负责人" width="100" align="center" />
                <el-table-column prop="schoolDesc" label="所属学校" width="140" align="center" />
                <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" align="center" />
                <el-table-column prop="statusDesc" label="状态" width="120" align="center">
                  <template slot-scope="scope"><el-tag type="warning" size="small" effect="dark">{{ scope.row.statusDesc }}</el-tag></template>
                </el-table-column>
                <el-table-column prop="submitTime" label="提交时间" width="160" align="center" />
                <el-table-column label="操作" width="200" align="center" fixed="right">
                  <template slot-scope="scope">
                    <el-button type="text" size="small" icon="el-icon-view" @click="viewDetail(scope.row)">查看</el-button>
                    <el-button type="text" size="small" icon="el-icon-check" style="color: #67C23A;" @click="passResults(scope.row)">通过</el-button>
                    <el-button type="text" size="small" icon="el-icon-close" style="color: #F56C6C;" @click="rejectResults(scope.row)">驳回</el-button>
                  </template>
                </el-table-column>
              </el-table>
            </div>
            <div class="pagination-wrapper">
              <el-pagination
                :current-page="auditSearch.pageNo"
                :page-sizes="[10, 20, 50]"
                :page-size="auditSearch.pageSize"
                layout="total, sizes, prev, pager, next"
                :total="auditTotal"
                @size-change="handleAuditSizeChange"
                @current-change="handleAuditCurrentChange"
              />
            </div>
          </el-card>
        </el-tab-pane>

        <el-tab-pane name="fundStatistics">
          <span slot="label"><i class="el-icon-money"></i> 经费统计</span>
          <el-row :gutter="20">
            <el-col :span="8">
              <el-card class="chart-card" shadow="hover">
                <div slot="header" class="chart-header">
                  <i class="el-icon-pie-chart"></i>
                  <span>经费使用分布</span>
                </div>
                <div id="fundPieChart" style="width:100%; height:280px" />
              </el-card>
            </el-col>
            <el-col :span="16">
              <el-card class="chart-card" shadow="hover">
                <div slot="header" class="chart-header">
                  <i class="el-icon-data-line"></i>
                  <span>经费预算vs使用情况</span>
                </div>
                <div id="fundBarChart" style="width:100%; height:280px" />
              </el-card>
            </el-col>
          </el-row>
          <el-card class="table-card" style="margin-top: 20px;">
            <div slot="header" class="table-header">
              <span><i class="el-icon-notebook-2" /> 经费明细</span>
            </div>
            <div class="table-wrapper">
              <el-table :data="fundList" stripe border>
                <el-table-column prop="schoolName" label="学校" align="center" />
                <el-table-column prop="totalBudget" label="总预算(元)" align="center">
                  <template slot-scope="scope">{{ scope.row.totalBudget | formatMoney }}</template>
                </el-table-column>
                <el-table-column prop="totalUsed" label="已使用(元)" align="center">
                  <template slot-scope="scope">{{ scope.row.totalUsed | formatMoney }}</template>
                </el-table-column>
                <el-table-column prop="totalRemain" label="结余(元)" align="center">
                  <template slot-scope="scope">{{ scope.row.totalRemain | formatMoney }}</template>
                </el-table-column>
                <el-table-column prop="projectCount" label="项目数" align="center" />
                <el-table-column label="使用率" width="180" align="center">
                  <template slot-scope="scope">
                    <el-progress :percentage="scope.row.usageRate" :color="getProgressColor(scope.row.usageRate)" :stroke-width="10" />
                  </template>
                </el-table-column>
              </el-table>
            </div>
          </el-card>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <el-dialog :title="dialogTitle" :visible.sync="dialogVisible" width="75%" top="5vh" class="detail-dialog" :close-on-click-modal="false">
      <results-detail v-if="dialogVisible" :results-id="currentResultsId" />
    </el-dialog>
  </div>
</template>

<script>
import * as echarts from 'echarts'
import resultsApi from '@/api/resultsManage'
import schoolApi from '@/api/schoolManage'
import statusApi from '@/api/statusManage'
import resultsTypeApi from '@/api/resultsTypeManage'

export default {
  name: 'SuperAdminResultsManage',
  components: {
    ResultsDetail: () => import('@/views/schAdmin/res/list.vue')
  },
  data() {
    return {
      activeTab: 'resultsList',
      searchModel: {
        resultsName: '',
        resultsSchoolId: '',
        resultsStatusId: '',
        resultsTypeId: '',
        pageNo: 1,
        pageSize: 10
      },
      auditSearch: {
        resultsName: '',
        resultsSchoolId: '',
        pageNo: 1,
        pageSize: 10
      },
      resultsList: [],
      auditList: [],
      fundList: [
        { schoolName: '计算机学院', totalBudget: 500000, totalUsed: 350000, totalRemain: 150000, projectCount: 15, usageRate: 70 },
        { schoolName: '电子工程学院', totalBudget: 400000, totalUsed: 280000, totalRemain: 120000, projectCount: 12, usageRate: 70 },
        { schoolName: '机械学院', totalBudget: 350000, totalUsed: 180000, totalRemain: 170000, projectCount: 10, usageRate: 51 },
        { schoolName: '经管学院', totalBudget: 300000, totalUsed: 220000, totalRemain: 80000, projectCount: 8, usageRate: 73 }
      ],
      schoolList: [],
      statusList: [],
      resultsTypeList: [],
      total: 0,
      auditTotal: 0,
      auditCount: 0,
      dialogVisible: false,
      currentResultsId: null,
      dialogTitle: '成果详情',
      loading: false
    }
  },
  created() {
    this.getSchoolList()
    this.getStatusList()
    this.getResultsTypeList()
    this.getResultsList()
    this.getAuditList()
  },
  mounted() {
    this.initFundCharts()
  },
  methods: {
    getSchoolList() { schoolApi.getAllSchool().then(res => { this.schoolList = res.data }) },
    getStatusList() { statusApi.getAllStatus().then(res => { this.statusList = res.data }) },
    getResultsTypeList() { resultsTypeApi.getAll().then(res => { this.resultsTypeList = res.data }) },
    getResultsList() {
      resultsApi.getResultsList(this.searchModel).then(res => {
        this.resultsList = res.data.records
        this.total = res.data.total
      })
    },
    getAuditList() {
      resultsApi.getResultsAuditList(this.auditSearch).then(res => {
        this.auditList = res.data.records
        this.auditTotal = res.data.total
        this.auditCount = this.auditTotal
      })
    },
    handleSizeChange(size) { this.searchModel.pageSize = size; this.getResultsList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo = pageNo; this.getResultsList() },
    handleAuditSizeChange(size) { this.auditSearch.pageSize = size; this.getAuditList() },
    handleAuditCurrentChange(pageNo) { this.auditSearch.pageNo = pageNo; this.getAuditList() },
    viewDetail(row) {
      this.currentResultsId = row.resultsId
      this.dialogVisible = true
    },
    passResults(row) {
      this.$confirm('确认通过该成果?', '提示', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'warning' })
        .then(() => {
          resultsApi.passResults(row.resultsId).then(() => {
            this.$message.success('操作成功')
            this.getAuditList()
          })
        })
    },
    rejectResults(row) {
      this.$prompt('请输入驳回原因', '驳回成果', { confirmButtonText: '确定', cancelButtonText: '取消' })
        .then(({ value }) => {
          resultsApi.rejectResults(row.resultsId, value).then(() => {
            this.$message.success('操作成功')
            this.getAuditList()
          })
        })
    },
    exportResults() {
      this.$message.info('导出功能开发中')
    },
    getStatusType(status) {
      const statusMap = {
        '已发布': 'success',
        '待审核': 'warning',
        '已驳回': 'danger',
        '草稿': 'info'
      }
      return statusMap[status] || 'info'
    },
    resetSearch() {
      this.searchModel = {
        resultsName: '',
        resultsSchoolId: '',
        resultsStatusId: '',
        resultsTypeId: '',
        pageNo: 1,
        pageSize: 10
      }
      this.getResultsList()
    },
    getProgressColor(percentage) {
      if (percentage < 50) return '#67C23A'
      if (percentage < 80) return '#E6A23C'
      return '#F56C6C'
    },
    initFundCharts() {
      this.initFundPieChart()
      this.initFundBarChart()
    },
    initFundPieChart() {
      const chart = echarts.init(document.getElementById('fundPieChart'))
      chart.setOption({
        title: { text: '经费使用分布', left: 'center', textStyle: { fontSize: 14 } },
        tooltip: { trigger: 'item' },
        series: [{
          type: 'pie',
          radius: '60%',
          data: [
            { value: 350000, name: '计算机学院' },
            { value: 280000, name: '电子工程学院' },
            { value: 180000, name: '机械学院' },
            { value: 220000, name: '经管学院' }
          ]
        }]
      })
    },
    initFundBarChart() {
      const chart = echarts.init(document.getElementById('fundBarChart'))
      chart.setOption({
        title: { text: '经费预算vs使用情况', left: 'center', textStyle: { fontSize: 14 } },
        tooltip: { trigger: 'axis' },
        legend: { data: ['预算', '已使用'], bottom: 0 },
        xAxis: { type: 'category', data: ['计算机学院', '电子工程学院', '机械学院', '经管学院'] },
        yAxis: { type: 'value' },
        series: [
          { name: '预算', type: 'bar', data: [500000, 400000, 350000, 300000], itemStyle: { color: '#409EFF' } },
          { name: '已使用', type: 'bar', data: [350000, 280000, 180000, 220000], itemStyle: { color: '#67C23A' } }
        ]
      })
    }
  },
  filters: {
    formatMoney(value) {
      return value ? value.toLocaleString() : '0'
    }
  }
}
</script>

<style scoped>
.results-manage-container {
  padding: 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  min-height: calc(100vh - 84px);
}

.main-card {
  border-radius: 12px;
  overflow: hidden;
}

.main-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 4px;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-left {
  display: flex;
  align-items: center;
  font-size: 18px;
  font-weight: bold;
  color: #303133;
}

.header-left i {
  margin-right: 8px;
  font-size: 24px;
  color: #667eea;
}

.header-stats {
  display: flex;
  gap: 30px;
}

.stat-item {
  text-align: center;
  padding: 10px 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 8px;
  color: #fff;
  min-width: 100px;
}

.stat-item.pending {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
}

.stat-value {
  font-size: 28px;
  font-weight: bold;
  line-height: 1;
}

.stat-label {
  font-size: 12px;
  margin-top: 4px;
  opacity: 0.9;
}

.custom-tabs {
  border-radius: 8px;
  overflow: hidden;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
}

.search-form {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.table-card {
  border-radius: 8px;
}

.custom-table {
  border-radius: 8px;
  overflow: hidden;
}

.custom-table::before {
  display: none;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding-top: 16px;
  border-top: 1px solid #ebeef5;
}

.chart-card {
  border-radius: 12px;
  transition: transform 0.3s, box-shadow 0.3s;
}

.chart-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0,0,0,0.1);
}

.chart-header {
  display: flex;
  align-items: center;
  font-weight: bold;
  color: #303133;
}

.chart-header i {
  margin-right: 8px;
  font-size: 18px;
  color: #667eea;
}

.table-card {
  margin-top: 20px;
}

.table-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-weight: bold;
  color: #303133;
}

.table-header i {
  margin-right: 8px;
  font-size: 18px;
  color: #409EFF;
}

.detail-dialog {
  border-radius: 12px;
}

:deep(.el-tabs__header) {
  margin-bottom: 0;
}

:deep(.el-tabs--border-card) {
  border: none;
  box-shadow: none;
}

:deep(.el-tabs--border-card > .el-tabs__header) {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-bottom: none;
}

:deep(.el-tabs--border-card > .el-tabs__header .el-tabs__item) {
  color: rgba(255,255,255,0.8);
  border: none;
  margin: 0;
  padding: 0 24px;
  height: 50px;
  line-height: 50px;
}

:deep(.el-tabs--border-card > .el-tabs__header .el-tabs__item:hover) {
  color: #fff;
}

:deep(.el-tabs--border-card > .el-tabs__header .el-tabs__item.is-active) {
  color: #fff;
  background: rgba(255,255,255,0.2);
  border-radius: 8px 8px 0 0;
}

:deep(.el-tabs--border-card > .el-tabs__content) {
  padding: 20px;
}

:deep(.el-card__header) {
  padding: 14px 20px;
  border-bottom: 1px solid #ebeef5;
}

:deep(.el-form-item) {
  margin-bottom: 0;
}

:deep(.el-table th) {
  background: transparent !important;
}

:deep(.el-tag i) {
  margin-right: 5px;
}

.pro-name-cell {
  color: #409EFF;
  cursor: pointer;
  font-weight: 500;
}

:deep(.el-tag i) {
  margin-right: 5px;
}

.pro-name-cell {
  color: #409EFF;
  cursor: pointer;
  font-weight: 500;
}

:deep(.el-tag i) {
  margin-right: 5px;
}

.pro-name-cell {
  color: #409EFF;
  cursor: pointer;
  font-weight: 500;
}

:deep(.el-button--mini) {
  padding: 6px 12px;
}
</style>
<template>
  <div>
    <el-card>
      <el-tabs v-model="activeTab" type="border-card">
        <!-- 成果列表 -->
        <el-tab-pane label="成果列表" name="resultsList">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="searchModel.resultsName" placeholder="成果名称" clearable />
                <el-select v-model="searchModel.resultsSchoolId" placeholder="所属学校" filterable clearable>
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
                <el-select v-model="searchModel.resultsStatusId" placeholder="成果状态" filterable clearable>
                  <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                </el-select>
                <el-select v-model="searchModel.resultsTypeId" placeholder="成果类型" filterable clearable>
                  <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getResultsList">查询</el-button>
                <el-button type="success" icon="el-icon-download" round @click="exportResults">导出</el-button>
              </el-col>
            </el-row>
          </el-card>
          <el-card>
            <el-table :data="resultsList" stripe>
              <el-table-column label="序号" width="60">
                <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="resultsName" label="成果名称" width="200" show-overflow-tooltip />
              <el-table-column prop="userName" label="负责人" width="100" />
              <el-table-column prop="schoolDesc" label="所属学校" width="150" />
              <el-table-column prop="resultsSubject" label="学科" width="100" />
              <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" />
              <el-table-column prop="statusDesc" label="状态" width="120">
                <template slot-scope="scope"><el-tag>{{ scope.row.statusDesc }}</el-tag></template>
              </el-table-column>
              <el-table-column prop="publishDate" label="发表日期" width="110" />
              <el-table-column label="操作" width="100">
                <template slot-scope="scope">
                  <el-button type="text" @click="viewDetail(scope.row)">查看</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="searchModel.pageNo"
              :page-sizes="[10, 20, 50, 100]"
              :page-size="searchModel.pageSize"
              layout="total, sizes, prev, pager, next, jumper"
              :total="total"
              @size-change="handleSizeChange"
              @current-change="handleCurrentChange"
            />
          </el-card>
        </el-tab-pane>

        <!-- 成果审核 -->
        <el-tab-pane label="待审核成果" name="resultsAudit">
          <el-badge :value="auditCount" :hidden="auditCount === 0" :max="99">
            <el-card id="search">
              <el-row>
                <el-col :span="18">
                  <el-input v-model="auditSearch.resultsName" placeholder="成果名称" clearable />
                  <el-select v-model="auditSearch.resultsSchoolId" placeholder="所属学校" filterable clearable>
                    <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                  </el-select>
                  <el-button type="primary" icon="el-icon-search" round @click="getAuditList">查询</el-button>
                </el-col>
              </el-row>
            </el-card>
            <el-card>
              <el-table :data="auditList" stripe>
                <el-table-column label="序号" width="60">
                  <template slot-scope="scope">{{ (auditSearch.pageNo - 1) * auditSearch.pageSize + scope.$index + 1 }}</template>
                </el-table-column>
                <el-table-column prop="resultsName" label="成果名称" width="180" show-overflow-tooltip />
                <el-table-column prop="userName" label="负责人" width="100" />
                <el-table-column prop="schoolDesc" label="所属学校" width="140" />
                <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" />
                <el-table-column prop="statusDesc" label="状态" width="120">
                  <template slot-scope="scope"><el-tag type="warning">{{ scope.row.statusDesc }}</el-tag></template>
                </el-table-column>
                <el-table-column prop="submitTime" label="提交时间" width="140" />
                <el-table-column label="操作" width="180">
                  <template slot-scope="scope">
                    <el-button type="text" @click="viewDetail(scope.row)">查看</el-button>
                    <el-button type="text" style="color: #67C23A;" @click="passResults(scope.row)">通过</el-button>
                    <el-button type="text" style="color: #F56C6C;" @click="rejectResults(scope.row)">驳回</el-button>
                  </template>
                </el-table-column>
              </el-table>
              <el-pagination
                :current-page="auditSearch.pageNo"
                :page-sizes="[10, 20, 50]"
                :page-size="auditSearch.pageSize"
                layout="total, sizes, prev, pager, next"
                :total="auditTotal"
                @size-change="handleAuditSizeChange"
                @current-change="handleAuditCurrentChange"
              />
            </el-card>
          </el-badge>
        </el-tab-pane>

        <!-- 经费统计 -->
        <el-tab-pane label="经费统计" name="fundStatistics">
          <el-row :gutter="20">
            <el-col :span="8">
              <el-card>
                <div id="fundPieChart" style="width:100%; height:250px" />
              </el-card>
            </el-col>
            <el-col :span="16">
              <el-card>
                <div id="fundBarChart" style="width:100%; height:250px" />
              </el-card>
            </el-col>
          </el-row>
          <el-card style="margin-top: 20px;">
            <el-table :data="fundList" stripe>
              <el-table-column prop="schoolName" label="学校" />
              <el-table-column prop="totalBudget" label="总预算(元)">
                <template slot-scope="scope">{{ scope.row.totalBudget | formatMoney }}</template>
              </el-table-column>
              <el-table-column prop="totalUsed" label="已使用(元)">
                <template slot-scope="scope">{{ scope.row.totalUsed | formatMoney }}</template>
              </el-table-column>
              <el-table-column prop="totalRemain" label="结余(元)">
                <template slot-scope="scope">{{ scope.row.totalRemain | formatMoney }}</template>
              </el-table-column>
              <el-table-column prop="projectCount" label="项目数" />
              <el-table-column label="使用率" width="150">
                <template slot-scope="scope">
                  <el-progress :percentage="scope.row.usageRate" :color="getProgressColor(scope.row.usageRate)" />
                </template>
              </el-table-column>
            </el-table>
          </el-card>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 详情弹窗 -->
    <el-dialog :title="dialogTitle" :visible.sync="dialogVisible" width="70%" top="5vh">
      <results-detail v-if="dialogVisible" :results-id="currentResultsId" />
    </el-dialog>
  </div>
</template>
<script>
import * as echarts from 'echarts'
import resultsApi from '@/api/resultsManage'
import schoolApi from '@/api/schoolManage'
import statusApi from '@/api/statusManage'
import resultsTypeApi from '@/api/resultsTypeManage'

export default {
  name: 'SuperAdminResultsManage',
  components: {
    ResultsDetail: () => import('@/views/schAdmin/res/list.vue')
  },
  data() {
    return {
      activeTab: 'resultsList',
      searchModel: {
        resultsName: '',
        resultsSchoolId: '',
        resultsStatusId: '',
        resultsTypeId: '',
        pageNo: 1,
        pageSize: 10
      },
      auditSearch: {
        resultsName: '',
        resultsSchoolId: '',
        pageNo: 1,
        pageSize: 10
      },
      resultsList: [],
      auditList: [],
      fundList: [
        { schoolName: '计算机学院', totalBudget: 500000, totalUsed: 350000, totalRemain: 150000, projectCount: 15, usageRate: 70 },
        { schoolName: '电子工程学院', totalBudget: 400000, totalUsed: 280000, totalRemain: 120000, projectCount: 12, usageRate: 70 },
        { schoolName: '机械学院', totalBudget: 350000, totalUsed: 180000, totalRemain: 170000, projectCount: 10, usageRate: 51 },
        { schoolName: '经管学院', totalBudget: 300000, totalUsed: 220000, totalRemain: 80000, projectCount: 8, usageRate: 73 }
      ],
      schoolList: [],
      statusList: [],
      resultsTypeList: [],
      total: 0,
      auditTotal: 0,
      auditCount: 0,
      dialogVisible: false,
      currentResultsId: null,
      dialogTitle: '成果详情',
      loading: false
    }
  },
  created() {
    this.getSchoolList()
    this.getStatusList()
    this.getResultsTypeList()
    this.getResultsList()
    this.getAuditList()
  },
  mounted() {
    this.initFundCharts()
  },
  methods: {
    getSchoolList() { schoolApi.getAllSchool().then(res => { this.schoolList = res.data }) },
    getStatusList() { statusApi.getAllStatus().then(res => { this.statusList = res.data }) },
    getResultsTypeList() { resultsTypeApi.getAll().then(res => { this.resultsTypeList = res.data }) },
    getResultsList() {
      resultsApi.getResultsList(this.searchModel).then(res => {
        this.resultsList = res.data.records
        this.total = res.data.total
      })
    },
    getAuditList() {
      resultsApi.getResultsAuditList(this.auditSearch).then(res => {
        this.auditList = res.data.records
        this.auditTotal = res.data.total
        this.auditCount = this.auditTotal
      })
    },
    handleSizeChange(size) { this.searchModel.pageSize = size; this.getResultsList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo = pageNo; this.getResultsList() },
    handleAuditSizeChange(size) { this.auditSearch.pageSize = size; this.getAuditList() },
    handleAuditCurrentChange(pageNo) { this.auditSearch.pageNo = pageNo; this.getAuditList() },
    viewDetail(row) {
      this.currentResultsId = row.resultsId
      this.dialogVisible = true
    },
    passResults(row) {
      this.$confirm('确认通过该成果?', '提示', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'warning' })
        .then(() => {
          resultsApi.passResults(row.resultsId).then(() => {
            this.$message.success('操作成功')
            this.getAuditList()
          })
        })
    },
    rejectResults(row) {
      this.$prompt('请输入驳回原因', '驳回成果', { confirmButtonText: '确定', cancelButtonText: '取消' })
        .then(({ value }) => {
          resultsApi.rejectResults(row.resultsId, value).then(() => {
            this.$message.success('操作成功')
            this.getAuditList()
          })
        })
    },
    exportResults() {
      this.$message.info('导出功能开发中')
    },
    getProgressColor(percentage) {
      if (percentage < 50) return '#67C23A'
      if (percentage < 80) return '#E6A23C'
      return '#F56C6C'
    },
    initFundCharts() {
      this.initFundPieChart()
      this.initFundBarChart()
    },
    initFundPieChart() {
      const chart = echarts.init(document.getElementById('fundPieChart'))
      chart.setOption({
        title: { text: '经费使用分布', left: 'center', textStyle: { fontSize: 14 } },
        tooltip: { trigger: 'item' },
        series: [{
          type: 'pie',
          radius: '60%',
          data: [
            { value: 350000, name: '计算机学院' },
            { value: 280000, name: '电子工程学院' },
            { value: 180000, name: '机械学院' },
            { value: 220000, name: '经管学院' }
          ]
        }]
      })
    },
    initFundBarChart() {
      const chart = echarts.init(document.getElementById('fundBarChart'))
      chart.setOption({
        title: { text: '经费预算vs使用情况', left: 'center', textStyle: { fontSize: 14 } },
        tooltip: { trigger: 'axis' },
        legend: { data: ['预算', '已使用'], bottom: 0 },
        xAxis: { type: 'category', data: ['计算机学院', '电子工程学院', '机械学院', '经管学院'] },
        yAxis: { type: 'value' },
        series: [
          { name: '预算', type: 'bar', data: [500000, 400000, 350000, 300000], itemStyle: { color: '#409EFF' } },
          { name: '已使用', type: 'bar', data: [350000, 280000, 180000, 220000], itemStyle: { color: '#67C23A' } }
        ]
      })
    }
  },
  filters: {
    formatMoney(value) {
      return value ? value.toLocaleString() : '0'
    }
  }
}
</script>

<style scoped>
.el-col { margin-bottom: 0; }
.el-input, .el-select { margin-right: 10px; width: 160px; }
</style>
