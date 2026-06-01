<template>
  <div class="defense-manage-container">
    <el-card class="search-card">
      <div class="search-header">
        <i class="el-icon-filter"></i>
        <span>筛选查询</span>
      </div>
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-office-building" />
        </el-form-item>
        <el-form-item label="答辩日期">
          <el-date-picker v-model="searchModel.defenseDate" type="date" placeholder="选择答辩日期" value-format="yyyy-MM-dd" clearable />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" @click="getDefenseList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-data-analysis"></i> 答辩管理列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="defenseList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="defenseDate" label="答辩日期" width="120" align="center">
          <template slot-scope="scope">
            <span class="date-text">
              <i class="el-icon-calendar"></i> {{ scope.row.defenseDate }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseTime" label="答辩时间" width="100" align="center">
          <template slot-scope="scope">
            <span class="time-text">
              <i class="el-icon-time"></i> {{ scope.row.defenseTime }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseLocation" label="答辩地点" width="150" align="center">
          <template slot-scope="scope">
            <span class="location-text">
              <i class="el-icon-location"></i> {{ scope.row.defenseLocation }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseCommittee" label="答辩委员会" min-width="180" show-overflow-tooltip align="center">
          <template slot-scope="scope">
            <el-tooltip :content="scope.row.defenseCommittee" placement="top">
              <span class="committee-text">{{ scope.row.defenseCommittee }}</span>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column label="答辩状态" width="110" align="center">
          <template slot-scope="scope">
            <el-tag :type="getDefenseStatusType(scope.row)" size="small" effect="plain">
              {{ getDefenseStatus(scope.row) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="primary" size="small" icon="el-icon-edit" @click="openResultDialog(scope.row)">录入结果</el-button>
            <el-button type="info" size="small" icon="el-icon-view" @click="viewDefenseDetail(scope.row)">查看详情</el-button>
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

    <el-dialog title="录入答辩结果" :visible.sync="resultDialogVisible" width="700px" class="result-dialog" :close-on-click-modal="false">
      <el-card class="project-info-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-info"></i>
          <span>答辩项目信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ resultForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="答辩时间">{{ resultForm.defenseDate }} {{ resultForm.defenseTime }}</el-descriptions-item>
          <el-descriptions-item label="答辩地点">{{ resultForm.defenseLocation }}</el-descriptions-item>
          <el-descriptions-item label="答辩委员会">{{ resultForm.defenseCommittee }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="result-form-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-document-checked"></i>
          <span>答辩结果</span>
        </div>
        <el-form ref="resultFormRef" :model="resultForm" :rules="resultRules" label-width="100px">
          <el-form-item label="答辩结论" prop="defenseResult">
            <el-radio-group v-model="resultForm.defenseResult">
              <el-radio label="通过">
                <span class="result-label pass"><i class="el-icon-circle-check"></i> 通过</span>
              </el-radio>
              <el-radio label="不通过">
                <span class="result-label fail"><i class="el-icon-circle-close"></i> 不通过</span>
              </el-radio>
              <el-radio label="优秀">
                <span class="result-label excellent"><i class="el-icon-medal"></i> 优秀</span>
              </el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="答辩评分" prop="defenseScore">
            <el-input-number v-model="resultForm.defenseScore" :min="0" :max="100" :step="1" size="medium" />
            <span class="score-hint">（0-100分）</span>
          </el-form-item>
          <el-form-item label="答辩纪要" prop="defenseSummary">
            <el-input v-model="resultForm.defenseSummary" type="textarea" :rows="4" placeholder="请输入答辩纪要，包括专家评审意见、建议等..." maxlength="1000" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="resultDialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitResult">提交结果</el-button>
      </div>
    </el-dialog>

    <el-dialog title="答辩详情" :visible.sync="detailDialogVisible" width="800px" class="detail-dialog">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-document"></i>
          <span>答辩基本信息</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ defenseDetail.proName }}</el-descriptions-item>
          <el-descriptions-item label="答辩日期">{{ defenseDetail.defenseDate }}</el-descriptions-item>
          <el-descriptions-item label="答辩时间">{{ defenseDetail.defenseTime }}</el-descriptions-item>
          <el-descriptions-item label="答辩地点">{{ defenseDetail.defenseLocation }}</el-descriptions-item>
          <el-descriptions-item label="发布人">{{ defenseDetail.publisherName }}</el-descriptions-item>
          <el-descriptions-item label="发布时间">{{ formatTime(defenseDetail.publishTime) }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-user-solid"></i>
          <span>答辩委员会</span>
        </div>
        <div class="committee-list">
          <el-tag v-for="(member, index) in parseCommittee(defenseDetail.defenseCommittee)" :key="index" type="info" effect="plain" class="committee-tag">
            {{ member }}
          </el-tag>
        </div>
      </el-card>

      <el-card v-if="defenseDetail.defenseNotice" class="detail-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-warning-outline"></i>
          <span>答辩须知</span>
        </div>
        <div class="notice-content">{{ defenseDetail.defenseNotice }}</div>
      </el-card>

      <el-card v-if="defenseDetail.defenseResult" class="detail-card result-card" shadow="hover">
        <div slot="header" class="card-header">
          <i class="el-icon-circle-check"></i>
          <span>答辩结果</span>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="答辩结论">
            <el-tag :type="getResultTagType(defenseDetail.defenseResult)" size="small">{{ defenseDetail.defenseResult }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="答辩评分">
            <span class="score-value">{{ defenseDetail.defenseScore || 0 }} 分</span>
          </el-descriptions-item>
          <el-descriptions-item label="答辩纪要" :span="2">{{ defenseDetail.defenseSummary || '暂无' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
    </el-dialog>
  </div>
</template>

<script>
import defenseApi from '@/api/defenseManage'

export default {
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        defenseDate: '',
        pageNo: 1,
        pageSize: 10
      },
      defenseList: [],
      total: 0,
      resultDialogVisible: false,
      detailDialogVisible: false,
      resultForm: {
        defenseId: null,
        proName: '',
        defenseDate: '',
        defenseTime: '',
        defenseLocation: '',
        defenseCommittee: '',
        defenseResult: '通过',
        defenseScore: 0,
        defenseSummary: ''
      },
      defenseDetail: {},
      resultRules: {
        defenseResult: [{ required: true, message: '请选择答辩结论', trigger: 'change' }],
        defenseScore: [{ required: true, message: '请输入答辩评分', trigger: 'blur' }],
        defenseSummary: [{ required: true, message: '请输入答辩纪要', trigger: 'blur' }]
      }
    }
  },
  mounted() {
    this.getDefenseList()
  },
  methods: {
    getDefenseList() {
      this.loading = true
      defenseApi.getDefenseList(this.searchModel).then(res => {
        this.defenseList = res.data.rows
        this.total = res.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    resetSearch() {
      this.searchModel.proName = ''
      this.searchModel.defenseDate = ''
      this.searchModel.pageNo = 1
      this.getDefenseList()
    },
    formatTime(time) {
      if (!time) return '-'
      return time.substring(0, 16)
    },
    parseCommittee(committee) {
      if (!committee) return []
      return committee.split(/[,，]/).filter(item => item.trim())
    },
    getDefenseStatus(row) {
      if (row.defenseResult) return '已完成'
      if (!row.defenseDate) return '待安排'
      const today = new Date()
      today.setHours(0, 0, 0, 0)
      const defenseDate = new Date(row.defenseDate)
      defenseDate.setHours(0, 0, 0, 0)
      if (defenseDate > today) return '待答辩'
      if (defenseDate.getTime() === today.getTime()) return '今日答辩'
      return '待录入'
    },
    getDefenseStatusType(row) {
      const status = this.getDefenseStatus(row)
      const typeMap = {
        '待安排': 'info',
        '待答辩': 'warning',
        '今日答辩': 'danger',
        '待录入': 'warning',
        '已完成': 'success'
      }
      return typeMap[status] || 'info'
    },
    getResultTagType(result) {
      const typeMap = {
        '通过': 'success',
        '优秀': 'warning',
        '不通过': 'danger'
      }
      return typeMap[result] || 'info'
    },
    openResultDialog(row) {
      this.resultForm.defenseId = row.defenseId
      this.resultForm.proName = row.proName
      this.resultForm.defenseDate = row.defenseDate
      this.resultForm.defenseTime = row.defenseTime
      this.resultForm.defenseLocation = row.defenseLocation
      this.resultForm.defenseCommittee = row.defenseCommittee
      this.resultForm.defenseResult = row.defenseResult || '通过'
      this.resultForm.defenseScore = row.defenseScore || 0
      this.resultForm.defenseSummary = row.defenseSummary || ''
      this.resultDialogVisible = true
    },
    viewDefenseDetail(row) {
      this.defenseDetail = { ...row }
      this.detailDialogVisible = true
    },
    submitResult() {
      this.$refs.resultFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交...' })
          defenseApi.addDefenseResult({
            defenseId: this.resultForm.defenseId,
            defenseResult: this.resultForm.defenseResult,
            defenseScore: this.resultForm.defenseScore,
            defenseSummary: this.resultForm.defenseSummary
          }).then(() => {
            loading.close()
            this.$message.success('答辩结果录入成功')
            this.resultDialogVisible = false
            this.getDefenseList()
          }).catch(() => {
            loading.close()
          })
        }
      })
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getDefenseList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getDefenseList()
    }
  }
}
</script>

<style scoped>
.defense-manage-container {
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
  color: #909399;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.date-text,
.time-text,
.location-text {
  color: #606266;
}

.date-text i,
.time-text i,
.location-text i {
  margin-right: 4px;
  color: #409eff;
}

.committee-text {
  color: #606266;
  font-size: 13px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.result-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  color: #fff;
  padding: 15px 20px;
}

.result-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.result-dialog >>> .el-dialog__close {
  color: #fff;
}

.detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #909399 0%, #a6a9ad 100%);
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

.project-info-card,
.result-form-card,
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

.result-label {
  font-size: 14px;
  padding: 2px 8px;
}

.result-label i {
  margin-right: 4px;
}

.result-label.pass {
  color: #67c23a;
}

.result-label.fail {
  color: #f56c6c;
}

.result-label.excellent {
  color: #e6a23c;
}

.score-hint {
  margin-left: 10px;
  color: #909399;
  font-size: 13px;
}

.dialog-footer {
  text-align: right;
}

.committee-list {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.committee-tag {
  margin: 0;
}

.notice-content {
  padding: 12px;
  background: #f0f9eb;
  border-radius: 4px;
  line-height: 1.6;
  color: #606266;
}

.result-card {
  background: #f0f9eb;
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
  background-color: #f5f7fa;
}
</style>
