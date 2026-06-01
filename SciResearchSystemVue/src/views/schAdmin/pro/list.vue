<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <h2><i class="el-icon-folder-opened" /> 项目管理</h2>
      <span class="school-name">{{ schoolDesc }}</span>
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
        <el-button type="primary" icon="el-icon-download" size="small" @click="getExcel">导出Excel</el-button>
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

    <!-- 项目信息查看对话框 -->
    <el-dialog :title="title" :visible.sync="dialogFormVisible" :close-on-click-modal="false" width="75%" top="5vh" @close="clearForm">
      <el-form ref="proFormRef" :model="proForm" label-width="120px" class="pro-form">
        <el-divider content-position="left"><i class="el-icon-info" /> 基本信息</el-divider>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="项目名称">
              <el-input v-model="proForm.proName" readonly />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="项目负责人">
              <el-select v-model="proForm.proChargeId" placeholder="请选择" filterable class="full-width">
                <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="项目学科">
              <el-input v-model="proForm.proSubject" readonly />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="项目所属">
              <el-select v-model="proForm.proSchoolId" placeholder="请选择" filterable class="full-width">
                <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolDesc" :value="item.schoolId" />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="成果类别">
              <el-select v-model="proForm.resultsTypeId" placeholder="请选择" filterable class="full-width">
                <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="项目状态">
              <el-tag :type="getStatusTagType(proForm.proStatusId)" size="small">{{ proForm.statusDesc }}</el-tag>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="项目成员">
              <el-input v-model="proForm.members" readonly />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="项目预算">
              <el-input v-model="proForm.budget" readonly />
            </el-form-item>
          </el-col>
        </el-row>

        <el-divider content-position="left"><i class="el-icon-document" /> 项目内容</el-divider>
        <el-form-item label="预期目标">
          <el-input v-model="proForm.purpose" type="textarea" :rows="3" readonly />
        </el-form-item>
        <el-form-item label="预期结果">
          <el-input v-model="proForm.expectedResult" type="textarea" :rows="3" readonly />
        </el-form-item>
        <el-form-item label="方案分析">
          <el-input v-model="proForm.schemeAnalysis" type="textarea" :rows="4" readonly />
        </el-form-item>

        <el-divider content-position="left"><i class="el-icon-paperclip" /> 附件材料</el-divider>
        <el-form-item label="项目申报书">
          <div class="file-item">
            <el-input v-model="proForm.proProposalUrl" style="width: 70%;" readonly />
            <el-button v-if="proForm.proProposalUrl" type="primary" size="small" @click="download(proForm.proProposalUrl)">
              <i class="el-icon-download" /> 下载
            </el-button>
          </div>
        </el-form-item>
        <el-form-item v-if="proForm.proStatusId >= 5" label="中期检查报告">
          <div class="file-item">
            <el-input v-model="proForm.interInspectUrl" style="width: 70%;" readonly />
            <el-button v-if="proForm.interInspectUrl" type="success" size="small" @click="download(proForm.interInspectUrl)">
              <i class="el-icon-download" /> 下载
            </el-button>
          </div>
        </el-form-item>
        <el-form-item v-if="proForm.proStatusId >= 7" label="项目结项书">
          <div class="file-item">
            <el-input v-model="proForm.proEndfileUrl" style="width: 70%;" readonly />
            <el-button v-if="proForm.proEndfileUrl" type="success" size="small" @click="download(proForm.proEndfileUrl)">
              <i class="el-icon-download" /> 下载
            </el-button>
          </div>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible = false">关闭</el-button>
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
        item.proStatusId === 2 || item.proStatusId === 3
      ).length
      this.statistics.inProgress = this.proList.filter(item =>
        item.proStatusId >= 4 && item.proStatusId <= 6
      ).length
      this.statistics.completed = this.proList.filter(item =>
        item.proStatusId >= 7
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
        1: 'info',
        2: 'warning',
        3: 'warning',
        4: 'primary',
        5: 'primary',
        6: 'primary',
        7: 'success',
        8: 'success',
        9: 'danger',
        10: 'danger',
        11: 'success',
        12: 'info',
        13: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        1: 'el-icon-edit',
        2: 'el-icon-time',
        3: 'el-icon-time',
        4: 'el-icon-check',
        5: 'el-icon-document',
        6: 'el-icon-refresh',
        7: 'el-icon-circle-check',
        8: 'el-icon-medal',
        9: 'el-icon-close',
        10: 'el-icon-remove',
        11: 'el-icon-circle-check',
        12: 'el-icon-document',
        13: 'el-icon-warning'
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
  padding: 15px 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 8px;
  color: white;
}

.page-header h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
}

.page-header h2 i {
  margin-right: 10px;
}

.school-name {
  font-size: 14px;
  background: rgba(255, 255, 255, 0.2);
  padding: 6px 16px;
  border-radius: 20px;
}

.statistics-cards {
  margin-bottom: 20px;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 20px;
  border-radius: 10px;
  transition: transform 0.3s, box-shadow 0.3s;
  cursor: pointer;
}

.stat-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.stat-icon {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
  color: white;
  margin-right: 20px;
}

.stat-total .stat-icon {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.stat-pending .stat-icon {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
}

.stat-progress .stat-icon {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
}

.stat-completed .stat-icon {
  background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
}

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 32px;
  font-weight: 700;
  color: #303133;
  line-height: 1;
}

.stat-label {
  font-size: 14px;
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
