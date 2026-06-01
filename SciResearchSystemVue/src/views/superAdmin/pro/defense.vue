<template>
  <div class="defense-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-data-analysis"></i>
        <h2>答辩管理</h2>
        <span class="header-subtitle">上级科研管理部门</span>
      </div>
    </div>

    <el-card class="main-card">
      <div class="tab-content">
        <div class="search-section">
          <el-collapse>
            <el-collapse-item title="高级筛选" name="search">
              <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
                <el-row :gutter="20" style="margin-bottom: 5px;">
                  <el-col :span="8">
                    <el-form-item label="项目名称" class="form-item">
                      <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small" style="width: 225px;" />
                    </el-form-item>
                  </el-col>
                  <el-col :span="8">
                    <el-form-item label="学校" class="form-item">
                      <el-select v-model="searchModel.schoolId" placeholder="请选择学校" clearable filterable size="small" style="width: 225px;">
                        <el-option v-for="school in schoolList" :key="school.schoolId" :label="school.schoolName" :value="school.schoolId" />
                      </el-select>
                    </el-form-item>
                  </el-col>
                  <el-col :span="8">
                    <el-form-item label="答辩状态" class="form-item">
                      <el-select v-model="searchModel.defenseStatus" placeholder="请选择状态" clearable size="small" style="width: 225px;">
                        <el-option label="待发布" value="pending" />
                        <el-option label="已发布" value="published" />
                        <el-option label="已完成" value="completed" />
                      </el-select>
                    </el-form-item>
                  </el-col>
                </el-row>
                <el-row :gutter="20">
                  <el-col :span="8">
                    <el-form-item label="答辩日期" class="form-item">
                      <el-date-picker v-model="searchModel.defenseDate" type="date" placeholder="选择日期" value-format="yyyy-MM-dd" clearable size="small" style="width: 225px;" />
                    </el-form-item>
                  </el-col>
                  <el-col :span="16" style="text-align: right; padding-right: 25px;">
                    <el-form-item class="form-item" style="display: inline-block;">
                      <el-button type="primary" icon="el-icon-search" size="small" style="margin-right: 30px; padding: 10px 20px;" @click="getDefenseList">查询</el-button>
                      <el-button icon="el-icon-refresh" size="small" style="padding: 10px 20px;" @click="resetSearch">重置</el-button>
                    </el-form-item>
                  </el-col>
                </el-row>
              </el-form>
            </el-collapse-item>
          </el-collapse>
        </div>

        <div class="table-section">
          <div class="table-toolbar">
            <span class="table-title"><i class="el-icon-document"></i> 答辩安排列表</span>
            <div class="toolbar-actions">
              <el-button type="primary" icon="el-icon-plus" size="small" @click="openPublishDialog">发布答辩通知</el-button>
              <el-button type="success" icon="el-icon-download" size="small" @click="exportDefenseList">导出数据</el-button>
            </div>
          </div>

          <el-table :data="defenseList" stripe border v-loading="loading" :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="schoolName" label="所属学校" width="150" align="center" />
        <el-table-column prop="proLeader" label="项目负责人" width="100" align="center" />
        <el-table-column prop="defenseDate" label="答辩日期" width="120" align="center">
          <template slot-scope="scope">
            <span v-if="scope.row.defenseDate"><i class="el-icon-calendar"></i> {{ scope.row.defenseDate }}</span>
            <el-tag v-else type="warning" size="small">待定</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="defenseTime" label="答辩时间" width="100" align="center">
          <template slot-scope="scope">
            <span v-if="scope.row.defenseTime">{{ scope.row.defenseTime }}</span>
            <el-tag v-else type="info" size="small">待定</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="defenseLocation" label="答辩地点" width="150" align="center">
          <template slot-scope="scope">
            <span v-if="scope.row.defenseLocation"><i class="el-icon-location"></i> {{ scope.row.defenseLocation }}</span>
            <el-tag v-else type="info" size="small">待定</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="答辩状态" width="110" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row)" size="small" effect="dark">
              {{ getStatusText(scope.row) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="答辩结果" width="100" align="center">
          <template slot-scope="scope">
            <el-tag v-if="scope.row.defenseResult" :type="getResultType(scope.row.defenseResult)">{{ scope.row.defenseResult }}</el-tag>
            <span v-else class="text-muted">待答辩</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="240" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" size="small" icon="el-icon-view" @click="viewDetail(scope.row)">查看</el-button>
                  <el-button type="text" size="small" icon="el-icon-edit" @click="editDefense(scope.row)">编辑</el-button>
                  <el-button type="text" size="small" icon="el-icon-document-checked" @click="openResultDialog(scope.row)">录入结果</el-button>
                  <el-button type="text" size="small" icon="el-icon-message" @click="sendNotification(scope.row)">通知</el-button>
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
          </div>
        </div>
      </el-card>

    <el-dialog :title="dialogTitle" :visible.sync="dialogVisible" width="700px" :close-on-click-modal="false" class="defense-dialog">
      <el-form ref="defenseFormRef" :model="defenseForm" :rules="defenseRules" label-width="110px">
        <el-form-item label="选择项目" prop="proId">
          <el-select v-model="defenseForm.proId" placeholder="请选择项目" filterable @change="onProjectChange">
            <el-option v-for="pro in projectList" :key="pro.proId" :label="pro.proName" :value="pro.proId">
              <span>{{ pro.proName }}</span>
              <span class="option-sub">负责人: {{ pro.proChargeName }}</span>
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="项目负责人">{{ defenseForm.proLeader || '-' }}</el-form-item>
        <el-form-item label="所属学校">{{ defenseForm.schoolName || '-' }}</el-form-item>
        <el-divider content-position="left">答辩安排</el-divider>
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="答辩日期" prop="defenseDate">
              <el-date-picker v-model="defenseForm.defenseDate" type="date" placeholder="选择答辩日期" value-format="yyyy-MM-dd" style="width: 100%;" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="答辩时间" prop="defenseTime">
              <el-time-picker v-model="defenseForm.defenseTime" placeholder="选择答辩时间" format="HH:mm" value-format="HH:mm" style="width: 100%;" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="答辩地点" prop="defenseLocation">
          <el-input v-model="defenseForm.defenseLocation" placeholder="请输入答辩地点" />
        </el-form-item>
        <el-form-item label="答辩时长">
          <el-input-number v-model="defenseForm.defenseDuration" :min="10" :max="120" :step="10" /> 分钟
        </el-form-item>
        <el-form-item label="答辩委员会" prop="defenseCommittee">
          <el-input v-model="defenseForm.defenseCommittee" type="textarea" :rows="2" placeholder="请输入答辩委员会成员，用逗号分隔" />
        </el-form-item>
        <el-form-item label="答辩须知">
          <el-input v-model="defenseForm.defenseNotice" type="textarea" :rows="3" placeholder="请输入答辩须知，如准备材料、注意事项等" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitDefense">保存</el-button>
      </div>
    </el-dialog>

    <el-dialog title="录入答辩结果" :visible.sync="resultDialogVisible" width="600px" :close-on-click-modal="false">
      <el-card class="info-card" shadow="hover">
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ resultForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="答辩时间">{{ resultForm.defenseDate }} {{ resultForm.defenseTime }}</el-descriptions-item>
          <el-descriptions-item label="答辩地点">{{ resultForm.defenseLocation }}</el-descriptions-item>
          <el-descriptions-item label="答辩委员会">{{ resultForm.defenseCommittee }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
      <el-form ref="resultFormRef" :model="resultForm" :rules="resultRules" label-width="100px" class="result-form">
        <el-form-item label="答辩结论" prop="defenseResult">
          <el-radio-group v-model="resultForm.defenseResult">
            <el-radio label="优秀"><span class="result-label excellent"><i class="el-icon-medal"></i> 优秀</span></el-radio>
            <el-radio label="通过"><span class="result-label pass"><i class="el-icon-circle-check"></i> 通过</span></el-radio>
            <el-radio label="不通过"><span class="result-label fail"><i class="el-icon-circle-close"></i> 不通过</span></el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="答辩评分" prop="defenseScore">
          <el-input-number v-model="resultForm.defenseScore" :min="0" :max="100" :step="1" />
          <span class="score-hint">（0-100分）</span>
        </el-form-item>
        <el-form-item label="答辩纪要" prop="defenseSummary">
          <el-input v-model="resultForm.defenseSummary" type="textarea" :rows="4" placeholder="请输入答辩纪要，包括专家评审意见、建议等..." maxlength="1000" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="resultDialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitResult">提交结果</el-button>
      </div>
    </el-dialog>

    <el-dialog title="答辩详情" :visible.sync="detailDialogVisible" width="750px">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-document"></i> 基本信息</div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称" :span="2">{{ detailForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="项目负责人">{{ detailForm.proLeader }}</el-descriptions-item>
          <el-descriptions-item label="所属学校">{{ detailForm.schoolName }}</el-descriptions-item>
          <el-descriptions-item label="答辩日期">{{ detailForm.defenseDate || '待定' }}</el-descriptions-item>
          <el-descriptions-item label="答辩时间">{{ detailForm.defenseTime || '待定' }}</el-descriptions-item>
          <el-descriptions-item label="答辩地点">{{ detailForm.defenseLocation || '待定' }}</el-descriptions-item>
          <el-descriptions-item label="答辩时长">{{ detailForm.defenseDuration ? detailForm.defenseDuration + '分钟' : '-' }}</el-descriptions-item>
          <el-descriptions-item label="答辩状态">
            <el-tag :type="getStatusType(detailForm)" size="small">{{ getStatusText(detailForm) }}</el-tag>
          </el-descriptions-item>
        </el-descriptions>
      </el-card>
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-user-solid"></i> 答辩委员会</div>
        <div class="committee-list" v-if="detailForm.defenseCommittee">
          <el-tag v-for="(member, index) in parseCommittee(detailForm.defenseCommittee)" :key="index" type="info" effect="plain">{{ member }}</el-tag>
        </div>
        <span v-else class="text-muted">暂无</span>
      </el-card>
      <el-card v-if="detailForm.defenseNotice" class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-warning-outline"></i> 答辩须知</div>
        <div class="notice-content">{{ detailForm.defenseNotice }}</div>
      </el-card>
      <el-card v-if="detailForm.defenseResult" class="detail-card result-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-circle-check"></i> 答辩结果</div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="答辩结论">
            <el-tag :type="getResultType(detailForm.defenseResult)" size="small">{{ detailForm.defenseResult }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="答辩评分">{{ detailForm.defenseScore || 0 }} 分</el-descriptions-item>
          <el-descriptions-item label="答辩纪要" :span="2">{{ detailForm.defenseSummary || '暂无' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
      <div slot="footer"><el-button @click="detailDialogVisible = false">关闭</el-button></div>
    </el-dialog>
  </div>
</template>

<script>
import defenseApi from '@/api/defenseManage'
import schoolApi from '@/api/schoolManage'
import proManageApi from '@/api/proManage'

export default {
  name: 'SuperAdminProDefense',
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        schoolId: '',
        defenseDate: '',
        defenseStatus: '',
        pageNo: 1,
        pageSize: 10
      },
      defenseList: [],
      schoolList: [],
      projectList: [],
      total: 0,
      dialogVisible: false,
      dialogTitle: '发布答辩通知',
      defenseForm: {
        proId: '',
        proName: '',
        proLeader: '',
        schoolName: '',
        defenseDate: '',
        defenseTime: '',
        defenseLocation: '',
        defenseDuration: 30,
        defenseCommittee: '',
        defenseNotice: ''
      },
      defenseRules: {
        proId: [{ required: true, message: '请选择项目', trigger: 'change' }],
        defenseDate: [{ required: true, message: '请选择答辩日期', trigger: 'change' }],
        defenseTime: [{ required: true, message: '请选择答辩时间', trigger: 'change' }],
        defenseLocation: [{ required: true, message: '请输入答辩地点', trigger: 'blur' }]
      },
      resultDialogVisible: false,
      resultForm: {
        defenseId: '',
        proName: '',
        defenseDate: '',
        defenseTime: '',
        defenseLocation: '',
        defenseCommittee: '',
        defenseResult: '',
        defenseScore: 0,
        defenseSummary: ''
      },
      resultRules: {
        defenseResult: [{ required: true, message: '请选择答辩结论', trigger: 'change' }]
      },
      detailDialogVisible: false,
      detailForm: {},
      currentDefenseId: null
    }
  },
  created() {
    this.getDefenseList()
    this.getSchoolList()
    this.getProjectList()
  },
  methods: {
    tableHeaderStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center; background-color: #ecf5ff; color: #409EFF; font-weight: 500;'
    },
    tableCellStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center;'
    },
    getDefenseList() {
      this.loading = true
      defenseApi.getDefenseList(this.searchModel).then(res => {
        this.defenseList = res.data.records
        this.total = res.data.total
        this.loading = false
      }).catch(() => { this.loading = false })
    },
    getSchoolList() {
      schoolApi.getSchoolList().then(res => { this.schoolList = res.data })
    },
    getProjectList() {
      proManageApi.getSciProList({ pageNo: 1, pageSize: 1000 }).then(res => { this.projectList = res.data.rows })
    },
    resetSearch() {
      this.searchModel = { proName: '', schoolId: '', defenseDate: '', defenseStatus: '', pageNo: 1, pageSize: 10 }
      this.getDefenseList()
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getDefenseList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getDefenseList()
    },
    getStatusType(row) {
      if (row.defenseResult) return 'success'
      if (row.defenseDate && row.defenseTime) return 'warning'
      return 'info'
    },
    getStatusText(row) {
      if (row.defenseResult) return '已完成'
      if (row.defenseDate && row.defenseTime) return '已发布'
      return '待发布'
    },
    getResultType(result) {
      const typeMap = { '优秀': 'success', '通过': 'warning', '不通过': 'danger' }
      return typeMap[result] || 'info'
    },
    parseCommittee(committee) {
      if (!committee) return []
      return committee.split(/[,，;；]/).filter(item => item.trim())
    },
    openPublishDialog() {
      this.dialogTitle = '发布答辩通知'
      this.defenseForm = { proId: '', proName: '', proLeader: '', schoolName: '', defenseDate: '', defenseTime: '', defenseLocation: '', defenseDuration: 30, defenseCommittee: '', defenseNotice: '' }
      this.currentDefenseId = null
      this.dialogVisible = true
    },
    onProjectChange(proId) {
      const pro = this.projectList.find(p => p.proId === proId)
      if (pro) {
        this.defenseForm.proLeader = pro.proChargeName
        this.defenseForm.schoolName = pro.schoolDesc
      }
    },
    submitDefense() {
      this.$refs.defenseFormRef.validate(valid => {
        if (!valid) return
        const action = this.currentDefenseId ? defenseApi.updateDefense : defenseApi.addDefense
        const data = { ...this.defenseForm }
        if (this.currentDefenseId) data.defenseId = this.currentDefenseId
        action(data).then(() => {
          this.$message.success('保存成功')
          this.dialogVisible = false
          this.getDefenseList()
        })
      })
    },
    editDefense(row) {
      this.dialogTitle = '编辑答辩安排'
      this.defenseForm = { ...row }
      this.currentDefenseId = row.defenseId
      this.dialogVisible = true
    },
    viewDetail(row) {
      this.detailForm = { ...row }
      this.detailDialogVisible = true
    },
    openResultDialog(row) {
      this.resultForm = {
        defenseId: row.defenseId,
        proName: row.proName,
        defenseDate: row.defenseDate,
        defenseTime: row.defenseTime,
        defenseLocation: row.defenseLocation,
        defenseCommittee: row.defenseCommittee,
        defenseResult: row.defenseResult || '',
        defenseScore: row.defenseScore || 0,
        defenseSummary: row.defenseSummary || ''
      }
      this.resultDialogVisible = true
    },
    submitResult() {
      this.$refs.resultFormRef.validate(valid => {
        if (!valid) return
        defenseApi.addDefenseResult(this.resultForm).then(() => {
          this.$message.success('答辩结果录入成功')
          this.resultDialogVisible = false
          this.getDefenseList()
        })
      })
    },
    sendNotification(row) {
      this.$confirm('确认向项目负责人发送答辩通知?', '发送通知', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'info'
      }).then(() => {
        this.$message.success('通知已发送')
      }).catch(() => {})
    },
    exportDefenseList() {
      this.$message.info('正在导出数据...')
    }
  }
}
</script>

<style scoped>
.defense-container {
  padding: 20px;
  background: #e8f4fd;
  min-height: calc(100vh - 84px);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: #fff;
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

.header-subtitle {
  padding: 4px 12px;
  background: #409eff;
  border-radius: 20px;
  font-size: 12px;
  color: #fff;
}

.main-card {
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
  overflow: hidden;
}

.tab-content {
  padding: 15px;
  background: #fff;
}

.search-section {
  margin-bottom: 5px;
}

.search-form {
  padding: 5px;
}

.search-form >>> .el-collapse-item__header {
  font-size: 15px;
  font-weight: 600;
  color: #409eff;
  padding-left: 5px;
}

.search-form >>> .el-collapse-item__wrap {
  border-top: none;
}

.search-form >>> .el-collapse-item__content {
  padding: 5px 5px 0 5px;
}

.form-item {
  width: 100%;
}

.button-group {
  text-align: right;
}

.table-section {
  margin-top: 20px;
}

.table-toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.table-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.table-title i {
  margin-right: 8px;
  color: #667eea;
}

.toolbar-actions {
  display: flex;
  gap: 10px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.text-muted { color: #909399; }

.option-sub { color: #909399; font-size: 12px; margin-left: 10px; }
.info-card { margin-bottom: 15px; }
.card-header { font-size: 14px; font-weight: 600; }
.card-header i { margin-right: 6px; color: #409eff; }
.committee-list { display: flex; flex-wrap: wrap; gap: 8px; }
.notice-content { color: #606266; line-height: 1.6; }
.result-label.excellent { color: #67c23a; }
.result-label.pass { color: #e6a23c; }
.result-label.fail { color: #f56c6c; }
.result-label i { margin-right: 4px; }
.score-hint { color: #909399; margin-left: 10px; font-size: 12px; }
.result-form { margin-top: 15px; }
.detail-card { margin-bottom: 15px; }
</style>
