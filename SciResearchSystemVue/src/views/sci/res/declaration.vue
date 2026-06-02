<template>
  <div class="declaration-container">
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-trophy"></i> 新增科研成果</h2>
        <p class="subtitle">填写科研成果信息</p>
      </div>
    </div>

    <el-card class="form-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-edit-outline"></i> 成果信息</span>
      </div>

      <el-form ref="resultsFormRef" :model="resultsForm" :rules="rules" label-width="110px" class="results-form">
        <el-card class="section-card" shadow="hover">
          <div slot="header" class="section-header">
            <i class="el-icon-info"></i> 基本信息
          </div>
          <el-form-item label="成果名称" prop="resultsName">
            <el-input v-model="resultsForm.resultsName" placeholder="请输入成果名称（3-30个字符）" maxlength="30" show-word-limit size="small" prefix-icon="el-icon-document"/>
          </el-form-item>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="成果类别" prop="typeId">
                <el-select v-model="resultsForm.typeId" placeholder="请选择成果类别" filterable style="width: 100%" size="small">
                  <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="成果学科" prop="resultsSubject">
                <el-input v-model="resultsForm.resultsSubject" placeholder="请输入成果学科（2-20个字符）" maxlength="20" size="small" prefix-icon="el-icon-reading"/>
              </el-form-item>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="section-card" shadow="hover">
          <div slot="header" class="section-header">
            <i class="el-icon-document"></i> 成果详情
          </div>
          <el-form-item label="成果描述" prop="resultsDesc">
            <el-input v-model="resultsForm.resultsDesc" type="textarea" :rows="4" placeholder="请详细描述成果内容..." maxlength="500" show-word-limit />
          </el-form-item>
        </el-card>

        <el-card class="section-card" shadow="hover">
          <div slot="header" class="section-header">
            <i class="el-icon-paperclip"></i> 附件信息
          </div>
          <el-form-item label="证明文件">
            <div class="upload-area">
              <el-input v-model="fileName" style="width: 400px" placeholder="请上传证明文件" readonly />
              <el-upload
                :action="'http://' + serverIp + ':9999/files/upload'"
                :show-file-list="false"
                :on-success="handleFileUploadSuccess"
                accept=".doc,.docx,.pdf,.zip,.rar,.7z"
                style="display: inline"
              >
                <el-button type="primary" style="margin-left: 10px;">上传<i class="el-icon-top" /></el-button>
              </el-upload>
              <el-button v-if="resultsForm.resultsUrl" type="success" style="margin-left: 10px;"
                @click="download(resultsForm.resultsUrl)">下载<i class="el-icon-download" /></el-button>
            </div>
            <div class="upload-tip">支持 Word、PDF、压缩包格式</div>
          </el-form-item>
        </el-card>
      </el-form>

      <div class="form-footer">
        <el-button type="primary" icon="el-icon-check" @click="saveResults">提交</el-button>
      </div>
    </el-card>
  </div>
</template>

