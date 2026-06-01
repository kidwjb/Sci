<!-- views/sys/resultsType.vue - 成果类型管理 -->
<template>
  <div>
    <el-card id="search" class="search-card">
      <div class="search-title"><i class="el-icon-search"></i> 条件筛选</div>
      <el-row :gutter="20">
        <el-col :span="18">
          <div class="search-inputs">
            <el-input v-model="searchModel.resultsTypeName" placeholder="成果类型名称" clearable class="search-item results-type-search-input">
              <template slot="prepend"><i class="el-icon-trophy"></i></template>
            </el-input>
          </div>
        </el-col>
        <el-col :span="6" align="right">
          <el-button type="primary" icon="el-icon-search" @click="getResultsTypeList" class="btn-search">查询</el-button>
          <span class="btn-add-text btn-add-blue" @click="openEditUI()">
            <i class="el-icon-plus"></i> 新增类型
          </span>
        </el-col>
      </el-row>
    </el-card>
    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-s-grid"></i> 成果类型列表</span>
        <span class="table-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="resultsTypeList" stripe style="width: 100%">
        <el-table-column label="序号" width="60" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo-1)*searchModel.pageSize+scope.$index+1 }}</template>
        </el-table-column>
        <el-table-column prop="resultsTypeName" label="类型名称" min-width="150" align="center" />
        <el-table-column prop="resultsTypeDesc" label="类型描述" min-width="200" align="center" />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column prop="updateTime" label="更新时间" width="180" align="center" />
        <el-table-column label="操作" width="120" align="center">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-edit" circle size="mini" @click="openEditUI(scope.row)" />
            <el-button type="danger" icon="el-icon-delete" circle size="mini" @click="deleteResultsType(scope.row)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
    <el-pagination :current-page="searchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="searchModel.pageSize"
                   layout="total, sizes, prev, pager, next, jumper" :total="total" @size-change="handleSizeChange" @current-change="handleCurrentChange" />
    <el-dialog :title="title" :visible.sync="dialogFormVisible" width="520px" @close="clearForm" class="custom-dialog">
      <div class="dialog-header">
        <div class="dialog-header-icon">
          <i :class="title === '新增类型' ? 'el-icon-plus' : 'el-icon-edit'"></i>
        </div>
        <div class="dialog-header-info">
          <h3>{{ title }}</h3>
          <p>{{ title === '新增类型' ? '创建新的成果类型' : '修改成果类型信息' }}</p>
        </div>
      </div>
      <el-form ref="resultsTypeFormRef" :model="resultsTypeForm" :rules="rules" label-width="100px" class="dialog-form">
        <el-form-item label="类型名称" prop="resultsTypeName">
          <el-input v-model="resultsTypeForm.resultsTypeName" placeholder="请输入类型名称" prefix-icon="el-icon-trophy" clearable />
        </el-form-item>
        <el-form-item label="类型描述" prop="resultsTypeDesc">
          <el-input v-model="resultsTypeForm.resultsTypeDesc" type="textarea" :rows="4" placeholder="请输入类型描述" maxlength="200" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button class="btn-cancel" @click="dialogFormVisible=false">
          <i class="el-icon-close"></i> 取消
        </el-button>
        <el-button type="primary" class="btn-confirm" @click="saveResultsType">
          <i class="el-icon-check"></i> 确定
        </el-button>
      </div>
    </el-dialog>
  </div>
</template>
<script>
import resTypeApi from '@/api/resultsTypeManage'
export default {
  data() {
    return {
      resultsTypeList: [], total: 0, title: '', dialogFormVisible: false,
      searchModel: { pageNo: 1, pageSize: 10, resultsTypeName: '' },
      resultsTypeForm: {}, rules: { resultsTypeName: [{required:true,message:'请输入类型名称',trigger:'blur'}] }
    }
  },
  created() { this.getResultsTypeList() },
  methods: {
    getResultsTypeList() { resTypeApi.getResultsTypeList(this.searchModel).then(response => { this.resultsTypeList=response.data.rows; this.total=response.data.total }) },
    handleSizeChange(pageSize) { this.searchModel.pageSize=pageSize; this.getResultsTypeList() },
    handleCurrentChange(pageNo) { this.searchModel.pageNo=pageNo; this.getResultsTypeList() },
    openEditUI(row) { this.title=row?'编辑类型':'新增类型'; this.resultsTypeForm=row?{...row}:{}; this.dialogFormVisible=true },
    saveResultsType() { this.$refs.resultsTypeFormRef.validate(valid => { if(valid) { resTypeApi.saveResultsType(this.resultsTypeForm).then(() => { this.$message.success('保存成功'); this.dialogFormVisible=false; this.getResultsTypeList() }) } }) },
    deleteResultsType(row) { this.$confirm('确认删除?').then(() => { resTypeApi.deleteResultsType(row.resultsTypeId).then(() => { this.$message.success('删除成功'); this.getResultsTypeList() }) }) },
    clearForm() { this.resultsTypeForm={}; this.$refs.resultsTypeFormRef.clearValidate() }
  }
}
</script>

