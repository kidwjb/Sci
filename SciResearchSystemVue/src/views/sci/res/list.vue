<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="results-container">
    <!-- 页面标题区 -->
    <div class="page-header">
      <div class="header-content">
        <h2 class="page-title">
          <i class="el-icon-trophy" />
          科研成果管理
        </h2>
        <p class="page-desc">管理我的科研成果，支持成果申报、审核与查询</p>
      </div>
    </div>

    <!-- 统计卡片区域 -->
    <el-row :gutter="20" class="stats-row">
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-draft">
          <div class="stat-icon">
            <i class="el-icon-document" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ draftCount }}</span>
            <span class="stat-label">草稿</span>
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-pending">
          <div class="stat-icon">
            <i class="el-icon-time" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ pendingCount }}</span>
            <span class="stat-label">待审核</span>
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-approved">
          <div class="stat-icon">
            <i class="el-icon-circle-check" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ approvedCount }}</span>
            <span class="stat-label">已通过</span>
          </div>
        </div>
      </el-col>
      <el-col :xs="12" :sm="6">
        <div class="stat-card stat-total">
          <div class="stat-icon">
            <i class="el-icon-data-line" />
          </div>
          <div class="stat-info">
            <span class="stat-value">{{ total }}</span>
            <span class="stat-label">总计</span>
          </div>
        </div>
      </el-col>
    </el-row>

    <!--搜索框-->
    <el-card class="search-card" shadow="hover">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="成果名称" class="form-item">
                  <el-input v-model="searchModel.resultsName" placeholder="请输入成果名称" clearable size="small" style="width: 100%;" prefix-icon="el-icon-document"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果状态" class="form-item">
                  <el-select v-model="searchModel.resultsStatusId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item">
                  <el-select v-model="searchModel.typeId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="成果学科" class="form-item">
                  <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
              <el-col :span="16" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getSciResultsList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!--结果列表-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 成果列表</span>
      </div>
      <el-table :data="resultsList" stripe border highlight-current-row class="results-table" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="resultsName" label="成果名称" min-width="180" align="center" show-overflow-tooltip>
          <template slot-scope="scope">
            <div class="result-name">
              <i class="el-icon-trophy" />
              <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                <span class="name-text">{{ scope.row.resultsName }}</span>
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="resultsChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="120" align="center" show-overflow-tooltip />
        <el-table-column prop="resultsSubject" label="学科" width="100" align="center" />
        <el-table-column prop="typeDesc" label="类别" width="100" align="center" />
        <el-table-column prop="statusDesc" label="状态" width="110" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" effect="dark" size="small" class="status-tag">
              <i :class="getStatusIcon(scope.row.resultsStatusId)" /> {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="160" align="center" />
        <el-table-column label="操作" width="180" fixed="right" align="center">
          <template slot-scope="scope">
            <div class="action-buttons">
              <el-tooltip content="编辑" placement="top" :disabled="scope.row.resultsStatusId != 22">
                <el-button type="primary" icon="el-icon-edit" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 22"
                  @click="openEditUI(scope.row.resultsId, 22)" />
              </el-tooltip>
              <el-tooltip content="查看" placement="top">
                <el-button type="info" icon="el-icon-view" circle size="mini"
                  @click="openEditUI(scope.row.resultsId, scope.row.resultsStatusId)" />
              </el-tooltip>
              <el-tooltip content="删除" placement="top" :disabled="scope.row.resultsStatusId != 22">
                <el-button type="danger" icon="el-icon-delete" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 22"
                  @click="deleteResults(scope.row)" />
              </el-tooltip>
              <el-tooltip content="撤回" placement="top" :disabled="scope.row.resultsStatusId != 23">
                <el-button type="warning" icon="el-icon-refresh-left" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 23"
                  @click="withdraw(scope.row.resultsId)" />
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <!-- 空数据提示 -->
      <div v-if="resultsList.length === 0 && !loading" class="empty-state">
        <i class="el-icon-folder-opened" />
        <p>暂无数据</p>
      </div>

      <!-- 分页组件 -->
      <div class="pagination-wrapper">
        <el-pagination
          :current-page="searchModel.pageNo"
          :page-sizes="[5, 10, 20, 50]"
          :page-size="searchModel.pageSize"
          layout="total, sizes, prev, pager, next, jumper"
          :total="total"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
          background
        />
      </div>
    </el-card>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import resultsApi from '@/api/resultsManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
export default {
  data() {
    return {
      total: 0,
      loading: false,
      draftCount: 0,
      pendingCount: 0,
      approvedCount: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: null
      },
      resultsList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: []
    }
  },
  created() {
    this.getUserInfo()
    this.getAllSchoolList()
    this.getAllResultsTypeList()
    this.getAllResStatusList()
  },
  methods: {
    resetSearch() {
      this.searchModel = {
        pageNo: 1,
        pageSize: 10,
        resultsName: '',
        resultsSubject: '',
        typeId: null,
        resultsStatusId: null,
        resultsChargeId: this.searchModel.resultsChargeId,
        resultsSchoolId: this.searchModel.resultsSchoolId
      }
      this.getSciResultsList()
    },
    getStatusType(statusId) {
      const statusMap = {
        22: 'info',     // 成果草稿
        23: 'warning', // 成果待学校审核
        24: 'primary', // 成果待上级审核
        25: 'danger',  // 成果驳回
        26: 'success', // 成果已发布
        27: 'danger'   // 成果校级驳回
      }
      return statusMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        22: 'el-icon-edit-outline',  // 成果草稿
        23: 'el-icon-s-promotion',   // 成果待学校审核
        24: 'el-icon-s-check',       // 成果待上级审核
        25: 'el-icon-circle-close',  // 成果驳回
        26: 'el-icon-circle-check',  // 成果已发布
        27: 'el-icon-close'          // 成果校级驳回
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    updateStats() {
      this.draftCount = this.resultsList.filter(item => item.resultsStatusId === 22).length
      this.pendingCount = this.resultsList.filter(item => item.resultsStatusId === 23 || item.resultsStatusId === 24).length
      this.approvedCount = this.resultsList.filter(item => item.resultsStatusId === 26).length
    },
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.resultsChargeId = response.data.userId
        this.searchModel.resultsSchoolId = response.data.userSchoolId
        this.getSciResultsList()
      })
    },
    getAllResStatusList() {
      this.$http.get('/status/list').then(response => {
        this.statusList = response.data
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getSciResultsList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getSciResultsList()
    },
    getSciResultsList() {
      this.loading = true
      resultsApi.getSciResultsList(this.searchModel).then(response => {
        this.resultsList = response.data.rows
        this.total = response.data.total
        this.updateStats()
      }).finally(() => {
        this.loading = false
      })
    },
    openEditUI(id, resultsStatusId) {
      this.$router.push({
        path: '/sci/res/declaration',
        query: {id: id, mode: resultsStatusId === 10 ? 'edit' : 'view'}
      })
    },
    getAllSchoolList() {
      schoolApi.getAllSchoolList().then(response => {
        this.schoolList = response.data
      })
    },
    getAllResultsTypeList() {
      this.$http.get('/sciResultsType/list').then(response => {
        this.resultsTypeList = response.data
      })
    }
  }
}
</script>

