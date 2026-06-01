<template>
  <div class="defense-container">
    <el-card class="search-card">
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称" style="margin-right: 35px;">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-search" style="width: 260px;" />
        </el-form-item>
        <el-form-item label="学校" style="margin-right: 35px;">
          <el-select v-model="searchModel.schoolId" placeholder="请选择学校" clearable filterable style="width: 260px;">
            <el-option v-for="school in schoolList" :key="school.schoolId" :label="school.schoolName" :value="school.schoolId" />
          </el-select>
        </el-form-item>
        <el-form-item label="答辩状态" style="margin-right: 35px;">
          <el-select v-model="searchModel.defenseStatus" placeholder="请选择状态" clearable style="width: 260px;">
            <el-option label="待发布" value="pending" />
            <el-option label="已发布" value="published" />
            <el-option label="已完成" value="completed" />
          </el-select>
        </el-form-item>
      </el-form>
      <el-form :inline="true" :model="searchModel" class="search-form" style="margin-top: 10px;">
        <el-form-item label="答辩日期" style="margin-right: 35px;">
          <el-date-picker v-model="searchModel.defenseDate" type="date" placeholder="选择日期" value-format="yyyy-MM-dd" clearable style="width: 260px;" />
        </el-form-item>
        <el-form-item style="width: 400px; margin-right: 40px;"></el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" @click="getDefenseList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-data-analysis"></i> 答辩安排管理</span>
        <div>
          <el-button type="primary" icon="el-icon-plus"><span style="color: #fff;">发布答辩通知</span></el-button>
          <el-button type="success" icon="el-icon-download"><span style="color: #fff;">导出数据</span></el-button>
        </div>
      </div>

      <el-table :data="defenseList" stripe border v-loading="loading">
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
            <el-button type="text" size="small" icon="el-icon-view" @click="viewDetail(scope.row)"><span style="color: #fff;">查看</span></el-button>
            <el-button type="text" size="small" icon="el-icon-edit" @click="editDefense(scope.row)"><span style="color: #fff;">编辑</span></el-button>
            <el-button type="text" size="small" icon="el-icon-document-checked" @click="openResultDialog(scope.row)"><span style="color: #fff;">录入结果</span></el-button>
            <el-button type="text" size="small" icon="el-icon-message" @click="sendNotification(scope.row)"><span style="color: #fff;">通知</span></el-button>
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
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}
.search-row {
  margin-bottom: 15px;
  align-items: center;
}
.search-row:last-child {
  margin-bottom: 0;
}
.search-label {
  display: inline-block;
  width: 70px;
  text-align: right;
  margin-right: 10px;
  color: #606266;
  font-size: 14px;
}
.search-row /deep/ .el-select,
.search-row /deep/ .el-date-editor {
  width: calc(100% - 80px);
}
.search-row /deep/ .el-input {
  width: 100%;
}
.button-group {
  display: flex;
  gap: 10px;
}

.table-header { display: flex; justify-content: space-between; align-items: center; }
.table-header span { font-size: 15px; font-weight: 600; color: #303133; }
.table-header i { margin-right: 6px; color: #409eff; }
.table-header div { display: flex; gap: 10px; }
.pagination { margin-top: 15px; text-align: right; }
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
.text-muted { color: #909399; }
.result-form { margin-top: 15px; }
.detail-card { margin-bottom: 15px; }
</style>
