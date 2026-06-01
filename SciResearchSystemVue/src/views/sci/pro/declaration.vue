<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div>
    <el-card>
      <div slot="header" class="clearfix">
        <span style="font-size: 18px; font-weight: bold;">项目申报</span>
      </div>
      <el-form ref="proFormRef" :model="proForm" :rules="rules" label-width="120px">
        <el-row>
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
        <el-row>
          <el-col :span="12">
            <el-form-item label="成果类别" prop="resultsTypeId">
              <el-select v-model="proForm.resultsTypeId" placeholder="请选择成果类别" filterable style="width: 100%">
                <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc"
                  :value="item.resultsTypeId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="项目预算" prop="budget">
              <el-input-number v-model="proForm.budget" :min="0" :step="1000" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="组长" prop="proChargeName">
              <el-input v-model="proForm.proChargeName" placeholder="组长姓名" clearable />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="成员" prop="members">
              <el-input v-model="proForm.members" placeholder="请输入成员姓名" clearable />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="项目描述" prop="proDesc">
          <el-input v-model="proForm.proDesc" type="textarea" :rows="4" placeholder="请输入项目描述" />
        </el-form-item>
        <el-form-item label="项目申报书" prop="proUrl">
          <el-input v-model="proForm.proUrl" style="width: 400px" placeholder="请上传项目申报书"
            autocomplete="off" />
          <el-upload :action="'http://' + serverIp + ':9999/files/upload'" :show-file-list="false"
            :on-success="handleFileUploadSuccess" style="display: inline">
            <el-button type="primary" style="margin-left: 10px;">上传<i class="el-icon-top" /></el-button>
          </el-upload>
          <el-button v-if="proForm.proUrl" type="primary" style="margin-left: 10px;"
            @click="download(proForm.proUrl)">下载<i class="el-icon-download" /></el-button>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-document" @click="savePro">保存草稿</el-button>
          <el-button type="success" icon="el-icon-check" @click="submitPro">提交申报</el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script>
import proApi from '@/api/proManage'
import resTypeApi from '@/api/resultsTypeManage'
import { getPersonInfo } from '@/api/user'
import store from '@/store'
import { serverIp } from '@/serverConfig'
export default {
  data() {
    return {
      serverIp: serverIp,
      formLabelWidth: '120px',
      proForm: {},
      rules: {
        proName: [
          { required: true, message: '请输入项目名称', trigger: 'blur' },
          { min: 2, max: 50, message: '长度在 2 到 50 个字符', trigger: 'blur' }
        ],
        proSubject: [
          { required: true, message: '请输入项目学科', trigger: 'blur' },
          { min: 2, max: 20, message: '长度在 2 到 20 个字符', trigger: 'blur' }
        ],
        resultsTypeId: [
          { required: true, message: '请选择成果类别', trigger: 'change' }
        ],
        proChargeName: [
          { required: true, message: '请输入组长姓名', trigger: 'blur' }
        ],
        members: [
          { required: true, message: '请输入成员姓名', trigger: 'blur' }
        ],
        budget: [
          { required: true, message: '请输入项目预算', trigger: 'blur' }
        ]
      },
      resultsTypeList: []
    }
  },
  created() {
    this.getAllResultsTypeList()
    this.getUserInfo()
  },
  methods: {
    getUserInfo() {
      const token = store.getters.token
      getPersonInfo(token).then(response => {
        this.proForm.proChargeId = response.data.userId
        this.proForm.proSchoolId = response.data.userSchoolId
        this.proForm.proChargeName = response.data.userName
      })
    },
    getAllResultsTypeList() {
      resTypeApi.getAllResultsTypeList().then(response => {
        this.resultsTypeList = response.data
      })
    },
    savePro() {
      this.$refs.proFormRef.validate((valid) => {
        if (valid) {
          this.proForm.proStatusId = 5
          this.proForm.createTimeString = this.getCurrentDateTime()
          this.proForm.updateTimeString = this.getCurrentDateTime()
          proApi.savePro(this.proForm).then(response => {
            this.$message({
              message: response.message,
              type: 'success'
            })
            this.resetForm()
          })
        }
      })
    },
    submitPro() {
      this.$refs.proFormRef.validate((valid) => {
        if (valid) {
          if (!this.proForm.proUrl) {
            this.$message({
              message: '请先上传项目申报书',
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
            this.proForm.proStatusId = 6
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
          }).catch(() => {
            this.$message({
              type: 'info',
              message: '已取消提交'
            })
          })
        }
      })
    },
    resetForm() {
      this.proForm = {}
      this.$refs.proFormRef.clearValidate()
      this.getUserInfo()
    },
    handleFileUploadSuccess(res) {
      this.proForm.proUrl = res
      this.$message({
        type: 'success',
        message: '上传成功'
      })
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
.el-input,
.el-select,
.el-textarea {
  width: 100%;
}
</style>
