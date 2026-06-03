<template>
  <div class="pro-list-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-suitcase-1"></i> 科研项目管理</h2>
        <p class="subtitle">查看和管理您的科研项目</p>
      </div>
    </div>

    <!-- 搜索区域 -->
    <el-card class="search-card" shadow="hover">
      <el-collapse>
        <el-collapse-item title="高级筛选" name="search">
          <el-form :inline="true" :model="searchModel" label-width="90px" class="search-form">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="项目名称" class="form-item">
                  <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable size="small"
                            style="width: 100%;" prefix-icon="el-icon-document"/>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="项目状态" class="form-item">
                  <el-select v-model="searchModel.proStatusId" placeholder="请选择" filterable clearable size="small"
                             style="width: 100%;">
                    <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusDesc"
                               :value="item.statusId"/>
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="所属院校" class="form-item">
                  <el-select v-model="searchModel.proSchoolId" placeholder="请选择" filterable clearable size="small"
                             style="width: 100%;">
                    <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolDesc"
                               :value="item.schoolId"/>
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="学科分类" class="form-item">
                  <el-input v-model="searchModel.proSubject" placeholder="请输入学科" clearable size="small"
                            style="width: 100%;" prefix-icon="el-icon-reading"/>
                </el-form-item>
              </el-col>
              <el-col :span="16" class="button-col">
                <el-form-item class="button-item">
                  <el-button type="primary" icon="el-icon-search" size="small" @click="getSciProList">查询</el-button>
                  <el-button icon="el-icon-refresh" size="small" @click="resetSearch">重置</el-button>
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-collapse-item>
      </el-collapse>
    </el-card>

    <!-- 项目列表 -->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-tickets"></i> 项目列表</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="proList" stripe border highlight-current-row class="pro-table" v-loading="loading"
                element-loading-text="加载中...">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">
            {{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}
          </template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="200" show-overflow-tooltip align="center"/>
        <el-table-column prop="proChargeName" label="负责人" width="100" align="center"/>
        <el-table-column prop="schoolDesc" label="所属学院" min-width="150" align="center" show-overflow-tooltip/>
        <el-table-column prop="proSubject" label="学科分类" width="120" align="center"/>
        <el-table-column prop="statusDesc" label="项目状态" width="200" align="center">
          <template slot-scope="scope">
            <el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="dark">
              <i :class="getStatusIcon(scope.row.proStatusId)"></i>
              {{ scope.row.statusDesc }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="budget" label="预算(元)" width="120" align="center">
          <template slot-scope="scope">
            <span class="budget-value">{{ formatBudget(scope.row.budget) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" align="center" fixed="right">
          <template slot-scope="scope">
            <template v-if="scope.row.proStatusId === 1">
              <el-button type="text" size="small" icon="el-icon-edit" class="edit-btn"
                         @click="continueEdit(scope.row.proId)">录入
              </el-button>
              <el-divider direction="vertical"/>
              <el-button type="text" size="small" icon="el-icon-delete" class="delete-btn"
                         @click="deleteProject(scope.row.proId)">删除
              </el-button>
              <el-divider direction="vertical"/>
            </template>
            <el-button type="text" size="small" icon="el-icon-view" @click="openDetailUI(scope.row.proId)">查看
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 分页组件 -->
    <div class="pagination-wrapper">
      <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5, 10, 20, 50]" :page-size="searchModel.pageSize"
                     layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange"
                     @current-change="handleCurrentChange" background/>
      <!-- 项目详情对话框 -->
      <el-dialog :title="'项目详情 - ' + proForm.proName" :visible.sync="dialogDetailVisible"
                 :close-on-click-modal="false"
                 width="900px" class="detail-dialog" @close="clearDetailForm">
        <div class="detail-content">
          <!-- 基本信息卡片 -->
          <el-card class="detail-card" shadow="hover">
            <div slot="header" class="card-header-custom">
              <i class="el-icon-info"></i>
              <span>基本信息</span>
            </div>
            <el-row :gutter="20">
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                  <div class="info-value">{{ proForm.proChargeName }}</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-office-building"></i> 所属单位</div>
                  <div class="info-value">{{ proForm.schoolDesc }}</div>
                </div>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                  <div class="info-value">{{ proForm.proSubject }}</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                  <div class="info-value budget">{{ formatBudget(proForm.budget) }} 元</div>
                </div>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-s-order"></i> 项目状态</div>
                  <div class="info-value">
                    <el-tag :type="getStatusType(proForm.proStatusId)" size="small">{{ proForm.statusDesc }}</el-tag>
                  </div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-date"></i> 更新时间</div>
                  <div class="info-value">{{ proForm.updateTime }}</div>
                </div>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="12">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                  <div class="info-value">{{ proForm.members || '暂无' }}</div>
                </div>
              </el-col>
            </el-row>
          </el-card>

          <!-- 项目详情卡片 -->
          <el-card class="detail-card" shadow="hover">
            <div slot="header" class="card-header-custom">
              <i class="el-icon-document"></i>
              <span>项目详情</span>
            </div>
            <div class="detail-section">
              <div class="detail-title"><i class="el-icon-target"></i> 预期目标</div>
              <div class="detail-content-text">{{ proForm.purpose || '暂无' }}</div>
            </div>
            <el-divider></el-divider>
            <div class="detail-section">
              <div class="detail-title"><i class="el-icon-trophy"></i> 预期结果</div>
              <div class="detail-content-text">{{ proForm.expectedResult || '暂无' }}</div>
            </div>
            <el-divider></el-divider>
            <div class="detail-section">
              <div class="detail-title"><i class="el-icon-data-analysis"></i> 方案分析</div>
              <div class="detail-content-text">{{ proForm.schemeAnalysis || '暂无' }}</div>
            </div>
          </el-card>

          <!-- 文件下载卡片 -->
          <el-card class="detail-card" shadow="hover">
            <div slot="header" class="card-header-custom">
              <i class="el-icon-folder-opened"></i>
              <span>项目文件</span>
            </div>
            <el-row :gutter="20">
              <el-col :span="8">
                <div class="file-item">
                  <div class="file-icon project-file"><i class="el-icon-document"></i></div>
                  <div class="file-info">
                    <div class="file-name">项目申报书</div>
                    <div class="file-status" v-if="proForm.proProposalUrl"><i class="el-icon-check"></i> 已上传</div>
                    <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                  </div>
                  <el-button v-if="proForm.proProposalUrl" type="primary" size="small" icon="el-icon-download"
                             @click="download(proForm.proProposalUrl)">下载
                  </el-button>
                </div>
              </el-col>
              <el-col :span="8">
                <div class="file-item">
                  <div class="file-icon inspect-file"><i class="el-icon-edit-outline"></i></div>
                  <div class="file-info">
                    <div class="file-name">中期检查报告</div>
                    <div class="file-status" v-if="proForm.interInspectUrl"><i class="el-icon-check"></i> 已上传</div>
                    <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                  </div>
                  <el-button v-if="proForm.interInspectUrl" type="warning" size="small" icon="el-icon-download"
                             @click="download(proForm.interInspectUrl)">下载
                  </el-button>
                </div>
              </el-col>
              <el-col :span="8">
                <div class="file-item">
                  <div class="file-icon end-file"><i class="el-icon-finished"></i></div>
                  <div class="file-info">
                    <div class="file-name">项目结项书</div>
                    <div class="file-status" v-if="proForm.proEndfileUrl"><i class="el-icon-check"></i> 已上传</div>
                    <div class="file-status no-file" v-else><i class="el-icon-close"></i> 暂无文件</div>
                  </div>
                  <el-button v-if="proForm.proEndfileUrl" type="success" size="small" icon="el-icon-download"
                             @click="download(proForm.proEndfileUrl)">下载
                  </el-button>
                </div>
              </el-col>
            </el-row>
          </el-card>
        </div>
        <div slot="footer" class="dialog-footer">
          <el-button icon="el-icon-close" @click="dialogDetailVisible = false">关 闭</el-button>
        </div>
      </el-dialog>
    </div>

    <!-- 编辑弹窗 -->
    <el-dialog title="编辑项目" :visible.sync="dialogEditVisible" width="900px" class="edit-dialog" @close="dialogEditVisible = false">
      <el-form ref="editFormRef" :model="editForm" :rules="editRules" label-width="110px" class="edit-form">
        <el-row :gutter="20">
          <el-col :span="12">
            <el-form-item label="项目名称" prop="proName">
                <el-input v-model="editForm.proName"/>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="项目学科" prop="proSubject">
                <el-input v-model="editForm.proSubject"/>
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="项目层次" prop="proLevel">
                <el-select v-model="editForm.proLevel" style="width: 100%">
                  <el-option label="国家级" value="国家级"/>
                  <el-option label="省部级" value="省部级"/>
                  <el-option label="厅局级" value="厅局级"/>
                  <el-option label="校级" value="校级"/>
                  <el-option label="其他" value="其他"/>
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="项目类别" prop="proCategory">
                <el-select v-model="editForm.proCategory" style="width: 100%">
                  <el-option label="重点项目" value="重点项目"/>
                  <el-option label="一般项目" value="一般项目"/>
                  <el-option label="青年项目" value="青年项目"/>
                  <el-option label="委托项目" value="委托项目"/>
                  <el-option label="其他" value="其他"/>
                </el-select>
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="项目预算" prop="budget">
                <el-input-number v-model="editForm.budget" :min="0" style="width: 100%"/>
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="开始时间" prop="startDate">
                <el-date-picker v-model="editForm.startDate" type="date" value-format="yyyy-MM-dd" style="width: 100%"/>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="结束时间" prop="endDate">
                <el-date-picker v-model="editForm.endDate" type="date" value-format="yyyy-MM-dd" style="width: 100%"/>
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="24">
              <el-form-item label="项目成员" prop="members">
                <el-input v-model="editForm.members" placeholder="多个成员用逗号分隔"/>
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item label="立项目的" prop="purpose">
            <el-input v-model="editForm.purpose" type="textarea" :rows="3"/>
          </el-form-item>
          <el-form-item label="预期结果" prop="expectedResult">
            <el-input v-model="editForm.expectedResult" type="textarea" :rows="3"/>
          </el-form-item>
          <el-form-item label="方案分析" prop="schemeAnalysis">
            <el-input v-model="editForm.schemeAnalysis" type="textarea" :rows="3"/>
          </el-form-item>
        <el-form-item label="项目申报书" prop="proProposalUrl">
          <div class="upload-area">
            <el-input v-model="editForm.proProposalFileName" style="width: 350px" placeholder="请上传项目申报书" readonly />
            <el-upload :action="'http://' + serverIp + ':9999/files/upload'" :show-file-list="false"
              :on-success="handleFileUploadSuccess" :before-upload="beforeUpload" style="display: inline">
              <el-button type="primary" size="small" style="margin-left: 10px;">上传</el-button>
            </el-upload>
            <el-button v-if="editForm.proProposalUrl" type="success" size="small" style="margin-left: 10px;"
              @click="download(editForm.proProposalUrl)">下载</el-button>
          </div>
          <div class="upload-tip">请上传 PDF 或 Word 文档</div>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer-btns">
        <el-button icon="el-icon-refresh" @click="dialogEditVisible = false">重置</el-button>
        <el-button type="warning" icon="el-icon-document" @click="saveEditDraft">保存草稿</el-button>
        <el-button type="primary" icon="el-icon-check" @click="saveEdit">提交</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import schoolApi from '@/api/schoolManage'
import statusApi from '@/api/statusManage'
import {getPersonInfo} from '@/api/user'
import {serverIp} from '@/serverConfig'
import store from '@/store'

export default {
  data() {
    const validateStartDate = (rule, value, callback) => {
      if (value && this.editForm.endDate) {
        const start = new Date(value)
        const end = new Date(this.editForm.endDate)
        if (start > end) {
          callback(new Error('开始日期不能晚于结束日期'))
        } else {
          callback()
        }
      } else {
        callback()
      }
    }
    const validateEndDate = (rule, value, callback) => {
      if (value && this.editForm.startDate) {
        const start = new Date(this.editForm.startDate)
        const end = new Date(value)
        if (end < start) {
          callback(new Error('结束日期不能早于开始日期'))
        } else {
          callback()
        }
      } else {
        callback()
      }
    }
    return {
      proForm: {},
      dialogDetailVisible: false,
      dialogEditVisible: false,
      editForm: {},
      serverIp: serverIp,
      total: 0,
      searchModel: {
        pageNo: 1,
        pageSize: 10
      },
      proList: [],
      resultsTypeList: [],
      statusList: [],
      schoolList: [],
      editRules: {
        proName: [
          {required: true, message: '请输入项目名称', trigger: 'blur'},
          {min: 2, max: 50, message: '长度在 2 到 50 个字符', trigger: 'blur'}
        ],
        proSubject: [
          {required: true, message: '请输入项目学科', trigger: 'blur'},
          {min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur'}
        ],
        proLevel: [
          {required: true, message: '请选择项目层次', trigger: 'change'}
        ],
        proCategory: [
          {required: true, message: '请选择项目类别', trigger: 'change'}
        ],
        members: [
          {required: true, message: '请输入成员姓名', trigger: 'blur'}
        ],
        budget: [
          {required: true, message: '请输入项目预算', trigger: 'blur'}
        ],
        startDate: [
          {required: true, message: '请选择开始时间', trigger: 'change'},
          {validator: validateStartDate, trigger: 'change'}
        ],
        endDate: [
          {required: true, message: '请选择结束时间', trigger: 'change'},
          {validator: validateEndDate, trigger: 'change'}
        ],
        purpose: [
          {required: true, message: '请输入立项目的与意义', trigger: 'blur'}
        ],
        expectedResult: [
          {required: true, message: '请输入预期成果', trigger: 'blur'}
        ],
        schemeAnalysis: [
          {required: true, message: '请输入研究方案分析', trigger: 'blur'}
        ],
        proProposalUrl: [
          {required: true, message: '请上传项目申报书', trigger: 'change'}
        ]
      }
    }
  },
  created() {
    this.loading = false
    this.getUserInfo()
    this.getAllSchoolList()
    this.getAllProStatusList()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.searchModel.proChargeId = response.data.userId
        this.getSciProList()
      })
    },
    handleSizeChange(pageSize) {
      this.searchModel.pageSize = pageSize
      this.getSciProList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getSciProList()
    },
    getSciProList() {
      console.log('搜索条件:', this.searchModel)
      proApi.getSciProList(this.searchModel).then(response => {
        console.log('返回数据:', response)
        this.proList = response.data.rows
        this.total = response.data.total
      })
    },
    resetSearch() {
      this.searchModel = {
        pageNo: 1,
        pageSize: this.searchModel.pageSize,
        proChargeId: this.searchModel.proChargeId
      }
      this.getSciProList()
    },
    openDetailUI(id) {
      proApi.getProById(id).then(response => {
        this.proForm = response.data
      })
      this.dialogDetailVisible = true
    },
    continueEdit(id) {
      proApi.getProById(id).then(response => {
        this.editForm = {...response.data}
        if (this.editForm.proProposalUrl && !this.editForm.proProposalFileName) {
          const fileName = this.editForm.proProposalUrl.substring(this.editForm.proProposalUrl.lastIndexOf('/') + 1)
          this.editForm.proProposalFileName = fileName
        }
        this.dialogEditVisible = true
      })
    },
    deleteProject(id) {
      this.$confirm('确定要删除该项目吗？此操作不可恢复！', '删除确认', {
        confirmButtonText: '确定删除',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        proApi.deleteProById(id).then(response => {
          this.$message({
            message: '删除成功',
            type: 'success'
          })
          this.getSciProList()
        })
      }).catch(() => {
        this.$message({
          type: 'info',
          message: '已取消删除'
        })
      })
    },
    saveEdit() {
      this.$refs.editFormRef.validate(valid => {
        if (valid) {
          if (!this.editForm.proProposalUrl) {
            this.$message({
              message: '请上传项目申报书',
              type: 'warning'
            })
            return
          }
          this.$confirm('<span style="color: red; font-size: 16px;">请确认信息是否填写正确且完整！</span>', '提示', {
            confirmButtonText: '确定提交',
            cancelButtonText: '信息有误',
            type: 'warning',
            dangerouslyUseHTMLString: true
          }).then(() => {
            const token = store.getters.token
            getPersonInfo(token).then(response => {
              this.editForm.proChargeId = response.data.userId
              this.editForm.proSchoolId = response.data.userSchoolId
              this.editForm.proStatusId = 2
              this.editForm.updateTimeString = this.getCurrentDateTime()
              this.editForm.submitTimeString = this.getCurrentDateTime()
              this.editForm.startDate = this.editForm.startDate || null
              this.editForm.endDate = this.editForm.endDate || null
              proApi.savePro(this.editForm).then(response => {
                this.$message({
                  message: response.message,
                  type: 'success'
                })
                this.dialogEditVisible = false
                this.getSciProList()
              })
            })
          }).catch(() => {
            this.$message({
              type: 'info',
              message: '已取消提交'
            })
          })
        } else {
          this.$message({
            message: '请检查并填写所有必填项',
            type: 'warning'
          })
        }
      })
    },
    saveEditDraft() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.editForm.proChargeId = response.data.userId
        this.editForm.proSchoolId = response.data.userSchoolId
        this.editForm.proStatusId = 1
        this.editForm.updateTimeString = this.getCurrentDateTime()
        this.editForm.startDate = this.editForm.startDate || null
        this.editForm.endDate = this.editForm.endDate || null
        proApi.savePro(this.editForm).then(response => {
          this.$message({
            message: '草稿保存成功',
            type: 'success'
          })
          this.dialogEditVisible = false
          this.getSciProList()
        })
      })
    },
    handleFileUploadSuccess(res) {
      this.editForm.proProposalUrl = res
      const fileName = res.substring(res.lastIndexOf('/') + 1)
      this.editForm.proProposalFileName = fileName
      this.$message({ message: '上传成功', type: 'success' })
    },
    beforeUpload(file) {
      const isValidType = file.type === 'application/pdf' ||
        file.type === 'application/msword' ||
        file.type === 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
      const isLt100M = file.size / 1024 / 1024 < 100

      if (!isValidType) {
        this.$message.error('只能上传 PDF 或 Word 格式的文件!')
        return false
      }
      if (!isLt100M) {
        this.$message.error('文件大小不能超过 100MB!')
        return false
      }
      return true
    },
    clearDetailForm() {
      this.proForm = {}
    },
    getAllSchoolList() {
      schoolApi.getAllSchoolList().then(response => {
        this.schoolList = response.data
      })
    },
    getAllProStatusList() {
      statusApi.getAllProStatusList().then(response => {
        this.statusList = response.data
      })
    },
    getStatusType(statusId) {
      const typeMap = {
        1: 'info',       // 草稿
        2: 'warning',    // 待校级审核
        3: 'danger',     // 校级驳回
        4: 'primary',    // 待上级审批
        5: 'danger',     // 上级驳回
        6: 'warning',    // 暂缓立项
        7: 'success',    // 已立项
        8: 'success',    // 执行中
        9: 'warning',    // 中期检查待审核
        10: 'success',   // 中期检查通过
        11: 'danger',    // 中期检查不通过
        12: 'warning',   // 延期待审批
        13: 'success',   // 延期批准
        14: 'danger',    // 延期驳回
        15: 'danger',    // 违约
        16: 'warning',   // 结题待审核
        17: 'success',   // 结题校级通过
        18: 'warning',   // 结题答辩待审核
        19: 'success',   // 已结题
        20: 'danger',    // 结题不通过
        21: 'info'       // 已终止
      }
      return typeMap[statusId] || 'info'
    },
    getStatusIcon(statusId) {
      const iconMap = {
        1: 'el-icon-edit',           // 草稿
        2: 'el-icon-time',           // 待校级审核
        3: 'el-icon-close',          // 校级驳回
        4: 'el-icon-upload2',        // 待上级审批
        5: 'el-icon-close',         // 上级驳回
        6: 'el-icon-warning',        // 暂缓立项
        7: 'el-icon-check',         // 已立项
        8: 'el-icon-loading',       // 执行中
        9: 'el-icon-time',          // 中期检查待审核
        10: 'el-icon-circle-check', // 中期检查通过
        11: 'el-icon-close',        // 中期检查不通过
        12: 'el-icon-time',         // 延期待审批
        13: 'el-icon-circle-check',// 延期批准
        14: 'el-icon-close',        // 延期驳回
        15: 'el-icon-warning',      // 违约
        16: 'el-icon-time',         // 结题待审核
        17: 'el-icon-circle-check',// 结题校级通过
        18: 'el-icon-time',         // 结题答辩待审核
        19: 'el-icon-finished',     // 已结题
        20: 'el-icon-close',        // 结题不通过
        21: 'el-icon-minus'         // 已终止
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    formatBudget(value) {
      if (!value) return '-'
      return Number(value).toLocaleString('zh-CN')
    },
    download(url) {
      window.open(url)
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
.pro-list-container {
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

.page-header h2 {
  margin: 0 0 4px 0;
  font-size: 20px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 8px;
}

.page-header .subtitle {
  margin: 0;
  font-size: 13px;
  opacity: 0.9;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-section {
  margin-bottom: 16px;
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

.search-section /deep/ .el-collapse-item__header {
  font-weight: 600;
  color: #409EFF;
  font-size: 14px;
}

.search-section /deep/ .el-collapse-item__arrow {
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

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.pro-table {
  font-size: 13px;
}

.pro-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.pro-table /deep/ .el-divider--vertical {
  margin: 0 4px;
}

.pro-table .edit-btn {
  color: #409EFF;
}

.pro-table .edit-btn:hover {
  color: #66b1ff;
}

.pro-table .delete-btn {
  color: #F56C6C;
}

.pro-table .delete-btn:hover {
  color: #f78989;
}

.pro-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.budget-value {
  font-weight: 600;
  color: #f56c6c;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
  padding: 16px 0;
}

.detail-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 18px 20px;
  border-radius: 8px 8px 0 0;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 18px;
}

.detail-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.detail-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}

.detail-content {
  max-height: 55vh;
  overflow-y: auto;
}

.detail-card {
  margin-bottom: 20px;
  border-radius: 8px;
  border: none;
}

.detail-card:last-child {
  margin-bottom: 0;
}

.card-header-custom {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
}

.card-header-custom i {
  margin-right: 10px;
  color: #409EFF;
  font-size: 18px;
}

.info-item {
  margin-bottom: 16px;
  padding: 12px;
  background-color: #fff;
  border-radius: 6px;
  border-left: 4px solid #409EFF;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.info-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 6px;
  display: flex;
  align-items: center;
}

.info-label i {
  margin-right: 6px;
  color: #409EFF;
}

.info-value {
  font-size: 15px;
  color: #303133;
  font-weight: 500;
}

.info-value.budget {
  color: #f56c6c;
  font-size: 18px;
  font-weight: 600;
}

.edit-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 16px 20px;
  border-radius: 8px 8px 0 0;
}

.edit-dialog /deep/ .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  font-size: 17px;
}

.edit-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 20px;
}

.edit-dialog /deep/ .el-dialog__body {
  padding: 16px 20px;
  background-color: #fafafa;
}

.edit-dialog /deep/ .el-dialog {
  border-radius: 10px;
  overflow: hidden;
}

.edit-form {
  max-height: 55vh;
  overflow-y: auto;
}

.edit-form .el-row {
  margin-bottom: 8px;
}

.edit-form .el-form-item {
  margin-bottom: 14px;
}

.edit-form /deep/ .el-input__inner,
.edit-form /deep/ .el-textarea__inner {
  border-radius: 6px;
  border-color: #dcdfe6;
  transition: all 0.3s;
}

.edit-form /deep/ .el-input__inner:focus,
.edit-form /deep/ .el-textarea__inner:focus {
  border-color: #409EFF;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.upload-tip {
  margin-top: 8px;
  color: #909399;
  font-size: 12px;
}

.dialog-footer-btns {
  display: flex;
  justify-content: center;
  gap: 16px;
  padding: 12px 0;
}

.dialog-footer-btns /deep/ .el-button {
  min-width: 100px;
  padding: 10px 24px;
}

.detail-section {
  margin-bottom: 16px;
}

.detail-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  background-color: #ecf5ff;
  padding: 10px 12px;
  border-radius: 6px;
}

.detail-title i {
  margin-right: 8px;
  color: #409EFF;
}

.detail-content-text {
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
  padding: 12px;
  background-color: #fff;
  border-radius: 6px;
  min-height: 60px;
}

.file-item {
  display: flex;
  align-items: center;
  padding: 16px;
  background-color: #fff;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: all 0.3s;
}

.file-item:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
  transform: translateY(-2px);
}

