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
                    <el-form-item label="学院" class="form-item">
                      <el-select v-model="searchModel.schoolId" placeholder="请选择学院" clearable filterable size="small" style="width: 225px;">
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
        <el-table-column prop="schoolName" label="所属学院" width="150" align="center" />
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
        <el-table-column label="操作" width="200" align="center" fixed="right">
                <template slot-scope="scope">
                  <!-- 待发布：显示 发布、删除 -->
                  <template v-if="getStatusText(scope.row) === '待发布'">
                    <el-button type="text" size="small" icon="el-icon-position" @click="publishDefense(scope.row)">发布</el-button>
                    <el-button type="text" size="small" icon="el-icon-delete" style="color:#f56c6c" @click="deleteDefense(scope.row)">删除</el-button>
                  </template>
                  <!-- 已发布/已完成：显示 编辑、评判、删除 -->
                  <template v-else>
                    <el-button type="text" size="small" icon="el-icon-edit" @click="editDefense(scope.row)">编辑</el-button>
                    <el-button type="text" size="small" icon="el-icon-document-checked" @click="openResultDialog(scope.row)">评判</el-button>
                    <el-button type="text" size="small" icon="el-icon-delete" style="color:#f56c6c" @click="deleteDefense(scope.row)">删除</el-button>
                  </template>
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
        <el-form-item label="所属学院">{{ defenseForm.schoolName || '-' }}</el-form-item>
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
        <el-form-item label="答辩委员会" prop="defenseCommittee">
          <el-select v-model="defenseForm.defenseCommittee" multiple filterable placeholder="请选择答辩委员会" style="width: 100%;">
            <el-option label="专家组A" value="专家组A" />
            <el-option label="专家组B" value="专家组B" />
            <el-option label="专家组C" value="专家组C" />
            <el-option label="专家组D" value="专家组D" />
            <el-option label="专家组E" value="专家组E" />
          </el-select>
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
        <el-form-item label="答辩评价" prop="defenseComment">
          <el-input v-model="resultForm.defenseComment" type="textarea" :rows="4" placeholder="请输入答辩评价意见" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="resultDialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitResult">提交结果</el-button>
      </div>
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
        defenseCommittee: [],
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
        defenseComment: ''
      },
      resultRules: {
        defenseResult: [{ required: true, message: '请选择答辩结论', trigger: 'change' }]
      },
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
      schoolApi.getAllSchoolList().then(res => {
        this.schoolList = res.data.filter(s => s.schoolName !== '学校')
      })
    },
    getProjectList() {
      proManageApi.getProList({ pageNo: 1, pageSize: 1000 }).then(res => { this.projectList = res.data.rows })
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
      this.defenseForm = { proId: '', proName: '', proLeader: '', schoolName: '', defenseDate: '', defenseTime: '', defenseLocation: '', defenseCommittee: [], defenseNotice: '' }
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
        // 多选数组转逗号分隔字符串
        if (Array.isArray(data.defenseCommittee)) {
          data.defenseCommittee = data.defenseCommittee.join(',')
        }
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
      const formData = { ...row }
      // 后端返回的committee是字符串，需要解析为数组
      if (formData.defenseCommittee && typeof formData.defenseCommittee === 'string') {
        formData.defenseCommittee = formData.defenseCommittee.split(/[,，;；]/).filter(s => s.trim())
      } else {
        formData.defenseCommittee = []
      }
      this.defenseForm = formData
      this.currentDefenseId = row.defenseId
      this.dialogVisible = true
    },
    publishDefense(row) {
      this.dialogTitle = '发布答辩通知'
      const formData = { ...row }
      if (formData.defenseCommittee && typeof formData.defenseCommittee === 'string') {
        formData.defenseCommittee = formData.defenseCommittee.split(/[,，;；]/).filter(s => s.trim())
      } else {
        formData.defenseCommittee = []
      }
      this.defenseForm = formData
      this.currentDefenseId = row.defenseId
      this.dialogVisible = true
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
        defenseComment: row.defenseComment || ''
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
    deleteDefense(row) {
      this.$confirm(`确定要删除项目【${row.proName}】的答辩安排吗？此操作不可恢复。`, '删除确认', {
        confirmButtonText: '确定删除',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        defenseApi.deleteDefense(row.defenseId).then(() => {
          this.$message.success('删除成功')
          this.getDefenseList()
        })
      }).catch(() => {})
    },
    exportDefenseList() {
      this.$message.info('正在导出数据，请稍候...')
      defenseApi.exportDefenseExcel(this.searchModel).then(res => {
        const blob = new Blob([res.data], { type: 'application/vnd.ms-excel' })
        const url = window.URL.createObjectURL(blob)
        const link = document.createElement('a')
        link.href = url
        link.download = '答辩安排表.xlsx'
        link.click()
        window.URL.revokeObjectURL(url)
        this.$message.success('导出成功')
      }).catch(() => {
        this.$message.error('导出失败，请重试')
      })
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
.result-form { margin-top: 15px; }
</style>
