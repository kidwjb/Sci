<template>
  <div class="declaration-container">
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-document-add"></i> 项目申报</h2>
        <p class="subtitle">填写项目基本信息并提交立项申请</p>
      </div>
    </div>

    <el-card class="main-card" shadow="hover">
      <el-tabs v-model="activeTab" type="border-card">
        <!-- 基本信息 -->
        <el-tab-pane label="基本信息" name="basic">
          <el-form ref="proFormRef" :model="proForm" :rules="rules" label-width="120px" class="declaration-form">
            <el-card class="info-section" shadow="hover">
              <div slot="header" class="section-header">
                <i class="el-icon-collection"></i>
                <span>项目基本信息</span>
              </div>
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="项目名称" prop="proName">
                    <el-input v-model="proForm.proName" placeholder="请输入项目名称" clearable />
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="项目学科" prop="proSubject">
                    <el-input v-model="proForm.proSubject" placeholder="请输入项目学科" clearable />
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="项目层次" prop="proLevel">
                    <el-select v-model="proForm.proLevel" placeholder="请选择项目层次" filterable style="width: 100%">
                      <el-option label="国家级" value="国家级" />
                      <el-option label="省部级" value="省部级" />
                      <el-option label="厅局级" value="厅局级" />
                      <el-option label="校级" value="校级" />
                      <el-option label="其他" value="其他" />
                    </el-select>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="项目类别" prop="proCategory">
                    <el-select v-model="proForm.proCategory" placeholder="请选择项目类别" filterable style="width: 100%">
                      <el-option label="重点项目" value="重点项目" />
                      <el-option label="一般项目" value="一般项目" />
                      <el-option label="青年项目" value="青年项目" />
                      <el-option label="委托项目" value="委托项目" />
                      <el-option label="其他" value="其他" />
                    </el-select>
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="项目预算" prop="budget">
                    <el-input-number v-model="proForm.budget" :min="0" :step="1000" style="width: 100%" />
                  </el-form-item>
                </el-col>
              </el-row>
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="开始时间" prop="startDate">
                    <el-date-picker v-model="proForm.startDate" type="date" placeholder="选择开始时间" value-format="yyyy-MM-dd" style="width: 100%" />
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="结束时间" prop="endDate">
                    <el-date-picker v-model="proForm.endDate" type="date" placeholder="选择结束时间" value-format="yyyy-MM-dd" style="width: 100%" />
                  </el-form-item>
                </el-col>
              </el-row>
            </el-card>

            <el-card class="info-section" shadow="hover">
              <div slot="header" class="section-header">
                <i class="el-icon-user"></i>
                <span>项目成员</span>
              </div>
              <el-row :gutter="20">
                <el-col :span="12">
                  <el-form-item label="项目组长">
                    <el-input v-model="proForm.proChargeName" placeholder="自动获取当前用户" disabled />
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="项目成员" prop="members">
                    <el-input v-model="proForm.members" placeholder="请输入成员姓名，多个成员用逗号分隔" clearable />
                  </el-form-item>
                </el-col>
              </el-row>
            </el-card>
          </el-form>
        </el-tab-pane>

        <!-- 项目方案 -->
        <el-tab-pane label="项目方案" name="detail">
          <el-form ref="detailFormRef" :model="proForm" :rules="detailRules" label-width="140px" class="declaration-form">
            <el-card class="info-section" shadow="hover">
              <div slot="header" class="section-header">
                <i class="el-icon-aim"></i>
                <span>立项目的与意义</span>
              </div>
              <el-form-item label="立项目的" prop="purpose">
                <el-input v-model="proForm.purpose" type="textarea" :rows="4" placeholder="请输入立项目的与意义" />
              </el-form-item>
            </el-card>

            <el-card class="info-section" shadow="hover">
              <div slot="header" class="section-header">
                <i class="el-icon-trophy"></i>
                <span>预期成果</span>
              </div>
              <el-form-item label="预期结果" prop="expectedResult">
                <el-input v-model="proForm.expectedResult" type="textarea" :rows="4" placeholder="请输入预期成果" />
              </el-form-item>
            </el-card>

            <el-card class="info-section" shadow="hover">
              <div slot="header" class="section-header">
                <i class="el-icon-data-analysis"></i>
                <span>研究方案</span>
              </div>
              <el-form-item label="方案分析" prop="schemeAnalysis">
                <el-input v-model="proForm.schemeAnalysis" type="textarea" :rows="6" placeholder="请输入研究方案分析" />
              </el-form-item>
            </el-card>
          </el-form>
        </el-tab-pane>

        <!-- 申报材料 -->
        <el-tab-pane label="申报材料" name="files">
          <el-card class="info-section" shadow="hover">
            <div slot="header" class="section-header">
              <i class="el-icon-paperclip"></i>
              <span>项目申报书</span>
            </div>
            <el-form ref="fileFormRef" :model="proForm" :rules="fileRules" label-width="140px" class="declaration-form">
              <el-form-item label="项目申报书" prop="proProposalUrl">
                <div class="upload-area">
                  <el-input v-model="proForm.proProposalFileName" style="width: 400px" placeholder="请上传项目申报书" readonly />
                  <el-upload :action="'http://' + serverIp + ':9999/files/upload'" :show-file-list="false"
                    :on-success="handleFileUploadSuccess" :before-upload="beforeUpload" style="display: inline">
                    <el-button type="primary" style="margin-left: 10px;">上传<i class="el-icon-top" /></el-button>
                  </el-upload>
                  <el-button v-if="proForm.proProposalUrl" type="success" style="margin-left: 10px;"
                    @click="download(proForm.proProposalUrl)">下载<i class="el-icon-download" /></el-button>
                </div>
                <div class="upload-tip">请上传项目申报书文件（支持 PDF、Word 格式）</div>
              </el-form-item>
            </el-form>
          </el-card>
        </el-tab-pane>
      </el-tabs>

      <!-- 底部操作按钮 -->
      <div class="form-actions">
        <el-button type="warning" icon="el-icon-refresh" size="medium" @click="clearForm">清空</el-button>
        <el-button type="info" icon="el-icon-document" size="medium" @click="saveDraft">保存草稿</el-button>
        <el-button type="success" icon="el-icon-check" size="medium" @click="submitPro">提交申报</el-button>
      </div>
    </el-card>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
