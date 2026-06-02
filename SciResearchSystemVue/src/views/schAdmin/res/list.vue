<template>
  <div class="results-list-container">
    <el-card class="search-card">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" class="search-form">
            <el-row :gutter="16">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item-full">
                  <el-input v-model="searchModel.resultsName" placeholder="请输入项目名称" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="负责人" class="form-item-full">
                  <el-select v-model="searchModel.resultsChargeId" placeholder="请选择负责人" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="学科" class="form-item-full">
                  <el-input v-model="searchModel.resultsSubject" placeholder="请输入学科" clearable size="small" class="input-width" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="16" class="second-row">
              <el-col :span="8">
                <el-form-item label="成果类别" class="form-item-full">
                  <el-select v-model="searchModel.typeId" placeholder="请选择成果类别" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目状态" class="form-item-full">
                  <el-select v-model="searchModel.resultsStatusId" placeholder="请选择状态" filterable clearable size="small" class="input-width">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8" class="button-col">
                <el-form-item class="form-item-full button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getResultsList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-collection"></i> 成果列表</span>
        <div class="header-actions">
          <el-button type="success" icon="el-icon-download" @click="getExcel">导出Excel</el-button>
        </div>
      </div>
      <el-table :data="resultsList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="resultsName" label="成果名称" min-width="200" show-overflow-tooltip align="center" />
        <el-table-column prop="resultsChargeName" label="负责人" width="120" align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="140" align="center" />
        <el-table-column prop="resultsSubject" label="成果学科" width="160" align="center" show-overflow-tooltip>
          <template slot-scope="scope">
            <el-tag type="info" size="small">{{ scope.row.resultsSubject }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="typeDesc" label="成果类别" width="130" align="center">
          <template slot-scope="scope">
            <el-tag type="primary" size="small" effect="plain">{{ scope.row.typeDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="statusDesc" label="成果状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" size="small" effect="plain">
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="160" align="center">
          <template slot-scope="scope">
            <span class="time-text">{{ formatTime(scope.row.updateTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="primary" size="small" icon="el-icon-view" circle @click="openEditUI(scope.row.resultsId)" />
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[5, 10, 20, 50]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        class="pagination"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>

    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="800px" class="detail-dialog" :close-on-click-modal="false" @close="clearForm">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="成果名称">{{ resultsForm.resultsName }}</el-descriptions-item>
          <el-descriptions-item label="负责人">{{ resultsForm.resultsChargeName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ resultsForm.schoolDesc }}</el-descriptions-item>
          <el-descriptions-item label="成果学科">{{ resultsForm.resultsSubject }}</el-descriptions-item>
          <el-descriptions-item label="成果类别">
            <el-tag type="primary" size="small">{{ resultsForm.typeDesc }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="成果状态">
            <el-tag :type="getStatusType(resultsForm.resultsStatusId)" size="small">{{ resultsForm.statusDesc }}</el-tag>
          </el-descriptions-item>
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
          <el-link type="primary" :href="resultsForm.resultsUrl" target="_blank" :underline="false">
            <i class="el-icon-document"></i> 点击下载证明文件
          </el-link>
        </div>
      </el-card>
    </el-dialog>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import resultsApi from '@/api/resultsManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import userApi from '@/api/userManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'

export default {
  data() {
    return {
      loading: false,
      formLabelWidth: '100px',
      resultsForm: {},
      dialogFormVisible: false,
      title: '查看成果详情',
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      resultsList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: [],
      schoolId: '',
      schoolDesc: ''
    }
  },
  created() {
    this.getUserInfo()
    this.getAllSchoolExceptCollege()
    this.getAllResultsTypeList()
    this.getResStatusExceptDraft()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.resultsSchoolId = response.data.userSchoolId
        this.schoolId = response.data.userSchoolId
        schoolApi.getSchoolById(this.schoolId).then(schoolRes => {
          this.schoolDesc = schoolRes.data.schoolDesc
        })
        this.getResultsList()
        userApi.getAllSciUserList().then(userRes => {
          this.userList = userRes.data
          for (let i = 0; i < this.userList.length; i++) {
            if (this.userList[i].userSchoolId !== this.searchModel.resultsSchoolId) {
              this.userList.splice(i--, 1)
            }
          }
        })
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getResultsList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getResultsList()
    },
    resetSearch() {
      this.searchModel.resultsName = ''
      this.searchModel.resultsChargeId = null
      this.searchModel.resultsSubject = ''
      this.searchModel.typeId = null
      this.searchModel.resultsStatusId = null
      this.searchModel.pageNo = 1
      this.getResultsList()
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
    getResultsList() {
      this.loading = true
      resultsApi.getResultsList(this.searchModel).then(response => {
        this.resultsList = response.data.rows
        this.total = response.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    openEditUI(id) {
      this.title = '查看成果详情'
      resultsApi.getResultsById(id).then(response => {
        this.resultsForm = response.data
      })
      this.dialogFormVisible = true
    },
    clearForm() {
      this.resultsForm = {}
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
    getResStatusExceptDraft() {
      statusApi.getResStatusExceptDraft().then(response => {
        this.statusList = response.data
      })
    },
    getExcel() {
      const excelModel = {
        resultsChargeId: '',
        resultsSchoolId: this.schoolId,
        resultsStatusId: '10'
      }
      resultsApi.getExcelFile(excelModel).then(response => {
        const url = window.URL.createObjectURL(new Blob([response.data]))
        const link = document.createElement('a')
        link.href = url
        link.setAttribute('download', this.schoolDesc + '成果表.xlsx')
        document.body.appendChild(link)
        link.click()
        link.remove()
        this.$message.success('导出成功')
      }).catch(() => {
        this.$message.error('导出失败')
      })
    }
  }
}
</script>

<style scoped>
.results-list-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 8px;
}

.search-form {
  margin-top: 10px;
}

.search-form >>> .el-collapse-item__header {
  font-size: 15px;
  font-weight: 600;
  color: #409eff;
}

.search-form >>> .el-collapse-item__wrap {
  border-top: none;
}

.input-width {
  width: 100%;
}

.form-item-full {
  width: 100%;
}

.second-row {
  margin-top: 10px;
}

.button-col {
  text-align: right;
}

.button-item {
  margin-right: 0;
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

.table-header i {
  margin-right: 8px;
  color: #67c23a;
}

.time-text {
  color: #909399;
  font-size: 13px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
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
  color: #409eff;
}

.description-content {
  padding: 15px;
  background: #f5f7fa;
  border-radius: 4px;
  line-height: 1.8;
  color: #606266;
  min-height: 80px;
}

.file-section {
  padding: 15px;
  background: #ecf5ff;
  border-radius: 4px;
  text-align: center;
}

.file-section i {
  margin-right: 5px;
  font-size: 18px;
}

.table-card >>> .el-table th {
  background-color: #fafafa;
  color: #606266;
  font-weight: 600;
}

.table-card >>> .el-table tr:hover > td {
  background-color: #ecf5ff;
}
</style>
