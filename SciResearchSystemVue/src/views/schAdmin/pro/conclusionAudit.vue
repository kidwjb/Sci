<template>
  <div class="conclusion-audit-container">
    <el-card class="search-card">
      <div class="search-header">
        <i class="el-icon-search"></i>
        <span>筛选查询</span>
      </div>
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-office-building" />
        </el-form-item>
        <el-form-item label="项目状态">
          <el-select v-model="searchModel.proStatusId" placeholder="请选择项目状态" filterable clearable>
            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" @click="getProList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-document-checked"></i> 结题审核列表</span>
        <span class="total-count">共 {{ total }} 条待审核项目</span>
      </div>
      <el-table :data="proList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="proChargeName" label="项目负责人" width="100" align="center" />
        <el-table-column prop="schoolDesc" label="所属学院" width="120" align="center" />
        <el-table-column prop="budget" label="项目预算(元)" width="120" align="center">
          <template slot-scope="scope">
            <span class="budget-text">{{ scope.row.budget | formatMoney }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="statusDesc" label="项目状态" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small">
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="结题材料" width="120" align="center">
          <template slot-scope="scope">
            <el-button v-if="scope.row.proEndfileUrl" type="text" size="small" @click="viewMaterials(scope.row)">
              <i class="el-icon-paperclip"></i> 查看材料
            </el-button>
            <span v-else class="no-material">暂无材料</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="220" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button v-if="canAudit(scope.row)" type="primary" size="small" icon="el-icon-edit" @click="openAuditDialog(scope.row)">审核</el-button>
            <el-button type="info" size="small" icon="el-icon-view" @click="viewOpinion(scope.row.proId)">查看意见</el-button>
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

    <el-dialog title="项目结题审核" :visible.sync="auditDialogVisible" width="800px" class="audit-dialog" :close-on-click-modal="false">
      <el-card class="project-info-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>项目基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ auditForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="项目负责人">{{ auditForm.proChargeName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ auditForm.schoolDesc }}</el-descriptions-item>
          <el-descriptions-item label="项目预算">¥ {{ auditForm.budget | formatMoney }}</el-descriptions-item>
        </el-descriptions>
        <div class="material-section" v-if="auditForm.proEndfileUrl">
          <el-link type="primary" :href="auditForm.proEndfileUrl" target="_blank">
            <i class="el-icon-paperclip"></i> 点击查看结项书
          </el-link>
        </div>
      </el-card>

      <el-card class="audit-form-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-edit-outline"></i>
          <span>审核信息</span>
        </div>
        <el-form ref="auditFormRef" :model="auditForm" :rules="rules" label-width="100px">
          <el-form-item label="审核结果" prop="proStatusId">
            <el-radio-group v-model="auditForm.proStatusId" class="audit-result-group">
              <el-radio :label="20">
                <span class="radio-label pass"><i class="el-icon-circle-check"></i> 提交答辩</span>
              </el-radio>
              <el-radio :label="22">
                <span class="radio-label reject"><i class="el-icon-circle-close"></i> 审核不通过</span>
              </el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="结题评分" prop="conclusionScore">
            <el-input-number v-model="auditForm.conclusionScore" :min="0" :max="100" :step="1" size="medium" />
            <span class="score-hint">（0-100分）</span>
          </el-form-item>
          <el-form-item label="审核意见" prop="conclusionContent">
            <el-input v-model="auditForm.conclusionContent" type="textarea" :rows="4" placeholder="请输入详细的审核意见..." maxlength="500" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
    </el-dialog>

    <el-dialog title="结题意见记录" :visible.sync="opinionDialogVisible" width="900px" class="opinion-dialog">
      <div class="opinion-timeline" v-if="opinionList.length > 0">
        <el-timeline>
          <el-timeline-item v-for="(item, index) in opinionList" :key="index" :timestamp="item.auditTime" placement="top" :type="getOpinionType(item.conclusionResult)">
            <el-card shadow="hover">
              <el-descriptions :column="3" size="small">
                <el-descriptions-item label="意见类型">
                  <el-tag size="small">{{ item.conclusionType }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="审核结论">
                  <el-tag :type="getOpinionTagType(item.conclusionResult)" size="small">{{ item.conclusionResult || '待定' }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="评分">
                  <span class="score-value">{{ item.conclusionScore || 0 }} 分</span>
                </el-descriptions-item>
              </el-descriptions>
              <div class="opinion-content" v-if="item.conclusionContent">
                <strong>意见内容：</strong>{{ item.conclusionContent }}
              </div>
              <div class="auditor-info">
                <i class="el-icon-user"></i> 审核人：{{ item.auditorName || '系统' }}
              </div>
            </el-card>
          </el-timeline-item>
        </el-timeline>
      </div>
      <el-empty v-else description="暂无审核意见记录" />
    </el-dialog>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import conclusionApi from '@/api/conclusionManage'
import statusApi from '@/api/statusManage'

export default {
  filters: {
    formatMoney(value) {
      if (!value) return '0.00'
      return Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2 })
    }
  },
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        proStatusId: null,
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      statusList: [],
      total: 0,
      auditDialogVisible: false,
      opinionDialogVisible: false,
      auditForm: {
        proId: null,
        proName: '',
        proChargeName: '',
        schoolDesc: '',
        budget: 0,
        proEndfileUrl: '',
        proStatusId: 20,
        conclusionContent: '',
        conclusionScore: 0,
        userId: this.$store.state.user.userId
      },
      opinionList: [],
      rules: {
        proStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }],
        conclusionContent: [{ required: true, message: '请输入审核意见', trigger: 'blur' }]
      }
    }
  },
  mounted() {
    this.getProList()
    this.getStatusList()
  },
  methods: {
    getProList() {
      this.loading = true
      proApi.getProAuditList(this.searchModel).then(res => {
        this.proList = res.data.rows
        this.total = res.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    getStatusList() {
      statusApi.getStatusList().then(res => {
        this.statusList = res.data.filter(s => s.statusType === 'project' && s.statusName.includes('结题'))
      })
    },
    resetSearch() {
      this.searchModel.proName = ''
      this.searchModel.proStatusId = null
      this.searchModel.pageNo = 1
      this.getProList()
    },
    getStatusType(statusId) {
      const typeMap = {
        19: 'warning',
        20: 'primary',
        21: 'success',
        22: 'danger',
        24: 'success'
      }
      return typeMap[statusId] || 'info'
    },
    getOpinionType(result) {
      const typeMap = {
        '优秀': 'success',
        '良好': 'primary',
        '合格': 'warning',
        '不合格': 'danger'
      }
      return typeMap[result] || 'info'
    },
    getOpinionTagType(result) {
      const typeMap = {
        '优秀': 'success',
        '良好': '',
        '合格': 'warning',
        '不合格': 'danger'
      }
      return typeMap[result] || 'info'
    },
    canAudit(pro) {
      return pro.proStatusId === 19
    },
    openAuditDialog(pro) {
      this.auditForm.proId = pro.proId
      this.auditForm.proName = pro.proName
      this.auditForm.proChargeName = pro.proChargeName
      this.auditForm.schoolDesc = pro.schoolDesc
      this.auditForm.budget = pro.budget
      this.auditForm.proEndfileUrl = pro.proEndfileUrl
      this.auditForm.proStatusId = 20
      this.auditForm.conclusionContent = ''
      this.auditForm.conclusionScore = 0
      this.auditDialogVisible = true
    },
    viewMaterials(pro) {
      if (pro.proEndfileUrl) {
        window.open(pro.proEndfileUrl, '_blank')
      }
    },
    submitAudit() {
      this.$refs.auditFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交审核...' })
          proApi.updatePro({ proId: this.auditForm.proId, proStatusId: this.auditForm.proStatusId }).then(() => {
            conclusionApi.addConclusion({
              proId: this.auditForm.proId,
              userId: this.auditForm.userId,
              userSchoolId: this.$store.state.user.userSchoolId,
              conclusionType: '学校意见',
              conclusionContent: this.auditForm.conclusionContent,
              conclusionScore: this.auditForm.conclusionScore,
              auditorId: this.$store.state.user.userId
            }).then(() => {
              loading.close()
              this.$message.success('审核成功')
              this.auditDialogVisible = false
              this.getProList()
            }).catch(() => {
              loading.close()
            })
          }).catch(() => {
            loading.close()
          })
        }
      })
    },
    viewOpinion(proId) {
      conclusionApi.getConclusionByProId(proId).then(res => {
        this.opinionList = res.data.rows || []
        this.opinionDialogVisible = true
      })
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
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
.conclusion-audit-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 8px;
}

.search-header {
  font-size: 16px;
  font-weight: 600;
  color: #409eff;
  margin-bottom: 20px;
  padding-bottom: 10px;
  border-bottom: 1px solid #ebeef5;
}

.search-header i {
  margin-right: 8px;
}

.search-form {
  margin-top: 10px;
}

.search-form >>> .el-form-item {
  margin-bottom: 0;
}

.search-form >>> .el-input {
  width: 220px;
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
  color: #409eff;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.budget-text {
  color: #e6a23c;
  font-weight: 500;
}

.no-material {
  color: #c0c4cc;
  font-size: 12px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.audit-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
  padding: 15px 20px;
}

.audit-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.audit-dialog >>> .el-dialog__close {
  color: #fff;
}

.project-info-card {
  margin-bottom: 20px;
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

.material-section {
  margin-top: 15px;
  padding: 12px;
  background: #f0f9eb;
  border-radius: 4px;
  border: 1px solid #e1f3d8;
}

.material-section i {
  margin-right: 5px;
}

.audit-form-card {
  border-radius: 8px;
}

.audit-result-group >>> .el-radio {
  margin-right: 30px;
}

.radio-label {
  font-size: 15px;
  padding-left: 5px;
}

.radio-label.pass {
  color: #67c23a;
}

.radio-label.reject {
  color: #f56c6c;
}

.radio-label i {
  margin-right: 5px;
}

.score-hint {
  margin-left: 10px;
  color: #909399;
  font-size: 13px;
}

.opinion-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  color: #fff;
  padding: 15px 20px;
}

.opinion-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.opinion-dialog >>> .el-dialog__close {
  color: #fff;
}

.opinion-timeline {
  padding: 20px;
}

.opinion-content {
  margin-top: 15px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 4px;
  line-height: 1.6;
  color: #606266;
}

.auditor-info {
  margin-top: 10px;
  color: #909399;
  font-size: 13px;
}

.auditor-info i {
  margin-right: 5px;
}

.score-value {
  color: #e6a23c;
  font-weight: 600;
  font-size: 16px;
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
