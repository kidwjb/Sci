<!-- views/sys/notice.vue - 通知管理 -->
<template>
  <div>
    <el-card id="search" class="search-card">
      <div class="search-title"><i class="el-icon-search"></i> 条件筛选</div>
      <el-row :gutter="20">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.noticeTitle" placeholder="通知标题" clearable class="search-item" style="width: 300px">
              <template slot="prepend"><i class="el-icon-bell"></i></template>
            </el-input>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getNoticeList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增通知
          </span>
        </el-col>
      </el-row>
    </el-card>
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 通知列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="noticeList" stripe style="width: 100%">
        <el-table-column label="序号" width="60" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo-1)*searchModel.pageSize+scope.$index+1 }}</template>
        </el-table-column>
        <el-table-column prop="noticeTitle" label="通知标题" min-width="150" align="center" />
        <el-table-column prop="noticeDesc" label="通知详情" min-width="200" align="center" show-overflow-tooltip />
        <el-table-column prop="noticeFile" label="通知文件" width="120" align="center">
          <template slot-scope="scope">{{ scope.row.noticeFile || '-' }}</template>
        </el-table-column>
        <el-table-column prop="schoolDesc" label="所属学院" width="120" align="center" />
        <el-table-column prop="noticeTime" label="通知时间" width="160" align="center" />
        <el-table-column prop="publisher" label="发布人" width="100" align="center" />
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteNotice(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange" @current-change="handleCurrentChange" />
    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="600px" class="notice-dialog" @close="clearForm">
      <div slot="title" class="dialog-header">
        <i class="el-icon-bell"></i>
        <span>{{ title }}</span>
      </div>
      <el-form ref="noticeFormRef" :model="noticeForm" :rules="rules" label-width="100px" class="notice-form">
        <el-form-item label="通知标题" prop="noticeTitle">
          <el-input v-model="noticeForm.noticeTitle" placeholder="请输入通知标题" prefix-icon="el-icon-tickets" clearable />
        </el-form-item>
        <el-form-item label="通知详情" prop="noticeDesc">
          <el-input v-model="noticeForm.noticeDesc" type="textarea" :rows="3" placeholder="请输入通知详情" maxlength="500" show-word-limit />
        </el-form-item>
        <el-form-item label="通知文件">
          <el-upload class="notice-upload" action="#" :auto-upload="false" :limit="1" accept=".pdf,.doc,.docx,.xls,.xlsx"
                     :file-list="fileList" :on-change="handleFileChange" :on-remove="handleFileRemove">
            <el-button size="small" type="primary" plain><i class="el-icon-upload2"></i> 点击上传</el-button>
            <div slot="tip" class="el-upload__tip">支持pdf、word、excel格式</div>
          </el-upload>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible=false" class="btn-cancel"><i class="el-icon-close"></i> 取消</el-button>
        <el-button type="primary" @click="saveNotice" class="btn-confirm"><i class="el-icon-check"></i> 确定</el-button>
      </div>
    </el-dialog>
  </div>
</template>
<script>
import noticeApi from '@/api/noticeManage'
export default {
  data() {
    return {
      noticeList: [], total: 0, title: '', dialogFormVisible: false, fileList: [],
      searchModel: { pageNo: 1, pageSize: 10, noticeTitle: '' },
      noticeForm: {}, rules: { noticeTitle: [{required:true,message:'请输入通知标题',trigger:'blur'}] }
    }
  },
  created() { this.getNoticeList() },
  methods: {
    getNoticeList() { noticeApi.getNoticeList(this.searchModel).then(response => { this.noticeList=response.data.rows; this.total=response.data.total }) },
    handleSizeChange(pageSize) { this.searchModel.pageSize=pageSize; this.getNoticeList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo=pageNo; this.getNoticeList() },
    openEditUI(row) {
      this.title=row?'编辑通知':'新增通知'
      this.noticeForm=row?{...row}:{}
      if(!row) {
        this.noticeForm.noticeTime=this.formatDate(new Date())
        const userStr=sessionStorage.getItem('user') || '{}'
        const user=JSON.parse(userStr)
        this.noticeForm.publisher=user.userId || ''
      }
      this.dialogFormVisible=true
    },
    formatDate(date) {
      const y=date.getFullYear()
      const m=String(date.getMonth()+1).padStart(2,'0')
      const d=String(date.getDate()).padStart(2,'0')
      const h=String(date.getHours()).padStart(2,'0')
      const i=String(date.getMinutes()).padStart(2,'0')
      const s=String(date.getSeconds()).padStart(2,'0')
      return `${y}-${m}-${d} ${h}:${i}:${s}`
    },
    saveNotice() { this.$refs.noticeFormRef.validate(valid => { if(valid) { noticeApi.saveNotice(this.noticeForm).then(() => { this.$message.success('保存成功'); this.dialogFormVisible=false; this.getNoticeList() }) } }) },
    deleteNotice(row) { this.$confirm('确认删除?').then(() => { noticeApi.deleteNotice(row.noticeId).then(() => { this.$message.success('删除成功'); this.getNoticeList() }) }) },
    clearForm() { this.noticeForm={}; this.fileList=[]; this.$refs.noticeFormRef.clearValidate() },
    handleFileChange(file, files) { this.noticeForm.noticeFile=file.raw; this.fileList=files.slice(-1) },
    handleFileRemove() { this.noticeForm.noticeFile=null; this.fileList=[] }
  }
}
</script>
<style scoped>
/deep/ .search-item .el-input__inner { width: 300px; }
.notice-form .el-form-item { margin-bottom: 20px; }
.notice-upload { display: inline-block; }
.notice-upload .el-upload__tip { display: inline-block; margin-left: 10px; color: #909399; font-size: 12px; }
/deep/ .notice-dialog { border-radius: 12px; overflow: hidden; }
/deep/ .notice-dialog .el-dialog__header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 18px 25px;
  margin: 0;
}
/deep/ .notice-dialog .el-dialog__title { color: #fff; font-weight: 600; font-size: 17px; }
/deep/ .notice-dialog .el-dialog__headerbtn .el-dialog__close { color: #fff; font-size: 20px; }
/deep/ .notice-dialog .el-dialog__headerbtn:hover .el-dialog__close { color: #ffd04b; }
/deep/ .notice-dialog .el-dialog__body { padding: 25px 30px 10px; background: #fff; }
/deep/ .notice-dialog .el-dialog__footer { padding: 15px 25px; background: #fafafa; }
/deep/ .notice-dialog .el-form-item__label { font-weight: 500; color: #606266; }
/deep/ .notice-dialog .el-input__inner { border-radius: 6px; }
/deep/ .notice-dialog .el-textarea__inner { border-radius: 6px; }
.dialog-footer { display: flex; justify-content: flex-end; gap: 12px; }
.dialog-footer .el-button { min-width: 90px; border-radius: 6px; font-weight: 500; }
.dialog-footer .btn-cancel { background: #f5f7fa; border: 1px solid #dcdfe6; color: #606266; }
.dialog-footer .btn-cancel:hover { background: #fff; border-color: #409eff; color: #409eff; }
.dialog-footer .btn-confirm { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; color: #fff; }
.dialog-footer .btn-confirm:hover { opacity: 0.9; transform: translateY(-1px); box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4); }
</style>
