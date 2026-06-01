<!-- views/sys/status.vue - 状态管理 -->
<template>
  <div>
    <el-card id="search" class="search-card">
      <div class="search-title"><i class="el-icon-search"></i> 条件筛选</div>
      <el-row :gutter="20">
        <el-col :span="5">
          <div class="search-inputs">
            <el-select v-model="searchModel.statusType" placeholder="状态类型" clearable class="search-item" style="width: 300px;" popper-class="search-select-popper">
              <el-option label="项目状态" value="project" />
              <el-option label="成果状态" value="result" />
            </el-select>
          </div>
        </el-col>
        <el-col :span="19" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getStatusList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增状态
          </span>
        </el-col>
      </el-row>
    </el-card>
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 状态列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="statusList" stripe style="width: 100%">
        <el-table-column label="序号" width="60" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo-1)*searchModel.pageSize+scope.$index+1 }}</template>
        </el-table-column>
        <el-table-column prop="statusName" label="状态名称" width="150" align="center" />
        <el-table-column prop="statusDesc" label="状态描述" min-width="200" align="center" />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column prop="updateTime" label="更新时间" width="180" align="center" />
        <el-table-column prop="statusType" label="状态类型" width="120" align="center">
          <template slot-scope="scope">
            <el-tag :type="scope.row.statusType==='project'?'primary':'success'">{{scope.row.statusType==='project'?'项目':'成果'}}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteStatus(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange" @current-change="handleCurrentChange" />
    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="550px" @close="clearForm" class="status-dialog">
      <el-form ref="statusFormRef" :model="statusForm" :rules="rules" label-width="100px" class="status-form">
        <el-form-item label="状态名称" prop="statusName"><el-input v-model="statusForm.statusName" placeholder="请输入状态名称" /></el-form-item>
        <el-form-item label="状态描述" prop="statusDesc"><el-input v-model="statusForm.statusDesc" type="textarea" :rows="3" placeholder="请输入状态描述" /></el-form-item>
        <el-form-item label="状态类型" prop="statusType">
          <el-select v-model="statusForm.statusType" placeholder="请选择状态类型" style="width: 300px;">
            <el-option label="项目状态" value="project" />
            <el-option label="成果状态" value="result" />
          </el-select>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button @click="dialogFormVisible=false" class="btn-cancel">取消</el-button>
        <el-button type="primary" @click="saveStatus" class="btn-confirm">确定</el-button>
      </div>
    </el-dialog>
  </div>
</template>
<script>
import statusApi from '@/api/statusManage'
export default {
  data() {
    return {
      statusList: [], total: 0, title: '', dialogFormVisible: false,
      searchModel: { pageNo: 1, pageSize: 10, statusType: '' },
      statusForm: {}, rules: { statusName: [{required:true,message:'请输入状态名称',trigger:'blur'}], statusType: [{required:true,message:'请选择状态类型',trigger:'change'}] }
    }
  },
  created() { this.getStatusList() },
  methods: {
    getStatusList() { statusApi.getStatusList(this.searchModel).then(response => { this.statusList=response.data.rows; this.total=response.data.total }) },
    handleSizeChange(pageSize) { this.searchModel.pageSize=pageSize; this.getStatusList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo=pageNo; this.getStatusList() },
    openEditUI(row) { this.title=row?'编辑状态':'新增状态'; this.statusForm=row?{...row}:{statusType:'project'}; this.dialogFormVisible=true },
    saveStatus() { this.$refs.statusFormRef.validate(valid => { if(valid) { statusApi.saveStatus(this.statusForm).then(() => { this.$message.success('保存成功'); this.dialogFormVisible=false; this.getStatusList() }) } }) },
    deleteStatus(row) { this.$confirm('确认删除?').then(() => { statusApi.deleteStatus(row.statusId).then(() => { this.$message.success('删除成功'); this.getStatusList() }) }) },
    clearForm() { this.statusForm={}; this.$refs.statusFormRef.clearValidate() }
  }
}
</script>
<style scoped>
.status-dialog /deep/ .el-dialog {
  border-radius: 12px;
  overflow: hidden;
}
.status-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 16px 20px;
}
.status-dialog /deep/ .el-dialog__title {
  color: #fff;
  font-weight: 600;
  font-size: 16px;
}
.status-dialog /deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff;
}
.status-dialog /deep/ .el-dialog__body {
  padding: 30px 40px;
  background: #fafafa;
}
.status-form {
  margin-top: 10px;
}
.status-form /deep/ .el-form-item {
  margin-bottom: 22px;
}
.status-form /deep/ .el-form-item__label {
  font-weight: 500;
  color: #303133;
  padding-right: 16px;
}
.status-form /deep/ .el-input__inner {
  border-radius: 6px;
  height: 38px;
}
.status-form /deep/ .el-input__inner:focus {
  border-color: #409EFF;
}
.status-form /deep/ .el-textarea__inner {
  border-radius: 6px;
  resize: none;
}
.status-form /deep/ .el-textarea__inner:focus {
  border-color: #409EFF;
}
.status-form /deep/ .el-select .el-input__inner {
  border-radius: 6px;
}
.dialog-footer {
  text-align: right;
  padding: 10px 40px 20px;
  background: #fafafa;
}
.btn-cancel {
  border-radius: 6px;
  padding: 10px 24px;
  margin-right: 12px;
}
.btn-confirm {
  border-radius: 6px;
  padding: 10px 24px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
}
.btn-confirm:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #3a8ee6 100%);
}

/* 搜索区域样式 */
.search-item {
  width: 300px;
}
.search-item /deep/ .el-input__inner {
  border-radius: 6px;
}
</style>
