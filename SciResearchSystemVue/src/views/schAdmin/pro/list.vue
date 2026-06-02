<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-suitcase-1"></i>
        <h2>科研项目管理</h2>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-total">
          <span class="stat-value">{{ statistics.total }}</span>
          <span class="stat-label">项目总数</span>
        </div>
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ statistics.pending }}</span>
          <span class="stat-label">待审核</span>
        </div>
        <div class="stat-item stat-progress">
          <span class="stat-value">{{ statistics.inProgress }}</span>
          <span class="stat-label">进行中</span>
        </div>
        <div class="stat-item stat-completed">
          <span class="stat-value">{{ statistics.completed }}</span>
          <span class="stat-label">已完成</span>
        </div>
      </div>
    </div>

    <!-- 搜索和筛选区域 -->
    <el-card class="search-card">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" class="search-form">
            <el-row :gutter="16">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item-full">
                  <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目负责人" class="form-item-full">
                  <el-select v-model="searchModel.proChargeId" placeholder="请选择负责人" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目学科" class="form-item-full">
                  <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" class="second-row">
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item-full">
                  <el-select v-model="searchModel.resultsTypeId" placeholder="请选择成果类别" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目状态" class="form-item-full">
                  <el-select v-model="searchModel.proStatusId" placeholder="请选择状态" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="form-item-full button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="handleSearch">查询</el-button>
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
        <el-button type="" icon="el-icon-download" size="small" class="export-btn" @click="getExcel">导出Excel</el-button>
      </div>
      <div class="table-wrapper">
        <el-table v-loading="loading" :data="proList" stripe border highlight-current-row>
          <el-table-column type="index" label="序号" width="70" align="center" />
          <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip>
            <template slot-scope="scope">
              <el-tooltip :content="scope.row.proName" placement="top" :open-delay="300">
                <span class="pro-name-cell">{{ scope.row.proName }}</span>
              </el-tooltip>
            </template>
          </el-table-column>
          <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
          <el-table-column prop="proSubject" label="学科" width="120" align="center" show-overflow-tooltip />
          <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" align="center" />
          <el-table-column prop="budget" label="预算(元)" width="120" align="center">
            <template slot-scope="scope">
              <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="statusDesc" label="项目状态" width="140" align="center">
            <template slot-scope="scope">
              <el-tag :type="getStatusTagType(scope.row.proStatusId)" effect="dark" size="small">
                <i :class="getStatusIcon(scope.row.proStatusId)" /> {{ scope.row.statusDesc }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="updateTime" label="更新时间" width="160" align="center" />
          <el-table-column label="操作" width="120" align="center" fixed="right">
            <template slot-scope="scope">
              <el-button type="text" size="small" icon="el-icon-view" @click="openEditUI(scope.row.proId)">查看</el-button>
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

    <!-- 项目详情对话框 -->
    <el-dialog :title="'项目详情 - ' + proForm.proName" :visible.sync="dialogFormVisible" :close-on-click-modal="false"
               width="900px" class="detail-dialog" style="left: 180px; top: -50px;" @close="clearForm">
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
                <div class="info-value"><el-tag :type="getStatusTagType(proForm.proStatusId)" size="small">{{ proForm.statusDesc }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                <div class="info-value">{{ proForm.members || '暂无' }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-date"></i> 更新时间</div>
                <div class="info-value">{{ proForm.updateTime }}</div>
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
        <el-button icon="el-icon-close" @click="dialogFormVisible = false">关闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import proApi from '@/api/proManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import userApi from '@/api/userManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'

export default {
  data() {
    return {
      loading: false,
      formLabelWidth: '120px',
      proForm: {},
      dialogFormVisible: false,
      title: '',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10,
        proName: '',
        proChargeId: '',
        proSchoolId: '',
        proSubject: '',
        resultsTypeId: '',
        proStatusId: ''
      },
      proList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: [],
      schoolId: '',
      schoolDesc: '',
      statistics: {
        total: 0,
        pending: 0,
        inProgress: 0,
        completed: 0
      }
    }
  },
  created() {
    this.getUserInfo()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.proSchoolId = response.data.userSchoolId
        this.schoolId = response.data.userSchoolId
        schoolApi.getSchoolById(this.schoolId).then(schoolRes => {
          this.schoolDesc = schoolRes.data.schoolDesc
        })
        this.getProList()
        this.getAllSchoolExceptCollege()
        this.getAllResultsTypeList()
        this.getProStatusExceptDraft()
        userApi.getAllSciUserList().then(userRes => {
          this.userList = userRes.data
          for (let i = 0; i < this.userList.length; i++) {
            if (this.userList[i].userSchoolId !== this.searchModel.proSchoolId) {
              this.userList.splice(i--, 1)
            }
          }
        })
      })
    },
    handleSearch() {
      this.searchModel.pageNo = 1
      this.getProList()
    },
    handleReset() {
      this.searchModel = {
        pageNo: 1,
        pageSize: this.searchModel.pageSize,
        proName: '',
        proChargeId: '',
        proSchoolId: this.schoolId,
        proSubject: '',
        resultsTypeId: '',
        proStatusId: ''
      }
      this.getProList()
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getProList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getProList()
    },
    getProList() {
      this.loading = true
      proApi.getProList(this.searchModel).then(response => {
        this.proList = response.data.rows
        this.total = response.data.total
        this.calculateStatistics()
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    calculateStatistics() {
      this.statistics.total = this.total
      this.statistics.pending = this.proList.filter(item =>
        [2, 4, 9, 12, 16, 18].includes(item.proStatusId)
      ).length
      this.statistics.inProgress = this.proList.filter(item =>
        [7, 8, 10, 13].includes(item.proStatusId)
      ).length
      this.statistics.completed = this.proList.filter(item =>
        [19, 20, 21].includes(item.proStatusId)
      ).length
    },
    openEditUI(id) {
      this.title = '项目详情'
      proApi.getProById(id).then(response => {
        this.proForm = response.data
      })
      this.dialogFormVisible = true
    },
    clearForm() {
      this.proForm = {}
    },
    getAllSchoolExceptCollege() {
      schoolApi.getAllSchoolExceptCollege().then(response => {
        this.schoolList = response.data
      })
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    getProStatusExceptDraft() {
      statusApi.getProStatusExceptDraft().then(response => {
        this.statusList = response.data
      })
    },
    download(url) {
      window.open(url)
      this.$message({
        type: 'success',
        message: '下载成功'
      })
    },
    formatBudget(value) {
      if (!value) return '0.00'
      return parseFloat(value).toLocaleString('zh-CN', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
      })
    },
    getStatusTagType(statusId) {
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
        1: 'el-icon-edit',      // 草稿
        2: 'el-icon-time',      // 待校级审核
        3: 'el-icon-close',     // 校级驳回
        4: 'el-icon-upload2',   // 待上级审批
        5: 'el-icon-close',     // 上级驳回
        6: 'el-icon-warning',   // 暂缓立项
        7: 'el-icon-check',     // 已立项
        8: 'el-icon-loading',   // 执行中
        9: 'el-icon-time',      // 中期检查待审核
        10: 'el-icon-circle-check',  // 中期检查通过
        11: 'el-icon-close',    // 中期检查不通过
        12: 'el-icon-time',     // 延期待审批
        13: 'el-icon-circle-check',  // 延期批准
        14: 'el-icon-close',    // 延期驳回
        15: 'el-icon-warning',  // 违约
        16: 'el-icon-time',     // 结题待审核
        17: 'el-icon-circle-check',  // 结题校级通过
        18: 'el-icon-time',     // 结题答辩待审核
        19: 'el-icon-finished', // 已结题
        20: 'el-icon-close',    // 结题不通过
        21: 'el-icon-minus'     // 已终止
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    async getExcel() {
      try {
        const excelModel = {
          proChargeId: '',
          proSchoolId: this.schoolId,
          proStatusId: ''
        }
        const response = await proApi.getExcelFile(excelModel)
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', this.schoolDesc + '项目表.xlsx')
        document.body.appendChild(link)
        link.click()
        link.remove()
        this.$message({
          type: 'success',
          message: '导出成功'
        })
      } catch (error) {
        console.error('导出失败', error)
        this.$message({
          type: 'error',
          message: '导出失败'
        })
      }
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
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #ecf5ff 0%, #d9ecff 100%);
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
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #409EFF;
}

.stat-label {
  font-size: 12px;
  color: #606266;
  margin-top: 4px;
}

.stat-total { background: #ecf5ff; }
.stat-pending { background: #fdf6ec; }
.stat-progress { background: #f0f9eb; }
.stat-completed { background: #e1f3d8; }

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 24px;
  font-weight: 600;
  color: #303133;
  line-height: 1;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-top: 8px;
}

.status-flow-card {
  margin-bottom: 20px;
  border-radius: 10px;
}

.status-flow {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 30px;
}

.flow-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  min-width: 80px;
}

.flow-dot {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  margin-bottom: 10px;
  border: 3px solid;
}

.dot-draft {
  background-color: #909399;
  border-color: #909399;
}

.dot-school-review {
  background-color: #E6A23C;
  border-color: #E6A23C;
}

.dot-superior-review {
  background-color: #409EFF;
  border-color: #409EFF;
}

.dot-interim {
  background-color: #67C23A;
  border-color: #67C23A;
}

.dot-conclusion {
  background-color: #909399;
  border-color: #909399;
}

.dot-completed {
  background-color: #67C23A;
  border-color: #67C23A;
}

.flow-label {
  font-size: 13px;
  color: #606266;
  text-align: center;
}

.flow-line {
  flex: 1;
  height: 3px;
  background: linear-gradient(90deg, #E6A23C 0%, #409EFF 50%, #67C23A 100%);
  margin: 0 10px;
  border-radius: 2px;
  margin-bottom: 25px;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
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
  border-radius: 8px;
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

.export-btn {
  background-color: #ecf5ff !important;
  border-color: #b3d8fd !important;
  color: #409EFF !important;
}

.export-btn:hover {
  background-color: #d9ecff !important;
  border-color: #9ac5f2 !important;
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
  margin-top: 16px;
  text-align: right;
}

.pro-form .el-divider {
  margin: 25px 0 20px;
}

.pro-form .el-divider i {
  margin-right: 8px;
  color: #409EFF;
}

.file-item {
  display: flex;
  align-items: center;
  gap: 15px;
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

.file-status.no-file {
  color: #909399;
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

  .school-name {
    margin-top: 10px;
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
