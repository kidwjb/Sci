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
               width="900px" class="detail-dialog" style="left: 180px; top: -50px;" @close="clearDetailForm">
      <div class="detail-content">
        <!-- 基本信息卡片 -->
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom">
            <i class="el-icon-info"></i>
            <span>基本信息</span>
          </div>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                <div class="info-value">{{ proForm.proChargeName }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-office-building"></i> 所属单位</div>
                <div class="info-value">{{ proForm.schoolDesc }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                <div class="info-value">{{ proForm.proSubject }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-collection"></i> 成果类别</div>
                <div class="info-value">{{ proForm.resultsTypeDesc }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                <div class="info-value budget">{{ formatBudget(proForm.budget) }} 元</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-s-order"></i> 项目状态</div>
                <div class="info-value"><el-tag :type="getStatusType(proForm.proStatusId)" size="small">{{ proForm.statusDesc }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-date"></i> 更新时间</div>
                <div class="info-value">{{ proForm.updateTime }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                <div class="info-value">{{ proForm.members || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <!-- 项目详情卡片 -->
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom">
            <i class="el-icon-document"></i>
            <span>项目详情</span>
          </div>
          <div class="detail-section">
            <div class="detail-title"><i class="el-icon-target"></i> 预期目标</div>
            <div class="detail-content-text">{{ proForm.purpose || '暂无' }}</div>
          </div>
          <el-divider></el-divider>
          <div class="detail-section">
            <div class="detail-title"><i class="el-icon-trophy"></i> 预期结果</div>
            <div class="detail-content-text">{{ proForm.expectedResult || '暂无' }}</div>
          </div>
          <el-divider></el-divider>
          <div class="detail-section">
            <div class="detail-title"><i class="el-icon-data-analysis"></i> 方案分析</div>
            <div class="detail-content-text">{{ proForm.schemeAnalysis || '暂无' }}</div>
          </div>
        </el-card>

        <!-- 文件下载卡片 -->
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom">
            <i class="el-icon-folder-opened"></i>
            <span>项目文件</span>
          </div>
          <el-row :gutter="20">
            <el-col :span="8">
              <div class="file-item">
                <div class="file-icon project-file"><i class="el-icon-document"></i></div>
                <div class="file-info">
                  <div class="file-name">项目申报书</div>
                  <div class="file-status" v-if="proForm.proProposalUrl"><i class="el-icon-check"></i> 已上传</div>
                  <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                </div>
                <el-button v-if="proForm.proProposalUrl" type="primary" size="small" icon="el-icon-download" @click="download(proForm.proProposalUrl)">下载</el-button>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="file-item">
                <div class="file-icon inspect-file"><i class="el-icon-edit-outline"></i></div>
                <div class="file-info">
                  <div class="file-name">中期检查报告</div>
                  <div class="file-status" v-if="proForm.interInspectUrl"><i class="el-icon-check"></i> 已上传</div>
                  <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                </div>
                <el-button v-if="proForm.interInspectUrl" type="warning" size="small" icon="el-icon-download" @click="download(proForm.interInspectUrl)">下载</el-button>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="file-item">
                <div class="file-icon end-file"><i class="el-icon-finished"></i></div>
                <div class="file-info">
                  <div class="file-name">项目结项书</div>
                  <div class="file-status" v-if="proForm.proEndfileUrl"><i class="el-icon-check"></i> 已上传</div>
                  <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                </div>
                <el-button v-if="proForm.proEndfileUrl" type="success" size="small" icon="el-icon-download" @click="download(proForm.proEndfileUrl)">下载</el-button>
              </div>
            </el-col>
          </el-row>
        </el-card>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogDetailVisible = false">关 闭</el-button>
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
      const typeMap = {
        1: 'info',       // 草稿
        2: 'warning',    // 待校级审核
        3: 'danger',     // 校级驳回
        4: 'primary',    // 待上级审批
        5: 'danger',     // 上级驳回
        6: 'warning',    // 暂缓立项
        7: 'success',    // 已立项
        8: 'success',    // 执行中
        9: 'warning',    // 中期检查待审核
        10: 'success',   // 中期检查通过
        11: 'danger',    // 中期检查不通过
        12: 'warning',   // 延期待审批
        13: 'success',   // 延期批准
        14: 'danger',    // 延期驳回
        15: 'danger',    // 违约
        16: 'warning',   // 结题待审核
        17: 'success',   // 结题校级通过
        18: 'warning',   // 结题答辩待审核
        19: 'success',   // 已结题
        20: 'danger',    // 结题不通过
        21: 'info'       // 已终止
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        1: 'el-icon-edit',           // 草稿
        2: 'el-icon-time',           // 待校级审核
        3: 'el-icon-close',          // 校级驳回
        4: 'el-icon-upload2',        // 待上级审批
        5: 'el-icon-close',         // 上级驳回
        6: 'el-icon-warning',        // 暂缓立项
        7: 'el-icon-check',         // 已立项
        8: 'el-icon-loading',       // 执行中
        9: 'el-icon-time',          // 中期检查待审核
        10: 'el-icon-circle-check', // 中期检查通过
        11: 'el-icon-close',        // 中期检查不通过
        12: 'el-icon-time',         // 延期待审批
        13: 'el-icon-circle-check',// 延期批准
        14: 'el-icon-close',        // 延期驳回
        15: 'el-icon-warning',      // 违约
        16: 'el-icon-time',         // 结题待审核
        17: 'el-icon-circle-check',// 结题校级通过
        18: 'el-icon-time',         // 结题答辩待审核
        19: 'el-icon-finished',     // 已结题
        20: 'el-icon-close',        // 结题不通过
        21: 'el-icon-minus'         // 已终止
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    formatBudget(value) {
      if (!value) return '-'
      return Number(value).toLocaleString('zh-CN')
    },
    download(url) {
      window.open(url)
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
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 18px;
}

.detail-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.detail-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.detail-content {
  max-height: 55vh;
  overflow-y: auto;
}

.detail-card {
  margin-bottom: 20px;
  border-radius: 8px;
  border: none;
}

.detail-card:last-child {
  margin-bottom: 0;
}

.card-header-custom {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
}

.card-header-custom i {
  margin-right: 10px;
  color: #409EFF;
  font-size: 18px;
}

.info-item {
  margin-bottom: 16px;
  padding: 12px;
  background-color: #fff;
  border-radius: 6px;
  border-left: 4px solid #409EFF;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.info-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 6px;
  display: flex;
  align-items: center;
}

.info-label i {
  margin-right: 6px;
  color: #409EFF;
}

.info-value {
  font-size: 15px;
  color: #303133;
  font-weight: 500;
}

.info-value.budget {
  color: #f56c6c;
  font-size: 18px;
  font-weight: 600;
}

.detail-section {
  margin-bottom: 16px;
}

.detail-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  background-color: #ecf5ff;
  padding: 10px 12px;
  border-radius: 6px;
}

.detail-title i {
  margin-right: 8px;
  color: #409EFF;
}

.detail-content-text {
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
  padding: 12px;
  background-color: #fff;
  border-radius: 6px;
  min-height: 60px;
}

.file-item {
  display: flex;
  align-items: center;
  padding: 16px;
  background-color: #fff;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: all 0.3s;
}

.file-item:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
  transform: translateY(-2px);
}

.file-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
}

.file-icon i {
  font-size: 24px;
  color: #fff;
}

.file-icon.project-file {
  background: linear-gradient(135deg, #409EFF, #66b1ff);
}

.file-icon.inspect-file {
  background: linear-gradient(135deg, #e6a23c, #ebb563);
}

.file-icon.end-file {
  background: linear-gradient(135deg, #67c23a, #85ce61);
}

.file-info {
  flex: 1;
  margin-right: 12px;
}

.file-name {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 4px;
}

.file-status {
  font-size: 12px;
  color: #67c23a;
}

.file-status i {
  margin-right: 4px;
}

.file-status.no-file {
  color: #c0c4cc;
}

.dialog-footer {
  text-align: center;
  padding: 16px 20px;
  background-color: #fff;
  border-top: 1px solid #ebeef5;
}

.dialog-footer /deep/ .el-button {
  min-width: 120px;
  padding: 12px 30px;
  border-radius: 20px;
  font-weight: 500;
}

@media (max-width: 768px) {
  .pro-list-container {
    padding: 12px;
  }

  .search-card /deep/ .el-form--inline .el-form-item {
    display: block;
    margin-bottom: 10px;
  }

  .detail-dialog /deep/ .el-dialog {
    width: 95% !important;
  }
}
</style>
