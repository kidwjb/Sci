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
        <el-table-column prop="statusDesc" label="状态" width="200" align="center">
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
              <el-tooltip content="编辑" placement="top" :disabled="!(scope.row.resultsStatusId == 22)">
                <el-button type="primary" icon="el-icon-edit" circle size="mini"
                  :disabled="!(scope.row.resultsStatusId == 22)"
                  @click="openEditDialog(scope.row)" />
              </el-tooltip>
              <el-tooltip content="查看" placement="top">
                <el-button type="info" icon="el-icon-view" circle size="mini"
                  @click="viewResults(scope.row.resultsId)" />
              </el-tooltip>
              <el-tooltip content="删除" placement="top" :disabled="!(scope.row.resultsStatusId == 22)">
                <el-button type="danger" icon="el-icon-delete" circle size="mini"
                  :disabled="!(scope.row.resultsStatusId == 22)"
                  @click="deleteResults(scope.row)" />
              </el-tooltip>
              <el-tooltip content="重新申请" placement="top" :disabled="!(scope.row.resultsStatusId == 25 || scope.row.resultsStatusId == 27)">
                <el-button type="warning" icon="el-icon-refresh-left" circle size="mini"
                  :disabled="!(scope.row.resultsStatusId == 25 || scope.row.resultsStatusId == 27)"
                  @click="openResubmitDialog(scope.row)" />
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
    </el-card><!-- 详情弹窗 -->
      <el-dialog :visible.sync="viewDialogVisible" title="成果详情" width="800px" class="view-dialog" :close-on-click-modal="false" center>
        <div class="view-content">
          <div class="view-header">
            <div class="view-title">
              <i class="el-icon-trophy" />
              <span>{{ viewForm.resultsName || '未命名成果' }}</span>
            </div>
            <el-tag :type="getStatusType(viewForm.resultsStatusId)" effect="dark" size="small" class="view-status-tag">
              <i :class="getStatusIcon(viewForm.resultsStatusId)" /> {{ viewForm.statusDesc }}
            </el-tag>
          </div>

          <div class="view-section">
            <div class="info-row">
              <div class="info-item">
                <span class="info-label"><i class="el-icon-user" /> 负责人</span>
                <span class="info-value">{{ viewForm.resultsChargeName || '-' }}</span>
              </div>
              <div class="info-item">
                <span class="info-label"><i class="el-icon-office-building" /> 所属学院</span>
                <span class="info-value">{{ viewForm.schoolDesc || '-' }}</span>
              </div>
            </div>
            <div class="info-row">
              <div class="info-item">
                <span class="info-label"><i class="el-icon-reading" /> 学科</span>
                <span class="info-value">{{ viewForm.resultsSubject || '-' }}</span>
              </div>
              <div class="info-item">
                <span class="info-label"><i class="el-icon-collection-tag" /> 类别</span>
                <span class="info-value">{{ viewForm.typeDesc || '-' }}</span>
              </div>
            </div>
            <div class="info-row single">
              <div class="info-item">
                <span class="info-label"><i class="el-icon-time" /> 更新时间</span>
                <span class="info-value">{{ viewForm.updateTime || '-' }}</span>
              </div>
            </div>
          </div>

          <div class="view-section">
            <div class="section-title">
              <i class="el-icon-document" /> 成果描述
            </div>
            <div class="view-desc">{{ viewForm.resultsDesc || '暂无描述' }}</div>
          </div>

          <div class="view-section" v-if="viewForm.resultsUrl">
            <div class="section-title">
              <i class="el-icon-paperclip" /> 证明文件
            </div>
            <div class="file-item">
              <i class="el-icon-files" />
              <span class="file-name">{{ getFileName(viewForm.resultsUrl) }}</span>
              <el-button type="primary" size="small" icon="el-icon-download" @click="downloadFile(viewForm.resultsUrl)">下载</el-button>
            </div>
          </div>

          <div class="view-section" v-if="viewForm.auditOpinion">
            <div class="section-title">
              <i class="el-icon-chat-line-round" /> 审核意见
            </div>
            <div class="opinion-box">
              <i class="el-icon-warning" v-if="viewForm.resultsStatusId === 25 || viewForm.resultsStatusId === 27"></i>
              <i class="el-icon-success" v-else></i>
              <span>{{ viewForm.auditOpinion }}</span>
            </div>
          </div>
        </div>
        <div slot="footer" class="dialog-footer">
          <el-button type="primary" icon="el-icon-check" @click="viewDialogVisible = false">确 定</el-button>
        </div>
      </el-dialog>

      <!-- 编辑弹窗 -->
      <el-dialog :visible.sync="editDialogVisible" title="编辑成果" width="850px" class="edit-dialog" :close-on-click-modal="false">
        <el-form :model="editForm" :rules="editRules" ref="editFormRef" label-width="110px" class="edit-form">
          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-info"></i> 基本信息
            </div>
            <el-form-item label="成果名称" prop="resultsName">
              <el-input v-model="editForm.resultsName" placeholder="请输入成果名称（3-30个字符）" maxlength="30" show-word-limit size="small" prefix-icon="el-icon-document"/>
            </el-form-item>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="成果类别" prop="typeId">
                  <el-select v-model="editForm.typeId" placeholder="请选择成果类别" filterable style="width: 100%" size="small">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="成果学科" prop="resultsSubject">
                  <el-input v-model="editForm.resultsSubject" placeholder="请输入成果学科（2-20个字符）" maxlength="20" size="small" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
            </el-row>
          </el-card>

          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-document"></i> 成果详情
            </div>
            <el-form-item label="成果描述" prop="resultsDesc">
              <el-input v-model="editForm.resultsDesc" type="textarea" :rows="4" placeholder="请详细描述成果内容..." maxlength="500" show-word-limit />
            </el-form-item>
          </el-card>

          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-paperclip"></i> 附件信息
            </div>
            <el-form-item label="证明文件">
              <div class="upload-area">
                <el-input v-model="editFileName" style="width: 350px" placeholder="请上传证明文件" readonly />
                <el-upload
                  :action="'http://' + serverIp + ':9999/files/upload'"
                  :show-file-list="false"
                  :on-success="handleEditFileUploadSuccess"
                  accept=".doc,.docx,.pdf,.zip,.rar,.7z"
                  style="display: inline"
                >
                  <el-button type="primary" style="margin-left: 10px;">上传<i class="el-icon-top" /></el-button>
                </el-upload>
                <el-button v-if="editForm.resultsUrl" type="success" style="margin-left: 10px;"
                  @click="downloadFile(editForm.resultsUrl)">下载<i class="el-icon-download" /></el-button>
              </div>
              <div class="upload-tip">支持 Word、PDF、压缩包格式</div>
            </el-form-item>
          </el-card>
        </el-form>
        <div slot="footer" class="dialog-footer">
          <el-button @click="editDialogVisible = false">取消</el-button>
          <el-button type="primary" icon="el-icon-check" @click="submitEdit">提交</el-button>
        </div>
      </el-dialog>

      <!-- 重新申请弹窗 -->
      <el-dialog :visible.sync="resubmitDialogVisible" title="重新申请" width="850px" class="edit-dialog" :close-on-click-modal="false">
        <el-form :model="resubmitForm" :rules="editRules" ref="resubmitFormRef" label-width="110px" class="edit-form">
          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-info"></i> 基本信息
            </div>
            <el-form-item label="成果名称" prop="resultsName">
              <el-input v-model="resubmitForm.resultsName" placeholder="请输入成果名称（3-30个字符）" maxlength="30" show-word-limit size="small" prefix-icon="el-icon-document"/>
            </el-form-item>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="成果类别" prop="typeId">
                  <el-select v-model="resubmitForm.typeId" placeholder="请选择成果类别" filterable style="width: 100%" size="small">
                    <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="成果学科" prop="resultsSubject">
                  <el-input v-model="resubmitForm.resultsSubject" placeholder="请输入成果学科（2-20个字符）" maxlength="20" size="small" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
            </el-row>
          </el-card>

          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-document"></i> 成果详情
            </div>
            <el-form-item label="成果描述" prop="resultsDesc">
              <el-input v-model="resubmitForm.resultsDesc" type="textarea" :rows="4" placeholder="请详细描述成果内容..." maxlength="500" show-word-limit />
            </el-form-item>
          </el-card>

          <el-card class="section-card" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-paperclip"></i> 附件信息
            </div>
            <el-form-item label="证明文件">
              <div class="upload-area">
                <el-input v-model="resubmitFileName" style="width: 350px" placeholder="请上传证明文件" readonly />
                <el-upload
                  :action="'http://' + serverIp + ':9999/files/upload'"
                  :show-file-list="false"
                  :on-success="handleResubmitFileUploadSuccess"
                  accept=".doc,.docx,.pdf,.zip,.rar,.7z"
                  style="display: inline"
                >
                  <el-button type="primary" style="margin-left: 10px;">上传<i class="el-icon-top" /></el-button>
                </el-upload>
                <el-button v-if="resubmitForm.resultsUrl" type="success" style="margin-left: 10px;"
                  @click="downloadFile(resubmitForm.resultsUrl)">下载<i class="el-icon-download" /></el-button>
              </div>
              <div class="upload-tip">支持 Word、PDF、压缩包格式</div>
            </el-form-item>
          </el-card>
        </el-form>
        <div slot="footer" class="dialog-footer">
          <el-button @click="resubmitDialogVisible = false">取消</el-button>
          <el-button type="primary" icon="el-icon-check" @click="submitResubmit">申请</el-button>
        </div>
      </el-dialog>
    </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import resultsApi from '@/api/resultsManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
