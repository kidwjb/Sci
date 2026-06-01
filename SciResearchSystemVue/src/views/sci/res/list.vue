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
        <p class="page-desc">管理教师科研成果，支持成果申报、审核与查询</p>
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
      <div class="search-header">
        <i class="el-icon-search" />
        <span>筛选查询</span>
      </div>
      <div class="search-body">
        <el-form :inline="true" :model="searchModel" class="search-form">
          <el-form-item>
            <el-input v-model="searchModel.resultsName" placeholder="成果名称" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="searchModel.resultsSubject" placeholder="成果学科" clearable />
          </el-form-item>
          <el-form-item>
            <el-select v-model="searchModel.typeId" placeholder="成果类别" filterable clearable style="width: 140px">
              <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-select v-model="searchModel.resultsStatusId" placeholder="成果状态" filterable clearable style="width: 140px">
              <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
            </el-select>
          </el-form-item>
          <el-form-item class="search-buttons">
            <el-button type="primary" icon="el-icon-search" @click="getSciResultsList">查询</el-button>
            <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
          </el-form-item>
        </el-form>
      </div>
    </el-card>

    <!--结果列表-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="table-header">
        <span><i class="el-icon-menu" /> 成果列表</span>
        <div class="header-actions">
          <el-button type="primary" class="add-btn" @click="openEditUI(null, null)">
            <i class="el-icon-plus" /> 新增成果
          </el-button>
        </div>
      </div>
      <el-table :data="resultsList" stripe v-loading="loading" class="results-table" :header-cell-style="{ background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)', color: '#fff', fontWeight: '600' }">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            <span class="index-tag">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="resultsName" label="成果名称" min-width="180" show-overflow-tooltip>
          <template slot-scope="scope">
            <div class="result-name">
              <i class="el-icon-trophy" />
              <el-tooltip :content="scope.row.resultsName" placement="top" :open-delay="300">
                <span class="name-text">{{ scope.row.resultsName }}</span>
              </el-tooltip>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="resultsChargeName" label="负责人" width="100" align="center">
          <template slot-scope="scope">
            <div class="charge-info">
              <el-avatar :size="24" style="font-size: 12px;">{{ scope.row.resultsChargeName ? scope.row.resultsChargeName.charAt(0) : 'N' }}</el-avatar>
              <span class="charge-name">{{ scope.row.resultsChargeName }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="schoolDesc" label="所属单位" width="120" align="center">
          <template slot-scope="scope">
            <el-tag type="info" size="small" effect="plain" hit>{{ scope.row.schoolDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="resultsSubject" label="学科" width="100" align="center">
          <template slot-scope="scope">
            <span class="subject-tag">{{ scope.row.resultsSubject }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="typeDesc" label="类别" width="100" align="center">
          <template slot-scope="scope">
            <el-tag type="warning" size="small" effect="plain" class="type-tag">
              <i class="el-icon-collection" /> {{ scope.row.typeDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="statusDesc" label="状态" width="110" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.resultsStatusId)" effect="dark" size="small" class="status-tag">
              <i :class="getStatusIcon(scope.row.resultsStatusId)" /> {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="更新时间" width="160" align="center">
          <template slot-scope="scope">
            <div class="time-info">
              <i class="el-icon-time" />
              <span>{{ scope.row.updateTime }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right" align="center">
          <template slot-scope="scope">
            <div class="action-buttons">
              <el-tooltip content="编辑" placement="top" :disabled="scope.row.resultsStatusId != 10">
                <el-button type="primary" icon="el-icon-edit" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 10"
                  @click="openEditUI(scope.row.resultsId, 10)" />
              </el-tooltip>
              <el-tooltip content="查看" placement="top">
                <el-button type="info" icon="el-icon-view" circle size="mini"
                  @click="openEditUI(scope.row.resultsId, scope.row.resultsStatusId)" />
              </el-tooltip>
              <el-tooltip content="删除" placement="top" :disabled="scope.row.resultsStatusId != 10">
                <el-button type="danger" icon="el-icon-delete" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 10"
                  @click="deleteResults(scope.row)" />
              </el-tooltip>
              <el-tooltip content="撤回" placement="top" :disabled="scope.row.resultsStatusId != 11">
                <el-button type="warning" icon="el-icon-refresh-left" circle size="mini"
                  :disabled="scope.row.resultsStatusId != 11"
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
        <el-button type="text" @click="openEditUI(null, null)">点击添加第一条记录</el-button>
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

    <!-- 成果信息编辑对话框 -->
    <el-dialog
      v-drag
      :title="title"
      :visible.sync="dialogFormVisible"
      :close-on-click-modal="false"
      width="680px"
      class="results-dialog"
      @close="clearForm"
    >
      <el-form ref="resultsFormRef" :model="resultsForm" :rules="rules" label-width="100px" class="results-form">
        <el-divider content-position="left">
          <i class="el-icon-info" /> 基本信息
        </el-divider>
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="成果名称" prop="resultsName">
              <el-input v-model="resultsForm.resultsName" placeholder="请输入成果名称（3-30个字符）" maxlength="30" show-word-limit />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="成果类别" prop="typeId">
              <el-select v-model="resultsForm.typeId" placeholder="请选择成果类别" filterable style="width: 100%">
                <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="成果学科" prop="resultsSubject">
              <el-input v-model="resultsForm.resultsSubject" placeholder="请输入成果学科（2-20个字符）" maxlength="20" />
            </el-form-item>
          </el-col>
        </el-row>

        <el-divider content-position="left">
          <i class="el-icon-document" /> 成果详情
        </el-divider>
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="成果描述" prop="resultsDesc">
              <el-input v-model="resultsForm.resultsDesc" type="textarea" :rows="4" placeholder="请详细描述成果内容..." maxlength="500" show-word-limit />
            </el-form-item>
          </el-col>
        </el-row>

        <el-divider content-position="left">
          <i class="el-icon-paperclip" /> 附件信息
        </el-divider>
        <el-row :gutter="20">
          <el-col :span="24">
            <el-form-item label="证明文件">
              <el-input v-model="resultsForm.resultsUrl" placeholder="上传成果证明文件（支持PDF、压缩包格式）" readonly>
                <template slot="prepend">
                  <i class="el-icon-link" />
                </template>
              </el-input>
              <div class="upload-actions">
                <el-upload
                  :action="'http://' + serverIp + ':9999/files/upload'"
                  :show-file-list="false"
                  :on-success="handleFileUploadSuccess"
                  accept=".pdf,.zip,.rar,.7z"
                >
                  <el-button :disabled="resultsForm.resultsStatusId > 10 && resultsForm.resultsStatusId != null" type="primary" size="small">
                    <i class="el-icon-upload2" /> 上传文件
                  </el-button>
                </el-upload>
                <el-button v-if="resultsForm.resultsUrl" type="success" size="small" @click="download(resultsForm.resultsUrl)">
                  <i class="el-icon-download" /> 下载附件
                </el-button>
              </div>
            </el-form-item>
          </el-col>
        </el-row>

        <el-row v-if="resultsForm.resultsStatusId && resultsForm.resultsStatusId > 10" :gutter="20">
          <el-col :span="24">
            <el-form-item label="审核状态">
              <el-select v-model="resultsForm.resultsStatusId" placeholder="请选择审核状态" style="width: 100%">
                <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible = false">取消</el-button>
        <el-button v-if="resultsForm.resultsStatusId == 10 || resultsForm.resultsStatusId == null || resultsForm.resultsStatusId === undefined" type="primary" @click="saveResults">
          <i class="el-icon-check" /> 提交
        </el-button>
      </div>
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
import { serverIp } from '@/serverConfig'
export default {
  data() {
    return {
      serverIp: serverIp,
      formLabelWidth: '100px',
      resultsForm: {},
      dialogFormVisible: false,
      title: '',
      total: 0,
      loading: false,
      searchExpanded: true,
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
      rules: {
        resultsName: [
          { required: true, message: '请输入成果名', trigger: 'blur' },
          { min: 3, max: 30, message: '长度在 3 到 30 个字符', trigger: 'blur' }
        ],
        resultsSubject: [
          { required: true, message: '请输入成果学科', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        typeId: [
          { required: true, message: '请选择一个', trigger: 'blur' }
        ]
      },
      resultsList: [],
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: []
    }
  },
  created() { // 构造函数
    this.getUserInfo()
    this.getAllSchoolList()
    this.getAllResultsTypeList()
    this.getAllResStatusList()
    this.getAllUserList()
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
        10: 'info',
        11: 'warning',
        12: 'success',
        13: 'danger',
        14: 'info'
      }
      return statusMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        10: 'el-icon-edit-outline',
        11: 'el-icon-s-promotion',
        12: 'el-icon-circle-check',
        13: 'el-icon-circle-close',
        14: 'el-icon-remove-outline'
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    updateStats() {
      this.draftCount = this.resultsList.filter(item => item.resultsStatusId === 10).length
      this.pendingCount = this.resultsList.filter(item => item.resultsStatusId === 11).length
      this.approvedCount = this.resultsList.filter(item => item.resultsStatusId === 12).length
    },
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.resultsChargeId = response.data.userId
        this.searchModel.resultsSchoolId = response.data.userSchoolId
        this.getSciResultsList()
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
      if (id == null) {
        this.title = '新增成果'
      } else if (resultsStatusId === 10) {
        this.title = '修改成果'
        // 根据ID查询成果
        resultsApi.getResultsById(id).then(response => {
          this.resultsForm = response.data
        })
      } else {
        this.title = '查看成果'
        // 根据ID查询成果
        resultsApi.getResultsById(id).then(response => {
          this.resultsForm = response.data
        })
      }
      this.dialogFormVisible = true
    },
    withdraw(id) {
      this.resultsForm.resultsId = id
      this.resultsForm.resultsStatusId = 10
      resultsApi.updateResults(this.resultsForm)
      // 成功提示
      this.$message({
        message: '撤回成功',
        type: 'success'
      })
      this.getSciResultsList()
      this.getSciResultsList()
    },
    clearForm() {
      this.resultsForm = {}
      this.$refs.resultsFormRef.clearValidate() // 清除表单验证信息
    },
    saveResults() {
      // 先触发表单验证
      this.$refs.resultsFormRef.validate((valid) => {
        if (valid) {
          // 提交给后台
          this.resultsForm.resultsChargeId = this.searchModel.resultsChargeId
          this.resultsForm.resultsSchoolId = this.searchModel.resultsSchoolId
          this.resultsForm.resultsStatusId = 10 // 成果草稿
          this.resultsForm.updateTimeString = this.getCurrentDateTime() // 修改时间
          resultsApi.saveResults(this.resultsForm).then(response => {
            // 成功提示
            this.$message({
              message: response.message,
              type: 'success'
            })
            // 关闭对话框
            this.dialogFormVisible = false
            // 刷新表格
            this.getSciResultsList()
          })
        } else {
          console.log('提交信息有错误！')
          return false
        }
      })
    },
    deleteResults(results) {
      this.$confirm(`您确认删除${results.resultsName}成果吗？`, '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => { // 确定
        resultsApi.deleteResultsById(results.resultsId).then(response => {
          this.$message({
            type: 'success',
            message: response.message
          })
          this.getSciResultsList()
        })
      }).catch(() => { // 取消
        this.$message({
          type: 'info',
          message: '已取消删除'
        })
      })
    },
    getAllSchoolList() {
      schoolApi.getAllSchoolList().then(response => {
        this.schoolList = response.data
      })
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    getAllResStatusList() {
      statusApi.getAllResStatusList().then(response => {
        this.statusList = response.data
      })
    },
    getAllUserList() {
      userApi.getAllUserList().then(response => {
        this.userList = response.data
      })
    },
    download(url) {
      window.open(url)
      this.$message({
        type: 'success',
        message: '下载成功'
      })
    },
    handleFileUploadSuccess(res) {
      this.resultsForm.resultsUrl = res
      this.$message({
        type: 'success',
        message: '上传成功'
      })
      this.dialogFormVisible = false
      this.dialogFormVisible = true
    },
    getCurrentDateTime() { // 获取当前时间
      const today = new Date()
      const year = today.getFullYear()
      const month = ('0' + (today.getMonth() + 1)).slice(-2)
      const day = ('0' + today.getDate()).slice(-2)
      const hours = ('0' + today.getHours()).slice(-2)
      const minutes = ('0' + today.getMinutes()).slice(-2)
      const seconds = ('0' + today.getSeconds()).slice(-2)
      return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
    }
  }
}
</script>

<style scoped>
.results-container {
  padding: 20px;
  background: linear-gradient(135deg, #f5f7fa 0%, #e4e8eb 100%);
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 24px;
  padding: 20px 30px;
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border-radius: 12px;
  box-shadow: 0 4px 20px rgba(64, 158, 255, 0.3);
}

.header-content {
  color: white;
}

.page-title {
  margin: 0 0 8px 0;
  font-size: 26px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 12px;
}

.page-title i {
  font-size: 30px;
}

.page-desc {
  margin: 0;
  font-size: 14px;
  opacity: 0.9;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
  background: white;
  border-radius: 12px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.12);
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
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
  font-size: 28px;
  font-weight: 700;
  color: #303133;
  line-height: 1;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-top: 6px;
}

.search-card {
  margin-bottom: 20px;
  border-radius: 12px;
  border: none;
}

.search-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-weight: 600;
  color: #303133;
  padding-bottom: 15px;
  border-bottom: 1px solid #ebeef5;
}

.search-header i:first-child {
  color: #409eff;
  font-size: 18px;
}

.search-header .el-button--text {
  margin-left: auto;
  color: #909399;
}

.search-body {
  padding-top: 18px;
}

.search-form .el-form-item {
  margin-bottom: 0;
}

.search-form .el-input {
  width: 150px;
}

.search-form .el-input__inner {
  border-radius: 20px;
}

.search-form .el-select .el-input__inner {
  border-radius: 20px;
}

.search-buttons {
  margin-left: 10px;
}

.search-buttons .el-button {
  border-radius: 20px;
  padding: 9px 20px;
}

.search-buttons .el-button--primary {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
}

.table-card {
  border-radius: 12px;
  border: none;
}

.table-card ::v-deep .el-card__header {
  padding: 18px 20px;
  border-bottom: 1px solid #ebeef5;
  background: linear-gradient(135deg, #f8f9ff 0%, #f0f2f5 100%);
  border-radius: 12px 12px 0 0;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
  color: #303133;
}

.table-header span {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 16px;
  color: #303133;
}

.table-header i {
  color: #409eff;
  font-size: 18px;
}

.header-actions {
  display: flex;
  gap: 12px;
}

.add-btn {
  border-radius: 24px;
  padding: 12px 24px;
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
  font-weight: 500;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
  transition: all 0.3s ease;
}

.add-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(64, 158, 255, 0.4);
  background: linear-gradient(135deg, #66b1ff 0%, #409eff 100%);
}

.add-btn i {
  margin-right: 6px;
  font-size: 14px;
}

.results-table {
  font-size: 14px;
}

.results-table ::v-deep .el-table__header th {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%) !important;
  color: white;
  font-weight: 600;
  border: none !important;
}

.results-table ::v-deep .el-table__header th:first-child .cell {
  border-radius: 8px 0 0 0;
}

.results-table ::v-deep .el-table__header th:last-child .cell {
  border-radius: 0 8px 0 0;
}

.results-table ::v-deep .el-table__row {
  transition: all 0.3s ease;
}

.results-table ::v-deep .el-table__row:hover {
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.08) 0%, rgba(102, 177, 255, 0.08) 100%) !important;
  transform: scale(1.01);
}

.results-table ::v-deep .el-table__row:hover td {
  background: transparent !important;
}

.index-tag {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border-radius: 50%;
  font-weight: 600;
  color: white;
  font-size: 12px;
}

.result-name {
  display: flex;
  align-items: center;
  gap: 10px;
  font-weight: 500;
}

.result-name i {
  color: #e6a23c;
  font-size: 16px;
}

.name-text {
  cursor: pointer;
  transition: color 0.3s;
}

.name-text:hover {
  color: #409eff;
}

.charge-info {
  display: flex;
  align-items: center;
  gap: 8px;
  justify-content: center;
}

.charge-info .el-avatar {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  font-size: 12px;
}

.charge-name {
  font-weight: 500;
}

.subject-tag {
  padding: 2px 8px;
  background: #ecf5ff;
  color: #409eff;
  border-radius: 10px;
  font-size: 12px;
}

.type-tag {
  display: flex;
  align-items: center;
  gap: 4px;
}

.status-tag {
  display: flex;
  align-items: center;
  gap: 5px;
}

.time-info {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #909399;
  font-size: 13px;
}

.action-buttons {
  display: flex;
  gap: 6px;
  justify-content: center;
}

.action-buttons .el-button {
  transition: all 0.3s ease;
}

.action-buttons .el-button:hover {
  transform: scale(1.1);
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
  justify-content: center;
  margin-top: 24px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
}

.pagination-wrapper ::v-deep .el-pager li {
  border-radius: 50%;
  transition: all 0.3s;
}

.pagination-wrapper ::v-deep .el-pager li:hover {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: white;
}

.pagination-wrapper ::v-deep .el-pager li.active {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: white;
}

.results-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  padding: 20px;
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
  padding: 30px;
}

.results-form .el-divider {
  margin: 24px 0 20px 0;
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
