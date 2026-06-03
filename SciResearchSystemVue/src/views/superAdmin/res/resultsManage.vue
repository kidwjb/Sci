<template>
  <div class="results-manage-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-trophy"></i>
        <h2>成果管理</h2>
        <span class="header-subtitle">上级科研管理部门</span>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ pendingCount }}</span>
          <span class="stat-label">待审核</span>
        </div>
        <div class="stat-item stat-pass">
          <span class="stat-value">{{ passCount }}</span>
          <span class="stat-label">已通过</span>
        </div>
        <div class="stat-item stat-reject">
          <span class="stat-value">{{ rejectCount }}</span>
          <span class="stat-label">已驳回</span>
        </div>
      </div>
    </div>

    <el-card class="main-card">
      <el-tabs v-model="activeTab" type="border-card" @tab-click="handleTabClick">
        <el-tab-pane name="query">
          <template slot="label">
            <i class="el-icon-search"></i>
            <span>成果列表</span>
          </template>
          <div class="tab-content">
            <div class="search-section">
              <el-collapse>
                <el-collapse-item title="高级筛选" name="query-search">
                  <el-form :inline="true" :model="queryModel" label-width="90px" class="search-form">
                    <el-row :gutter="20">
                      <el-col :span="8">
                        <el-form-item label="成果名称" class="form-item">
                          <el-input v-model="queryModel.resultsName" placeholder="请输入成果名称" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="所属学校" class="form-item">
                          <el-select v-model="queryModel.resultsSchoolId" placeholder="请选择学校" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="成果状态" class="form-item">
                          <el-select v-model="queryModel.resultsStatusId" placeholder="请选择状态" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                    </el-row>
                    <el-row :gutter="20">
                      <el-col :span="8">
                        <el-form-item label="成果学科" class="form-item">
                          <el-input v-model="queryModel.resultsSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="成果类别" class="form-item">
                          <el-select v-model="queryModel.typeId" placeholder="请选择类别" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="负责人" class="form-item">
                          <el-input v-model="queryModel.resultsChargeName" placeholder="请输入负责人" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                    </el-row>
                    <el-row :gutter="16">
                      <el-col :span="24" class="button-group">
                        <el-form-item class="form-item">
                          <el-button type="primary" icon="el-icon-search" size="small" style="margin-right: 20px; padding: 10px 20px;" @click="handleQuery">查询</el-button>
                          <el-button icon="el-icon-refresh" size="small" style="padding: 10px 20px;" @click="handleQueryReset">重置</el-button>
                        </el-form-item>
                      </el-col>
                    </el-row>
                  </el-form>
                </el-collapse-item>
              </el-collapse>
            </div>
            <div class="table-section">
              <el-table :data="queryResultsList" stripe border v-loading="queryLoading" :header-cell-style="tableHeaderStyle">
                <el-table-column type="index" label="序号" width="60" align="center" />
                <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center" />
                <el-table-column prop="resultsChargeName" label="负责人" width="120" align="center" />
                <el-table-column prop="schoolName" label="所属学校" width="150" align="center" />
                <el-table-column prop="resultsSubject" label="学科" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag type="info" size="small">{{ scope.row.resultsSubject }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="typeDesc" label="成果类别" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag type="primary" size="small">{{ scope.row.typeDesc }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="statusDesc" label="状态" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small">{{ scope.row.statusDesc }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="submitTime" label="提交时间" width="160" align="center">
                  <template slot-scope="scope">
                    <span class="time-text">{{ formatTime(scope.row.submitTime) }}</span>
                  </template>
                </el-table-column>
                <el-table-column label="操作" width="100" align="center" fixed="right">
                  <template slot-scope="scope">
                    <el-button type="text" icon="el-icon-view" @click="openDetail(scope.row)">查看</el-button>
                  </template>
                </el-table-column>
              </el-table>
              <el-pagination
                :current-page="queryModel.pageNo"
                :page-sizes="[10, 20, 50, 100]"
                :page-size="queryModel.pageSize"
                layout="total, sizes, prev, pager, next, jumper"
                :total="queryTotal"
                class="pagination"
                @size-change="handleQuerySizeChange"
                @current-change="handleQueryCurrentChange"
              />
            </div>
          </div>
        </el-tab-pane>

        <el-tab-pane name="audit">
          <template slot="label">
            <i class="el-icon-document-checked"></i>
            <span>成果审核</span>
            <el-badge :value="pendingCount" type="warning" class="tab-badge" v-if="pendingCount > 0" />
          </template>
          <div class="tab-content">
            <div class="search-section">
              <el-collapse>
                <el-collapse-item title="高级筛选" name="search">
                  <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
                    <el-row :gutter="20">
                      <el-col :span="8">
                        <el-form-item label="成果名称" class="form-item">
                          <el-input v-model="searchModel.resultsName" placeholder="请输入成果名称" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="所属学校" class="form-item">
                          <el-select v-model="searchModel.resultsSchoolId" placeholder="请选择学校" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="负责人" class="form-item">
                          <el-input v-model="searchModel.resultsChargeName" placeholder="请输入负责人" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                    </el-row>
                    <el-row :gutter="20">
                      <el-col :span="8">
                        <el-form-item label="成果学科" class="form-item">
                          <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" />
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="成果类别" class="form-item">
                          <el-select v-model="searchModel.typeId" placeholder="请选择类别" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                      <el-col :span="8">
                        <el-form-item label="审核状态" class="form-item">
                          <el-select v-model="searchModel.resultsStatusId" placeholder="请选择状态" filterable clearable size="small" style="width: 100%;">
                            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                          </el-select>
                        </el-form-item>
                      </el-col>
                    </el-row>
                    <el-row :gutter="16">
                      <el-col :span="24" class="button-group">
                        <el-form-item class="form-item">
                          <el-button type="primary" icon="el-icon-search" size="small" style="margin-right: 20px; padding: 10px 20px;" @click="handleSearch">查询</el-button>
                          <el-button icon="el-icon-refresh" size="small" style="padding: 10px 20px;" @click="handleReset">重置</el-button>
                        </el-form-item>
                      </el-col>
                    </el-row>
                  </el-form>
                </el-collapse-item>
              </el-collapse>
            </div>

            <div class="table-section">
              <div class="table-toolbar">
                <span class="table-title">
                  <i class="el-icon-collection"></i> 审核列表
                </span>
                <div class="toolbar-actions">
                  <el-button type="success" icon="el-icon-download" size="small" @click="handleExport">导出Excel</el-button>
                </div>
              </div>
              <el-table :data="resultsList" stripe border v-loading="loading" :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle">
                <el-table-column type="index" label="序号" width="60" align="center" />
                <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center" />
                <el-table-column prop="resultsChargeName" label="负责人" width="120" align="center" />
                <el-table-column prop="schoolName" label="所属学校" width="150" align="center" show-overflow-tooltip />
                <el-table-column prop="resultsSubject" label="学科" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag type="info" size="small" effect="plain">{{ scope.row.resultsSubject }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="typeDesc" label="成果类别" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag type="primary" size="small" effect="plain">{{ scope.row.typeDesc }}</el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="statusDesc" label="审核状态" width="130" align="center">
                  <template slot-scope="scope">
                    <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small" effect="plain">
                      <i :class="getStatusIcon(scope.row.resultsStatusId)"></i>
                      {{ scope.row.statusDesc }}
                    </el-tag>
                  </template>
                </el-table-column>
                <el-table-column prop="submitTime" label="提交时间" width="160" align="center">
                  <template slot-scope="scope">
                    <span class="time-text">{{ formatTime(scope.row.submitTime) }}</span>
                  </template>
                </el-table-column>
                <el-table-column label="操作" width="180" align="center" fixed="right">
                  <template slot-scope="scope">
                    <el-button type="text" icon="el-icon-view" @click="openDetail(scope.row)">查看</el-button>
                    <el-button v-if="scope.row.resultsStatusId === 24" type="text" icon="el-icon-check" class="action-pass" @click="handlePass(scope.row)">通过</el-button>
                    <el-button v-if="scope.row.resultsStatusId === 24" type="text" icon="el-icon-close" class="action-reject" @click="openRejectDialog(scope.row)">驳回</el-button>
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
            </div>
          </div>
        </el-tab-pane>

        <el-tab-pane name="statistics">
          <template slot="label">
            <i class="el-icon-data-analysis"></i>
            <span>成果统计</span>
          </template>
          <div class="tab-content">
            <el-row :gutter="20">
              <el-col :span="6">
                <el-card class="stat-card stat-total">
                  <div class="stat-icon"><i class="el-icon-trophy"></i></div>
                  <div class="stat-info">
                    <span class="stat-number">{{ statistics.total }}</span>
                    <span class="stat-name">成果总数</span>
                  </div>
                </el-card>
              </el-col>
              <el-col :span="6">
                <el-card class="stat-card stat-passed">
                  <div class="stat-icon"><i class="el-icon-circle-check"></i></div>
                  <div class="stat-info">
                    <span class="stat-number">{{ statistics.passed }}</span>
                    <span class="stat-name">已通过</span>
                  </div>
                </el-card>
              </el-col>
              <el-col :span="6">
                <el-card class="stat-card stat-pending">
                  <div class="stat-icon"><i class="el-icon-warning"></i></div>
                  <div class="stat-info">
                    <span class="stat-number">{{ statistics.pending }}</span>
                    <span class="stat-name">待审核</span>
                  </div>
                </el-card>
              </el-col>
              <el-col :span="6">
                <el-card class="stat-card stat-rejected">
                  <div class="stat-icon"><i class="el-icon-circle-close"></i></div>
                  <div class="stat-info">
                    <span class="stat-number">{{ statistics.rejected }}</span>
                    <span class="stat-name">已驳回</span>
                  </div>
                </el-card>
              </el-col>
            </el-row>
            <el-row :gutter="20" class="chart-row">
              <el-col :span="12">
                <el-card class="chart-card">
                  <div slot="header" class="chart-header">
                    <i class="el-icon-pie-chart"></i>
                    <span>成果类别分布</span>
                  </div>
                  <div ref="typeChart" class="chart-container"></div>
                </el-card>
              </el-col>
              <el-col :span="12">
                <el-card class="chart-card">
                  <div slot="header" class="chart-header">
                    <i class="el-icon-bar-chart"></i>
                    <span>各学院成果数量</span>
                  </div>
                  <div ref="schoolChart" class="chart-container"></div>
                </el-card>
              </el-col>
            </el-row>
          </div>
        </el-tab-pane>


      </el-tabs>
    </el-card>

    <el-dialog :title="detailTitle" :visible.sync="detailDialogVisible" width="800px" class="detail-dialog" :close-on-click-modal="false">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="成果名称">{{ resultsForm.resultsName }}</el-descriptions-item>
          <el-descriptions-item label="负责人">{{ resultsForm.resultsChargeName }}</el-descriptions-item>
          <el-descriptions-item label="所属学校">{{ resultsForm.schoolName || resultsForm.schoolDesc }}</el-descriptions-item>
          <el-descriptions-item label="成果学科">{{ resultsForm.resultsSubject }}</el-descriptions-item>
          <el-descriptions-item label="成果类别">
            <el-tag type="primary" size="small">{{ resultsForm.typeDesc }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="审核状态">
            <el-tag :type="getStatusType(resultsForm.resultsStatusId)" size="small">{{ resultsForm.statusDesc }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="提交时间" :span="2">{{ formatTime(resultsForm.submitTime) }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-document"></i>
          <span>成果描述</span>
        </div>
        <div class="description-content">
          {{ resultsForm.resultsDesc || '暂无描述' }}
        </div>
      </el-card>

      <el-card v-if="resultsForm.resultsUrl" class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-paperclip"></i>
          <span>证明文件</span>
        </div>
        <div class="file-section">
          <el-link type="primary" :href="resultsForm.resultsUrl" target="_blank" :underline="false" class="file-link">
            <i class="el-icon-document"></i> 点击下载证明文件
          </el-link>
        </div>
      </el-card>
    </el-dialog>

    <el-dialog title="驳回原因" :visible.sync="rejectDialogVisible" width="500px" class="reject-dialog" :close-on-click-modal="false">
      <el-form ref="rejectFormRef" :model="rejectForm" :rules="rejectRules" label-width="100px">
        <el-form-item label="成果名称">{{ rejectForm.resultsName }}</el-form-item>
        <el-form-item label="驳回原因" prop="rejectReason">
          <el-input v-model="rejectForm.rejectReason" type="textarea" :rows="4" placeholder="请输入驳回原因" />
        </el-form-item>
      </el-form>
      <span slot="footer" class="dialog-footer">
        <el-button @click="rejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="handleReject">确认驳回</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import * as echarts from 'echarts'
import schoolApi from '@/api/schoolManage'
import resultsApi from '@/api/resultsManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
import { serverIp } from '@/serverConfig'
import axios from 'axios'

export default {
  data() {
    return {
      activeTab: 'audit',
      loading: false,
      queryLoading: false,
      total: 0,
      queryTotal: 0,
      pendingCount: 0,
      passCount: 0,
      rejectCount: 0,
      resultsList: [],
      queryResultsList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      searchModel: {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSchoolId: null,
        resultsChargeName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: null
      },
      queryModel: {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSchoolId: null,
        resultsStatusId: null
      },
      statistics: {
        total: 0,
        passed: 0,
        pending: 0,
        rejected: 0
      },
      detailTitle: '查看成果详情',
      detailDialogVisible: false,
      rejectDialogVisible: false,
      resultsForm: {},
      rejectForm: {
        resultsId: null,
        resultsName: '',
        rejectReason: ''
      },
      rejectRules: {
        rejectReason: [{ required: true, message: '请输入驳回原因', trigger: 'blur' }]
      },
      typeChart: null,
      schoolChart: null,
      tableHeaderStyle: {
        background: '#f5f7fa',
        color: '#606266',
        fontWeight: '600',
        textAlign: 'center'
      },
      tableCellStyle: {
        textAlign: 'center'
      }
    }
  },
  created() {
    this.initData()
  },
  mounted() {
    this.initCharts()
  },
  beforeDestroy() {
    if (this.typeChart) {
      this.typeChart.dispose()
    }
    if (this.schoolChart) {
      this.schoolChart.dispose()
    }
  },
  methods: {
    async initData() {
      await this.getAllSchoolList()
      await this.getAllResultsTypeList()
      await this.getAllStatusList()
      await this.getResultsAuditList()
      await this.getStatistics()
    },
    handleTabClick(tab) {
      if (tab.name === 'statistics') {
        this.$nextTick(() => {
          this.initCharts()
        })
      } else if (tab.name === 'query') {
        this.getQueryResultsList()
      }
    },
    getAllSchoolList() {
      return schoolApi.getAllSchoolExceptCollege().then(response => {
        this.schoolList = response.data
      })
    },
    getAllResultsTypeList() {
      return resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    getAllStatusList() {
      return statusApi.getResStatusExceptDraft().then(response => {
        this.statusList = response.data
      })
    },
    getResultsAuditList() {
      this.loading = true
      resultsApi.getResultsAuditList(this.searchModel).then(response => {
        this.resultsList = response.data.rows
        this.total = response.data.total
        this.updatePendingCount()
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    updatePendingCount() {
      this.pendingCount = this.resultsList.filter(item => item.resultsStatusId === 24).length
      this.passCount = this.resultsList.filter(item => item.resultsStatusId === 26).length
      this.rejectCount = this.resultsList.filter(item => item.resultsStatusId === 25).length
    },
    getStatistics() {
      resultsApi.getResultsAuditList({ pageNo: 1, pageSize: 1000 }).then(response => {
        const list = response.data.rows || []
        this.statistics.total = response.data.total || 0
        this.statistics.pending = list.filter(item => item.resultsStatusId === 24).length
        this.statistics.passed = list.filter(item => item.resultsStatusId === 26).length
        this.statistics.rejected = list.filter(item => item.resultsStatusId === 25).length
      })
    },
    getQueryResultsList() {
      this.queryLoading = true
      resultsApi.getResultsAuditList(this.queryModel).then(response => {
        this.queryResultsList = response.data.rows
        this.queryTotal = response.data.total
        this.queryLoading = false
      }).catch(() => {
        this.queryLoading = false
      })
    },
    handleSearch() {
      this.searchModel.pageNo = 1
      this.getResultsAuditList()
    },
    handleReset() {
      this.searchModel = {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSchoolId: null,
        resultsChargeName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: 11
      }
      this.getResultsAuditList()
    },
    handleQuery() {
      this.queryModel.pageNo = 1
      this.getQueryResultsList()
    },
    handleQueryReset() {
      this.queryModel = {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSchoolId: null,
        resultsStatusId: null
      }
      this.getQueryResultsList()
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getResultsAuditList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getResultsAuditList()
    },
    handleQuerySizeChange(pageSize) {
      this.queryModel.pageSize = pageSize
      this.getQueryResultsList()
    },
    handleQueryCurrentChange(pageNo) {
      this.queryModel.pageNo = pageNo
      this.getQueryResultsList()
    },
    formatTime(time) {
      if (!time) return '-'
      return time.substring(0, 16)
    },
    getStatusType(statusId) {
      const typeMap = {
        10: 'info',
        11: 'warning',
        12: 'success',
        13: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        10: 'el-icon-minus',
        11: 'el-icon-time',
        12: 'el-icon-check',
        13: 'el-icon-close'
      }
      return iconMap[statusId] || 'el-icon-minus'
    },
    openDetail(row) {
      this.detailTitle = '查看成果详情 - ' + row.resultsName
      resultsApi.getResultsById(row.resultsId).then(response => {
        this.resultsForm = response.data
      })
      this.detailDialogVisible = true
    },
    handlePass(row) {
      this.$confirm('确认通过该成果审核?', '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'success'
      }).then(() => {
        const data = {
          resultsId: row.resultsId,
          resultsStatusId: 26 // 成果已发布
        }
        resultsApi.updateResults(data).then(() => {
          this.$message.success('审核通过成功')
          this.getResultsAuditList()
          this.getStatistics()
        })
      }).catch(() => {})
    },
    openRejectDialog(row) {
      this.rejectForm = {
        resultsId: row.resultsId,
        resultsName: row.resultsName,
        rejectReason: ''
      }
      this.rejectDialogVisible = true
    },
    handleReject() {
      this.$refs.rejectFormRef.validate(valid => {
        if (valid) {
          const data = {
            resultsId: this.rejectForm.resultsId,
            resultsStatusId: 25 // 成果驳回
          }
          resultsApi.updateResults(data).then(() => {
            this.$message.success('已驳回该成果')
            this.rejectDialogVisible = false
            this.getResultsAuditList()
            this.getStatistics()
          })
        }
      })
    },
    handleExport() {
      const url = `http://${serverIp}:9999/res/exportExcel?resultsSchoolId=${encodeURIComponent(this.searchModel.resultsSchoolId || '')}&resultsStatusId=${encodeURIComponent(this.searchModel.resultsStatusId || '')}`
      axios.get(url, { responseType: 'blob' }).then(response => {
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', '成果审核列表.xlsx')
        document.body.appendChild(link)
        link.click()
        link.remove()
        this.$message.success('导出成功')
      }).catch(() => {
        this.$message.error('导出失败')
      })
    },
    initCharts() {
      if (this.activeTab !== 'statistics') return
      this.$nextTick(() => {
        this.initTypeChart()
        this.initSchoolChart()
      })
    },
    initTypeChart() {
      if (!this.$refs.typeChart) return
      if (this.typeChart) {
        this.typeChart.dispose()
      }
      this.typeChart = echarts.init(this.$refs.typeChart)
      const typeData = {}
      this.resultsList.forEach(item => {
        const type = item.typeDesc || '未知'
        typeData[type] = (typeData[type] || 0) + 1
      })
      const option = {
        tooltip: {
          trigger: 'item',
          formatter: '{b}: {c} ({d}%)'
        },
        legend: {
          orient: 'vertical',
          left: 'left',
          textStyle: { color: '#666' }
        },
        series: [{
          type: 'pie',
          radius: ['40%', '70%'],
          avoidLabelOverlap: false,
          itemStyle: {
            borderRadius: 10,
            borderColor: '#fff',
            borderWidth: 2
          },
          label: {
            show: true,
            formatter: '{b}: {c}'
          },
          emphasis: {
            label: {
              show: true,
              fontSize: 14,
              fontWeight: 'bold'
            }
          },
          data: Object.keys(typeData).map(key => ({
            name: key,
            value: typeData[key]
          }))
        }]
      }
      this.typeChart.setOption(option)
    },
    initSchoolChart() {
      if (!this.$refs.schoolChart) return
      if (this.schoolChart) {
        this.schoolChart.dispose()
      }
      this.schoolChart = echarts.init(this.$refs.schoolChart)
      const schoolData = {}
      this.resultsList.forEach(item => {
        const school = item.schoolName || item.schoolDesc || '未知'
        schoolData[school] = (schoolData[school] || 0) + 1
      })
      const sortedData = Object.entries(schoolData).sort((a, b) => b[1] - a[1]).slice(0, 10)
      const option = {
        tooltip: {
          trigger: 'axis',
          axisPointer: { type: 'shadow' }
        },
        grid: {
          left: '3%',
          right: '4%',
          bottom: '3%',
          containLabel: true
        },
        xAxis: {
          type: 'category',
          data: sortedData.map(item => item[0]),
          axisLabel: { rotate: 30, color: '#666' }
        },
        yAxis: {
          type: 'value',
          axisLabel: { color: '#666' }
        },
        series: [{
          type: 'bar',
          data: sortedData.map(item => item[1]),
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: '#667eea' },
              { offset: 1, color: '#764ba2' }
            ]),
            borderRadius: [4, 4, 0, 0]
          },
          barWidth: '50%'
        }]
      }
      this.schoolChart.setOption(option)
    }
  }
}
</script>

<style scoped>
.results-manage-container {
  padding: 20px;
  background: #e8f4fd;
  min-height: calc(100vh - 84px);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: #fff;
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

.header-subtitle {
  padding: 4px 12px;
  background: #409eff;
  border-radius: 20px;
  font-size: 12px;
  color: #fff;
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
  background: #87ceeb;
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #fff;
}

.stat-label {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.9);
  margin-top: 4px;
}

.stat-pending { background: #b0c4de; }
.stat-pass { background: #98d8c8; }
.stat-reject { background: #ffb6b6; }

.main-card {
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
  overflow: hidden;
}

.main-card >>> .el-tabs__header {
  background: #f0f9ff;
  margin: 0;
}

.main-card >>> .el-tabs__item {
  height: 50px;
  line-height: 50px;
  font-size: 14px;
  transition: all 0.3s;
}

.main-card >>> .el-tabs__item:hover {
  color: #409eff;
}

.main-card >>> .el-tabs__item.is-active {
  color: #409eff;
  font-weight: 600;
}

.main-card >>> .el-tabs__nav-wrap::after {
  height: 0;
}

.main-card >>> .el-tabs__content {
  padding: 0;
}

.tab-badge {
  margin-left: 6px;
}

.tab-content {
  padding: 20px;
  background: #fff;
}

.search-section {
  margin-bottom: 20px;
}

.search-form >>> .el-collapse-item__header {
  font-size: 15px;
  font-weight: 600;
  color: #409eff;
}

.search-form >>> .el-collapse-item__wrap {
  border-top: none;
}

.form-item {
  width: 100%;
}

.button-group {
  text-align: right;
}

.table-section {
  margin-top: 20px;
}

.table-toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.table-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.table-title i {
  margin-right: 8px;
  color: #667eea;
}

.toolbar-actions {
  display: flex;
  gap: 10px;
}

.time-text {
  color: #909399;
  font-size: 13px;
}

.action-pass {
  color: #67c23a !important;
}

.action-reject {
  color: #f56c6c !important;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.stat-card {
  border-radius: 10px;
  display: flex;
  align-items: center;
  padding: 12px;
  transition: all 0.3s;
  border: none;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.15);
}

.stat-icon {
  width: 40px;
  height: 40px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
}

.stat-icon i {
  font-size: 18px;
  color: #fff;
}

.stat-total .stat-icon { background: #87ceeb; }
.stat-passed .stat-icon { background: #a8d8ea; }
.stat-pending .stat-icon { background: #b5d8eb; }
.stat-rejected .stat-icon { background: #c9e4f0; }

.stat-info {
  display: flex;
  flex-direction: column;
}

.stat-number {
  font-size: 28px;
  font-weight: 700;
  color: #303133;
}

.stat-name {
  font-size: 14px;
  color: #909399;
  margin-top: 4px;
}

.chart-row {
  margin-top: 20px;
}

.chart-card {
  border-radius: 12px;
}

.chart-header {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.chart-header i {
  margin-right: 8px;
  color: #667eea;
}

.chart-container {
  height: 300px;
  width: 100%;
}

.query-card {
  border-radius: 8px;
  background: #f5f7fa;
}

.query-form {
  margin: 0;
}

.detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 15px 20px;
}

.detail-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.detail-dialog >>> .el-dialog__close {
  color: #fff;
}

.detail-card {
  margin-bottom: 15px;
  border-radius: 8px;
}

.card-header {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 8px;
  color: #667eea;
}

.description-content {
  padding: 10px;
  background: #f5f7fa;
  border-radius: 6px;
  line-height: 1.8;
  color: #606266;
  min-height: 80px;
}

.file-section {
  padding: 15px;
  background: #f5f7fa;
  border-radius: 6px;
  text-align: center;
}

.file-link {
  font-size: 14px;
}

.file-link i {
  margin-right: 6px;
}

.reject-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #f5576c 0%, #f093fb 100%);
  padding: 15px 20px;
}

.reject-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.reject-dialog >>> .el-dialog__close {
  color: #fff;
}

/* 成果管理页面样式 */
.achievement-management {
  padding: 20px;
}

.statistics-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}

.stat-card {
  background: #e8f4fd;
  color: #1a5f7a;
  padding: 14px;
  border-radius: 10px;
  text-align: center;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.1);
  transition: transform 0.3s;
}

.stat-card:hover {
  transform: translateY(-3px);
}

.stat-card .stat-value {
  font-size: 22px;
  font-weight: bold;
  margin-bottom: 4px;
  color: #409eff;
}

.stat-card .stat-label {
  font-size: 12px;
  color: #606266;
}

.search-form {
  background: #f5f7fa;
  padding: 20px;
  border-radius: 8px;
  margin-bottom: 20px;
}

.operation-buttons {
  margin-bottom: 20px;
  display: flex;
  gap: 10px;
}

.table-container {
  background: white;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.pagination-container {
  margin-top: 20px;
  display: flex;
  justify-content: flex-end;
}

.status-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
}

.chart-container {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
  gap: 20px;
  margin-top: 20px;
}

.chart-card {
  background: white;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.chart-title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 15px;
  color: #333;
}

.chart-wrapper {
  height: 350px;
}

/* 表格样式 */
::v-deep .el-table th {
  background-color: #fafafa;
  color: #606266;
  font-weight: 600;
}

::v-deep .el-table td {
  text-align: center;
}

::v-deep .el-table--striped .el-table__body tr.el-table__row--striped td {
  background: #fafafa;
}

::v-deep .el-table tr:hover > td {
  background-color: #ecf5ff;
}

/* 按钮样式 */
::v-deep .el-button {
  border-radius: 6px;
  transition: all 0.3s;
}

::v-deep .el-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

/* 统计卡片动画 */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.stat-card {
  animation: fadeInUp 0.5s ease-out;
}

.stat-card:nth-child(1) { animation-delay: 0.1s; }
.stat-card:nth-child(2) { animation-delay: 0.2s; }
.stat-card:nth-child(3) { animation-delay: 0.3s; }
.stat-card:nth-child(4) { animation-delay: 0.4s; }

/* 响应式布局 */
@media (max-width: 768px) {
  .statistics-cards {
    grid-template-columns: 1fr;
  }

  .chart-container {
    grid-template-columns: 1fr;
  }

  .operation-buttons {
    flex-direction: column;
  }
}

/* 详情弹窗样式 */
.detail-container {
  padding: 20px;
}

.detail-item {
  margin-bottom: 15px;
  display: flex;
  border-bottom: 1px solid #eee;
  padding-bottom: 10px;
}

.detail-item:last-child {
  border-bottom: none;
}

.detail-label {
  font-weight: 600;
  color: #666;
  width: 120px;
  flex-shrink: 0;
}

.detail-value {
  color: #333;
  word-break: break-all;
}

/* 驳回弹窗样式 */
.reject-form {
  padding: 20px;
}

/* 加载动画 */
.loading-skeleton {
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: loading 1.5s infinite;
}

@keyframes loading {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
</style>
