<template>
  <div class="conclusion-manage-container">
    <el-card class="search-card">
      <div class="search-header">
        <i class="el-icon-filter"></i>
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
        <span><i class="el-icon-document-copy"></i> 结题管理列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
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
        <el-table-column prop="statusDesc" label="项目状态" width="130" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="plain">
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="280" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button v-if="canAddOpinion(scope.row)" type="primary" size="small" icon="el-icon-edit" @click="openOpinionDialog(scope.row)">添加意见</el-button>
            <el-button type="info" size="small" icon="el-icon-view" @click="viewConclusion(scope.row.proId)">查看意见</el-button>
            <el-button v-if="canFinalize(scope.row)" type="success" size="small" icon="el-icon-circle-check" @click="finalizeProject(scope.row)">正式结题</el-button>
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

    <el-dialog title="添加结题意见" :visible.sync="opinionDialogVisible" width="750px" class="opinion-dialog" :close-on-click-modal="false">
      <el-card class="project-info-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>项目基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ opinionForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="项目负责人">{{ opinionForm.proChargeName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ opinionForm.schoolDesc }}</el-descriptions-item>
          <el-descriptions-item label="项目预算">¥ {{ opinionForm.budget | formatMoney }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="opinion-form-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-edit-outline"></i>
          <span>意见信息</span>
        </div>
        <el-form ref="opinionFormRef" :model="opinionForm" :rules="rules" label-width="100px">
          <el-form-item label="意见类型" prop="conclusionType">
            <el-radio-group v-model="opinionForm.conclusionType">
              <el-radio label="上级意见">
                <span class="radio-label"><i class="el-icon-s-check"></i> 上级意见</span>
              </el-radio>
              <el-radio label="最终意见">
                <span class="radio-label"><i class="el-icon-s-flag"></i> 最终意见</span>
              </el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="结题结论" prop="conclusionResult">
            <el-radio-group v-model="opinionForm.conclusionResult">
              <el-radio label="优秀">
                <span class="result-label excellent"><i class="el-icon-star-on"></i> 优秀</span>
              </el-radio>
              <el-radio label="良好">
                <span class="result-label good"><i class="el-icon-like"></i> 良好</span>
              </el-radio>
              <el-radio label="合格">
                <span class="result-label pass"><i class="el-icon-circle-check"></i> 合格</span>
              </el-radio>
              <el-radio label="不合格">
                <span class="result-label fail"><i class="el-icon-circle-close"></i> 不合格</span>
              </el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="结题评分" prop="conclusionScore">
            <el-input-number v-model="opinionForm.conclusionScore" :min="0" :max="100" :step="1" size="medium" />
            <span class="score-hint">（0-100分）</span>
          </el-form-item>
          <el-form-item label="意见内容" prop="conclusionContent">
            <el-input v-model="opinionForm.conclusionContent" type="textarea" :rows="4" placeholder="请输入详细的结题意见..." maxlength="500" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="opinionDialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitOpinion">提交意见</el-button>
      </div>
    </el-dialog>

    <el-dialog title="结题意见记录" :visible.sync="listDialogVisible" width="900px" class="list-dialog">
      <div class="opinion-timeline" v-if="opinionList.length > 0">
        <el-timeline>
          <el-timeline-item v-for="(item, index) in opinionList" :key="index" :timestamp="item.auditTime" placement="top" :type="getOpinionType(item.conclusionResult)">
            <el-card shadow="hover">
              <el-descriptions :column="3" border size="small">
                <el-descriptions-item label="意见类型">
                  <el-tag size="small" :type="item.conclusionType === '最终意见' ? 'success' : 'primary'">{{ item.conclusionType }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="审核结论">
                  <el-tag :type="getResultTagType(item.conclusionResult)" size="small">{{ item.conclusionResult || '待定' }}</el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="评分">
                  <span class="score-value">{{ item.conclusionScore || 0 }} 分</span>
                </el-descriptions-item>
              </el-descriptions>
              <div class="opinion-content" v-if="item.conclusionContent">
                <strong><i class="el-icon-document"></i> 意见内容：</strong>{{ item.conclusionContent }}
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
      opinionDialogVisible: false,
      listDialogVisible: false,
      opinionForm: {
        proId: null,
        proName: '',
        proChargeName: '',
        schoolDesc: '',
        budget: 0,
        userId: this.$store.state.user.userId,
        conclusionType: '上级意见',
        conclusionResult: '合格',
        conclusionScore: 0,
        conclusionContent: ''
      },
      opinionList: [],
      rules: {
        conclusionType: [{ required: true, message: '请选择意见类型', trigger: 'change' }],
        conclusionResult: [{ required: true, message: '请选择结题结论', trigger: 'change' }],
        conclusionContent: [{ required: true, message: '请输入意见内容', trigger: 'blur' }]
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
        this.statusList = res.data.filter(s => s.statusType === 'project')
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
        23: 'info',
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
    getResultTagType(result) {
      const typeMap = {
        '优秀': 'success',
        '良好': '',
        '合格': 'warning',
        '不合格': 'danger'
      }
      return typeMap[result] || 'info'
    },
    canAddOpinion(pro) {
      return pro.proStatusId === 20 || pro.proStatusId === 21
    },
    canFinalize(pro) {
      return pro.proStatusId === 21
    },
    openOpinionDialog(pro) {
      this.opinionForm.proId = pro.proId
      this.opinionForm.proName = pro.proName
      this.opinionForm.proChargeName = pro.proChargeName
      this.opinionForm.schoolDesc = pro.schoolDesc
      this.opinionForm.budget = pro.budget
      this.opinionForm.conclusionType = '上级意见'
      this.opinionForm.conclusionResult = '合格'
      this.opinionForm.conclusionScore = 0
      this.opinionForm.conclusionContent = ''
      this.opinionDialogVisible = true
    },
    submitOpinion() {
      this.$refs.opinionFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交意见...' })
          conclusionApi.addConclusion(this.opinionForm).then(() => {
            loading.close()
            this.$message.success('意见添加成功')
            this.opinionDialogVisible = false
            this.getProList()
          }).catch(() => {
            loading.close()
          })
        }
      })
    },
    finalizeProject(pro) {
      this.$confirm('确定正式结题该项目？结题后项目状态将变更为"已结题"。', '结题确认', {
        confirmButtonText: '确定结题',
        cancelButtonText: '取消',
        type: 'success',
        iconClass: 'el-icon-success'
      }).then(() => {
        proApi.updatePro({ proId: pro.proId, proStatusId: 24 }).then(() => {
          this.$message.success('项目已正式结题')
          this.getProList()
        })
      })
    },
    viewConclusion(proId) {
      conclusionApi.getConclusionByProId(proId).then(res => {
        this.opinionList = res.data.rows || []
        this.listDialogVisible = true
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
.conclusion-manage-container {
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
  color: #67c23a;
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

.pagination {
  margin-top: 20px;
  text-align: right;
}

.opinion-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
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

.project-info-card {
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

.opinion-form-card {
  border-radius: 8px;
}

.radio-label {
  font-size: 14px;
  padding-left: 5px;
}

.radio-label i {
  margin-right: 4px;
}

.result-label {
  font-size: 14px;
  padding: 2px 8px;
}

.result-label i {
  margin-right: 4px;
}

.result-label.excellent {
  color: #67c23a;
}

.result-label.good {
  color: #409eff;
}

.result-label.pass {
  color: #e6a23c;
}

.result-label.fail {
  color: #f56c6c;
}

.score-hint {
  margin-left: 10px;
  color: #909399;
  font-size: 13px;
}

.dialog-footer {
  text-align: right;
}

.list-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  color: #fff;
  padding: 15px 20px;
}

.list-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.list-dialog >>> .el-dialog__close {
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

.opinion-content i {
  margin-right: 5px;
  color: #409eff;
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
