<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-suitcase-1"></i> 科研项目管理</h2>
        <p class="subtitle">查看和管理您的科研项目</p>
      </div>
    </div>

    <!-- 搜索区域 -->
    <el-card class="search-card" shadow="hover">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item">
                  <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" style="width: 100%;" prefix-icon="el-icon-document"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目状态" class="form-item">
                  <el-select v-model="searchModel.proStatusId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item">
                  <el-select v-model="searchModel.resultsTypeId" placeholder="请选择" filterable clearable size="small" style="width: 100%;">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
                               :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="学科分类" class="form-item">
                  <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable size="small" style="width: 100%;" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
              <el-col :span="16" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getSciProList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!-- 项目列表 -->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 项目列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table" v-loading="loading" element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="200" show-overflow-tooltip align="center" />
        <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属单位" min-width="150" align="center" show-overflow-tooltip />
        <el-table-column prop="proSubject" label="学科分类" width="120" align="center" />
        <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" align="center" />
        <el-table-column prop="statusDesc" label="项目状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="dark">
              <i :class="getStatusIcon(scope.row.proStatusId)"></i>
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="budget" label="预算(元)" width="120" align="center">
          <template slot-scope="scope">
            <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" align="center" fixed="right">
          <template slot-scope="scope">
            <el-tooltip content="查看详情" placement="top">
              <el-button type="primary" icon="el-icon-view" size="mini" circle @click="openDetailUI(scope.row.proId)" />
            </el-tooltip>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 分页组件 -->
    <div class="pagination-wrapper">
      <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5, 10, 20, 50]" :page-size="searchModel.pageSize"
                     layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange"
                     @current-change="handleCurrentChange" background />
    <!-- 项目详情对话框 -->
    <el-dialog :title="'项目详情 - ' + proForm.proName" :visible.sync="dialogDetailVisible" :close-on-click-modal="false"
               width="800px" class="detail-dialog" @close="clearDetailForm">
      <el-descriptions :column="2" border class="detail-descriptions">
        <el-descriptions-item label="项目名称">{{ proForm.proName }}</el-descriptions-item>
        <el-descriptions-item label="项目负责人">{{ proForm.proChargeName }}</el-descriptions-item>
        <el-descriptions-item label="所属单位">{{ proForm.schoolDesc }}</el-descriptions-item>
        <el-descriptions-item label="学科分类">{{ proForm.proSubject }}</el-descriptions-item>
        <el-descriptions-item label="成果类别">{{ proForm.resultsTypeDesc }}</el-descriptions-item>
        <el-descriptions-item label="项目预算">{{ proForm.budget }} 元</el-descriptions-item>
        <el-descriptions-item label="项目成员" :span="2">{{ proForm.members }}</el-descriptions-item>
        <el-descriptions-item label="项目状态">
          <el-tag :type="getStatusType(proForm.proStatusId)">{{ proForm.statusDesc }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="更新时间">{{ proForm.updateTime }}</el-descriptions-item>
        <el-descriptions-item label="预期目标" :span="2">{{ proForm.purpose }}</el-descriptions-item>
        <el-descriptions-item label="预期结果" :span="2">{{ proForm.expectedResult }}</el-descriptions-item>
        <el-descriptions-item label="方案分析" :span="2">{{ proForm.schemeAnalysis }}</el-descriptions-item>
        <el-descriptions-item label="项目申报书">
          <template v-if="proForm.proProposalUrl">
            <el-button type="primary" size="mini" icon="el-icon-download" @click="download(proForm.proProposalUrl)">下载</el-button>
          </template>
          <span v-else class="no-data">暂无文件</span>
        </el-descriptions-item>
        <el-descriptions-item label="中期检查报告">
          <template v-if="proForm.interInspectUrl">
            <el-button type="primary" size="mini" icon="el-icon-download" @click="download(proForm.interInspectUrl)">下载</el-button>
          </template>
          <span v-else class="no-data">暂无文件</span>
        </el-descriptions-item>
        <el-descriptions-item label="项目结项书">
          <template v-if="proForm.proEndfileUrl">
            <el-button type="primary" size="mini" icon="el-icon-download" @click="download(proForm.proEndfileUrl)">下载</el-button>
          </template>
          <span v-else class="no-data">暂无文件</span>
        </el-descriptions-item>
      </el-descriptions>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogDetailVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
export default {
  data() {
    return {
      proForm: {},
      dialogDetailVisible: false,
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      resultsTypeList: [],
      statusList: []
    }
  },
  created() {
    this.loading = false
    this.getUserInfo()
    this.getAllResultsTypeList()
    this.getAllProStatusList()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.proChargeId = response.data.userId
        this.searchModel.proSchoolId = response.data.userSchoolId
        this.getSciProList()
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getSciProList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getSciProList()
    },
    getSciProList() {
      proApi.getSciProList(this.searchModel).then(response => {
        this.proList = response.data.rows
        this.total = response.data.total
      })
    },
    resetSearch() {
      this.searchModel = {
        pageNo: 1,
        pageSize: this.searchModel.pageSize,
        proChargeId: this.searchModel.proChargeId,
        proSchoolId: this.searchModel.proSchoolId
      }
      this.getSciProList()
    },
    openDetailUI(id) {
      proApi.getProById(id).then(response => {
        this.proForm = response.data
      })
      this.dialogDetailVisible = true
    },
    clearDetailForm() {
      this.proForm = {}
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    getAllProStatusList() {
      statusApi.getAllProStatusList().then(response => {
        this.statusList = response.data
      })
    },
    getStatusType(statusId) {
      const typeMap = { 1: 'info', 2: 'warning', 3: 'success', 4: 'info', 5: 'warning', 6: 'info', 7: 'warning', 8: 'success' }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        1: 'el-icon-document',
        2: 'el-icon-edit',
        3: 'el-icon-circle-check',
        4: 'el-icon-s-data',
        5: 'el-icon-edit',
        6: 'el-icon-finished',
        7: 'el-icon-warning',
        8: 'el-icon-circle-check'
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    formatBudget(value) {
      if (!value) return '-'
      return Number(value).toLocaleString('zh-CN')
    }
  }
}
</script>

<style scoped>
.pro-list-container {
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

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-section {
  margin-bottom: 16px;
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

.search-section /deep/ .el-collapse-item__header {
  font-weight: 600;
  color: #409EFF;
  font-size: 14px;
}

.search-section /deep/ .el-collapse-item__arrow {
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

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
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

.budget-value {
  font-weight: 600;
  color: #f56c6c;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.detail-dialog /deep/ .el-dialog__header {
  background-color: #409EFF;
  padding: 15px 20px;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
}

.detail-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
}

.detail-descriptions /deep/ .el-descriptions-item__label {
  background-color: #f5f7fa;
  font-weight: 500;
  color: #606266;
}

.detail-descriptions /deep/ .el-descriptions-item__content {
  color: #303133;
}

.no-data {
  color: #c0c4cc;
  font-style: italic;
}

.dialog-footer {
  text-align: center;
}

.dialog-footer /deep/ .el-button {
  min-width: 100px;
  padding: 12px 30px;
}

@media (max-width: 768px) {
  .pro-list-container {
    padding: 12px;
  }

  .search-card /deep/ .el-form--inline .el-form-item {
    display: block;
    margin-bottom: 10px;
  }
}
</style>
