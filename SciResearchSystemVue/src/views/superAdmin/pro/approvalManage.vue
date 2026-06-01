<template>
  <div class="approval-manage-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-s-check"></i>
        <h2>审核管理</h2>
        <span class="header-subtitle">上级科研管理部门</span>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ projectTotal }}</span>
          <span class="stat-label">待审批</span>
        </div>
        <div class="stat-item stat-pass">
          <span class="stat-value">{{ conclusionTotal }}</span>
          <span class="stat-label">待结题</span>
        </div>
        <div class="stat-item stat-reject">
          <span class="stat-value">{{ extensionTotal }}</span>
          <span class="stat-label">待延期</span>
        </div>
      </div>
    </div>

    <el-card class="main-card">
      <el-tabs v-model="activeTab" type="border-card">
        <!-- 立项审批 -->
        <el-tab-pane label="立项审批" name="projectAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="projectSearch.proName" placeholder="项目名" clearable />
                <el-select v-model="projectSearch.proSchoolId" placeholder="所属学校" filterable clearable>
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
                <el-select v-model="projectSearch.proStatusId" placeholder="项目状态" filterable clearable>
                  <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getProjectAuditList">查询</el-button>
              </el-col>
            </el-row>
          </el-card>
          <el-card>
            <el-table :data="projectList" stripe border v-loading="loading" :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle">
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (projectSearch.pageNo - 1) * projectSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="200" align="center" />
              <el-table-column prop="userName" label="负责人" width="100" align="center" />
              <el-table-column prop="schoolName" label="所属学校" width="150" align="center" />
              <el-table-column prop="proSubject" label="学科" width="100" align="center" />
              <el-table-column prop="statusName" label="状态" width="120" align="center">
                <template slot-scope="scope"><el-tag>{{ scope.row.statusName }}</el-tag></template>
              </el-table-column>
              <el-table-column prop="submitTime" label="提交时间" width="110" align="center" />
              <el-table-column label="操作" width="200" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" @click="viewProjectDetail(scope.row)">查看</el-button>
                  <el-button type="text" style="color: #67C23A;" @click="passProject(scope.row)">通过</el-button>
                  <el-button type="text" style="color: #F56C6C;" @click="rejectProject(scope.row)">驳回</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="projectSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="projectSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="projectTotal"
              class="pagination"
              @size-change="handleProjectSizeChange"
              @current-change="handleProjectCurrentChange"
            />
          </el-card>
        </el-tab-pane>

        <!-- 结题审核 -->
        <el-tab-pane label="结题审核" name="conclusionAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="conclusionSearch.proName" placeholder="项目名" clearable />
                <el-select v-model="conclusionSearch.conclusionStatus" placeholder="结项状态" filterable clearable>
                  <el-option label="已结项" value="已结项" />
                  <el-option label="未结项" value="未结项" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getConclusionList">查询</el-button>
              </el-col>
            </el-row>
          </el-card>
          <el-card>
            <el-table :data="conclusionList" stripe border :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle">
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (conclusionSearch.pageNo - 1) * conclusionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="200" align="center" />
              <el-table-column prop="schoolName" label="所属学校" width="150" align="center" />
              <el-table-column prop="conclusionStatus" label="结项状态" width="100" align="center">
                <template slot-scope="scope">
                  <el-tag :type="scope.row.conclusionStatus === '已结项' ? 'success' : 'info'">{{ scope.row.conclusionStatus }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="conclusionDate" label="结项日期" width="120" align="center" />
              <el-table-column prop="conclusionOpinion" label="结项意见" show-overflow-tooltip align="center" />
              <el-table-column label="操作" width="180" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" @click="viewConclusionDetail(scope.row)">查看</el-button>
                  <el-button v-if="scope.row.conclusionStatus !== '已结项'" type="primary" size="small" @click="openOpinionDialog(scope.row)">添加意见</el-button>
                  <el-button v-if="scope.row.conclusionStatus !== '已结项'" type="success" size="small" @click="finalizeProject(scope.row)">正式结题</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="conclusionSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="conclusionSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="conclusionTotal"
              class="pagination"
              @size-change="handleConclusionSizeChange"
              @current-change="handleConclusionCurrentChange"
            />
          </el-card>
        </el-tab-pane>

        <!-- 延期审核 -->
        <el-tab-pane label="延期审核" name="extensionAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="extensionSearch.proName" placeholder="项目名" clearable />
                <el-input v-model="extensionSearch.userName" placeholder="申请人" clearable />
                <el-select v-model="extensionSearch.statusId" placeholder="审核状态" filterable clearable>
                  <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getExtensionList">查询</el-button>
              </el-col>
            </el-row>
          </el-card>
          <el-card>
            <el-table :data="extensionList" stripe border :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle">
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (extensionSearch.pageNo - 1) * extensionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="180" align="center" />
              <el-table-column prop="userName" label="申请人" width="100" align="center" />
              <el-table-column prop="schoolName" label="所属学院" width="120" align="center" />
              <el-table-column prop="originalEndDate" label="原结束日期" width="110" align="center" />
              <el-table-column prop="newEndDate" label="申请延期至" width="110" align="center" />
              <el-table-column prop="extensionReason" label="延期原因" width="150" show-overflow-tooltip align="center" />
              <el-table-column prop="statusName" label="状态" width="120" align="center">
                <template slot-scope="scope"><el-tag :type="getStatusType(scope.row.extensionStatusId)">{{ scope.row.statusName }}</el-tag></template>
              </el-table-column>
              <el-table-column label="操作" width="150" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button v-if="canSuperiorAudit(scope.row)" type="primary" size="small" @click="openAuditDialog(scope.row)">审核</el-button>
                  <el-button type="text" @click="viewExtensionDetail(scope.row)">查看</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="extensionSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="extensionSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="extensionTotal"
              class="pagination"
              @size-change="handleExtensionSizeChange"
              @current-change="handleExtensionCurrentChange"
            />
          </el-card>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 项目详情弹窗 -->
    <el-dialog :title="dialogTitle" :visible.sync="projectDialogVisible" width="70%" top="5vh">
      <project-detail v-if="projectDialogVisible" :project-id="currentProjectId" />
    </el-dialog>

    <!-- 结题意见弹窗 -->
    <el-dialog title="添加结题意见" :visible.sync="opinionDialogVisible" width="600px">
      <el-form ref="opinionFormRef" :model="opinionForm" :rules="rules" label-width="100px">
        <el-form-item label="项目名称">{{ opinionForm.proName }}</el-form-item>
        <el-form-item label="意见类型" prop="conclusionType">
          <el-select v-model="opinionForm.conclusionType">
            <el-option label="上级意见" value="上级意见" />
            <el-option label="最终意见" value="最终意见" />
          </el-select>
        </el-form-item>
        <el-form-item label="结题结论" prop="conclusionResult">
          <el-radio-group v-model="opinionForm.conclusionResult">
            <el-radio label="优秀">优秀</el-radio>
            <el-radio label="良好">良好</el-radio>
            <el-radio label="合格">合格</el-radio>
            <el-radio label="不合格">不合格</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="结题意见" prop="conclusionOpinion">
          <el-input v-model="opinionForm.conclusionOpinion" type="textarea" :rows="4" placeholder="请输入结题意见" />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="opinionDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitOpinion">提交</el-button>
      </span>
    </el-dialog>

    <!-- 延期审核弹窗 -->
    <el-dialog title="延期审核" :visible.sync="auditDialogVisible" width="500px">
      <el-form ref="auditFormRef" :model="auditForm" :rules="rules" label-width="100px">
        <el-form-item label="审核结果" prop="extensionStatusId">
          <el-radio-group v-model="auditForm.extensionStatusId">
            <el-radio :label="26">通过</el-radio>
            <el-radio :label="27">不通过</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="审核意见" prop="superiorAuditComment">
          <el-input v-model="auditForm.superiorAuditComment" type="textarea" :rows="3" placeholder="请输入审核意见" />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="auditDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitAudit">提交</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import projectApi from '@/api/proManage'
import schoolApi from '@/api/schoolManage'
import statusApi from '@/api/statusManage'
import conclusionApi from '@/api/conclusionManage'

export default {
  name: 'SuperAdminApprovalManage',
  components: {
    ProjectDetail: () => import('@/views/schAdmin/pro/audit.vue')
  },
  data() {
    return {
      activeTab: 'projectAudit',
      schoolList: [],
      statusList: [],
      loading: false,
      projectDialogVisible: false,
      opinionDialogVisible: false,
      auditDialogVisible: false,
      currentProjectId: null,
      dialogTitle: '项目详情',
      projectSearch: { proName: '', proSchoolId: null, proStatusId: null, pageNo: 1, pageSize: 10 },
      projectList: [],
      projectTotal: 0,
      conclusionSearch: { proName: '', conclusionStatus: '', pageNo: 1, pageSize: 10 },
      conclusionList: [],
      conclusionTotal: 0,
      extensionSearch: { proName: '', userName: '', statusId: null, pageNo: 1, pageSize: 10 },
      extensionList: [],
      extensionTotal: 0,
      opinionForm: { proId: null, proName: '', conclusionType: '', conclusionResult: '', conclusionOpinion: '' },
      auditForm: { proId: null, extensionStatusId: null, superiorAuditComment: '' },
      rules: {
        conclusionType: [{ required: true, message: '请选择意见类型', trigger: 'change' }],
        conclusionResult: [{ required: true, message: '请选择结题结论', trigger: 'change' }],
        conclusionOpinion: [{ required: true, message: '请输入结题意见', trigger: 'blur' }],
        extensionStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }]
      }
    }
  },
  created() {
    this.getAllSchool()
    this.getAllStatus()
    this.getProjectAuditList()
    this.getConclusionList()
    this.getExtensionList()
  },
  methods: {
    tableHeaderStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center; background-color: #ecf5ff; color: #409EFF; font-weight: 500;'
    },
    tableCellStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center;'
    },
    getAllSchool() {
      schoolApi.getAllSchool().then(res => { this.schoolList = res.data })
    },
    getAllStatus() {
      statusApi.getAllStatus().then(res => { this.statusList = res.data })
    },
    getProjectAuditList() {
      projectApi.getProAuditList(this.projectSearch).then(res => {
        this.projectList = res.data.records
        this.projectTotal = res.data.total
      })
    },
    handleProjectSizeChange(size) { this.projectSearch.pageSize = size; this.getProjectAuditList() },
    handleProjectCurrentChange(pageNo) { this.projectSearch.pageNo = pageNo; this.getProjectAuditList() },
    getConclusionList() {
      conclusionApi.getConclusionList(this.conclusionSearch).then(res => {
        this.conclusionList = res.data.records
        this.conclusionTotal = res.data.total
      })
    },
    handleConclusionSizeChange(size) { this.conclusionSearch.pageSize = size; this.getConclusionList() },
    handleConclusionCurrentChange(pageNo) { this.conclusionSearch.pageNo = pageNo; this.getConclusionList() },
    getExtensionList() {
      projectApi.getExtensionList(this.extensionSearch).then(res => {
        this.extensionList = res.data.records
        this.extensionTotal = res.data.total
      })
    },
    handleExtensionSizeChange(size) { this.extensionSearch.pageSize = size; this.getExtensionList() },
    handleExtensionCurrentChange(pageNo) { this.extensionSearch.pageNo = pageNo; this.getExtensionList() },
    getStatusType(statusId) {
      const map = { 26: 'success', 27: 'danger' }
      return map[statusId] || 'info'
    },
    canSuperiorAudit(row) {
      return row.extensionStatusId === 25
    },
    viewProjectDetail(row) {
      this.currentProjectId = row.proId
      this.projectDialogVisible = true
    },
    viewConclusionDetail(row) {
      this.currentProjectId = row.proId
      this.projectDialogVisible = true
    },
    viewExtensionDetail(row) {
      this.currentProjectId = row.proId
      this.projectDialogVisible = true
    },
    passProject(row) {
      this.$confirm('确认通过该项目立项?', '提示', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'warning' })
        .then(() => {
          projectApi.passProject(row.proId).then(() => {
            this.$message.success('操作成功')
            this.getProjectAuditList()
          })
        })
    },
    rejectProject(row) {
      this.$prompt('请输入驳回原因', '驳回项目', { confirmButtonText: '确定', cancelButtonText: '取消' })
        .then(({ value }) => {
          projectApi.rejectProject(row.proId, value).then(() => {
            this.$message.success('操作成功')
            this.getProjectAuditList()
          })
        })
    },
    openOpinionDialog(row) {
      this.opinionForm = { proId: row.proId, proName: row.proName, conclusionType: '', conclusionResult: '', conclusionOpinion: '' }
      this.opinionDialogVisible = true
    },
    submitOpinion() {
      this.$refs.opinionFormRef.validate(valid => {
        if (valid) {
          conclusionApi.addOpinion(this.opinionForm).then(() => {
            this.$message.success('提交成功')
            this.opinionDialogVisible = false
            this.getConclusionList()
          })
        }
      })
    },
    finalizeProject(row) {
      this.$confirm('确认正式结题?', '提示', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'warning' })
        .then(() => {
          conclusionApi.finalizeProject(row.proId).then(() => {
            this.$message.success('操作成功')
            this.getConclusionList()
          })
        })
    },
    openAuditDialog(row) {
      this.auditForm = { proId: row.proId, extensionStatusId: null, superiorAuditComment: '' }
      this.auditDialogVisible = true
    },
    submitAudit() {
      this.$refs.auditFormRef.validate(valid => {
        if (valid) {
          projectApi.superiorAudit(this.auditForm).then(() => {
            this.$message.success('提交成功')
            this.auditDialogVisible = false
            this.getExtensionList()
          })
        }
      })
    }
  }
}
</script>

<style scoped>
.approval-manage-container {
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

.header-stats {
  display: flex;
  gap: 20px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 12px 20px;
  border-radius: 8px;
  min-width: 80px;
  transition: transform 0.3s;
  background: #87ceeb;
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #fff;
}

.stat-label {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.9);
  margin-top: 4px;
}

.stat-pending { background: #b0c4de; }
.stat-pass { background: #98d8c8; }
.stat-reject { background: #ffb6b6; }

.main-card {
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
  overflow: hidden;
}

.main-card >>> .el-tabs__header {
  background: #f0f9ff;
  margin: 0;
}

.main-card >>> .el-tabs__item {
  height: 50px;
  line-height: 50px;
  font-size: 14px;
  transition: all 0.3s;
}

.main-card >>> .el-tabs__item:hover {
  color: #409eff;
}

.main-card >>> .el-tabs__item.is-active {
  color: #409eff;
  font-weight: 600;
}

.main-card >>> .el-tabs__nav-wrap::after {
  height: 0;
}

.main-card >>> .el-tabs__content {
  padding: 0;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.el-col { margin-bottom: 10px; }
.el-input, .el-select { margin-right: 10px; width: 180px; }
</style>