.file-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
}

.file-icon i {
  font-size: 24px;
  color: #fff;
}

.file-icon.project-file {
  background: linear-gradient(135deg, #409EFF, #66b1ff);
}

.file-icon.inspect-file {
  background: linear-gradient(135deg, #e6a23c, #ebb563);
}

.file-icon.end-file {
  background: linear-gradient(135deg, #67c23a, #85ce61);
}

.file-info {
  flex: 1;
  margin-right: 12px;
}

.file-name {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 4px;
}

.file-status {
  font-size: 12px;
  color: #67c23a;
}

.file-status i {
  margin-right: 4px;
}

.file-status.no-file {
  color: #c0c4cc;
}

.dialog-footer {
  text-align: center;
  padding: 16px 20px;
  background-color: #fff;
  border-top: 1px solid #ebeef5;
}

.dialog-footer /deep/ .el-button {
  min-width: 120px;
  padding: 12px 30px;
  border-radius: 20px;
  font-weight: 500;
}

@media (max-width: 768px) {
  .pro-list-container {
    padding: 12px;
  }

  .search-card /deep/ .el-form--inline .el-form-item {
    display: block;
    margin-bottom: 10px;
  }

  .detail-dialog /deep/ .el-dialog {
    width: 95% !important;
  }
}
</style>