import { serverIp } from '@/serverConfig'
export default {
  data() {
      return {
        serverIp: serverIp,
        total: 0,
        loading: false,
        draftCount: 0,
        pendingCount: 0,
        approvedCount: 0,
        viewDialogVisible: false,
        viewForm: {},
        editDialogVisible: false,
        editForm: {},
        editFileName: '',
        editRules: {
          resultsName: [
            { required: true, message: '请输入成果名称', trigger: 'blur' },
            { min: 3, max: 30, message: '长度在 3 到 30 个字符', trigger: 'blur' }
          ],
          resultsSubject: [
            { required: true, message: '请输入成果学科', trigger: 'blur' },
            { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
          ],
          typeId: [
            { required: true, message: '请选择成果类别', trigger: 'change' }
          ]
        },
        resubmitDialogVisible: false,
        resubmitForm: {},
        resubmitFileName: '',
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
    },
    viewResults(id) {
      resultsApi.getResultsById(id).then(response => {
        this.viewForm = response.data
        this.viewDialogVisible = true
      }).catch(error => {
        this.$message({
          message: '获取详情失败',
          type: 'error'
        })
      })
    },
    downloadFile(url) {
      window.open(url)
      this.$message({
        type: 'success',
        message: '下载成功'
      })
    },
    resubmit(row) {
      this.$confirm('确定要重新申请该成果吗？', '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        const data = {
          resultsId: row.resultsId,
          resultsStatusId: 23
        }
        resultsApi.updateResults(data).then(response => {
          this.$message({
            message: '重新申请成功',
            type: 'success'
          })
          this.getSciResultsList()
        })
      }).catch(() => {
        this.$message({
          type: 'info',
          message: '已取消重新申请'
        })
      })
    },
    getFileName(url) {
      if (!url) return ''
      return url.substring(url.lastIndexOf('/') + 1)
    },
    openEditDialog(row) {
      this.editForm = Object.assign({}, row)
      this.editFileName = row.resultsUrl ? this.getFileName(row.resultsUrl) : ''
      this.editDialogVisible = true
    },
    handleEditFileUploadSuccess(res) {
      this.editForm.resultsUrl = res
      this.editFileName = this.getFileName(res)
      this.$message({ type: 'success', message: '上传成功' })
    },
    submitEdit() {
      this.$refs.editFormRef.validate((valid) => {
        if (valid) {
          this.editForm.resultsStatusId = 23
          this.editForm.updateTimeString = this.getCurrentDateTime()
          resultsApi.saveResults(this.editForm).then(response => {
            this.$message({ message: '提交成功', type: 'success' })
            this.editDialogVisible = false
            this.getSciResultsList()
          })
        }
      })
    },
    openResubmitDialog(row) {
      this.resubmitForm = Object.assign({}, row)
      this.resubmitFileName = row.resultsUrl ? this.getFileName(row.resultsUrl) : ''
      this.resubmitDialogVisible = true
    },
    handleResubmitFileUploadSuccess(res) {
      this.resubmitForm.resultsUrl = res
      this.resubmitFileName = this.getFileName(res)
      this.$message({ type: 'success', message: '上传成功' })
    },
    submitResubmit() {
      this.$refs.resubmitFormRef.validate((valid) => {
        if (valid) {
          this.resubmitForm.resultsStatusId = 23
          this.resubmitForm.updateTimeString = this.getCurrentDateTime()
          this.resubmitForm.auditOpinion = null
          resultsApi.saveResults(this.resubmitForm).then(response => {
            this.$message({ message: '申请成功', type: 'success' })
            this.resubmitDialogVisible = false
            this.getSciResultsList()
          })
        }
      })
    },
    getCurrentDateTime() {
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

.results-dialog .edit-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.edit-dialog /deep/ .el-dialog {
  margin-top: 50px !important;
  margin-left: 340px;
}

.results-form .el-divider {
  margin: 16px 0;
}

.results-form .el-divider__text {
  background: white;
  color: #606266;
  font-weight: 600;
}

.edit-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 12px 12px 0 0;
}

.edit-dialog /deep/ .el-dialog__title {
  color: white;
  font-weight: 600;
  font-size: 18px;
}

.edit-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: white;
}