<style scoped>
.results-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background-color: #409EFF;
  border-radius: 8px;
  color: white;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.page-header .page-title {
  margin: 0 0 4px 0;
  font-size: 20px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 8px;
}

.page-header .page-desc {
  margin: 0;
  font-size: 13px;
  opacity: 0.9;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
  background: white;
  border-radius: 8px;
  padding: 16px;
  display: flex;
  align-items: center;
  gap: 14px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
}

.stat-icon {
  width: 48px;
  height: 48px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  color: white;
}

.stat-draft .stat-icon {
  background: linear-gradient(135deg, #909399 0%, #606266 100%);
}

.stat-pending .stat-icon {
  background: linear-gradient(135deg, #e6a23c 0%, #f56c6c 100%);
}

.stat-approved .stat-icon {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
}

.stat-total .stat-icon {
  background: linear-gradient(135deg, #409eff 0%, #3a8ee6 100%);
}

.stat-info {
  display: flex;
  flex-direction: column;
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #303133;
  line-height: 1;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-top: 4px;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-form {
  margin-bottom: 0;
}

.search-form /deep/ .el-form-item {
  margin-bottom: 0;
}

.form-item {
  width: 100%;
}

.form-item /deep/ .el-input__wrapper {
  width: 100%;
}

.form-item /deep/ .el-select {
  width: 100%;
}

.form-item /deep/ .el-select .el-input__wrapper {
  width: 100%;
}

.button-col {
  display: flex;
  justify-content: flex-end;
  align-items: flex-start;
}

.button-item {
  margin-bottom: 0;
  white-space: nowrap;
}

.button-item /deep/ .el-form-item__content {
  text-align: right;
  padding-right: 20px;
}

.search-card /deep/ .el-collapse-item__header {
  font-weight: 600;
  color: #409EFF;
  font-size: 14px;
}

.search-card /deep/ .el-collapse-item__arrow {
  color: #409EFF;
}

.table-card {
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
  color: #409EFF;
}

.header-actions {
  display: flex;
  gap: 12px;
}

.add-btn {
  border-radius: 20px;
  padding: 9px 20px;
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
}

.add-btn i {
  margin-right: 6px;
}

.results-table {
  font-size: 13px;
}

.results-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.results-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.status-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
}

.action-buttons {
  display: flex;
  gap: 4px;
  justify-content: center;
}

.empty-state {
  padding: 60px 20px;
  text-align: center;
  color: #909399;
}

.empty-state i {
  font-size: 60px;
  color: #dcdfe6;
  margin-bottom: 20px;
}

.empty-state p {
  font-size: 16px;
  margin: 0 0 15px 0;
}

.empty-state .el-button--text {
  color: #409eff;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.results-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.results-dialog .el-dialog__title {
  color: white;
  font-weight: 600;
  font-size: 18px;
}

.results-dialog .el-dialog__headerbtn .el-dialog__close {
  color: white;
}

.results-dialog .el-dialog__body {
  padding: 20px;
}

.results-dialog .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.results-form .el-divider {
  margin: 16px 0;
}

.results-form .el-divider__text {
  background: white;
  color: #606266;
  font-weight: 600;
}

.upload-actions {
  display: flex;
  gap: 12px;
  margin-top: 12px;
}

.dialog-footer {
  text-align: center;
  padding: 10px 0 20px;
}

.dialog-footer .el-button {
  padding: 12px 30px;
}
</style>