<script>
import resTypeApi from '@/api/resultsTypeManage'
import { getPersonInfo } from '@/api/user'
import { serverIp } from '@/serverConfig'
import store from '@/store'
import resultsApi from '@/api/resultsManage'
export default {
  data() {
    return {
      serverIp: serverIp,
      isEdit: false,
      resultsForm: {
        resultsUrl: ''
      },
      fileName: '',
      resultsTypeList: [],
      rules: {
        resultsName: [
          { required: true, message: '请输入成果名', trigger: 'blur' },
          { min: 3, max: 30, message: '长度在 3 到 30 个字符', trigger: 'blur' }
        ],
        resultsSubject: [
          { required: true, message: '请输入成果学科', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        typeId: [
          { required: true, message: '请选择一个', trigger: 'blur' }
        ]
      }
    }
  },
  created() {
    this.getUserInfo()
    this.getAllResultsTypeList()
    this.initFormData()
  },
  methods: {
    initFormData() {
      const id = this.$route.query.id
      if (id) {
        this.isEdit = true
        this.loadResultsData(id)
      }
    },
    loadResultsData(id) {
      resultsApi.getResultsById(id).then(response => {
        this.resultsForm = response.data
        if (this.resultsForm.resultsUrl) {
          const fileName = this.resultsForm.resultsUrl.substring(this.resultsForm.resultsUrl.lastIndexOf('/') + 1)
          this.fileName = fileName
        }
      })
    },
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.resultsForm.resultsChargeId = response.data.userId
        this.resultsForm.resultsSchoolId = response.data.userSchoolId
      })
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    saveResults() {
      this.$refs.resultsFormRef.validate((valid) => {
        if (valid) {
          this.resultsForm.resultsStatusId = 23
          this.resultsForm.updateTimeString = this.getCurrentDateTime()
          resultsApi.saveResults(this.resultsForm).then(response => {
            this.$message({
              message: response.message || '保存成功',
              type: 'success'
            })
            this.$router.push('/sci/res/list')
          }).catch(error => {
            this.$message({
              message: error.message || '保存失败',
              type: 'error'
            })
          })
        } else {
          this.$message({
            message: '请填写必填项',
            type: 'warning'
          })
          return false
        }
      })
    },
    handleFileUploadSuccess(res) {
      this.resultsForm.resultsUrl = res
      const fileName = res.substring(res.lastIndexOf('/') + 1)
      this.fileName = fileName
      this.$message({
        type: 'success',
        message: '上传成功'
      })
    },
    download(url) {
      window.open(url)
      this.$message({
        type: 'success',
        message: '下载成功'
      })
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
.declaration-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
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

.form-card {
  border-radius: 8px;
  border: none;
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

.results-form {
  margin-top: 20px;
}

.results-form /deep/ .el-form-item {
  margin-bottom: 20px;
}

.results-form /deep/ .el-form-item:last-child {
  margin-bottom: 0;
}

.section-card {
  margin-bottom: 16px;
  border-radius: 8px;
  border: none;
}

.section-card /deep/ .el-card__header {
  background: linear-gradient(135deg, #ecf5ff 0%, #f0f9ff 100%);
  border-bottom: 1px solid #dcdfe6;
  padding: 14px 20px;
}

.section-header {
  font-size: 15px;
  font-weight: 600;
  color: #409EFF;
  display: flex;
  align-items: center;
}

.section-header i {
  margin-right: 8px;
  font-size: 18px;
}

.results-form /deep/ .el-input__inner,
.results-form /deep/ .el-textarea__inner,
.results-form /deep/ .el-select .el-input__inner {
  border-radius: 6px;
}

.results-form /deep/ .el-input__wrapper {
  border-radius: 6px;
}

.upload-wrapper /deep/ .el-upload {
  width: 100%;
}

.upload-content {
  border: 2px dashed #dcdfe6;
  border-radius: 8px;
  padding: 30px 20px;
  text-align: center;
  background: #fafafa;
  transition: all 0.3s;
  cursor: pointer;
}

.upload-content:hover {
  border-color: #409EFF;
  background: #ecf5ff;
}

.upload-icon {
  font-size: 40px;
  color: #c0c4cc;
  margin-bottom: 10px;
}

.upload-text {
  font-size: 14px;
  color: #606266;
  margin-bottom: 5px;
}

.upload-hint {
  font-size: 12px;
  color: #909399;
}

.uploaded-file {
  display: flex;
  align-items: center;
  padding: 12px 16px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-radius: 8px;
  border: 1px solid #b3d8fd;
}

.file-icon {
  font-size: 24px;
  color: #409EFF;
  margin-right: 12px;
}

.file-name {
  flex: 1;
  color: #606266;
  font-size: 14px;
}

.form-footer {
  text-align: center;
  padding: 24px 0 10px;
  border-top: 1px solid #ebeef5;
  margin-top: 10px;
}

.form-footer /deep/ .el-button--primary {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  padding: 12px 50px;
  border-radius: 20px;
}

.form-footer /deep/ .el-button--primary:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
}
</style>