.edit-dialog /deep/ .el-dialog__body {
  padding: 20px;
  max-height: 500px;
  overflow-y: auto;
}

.edit-dialog /deep/ .el-dialog__footer {
  padding: 16px 20px;
  border-top: 1px solid #ebeef5;
  text-align: center;
}

.edit-dialog /deep/ .dialog-footer .el-button--primary {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  padding: 10px 30px;
  border-radius: 20px;
}

.edit-dialog /deep/ .dialog-footer .el-button--primary:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
}

.edit-dialog /deep/ .dialog-footer .el-button:not(.el-button--primary) {
  padding: 10px 30px;
  border-radius: 20px;
}

.edit-form /deep/ .el-input__wrapper {
  border-radius: 6px;
}

.edit-form /deep/ .el-textarea__inner {
  border-radius: 6px;
}

.edit-form /deep/ .el-select .el-input__wrapper {
  border-radius: 6px;
}

.section-card {
  margin-bottom: 16px;
  border-radius: 8px;
  border: none;
}

.section-card /deep/ .el-card__header {
  background: linear-gradient(135deg, #ecf5ff 0%, #f0f9ff 100%);
  border-bottom: 1px solid #dcdfe6;
  padding: 12px 20px;
}

.section-header {
  font-size: 14px;
  font-weight: 600;
  color: #409EFF;
  display: flex;
  align-items: center;
}

.section-header i {
  margin-right: 8px;
  font-size: 16px;
}

.upload-area {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
}

.upload-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 8px;
}

