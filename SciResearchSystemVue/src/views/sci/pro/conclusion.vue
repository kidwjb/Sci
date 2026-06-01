<template>
  <div>
    <!--搜索框-->
    <el-card class="search-card">
      <el-row :gutter="15">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.proName" placeholder="项目名称" clearable class="search-item">
              <template slot="prepend"><i class="el-icon-document"></i></template>
            </el-input>
            <el-select v-model="searchModel.proStatusId" placeholder="项目状态" filterable clearable class="search-item">
              <template slot="prepend"><i class="el-icon-s-order"></i></template>
              <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc" :value="item.statusId" />
            </el-select>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" round @click="getProList">查询</el-button>
          <el-button icon="el-icon-refresh" round @click="resetSearch">重置</el-button>
        </el-col>
      </el-row>
    </el-card>

    <!--项目列表-->
    <el-card class="table-card">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets" /> 结题管理</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="200" show-overflow-tooltip align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="130" align="center" />
        <el-table-column prop="statusDesc" label="项目状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)">{{ scope.row.statusDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="budget" label="项目预算(元)" width="120" align="center">
          <template slot-scope="scope">{{ formatBudget(scope.row.budget) }}</template>
        </el-table-column>
        <el-table-column prop="endDate" label="结束日期" width="120" align="center" />
        <el-table-column label="操作" width="220" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button v-if="canSubmitConclusion(scope.row)" type="success" icon="el-icon-document-checked" size="mini" @click="openConclusionDialog(scope.row)">申请结题</el-button>
            <el-button type="primary" icon="el-icon-view" size="mini" @click="viewConclusion(scope.row.proId)">查看意见</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!--分页-->
    <el-pagination
      :current-page="searchModel.pageNo"
      :page-sizes="[5, 10, 20, 50]"
      :page-size="searchModel.pageSize"
      layout="total, sizes, prev, pager, next, jumper"
      :total="total"
      @size-change="handleSizeChange"
      @current-change="handleCurrentChange"
    />

    <!--申请结题对话框-->
    <el-dialog title="申请结题" :visible.sync="conclusionDialogVisible" width="650px" class="detail-dialog" @close="resetConclusionForm">
      <el-form ref="conclusionFormRef" :model="conclusionForm" :rules="rules" label-width="120px" class="conclusion-form">
        <el-form-item label="项目名称">
          <el-input v-model="conclusionForm.proName" disabled class="disabled-input" />
        </el-form-item>
        <el-form-item label="项目结项书" prop="proEndfileUrl">
          <el-upload
            :action="uploadUrl"
            :headers="{ token: token }"
            :on-success="handleUploadSuccess"
            :before-upload="beforeUpload"
            :show-file-list="true"
            class="upload-demo"
          >
            <el-button size="small" type="primary" icon="el-icon-upload2">上传结项书</el-button>
            <div slot="tip" class="el-upload__tip">支持pdf、word、zip格式，文件大小不超过100MB</div>
          </el-upload>
        </el-form-item>
        <el-form-item label="结题说明">
          <el-input v-model="conclusionForm.conclusionContent" type="textarea" :rows="4" placeholder="请输入项目结题说明，包括研究成果、论文发表、专利获取等情况" maxlength="500" show-word-limit />
        </el-form-item>
        <el-alert title="温馨提示" type="info" :closable="false" show-icon>
          <template slot>
            <p>结题材料包括：论文、结题报告、专利、文献检索报告等</p>
            <p>请确保上传的结项书内容完整、真实有效</p>
          </template>
        </el-alert>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="conclusionDialogVisible = false">取 消</el-button>
        <el-button type="primary" icon="el-icon-check" :loading="submitLoading" @click="submitConclusion">提 交</el-button>
      </div>
    </el-dialog>

    <!--结题意见对话框-->
    <el-dialog title="结题意见" :visible.sync="opinionDialogVisible" width="850px" class="detail-dialog">
      <el-table v-if="opinionList.length > 0" :data="opinionList" stripe border class="pro-table">
        <el-table-column prop="conclusionType" label="意见类型" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="scope.row.conclusionType === '学校审核意见' ? 'success' : 'warning'">{{ scope.row.conclusionType }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="conclusionResult" label="结论" width="100" align="center">
          <template slot-scope="scope">
            <el-tag :type="getResultType(scope.row.conclusionResult)">{{ scope.row.conclusionResult || '待审核' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="conclusionScore" label="评分" width="80" align="center">
          <template slot-scope="scope">{{ scope.row.conclusionScore || '-' }}</template>
        </el-table-column>
        <el-table-column prop="conclusionContent" label="意见内容" min-width="200" show-overflow-tooltip />
        <el-table-column prop="auditorName" label="审核人" width="100" align="center" />
        <el-table-column prop="auditTime" label="审核时间" width="160" align="center" />
      </el-table>
      <el-empty v-else description="暂无结题意见" />
      <div slot="footer" class="dialog-footer">
        <el-button @click="opinionDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import conclusionApi from '@/api/conclusionManage'
import statusApi from '@/api/statusManage'
import { serverIp } from '@/serverConfig'

export default {
  data() {
    return {
      searchModel: {
        proName: '',
        proStatusId: null,
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      statusList: [],
      total: 0,
      conclusionDialogVisible: false,
      opinionDialogVisible: false,
      submitLoading: false,
      conclusionForm: {
        proId: null,
        proName: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId,
        proEndfileUrl: '',
        conclusionContent: ''
      },
      opinionList: [],
      rules: {
        proEndfileUrl: [{ required: true, message: '请上传项目结项书', trigger: 'change' }]
      },
      uploadUrl: `http://${serverIp}/files/upload`,
      token: localStorage.getItem('token')
    }
  },
  mounted() {
    this.getProList()
    this.getStatusList()
  },
  methods: {
    getProList() {
      proApi.getSciProList(this.searchModel).then(res => {
        this.proList = res.data.rows
        this.total = res.data.total
      })
    },
    getStatusList() {
      statusApi.getStatusList().then(res => {
        this.statusList = res.data.filter(s => s.statusType === 'project')
      })
    },
    resetSearch() {
      this.searchModel = {
        proName: '',
        proStatusId: null,
        pageNo: 1,
        pageSize: this.searchModel.pageSize
      }
      this.getProList()
    },
    getStatusType(statusId) {
      const typeMap = {
        10: 'success',
        19: 'warning',
        20: 'info',
        21: 'success',
        22: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getResultType(result) {
      const typeMap = {
        '通过': 'success',
        '不通过': 'danger',
        '优秀': 'success',
        '良好': 'warning',
        '合格': 'info',
        '待审核': 'info'
      }
      return typeMap[result] || 'info'
    },
    formatBudget(value) {
      if (!value) return '-'
      return Number(value).toLocaleString('zh-CN')
    },
    canSubmitConclusion(pro) {
      return pro.proStatusId === 10
    },
    openConclusionDialog(pro) {
      this.conclusionForm.proId = pro.proId
      this.conclusionForm.proName = pro.proName
      this.conclusionDialogVisible = true
    },
    resetConclusionForm() {
      this.conclusionForm = {
        proId: null,
        proName: '',
        userId: this.$store.state.user.userId,
        userSchoolId: this.$store.state.user.userSchoolId,
        proEndfileUrl: '',
        conclusionContent: ''
      }
      this.$refs.conclusionFormRef && this.$refs.conclusionFormRef.resetFields()
    },
    handleUploadSuccess(res) {
      this.conclusionForm.proEndfileUrl = res.data
      this.$refs.conclusionFormRef && this.$refs.conclusionFormRef.validateField('proEndfileUrl')
      this.$message.success('上传成功')
    },
    beforeUpload(file) {
      const isLt100M = file.size / 1024 / 1024 < 100
      if (!isLt100M) {
        this.$message.error('文件大小不能超过100MB')
        return false
      }
      const fileName = file.name.toLowerCase()
      const isAllowed = fileName.endsWith('.pdf') || fileName.endsWith('.doc') || fileName.endsWith('.docx') || fileName.endsWith('.zip')
      if (!isAllowed) {
        this.$message.error('只能上传pdf、word、zip格式的文件')
        return false
      }
    },
    submitConclusion() {
      this.$refs.conclusionFormRef.validate(valid => {
        if (valid) {
          this.submitLoading = true
          proApi.updatePro({
            proId: this.conclusionForm.proId,
            proEndfileUrl: this.conclusionForm.proEndfileUrl,
            proStatusId: 19
          }).then(() => {
            this.$message.success('结题申请提交成功')
            this.conclusionDialogVisible = false
            this.getProList()
          }).finally(() => {
            this.submitLoading = false
          })
        }
      })
    },
    viewConclusion(proId) {
      conclusionApi.getConclusionByProId(proId).then(res => {
        this.opinionList = res.data.rows || []
        this.opinionDialogVisible = true
      })
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.searchModel.pageNo = 1
      this.getProList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getProList()
    }
  }
}
</script>

<style scoped>
.search-card {
  margin-bottom: 15px;
}

.search-inputs {
  display: flex;
  gap: 10px;
  flex-wrap: nowrap;
}

.search-item {
  flex: 1;
  min-width: 150px;
}

.search-item /deep/ .el-input__inner {
  border-radius: 20px;
}

.search-item /deep/ .el-input-group__prepend {
  background-color: #fff;
  border-right: none;
}

.search-card /deep/ .el-col {
  display: flex;
  align-items: center;
}

.search-card /deep/ .el-button {
  margin-left: 5px;
}

.table-card {
  margin-bottom: 15px;
}

.table-card /deep/ .el-card__header {
  padding: 12px 20px;
  background-color: #f5f7fa;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header span:first-child {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 8px;
  color: #409eff;
}

.total-count {
  font-size: 13px;
  color: #909399;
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

.conclusion-form /deep/ .el-textarea__inner {
  border-radius: 8px;
}

.upload-demo /deep/ .el-upload__tip {
  margin-top: 8px;
  color: #909399;
}

.disabled-input /deep/ .el-input__inner {
  background-color: #f5f7fa;
  color: #606266;
}

.detail-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 15px 20px;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff;
  font-size: 16px;
  font-weight: 600;
}

.detail-dialog /deep/ .el-dialog__close {
  color: #fff;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
}

.dialog-footer {
  text-align: right;
}

.dialog-footer /deep/ .el-button {
  padding: 9px 20px;
}

.el-alert {
  margin-top: 15px;
}

.el-alert /deep/ p {
  margin: 5px 0;
  font-size: 13px;
}
</style>
