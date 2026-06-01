<template>
  <div>
    <el-card>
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
            <el-table :data="projectList" stripe>
              <el-table-column label="序号" width="60">
                <template slot-scope="scope">{{ (projectSearch.pageNo - 1) * projectSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="200" />
              <el-table-column prop="userName" label="负责人" width="100" />
              <el-table-column prop="schoolName" label="所属学校" width="150" />
              <el-table-column prop="proSubject" label="学科" width="100" />
              <el-table-column prop="statusName" label="状态" width="120">
                <template slot-scope="scope"><el-tag>{{ scope.row.statusName }}</el-tag></template>
              </el-table-column>
              <el-table-column prop="submitTime" label="提交时间" width="110" />
              <el-table-column label="操作" width="200">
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
            <el-table :data="conclusionList" stripe>
              <el-table-column label="序号" width="60">
                <template slot-scope="scope">{{ (conclusionSearch.pageNo - 1) * conclusionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="200" />
              <el-table-column prop="schoolName" label="所属学校" width="150" />
              <el-table-column prop="conclusionStatus" label="结项状态" width="100">
                <template slot-scope="scope">
                  <el-tag :type="scope.row.conclusionStatus === '已结项' ? 'success' : 'info'">{{ scope.row.conclusionStatus }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="conclusionDate" label="结项日期" width="120" />
              <el-table-column prop="conclusionOpinion" label="结项意见" show-overflow-tooltip />
              <el-table-column label="操作" width="180">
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
            <el-table :data="extensionList" stripe>
              <el-table-column label="序号" width="60">
                <template slot-scope="scope">{{ (extensionSearch.pageNo - 1) * extensionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" width="180" />
              <el-table-column prop="userName" label="申请人" width="100" />
              <el-table-column prop="schoolName" label="所属学院" width="120" />
              <el-table-column prop="originalEndDate" label="原结束日期" width="110" />
              <el-table-column prop="newEndDate" label="申请延期至" width="110" />
              <el-table-column prop="extensionReason" label="延期原因" width="150" show-overflow-tooltip />
              <el-table-column prop="statusName" label="状态" width="120">
                <template slot-scope="scope"><el-tag :type="getStatusType(scope.row.extensionStatusId)">{{ scope.row.statusName }}</el-tag></template>
              </el-table-column>
              <el-table-column label="操作" width="150">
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
.el-col { margin-bottom: 10px; }
.el-input, .el-select { margin-right: 10px; width: 180px; }
</style>