.edit-form /deep/ .el-form-item {
  margin-bottom: 18px;
}

.edit-form /deep/ .el-form-item:last-child {
  margin-bottom: 0;
}

.view-desc {
  padding: 14px 16px;
  background: linear-gradient(135deg, #f5f7fa 0%, #ecf5ff 100%);
  border-radius: 8px;
  min-height: 100px;
  white-space: pre-wrap;
  color: #606266;
  line-height: 1.8;
  border-left: 4px solid #409EFF;
}

.opinion-box {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 14px 16px;
  background: linear-gradient(135deg, #fff5f5 0%, #ffeaea 100%);
  border-radius: 8px;
  border-left: 4px solid #f56c6c;
  color: #c45656;
  line-height: 1.8;
}

.opinion-box i {
  font-size: 18px;
  margin-top: 2px;
  color: #f56c6c;
}

.view-dialog {
  border-radius: 12px;
  overflow: hidden;
  margin-left: 90px;
}

.view-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 12px 12px 0 0;
}

.view-dialog /deep/ .el-dialog__title {
  color: white;
  font-weight: 600;
  font-size: 18px;
}

.view-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: white;
}

.view-dialog /deep/ .el-dialog__body {
  padding: 0;
}

.view-dialog /deep/ .el-dialog__footer {
  padding: 16px 20px;
  border-top: 1px solid #ebeef5;
  text-align: center;
}

.view-content {
  padding: 20px;
  max-height: 450px;
  overflow-y: auto;
}

.view-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-bottom: 16px;
  border-bottom: 2px solid #ecf5ff;
  margin-bottom: 16px;
}

.view-title {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
}

.view-title i {
  color: #409EFF;
  font-size: 20px;
}

.view-status-tag {
  margin-left: 12px;
}

.view-section {
  margin-bottom: 20px;
}

.view-section:last-child {
  margin-bottom: 0;
}

.section-title {
  font-size: 14px;
  font-weight: 600;
  color: #409EFF;
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.info-row {
  display: flex;
  gap: 20px;
  margin-bottom: 12px;
}

.info-row.single {
  margin-bottom: 0;
}

.info-item {
  flex: 1;
  background: #f5f7fa;
  padding: 12px 16px;
  border-radius: 8px;
}

.info-label {
  display: block;
  font-size: 12px;
  color: #909399;
  margin-bottom: 6px;
}

.info-label i {
  margin-right: 4px;
}

.info-value {
  display: block;
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.file-item {
  display: flex;
  align-items: center;
  padding: 12px 16px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-radius: 8px;
  border: 1px solid #b3d8fd;
  gap: 10px;
}

.file-item i {
  font-size: 20px;
  color: #409EFF;
}

.file-name {
  flex: 1;
  font-size: 13px;
  color: #606266;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.view-dialog /deep/ .el-dialog__footer .el-button--primary {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  padding: 10px 40px;
  border-radius: 20px;
}

.view-dialog /deep/ .el-dialog__footer .el-button--primary:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
}
</style>
