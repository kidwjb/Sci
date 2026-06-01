<!-- views/sys/school.vue - 学院管理 -->
<template>
  <div>
    <el-card id="search" class="search-card">
      <div class="search-title"><i class="el-icon-search"></i> 条件筛选</div>
      <el-row :gutter="20">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.schoolName" placeholder="学院名称" clearable class="search-item school-search-input">
              <template slot="prepend"><i class="el-icon-office-building"></i></template>
            </el-input>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getSchoolList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增学院
          </span>
        </el-col>
      </el-row>
    </el-card>
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 学院列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="schoolList" stripe style="width: 100%">
        <el-table-column label="序号" width="120" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo-1)*searchModel.pageSize+scope.$index+1 }}</template>
        </el-table-column>
        <el-table-column prop="schoolName" label="学院名称" width="150" align="center" />
        <el-table-column prop="schoolDesc" label="学院描述" min-width="180" align="center" />
        <el-table-column prop="createdTime" label="创建时间" width="180" align="center" />
        <el-table-column prop="updatedTime" label="更新时间" width="180" align="center" />
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteSchool(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange" @current-change="handleCurrentChange" />
    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="500px" class="school-dialog" @close="clearForm">
      <div class="dialog-content">
        <el-form ref="schoolFormRef" :model="schoolForm" :rules="rules" label-width="100px" class="school-form">
          <el-form-item label="学院名称" prop="schoolName">
            <el-input v-model="schoolForm.schoolName" placeholder="请输入学院名称" prefix-icon="el-icon-office-building" clearable />
          </el-form-item>
          <el-form-item label="学院描述" prop="schoolDesc">
            <el-input v-model="schoolForm.schoolDesc" type="textarea" :rows="4" placeholder="请输入学院描述" prefix-icon="el-icon-document" maxlength="500" show-word-limit />
          </el-form-item>
        </el-form>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogFormVisible=false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="saveSchool">确定</el-button>
      </div>
    </el-dialog>
  </div>
</template>
<script>
import schoolApi from '@/api/schoolManage'
export default {
  data() {
    return {
      schoolList: [], total: 0, title: '', dialogFormVisible: false,
      searchModel: { pageNo: 1, pageSize: 10, schoolName: '' },
      schoolForm: {}, rules: { schoolName: [{required:true,message:'请输入学院名称',trigger:'blur'}] }
    }
  },
  created() { this.getSchoolList() },
  methods: {
    getSchoolList() { schoolApi.getSchoolList(this.searchModel).then(response => { this.schoolList=response.data.rows; this.total=response.data.total }) },
    handleSizeChange(pageSize) { this.searchModel.pageSize=pageSize; this.getSchoolList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo=pageNo; this.getSchoolList() },
    openEditUI(row) { this.title=row?'编辑学院':'新增学院'; this.schoolForm=row?{...row}:{}; this.dialogFormVisible=true },
    saveSchool() { this.$refs.schoolFormRef.validate(valid => { if(valid) { schoolApi.saveSchool(this.schoolForm).then(() => { this.$message.success('保存成功'); this.dialogFormVisible=false; this.getSchoolList() }) } }) },
    deleteSchool(row) { this.$confirm('确认删除?').then(() => { schoolApi.deleteSchool(row.schoolId).then(() => { this.$message.success('删除成功'); this.getSchoolList() }) }) },
    clearForm() { this.schoolForm={}; this.$refs.schoolFormRef.clearValidate() }
  }
}
</script>
<style scoped>
.school-search-input {
  width: 300px;
}

.school-search-input /deep/ .el-input__inner {
  width: 300px;
}
.school-dialog .dialog-content {
  padding: 15px 20px;
  background: #f8f9fb;
  border-radius: 8px;
  margin: 0 -10px;
}

.school-form .el-form-item {
  margin-bottom: 22px;
}

.school-form .el-form-item:last-child {
  margin-bottom: 0;
}

.school-form .el-input /deep/ .el-input__inner {
  border-radius: 4px;
  transition: all 0.3s;
}

.school-form .el-input /deep/ .el-input__inner:focus {
  border-color: #409eff;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.school-form .el-textarea /deep/ .el-textarea__inner {
  border-radius: 4px;
  transition: all 0.3s;
  resize: none;
}

.school-form .el-textarea /deep/ .el-textarea__inner:focus {
  border-color: #409eff;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
  margin-top: 10px;
}

.dialog-footer .el-button {
  padding: 10px 24px;
  border-radius: 4px;
  transition: all 0.3s;
}

.dialog-footer .el-button:first-child:hover {
  background: #f4f4f5;
  border-color: #dcdfe6;
  color: #606266;
}

.dialog-footer .el-button:last-child {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.dialog-footer .el-button:last-child:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409eff 100%);
  transform: translateY(-1px);
  box-shadow: 0 6px 16px rgba(64, 158, 255, 0.5);
}

/deep/ .el-dialog__header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 25px;
  border-radius: 12px 12px 0 0;
}

/deep/ .el-dialog__title {
  color: #fff;
  font-weight: 600;
  font-size: 18px;
  letter-spacing: 1px;
}

/deep/ .el-dialog__headerbtn .el-dialog__close {
  color: #fff;
  font-size: 20px;
}

/deep/ .el-dialog__headerbtn:hover .el-dialog__close {
  color: #ffd04b;
}

/deep/ .el-dialog__body {
  padding: 25px 30px 15px;
}

/deep/ .el-dialog__footer {
  padding: 15px 25px 20px;
  background: #fafafa;
  border-radius: 0 0 12px 12px;
}

/deep/ .el-form-item__label {
  font-weight: 500;
  color: #606266;
}
</style>