<style>
#search .el-input {
  width: 200px;
}

.results-type-search-input {
  width: 300px !important;
}

.results-type-search-input .el-input__inner {
  width: 300px;
  transition: all 0.3s ease;
}

.results-type-search-input .el-input__inner:focus {
  width: 320px;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 12px;
  transition: all 0.3s;
}

.search-card:hover {
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.search-title {
  font-size: 15px;
  font-weight: 600;
  color: #409EFF;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 2px solid #ecf5ff;
}

.search-title i {
  margin-right: 5px;
}

.search-inputs {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.search-item {
  flex: 1;
  min-width: 150px;
}

.btn-search {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  padding: 12px 25px;
  font-weight: 500;
  border-radius: 20px;
}

.btn-search:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
}

.btn-add-text.btn-add-blue {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.3);
}

.btn-add-text.btn-add-blue:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.btn-add-text {
  display: inline-block;
  padding: 10px 20px;
  background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%);
  color: #fff;
  border-radius: 20px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 500;
  margin-left: 10px;
  box-shadow: 0 2px 8px rgba(103, 194, 58, 0.3);
  transition: all 0.3s ease;
  vertical-align: middle;
}

.btn-add-text:hover {
  background: linear-gradient(135deg, #85ce61 0%, #67C23A 100%);
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.4);
  transform: translateY(-1px);
}

.btn-add-text i {
  margin-right: 5px;
}

.table-card {
  border-radius: 12px;
  margin-bottom: 20px;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.table-header i {
  color: #409EFF;
  margin-right: 5px;
}

.table-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.el-pagination {
  text-align: right;
  padding: 20px 10px;
  background: #fff;
  border-radius: 8px;
}

.custom-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 0;
  position: relative;
}

.custom-dialog .el-dialog__header::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #E6A23C, #409EFF, #67C23A);
}

.custom-dialog .el-dialog__title {
  color: #fff !important;
  font-weight: 600;
  display: none;
}

.custom-dialog .el-dialog__headerbtn {
  top: 15px;
  right: 20px;
}

.custom-dialog .el-dialog__headerbtn .el-dialog__close {
  color: #fff !important;
  font-size: 18px;
}

.dialog-header {
  display: flex;
  align-items: center;
  padding: 20px 25px 15px;
  background: linear-gradient(135deg, #f0f9ff 0%, #ecf5ff 100%);
  border-bottom: 1px solid #e4e7ed;
  margin: -10px -30px 15px;
}

.dialog-header-icon {
  width: 48px;
  height: 48px;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 15px;
}

.dialog-header-icon i {
  font-size: 24px;
  color: #fff;
}

.dialog-header-info h3 {
  margin: 0 0 5px;
  color: #303133;
  font-size: 16px;
}

.dialog-header-info p {
  margin: 0;
  color: #909399;
  font-size: 13px;
}

.dialog-form {
  padding: 10px 5px;
}

.dialog-form .el-form-item__label {
  color: #303133;
  font-weight: 500;
  padding: 8px 12px 8px 0;
}

.dialog-form .el-input__inner {
  border-radius: 6px;
  border-color: #dcdfe6;
  transition: all 0.3s;
  height: 38px;
}

.dialog-form .el-input__inner:focus {
  border-color: #409EFF;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.dialog-form .el-textarea__inner {
  border-radius: 6px;
  border-color: #dcdfe6;
  transition: all 0.3s;
  resize: none;
  padding: 12px;
}

.dialog-form .el-textarea__inner:focus {
  border-color: #409EFF;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.dialog-form .el-input__prefix {
  color: #409EFF;
}

.dialog-footer {
  padding: 15px 20px;
  text-align: right;
  border-top: 1px solid #e4e7ed;
  margin-top: 10px;
}

.dialog-footer .btn-cancel {
  padding: 10px 24px;
  border-radius: 20px;
  font-weight: 500;
  background: #fff;
  border: 1px solid #dcdfe6;
  color: #606266;
  transition: all 0.3s;
}

.dialog-footer .btn-cancel:hover {
  border-color: #409EFF;
  color: #409EFF;
}

.dialog-footer .btn-confirm {
  padding: 10px 24px;
  border-radius: 20px;
  font-weight: 500;
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  border: none;
  transition: all 0.3s;
  margin-left: 10px;
}

.dialog-footer .btn-confirm:hover {
  background: linear-gradient(135deg, #66b1ff 0%, #409EFF 100%);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.dialog-footer .el-button i {
  margin-right: 5px;
}
</style>