import { serverIp } from '@/serverConfig'
export default {
  data() {
    const validateStartDate = (rule, value, callback) => {
      if (value && this.proForm.endDate) {
        const start = new Date(value)
        const end = new Date(this.proForm.endDate)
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
      if (value && this.proForm.startDate) {
        const start = new Date(this.proForm.startDate)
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
      activeTab: 'basic',
      serverIp: serverIp,
      formLabelWidth: '120px',
      proForm: {
        budget: 0,
        startDate: '',
        endDate: '',
        proProposalUrl: '',
        proProposalFileName: ''
      },
      rules: {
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
        ]
      },
      detailRules: {
        purpose: [
          {required: true, message: '请输入立项目的与意义', trigger: 'blur'}
        ],
        expectedResult: [
          {required: true, message: '请输入预期成果', trigger: 'blur'}
        ],
        schemeAnalysis: [
          {required: true, message: '请输入研究方案分析', trigger: 'blur'}
        ]
      },
      fileRules: {
        proProposalUrl: [
          {required: true, message: '请上传项目申报书', trigger: 'change'}
        ]
      },
      resultsTypeList: []
    }
  },
  created() {
    this.initUserInfo()
  },
  methods: {
    initUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.proForm.proChargeId = response.data.userId
        this.proForm.proSchoolId = response.data.userSchoolId
        this.proForm.proChargeName = response.data.userName
      })
    },
    submitPro() {
      Promise.all([
        this.$refs.proFormRef.validate().catch(e => { throw { ref: 'proFormRef', error: e } }),
        this.$refs.detailFormRef.validate().catch(e => { throw { ref: 'detailFormRef', error: e } }),
        this.$refs.fileFormRef.validate().catch(e => { throw { ref: 'fileFormRef', error: e } })
      ]).then(() => {
        if (!this.proForm.proProposalUrl) {
          this.activeTab = 'files'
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
            this.proForm.proChargeId = response.data.userId
            this.proForm.proSchoolId = response.data.userSchoolId
            this.proForm.proStatusId = 2
            this.proForm.createTimeString = this.getCurrentDateTime()
            this.proForm.updateTimeString = this.getCurrentDateTime()
            this.proForm.submitTimeString = this.getCurrentDateTime()
            proApi.savePro(this.proForm).then(response => {
              this.$message({
                message: response.message,
                type: 'success'
              })
              this.resetForm()
            })
          })
        }).catch(() => {
          this.$message({
            type: 'info',
            message: '已取消提交'
          })
        })
      }).catch((error) => {
        if (error.ref === 'detailFormRef') {
          this.activeTab = 'detail'
        } else if (error.ref === 'fileFormRef') {
          this.activeTab = 'files'
        } else {
          this.activeTab = 'basic'
        }
        this.$message({
          message: '请检查并填写所有必填项',
          type: 'warning'
        })
      })
    },
    clearForm() {
      this.$confirm('确定要清空所有已填写的内容吗？', '提示', {
        confirmButtonText: '确定清空',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        this.proForm = {
          budget: 0,
          startDate: '',
          endDate: '',
          proProposalUrl: '',
          proProposalFileName: ''
        }
        if (this.$refs.proFormRef) {
          this.$refs.proFormRef.clearValidate()
        }
        if (this.$refs.detailFormRef) {
          this.$refs.detailFormRef.clearValidate()
        }
        if (this.$refs.fileFormRef) {
          this.$refs.fileFormRef.clearValidate()
        }
        this.activeTab = 'basic'
        this.$message({
          type: 'success',
          message: '已清空所有内容'
        })
      }).catch(() => {
        this.$message({
          type: 'info',
          message: '已取消清空'
        })
      })
    },
    resetForm() {
      this.activeTab = 'basic'
      this.proForm = {
        budget: 0,
        startDate: '',
        endDate: '',
        proProposalUrl: '',
        proProposalFileName: ''
      }
      this.$nextTick(() => {
        if (this.$refs.proFormRef) {
          this.$refs.proFormRef.resetFields()
        }
        if (this.$refs.detailFormRef) {
          this.$refs.detailFormRef.resetFields()
        }
        if (this.$refs.fileFormRef) {
          this.$refs.fileFormRef.resetFields()
        }
      })
    },
    handleFileUploadSuccess(res) {
      this.proForm.proProposalUrl = res
      const fileName = res.substring(res.lastIndexOf('/') + 1)
      this.proForm.proProposalFileName = fileName
      if (this.$refs.fileFormRef) {
        this.$refs.fileFormRef.clearValidate()
      }
      this.$message({
        type: 'success',
        message: '上传成功'
      })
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
    },
    saveDraft() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        const submitData = {
          ...this.proForm,
          proChargeId: response.data.userId,
          proSchoolId: response.data.userSchoolId,
          proStatusId: 1,
          updateTimeString: this.getCurrentDateTime(),
          startDate: this.proForm.startDate || null,
          endDate: this.proForm.endDate || null
        }
        proApi.savePro(submitData).then(response => {
          this.$message({
            message: '草稿保存成功',
            type: 'success'
          })
          this.resetForm()
          this.$router.go(0)
        })
      })
    }
  }
}
</script>
<style scoped>
.declaration-container {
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

.main-card {
  border-radius: 8px;
}

.declaration-form {
  max-width: 100%;
}

.info-section {
  margin-bottom: 20px;
  border-radius: 8px;
}

.section-header {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.section-header i {
  margin-right: 8px;
  color: #409EFF;
}

.el-input,
.el-select,
.el-textarea,
.el-date-editor {
  width: 100%;
}

.upload-area {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
}

.upload-tip {
  margin-top: 8px;
  color: #909399;
  font-size: 12px;
}

.form-actions {
  display: flex;
  justify-content: center;
  gap: 20px;
  margin-top: 30px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
}

.form-actions /deep/ .el-button {
  min-width: 120px;
  padding: 12px 30px;
}
</style>
