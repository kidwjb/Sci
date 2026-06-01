<template>
  <div class="defense-publish-container">
    <el-card class="search-card">
      <div class="search-header">
        <i class="el-icon-search"></i>
        <span>筛选查询</span>
      </div>
      <el-form :inline="true" :model="searchModel" class="search-form">
        <el-form-item label="项目名称">
          <el-input v-model="searchModel.proName" placeholder="请输入项目名称" clearable prefix-icon="el-icon-office-building" />
        </el-form-item>
        <el-form-item label="答辩日期">
          <el-date-picker v-model="searchModel.defenseDate" type="date" placeholder="选择答辩日期" value-format="yyyy-MM-dd" clearable />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" @click="getDefenseList">查询</el-button>
          <el-button icon="el-icon-refresh" @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card class="table-card">
      <div slot="header" class="table-header">
        <span><i class="el-icon-mic"></i> 答辩安排列表</span>
        <span class="total-count">共 {{ total }} 条安排</span>
      </div>
      <el-table :data="defenseList" stripe border v-loading="loading">
        <el-table-column type="index" label="序号" width="60" align="center" />
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="defenseDate" label="答辩日期" width="120" align="center">
          <template slot-scope="scope">
            <span class="date-text">
              <i class="el-icon-calendar"></i> {{ scope.row.defenseDate }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseTime" label="答辩时间" width="100" align="center">
          <template slot-scope="scope">
            <span class="time-text">
              <i class="el-icon-time"></i> {{ scope.row.defenseTime }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseLocation" label="答辩地点" width="150" align="center">
          <template slot-scope="scope">
            <span class="location-text">
              <i class="el-icon-location"></i> {{ scope.row.defenseLocation }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="defenseCommittee" label="答辩委员会" min-width="180" show-overflow-tooltip align="center">
          <template slot-scope="scope">
            <el-tooltip :content="scope.row.defenseCommittee" placement="top">
              <span class="committee-text">{{ scope.row.defenseCommittee }}</span>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column label="答辩状态" width="100" align="center">
          <template slot-scope="scope">
            <el-tag :type="getDefenseStatusType(scope.row)" size="small" effect="plain">
              {{ getDefenseStatus(scope.row) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="publisherName" label="发布人" width="100" align="center" />
        <el-table-column prop="publishTime" label="发布时间" width="160" align="center">
          <template slot-scope="scope">
            <span class="publish-time">{{ formatTime(scope.row.publishTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="primary" size="small" icon="el-icon-edit" @click="openEditDialog(scope.row)">编辑</el-button>
            <el-button type="danger" size="small" icon="el-icon-delete" @click="deleteDefense(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[5, 10, 20, 50]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        class="pagination"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>

    <el-dialog :title="title" :visible.sync="dialogVisible" width="700px" class="defense-dialog" :close-on-click-modal="false" @close="clearForm">
      <el-card class="form-card" shadow="hover">
        <el-form ref="defenseFormRef" :model="defenseForm" :rules="rules" label-width="110px">
          <el-form-item label="选择项目" prop="proId">
            <el-select v-model="defenseForm.proId" placeholder="请选择答辩项目" filterable class="full-width">
              <el-option v-for="item in proList" :key="item.proId" :label="item.proName" :value="item.proId">
                <span>{{ item.proName }}</span>
                <span class="pro-info"> - {{ item.proChargeName }}</span>
              </el-option>
            </el-select>
          </el-form-item>
          <el-form-item label="答辩日期" prop="defenseDate">
            <el-date-picker v-model="defenseForm.defenseDate" type="date" placeholder="选择答辩日期" value-format="yyyy-MM-dd" class="full-width" />
          </el-form-item>
          <el-form-item label="答辩时间" prop="defenseTime">
            <el-time-picker v-model="defenseForm.defenseTime" placeholder="选择答辩时间" value-format="HH:mm:ss" class="full-width" />
          </el-form-item>
          <el-form-item label="答辩地点" prop="defenseLocation">
            <el-input v-model="defenseForm.defenseLocation" placeholder="请输入答辩地点，如：综合楼301会议室" prefix-icon="el-icon-location" />
          </el-form-item>
          <el-form-item label="答辩委员会" prop="defenseCommittee">
            <el-input v-model="defenseForm.defenseCommittee" placeholder="请输入委员会成员，多人以逗号分隔" prefix-icon="el-icon-user-solid">
              <template slot="append">
                <el-tooltip content="格式示例：张教授,李教授,王副教授" placement="top">
                  <i class="el-icon-question"></i>
                </el-tooltip>
              </template>
            </el-input>
          </el-form-item>
          <el-form-item label="答辩须知">
            <el-input v-model="defenseForm.defenseNotice" type="textarea" :rows="4" placeholder="请输入答辩须知，如：准备材料、注意事项等..." maxlength="500" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" icon="el-icon-check" @click="submitForm">{{ defenseForm.defenseId ? '保存修改' : '发布安排' }}</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import defenseApi from '@/api/defenseManage'
import proApi from '@/api/proManage'

export default {
  data() {
    return {
      loading: false,
      searchModel: {
        proName: '',
        defenseDate: '',
        pageNo: 1,
        pageSize: 10
      },
      defenseList: [],
      proList: [],
      total: 0,
      title: '发布答辩安排',
      dialogVisible: false,
      defenseForm: {
        defenseId: null,
        proId: null,
        defenseDate: '',
        defenseTime: '',
        defenseLocation: '',
        defenseCommittee: '',
        defenseNotice: '',
        publisherId: this.$store.state.user.userId
      },
      rules: {
        proId: [{ required: true, message: '请选择项目', trigger: 'change' }],
        defenseDate: [{ required: true, message: '请选择答辩日期', trigger: 'change' }],
        defenseTime: [{ required: true, message: '请选择答辩时间', trigger: 'change' }],
        defenseLocation: [{ required: true, message: '请输入答辩地点', trigger: 'blur' }],
        defenseCommittee: [{ required: true, message: '请输入答辩委员会成员', trigger: 'blur' }]
      }
    }
  },
  mounted() {
    this.getDefenseList()
    this.getProList()
  },
  methods: {
    getDefenseList() {
      this.loading = true
      defenseApi.getDefenseList(this.searchModel).then(res => {
        this.defenseList = res.data.rows
        this.total = res.data.total
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    getProList() {
      proApi.getProAuditList({ proStatusId: 20, pageNo: 1, pageSize: 100 }).then(res => {
        this.proList = res.data.rows
      })
    },
    resetSearch() {
      this.searchModel.proName = ''
      this.searchModel.defenseDate = ''
      this.searchModel.pageNo = 1
      this.getDefenseList()
    },
    formatTime(time) {
      if (!time) return '-'
      return time.substring(0, 16)
    },
    getDefenseStatus(row) {
      if (!row.defenseDate) return '待安排'
      const today = new Date()
      today.setHours(0, 0, 0, 0)
      const defenseDate = new Date(row.defenseDate)
      defenseDate.setHours(0, 0, 0, 0)
      if (defenseDate > today) return '待答辩'
      if (defenseDate.getTime() === today.getTime()) return '今日答辩'
      return '已完成'
    },
    getDefenseStatusType(row) {
      const status = this.getDefenseStatus(row)
      const typeMap = {
        '待安排': 'info',
        '待答辩': 'warning',
        '今日答辩': 'danger',
        '已完成': 'success'
      }
      return typeMap[status] || 'info'
    },
    openAddDialog() {
      this.title = '发布答辩安排'
      this.defenseForm.defenseId = null
      this.defenseForm.proId = null
      this.defenseForm.defenseDate = ''
      this.defenseForm.defenseTime = ''
      this.defenseForm.defenseLocation = ''
      this.defenseForm.defenseCommittee = ''
      this.defenseForm.defenseNotice = ''
      this.dialogVisible = true
    },
    openEditDialog(row) {
      this.title = '编辑答辩安排'
      this.defenseForm.defenseId = row.defenseId
      this.defenseForm.proId = row.proId
      this.defenseForm.defenseDate = row.defenseDate
      this.defenseForm.defenseTime = row.defenseTime
      this.defenseForm.defenseLocation = row.defenseLocation
      this.defenseForm.defenseCommittee = row.defenseCommittee
      this.defenseForm.defenseNotice = row.defenseNotice
      this.dialogVisible = true
    },
    submitForm() {
      this.$refs.defenseFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: this.defenseForm.defenseId ? '正在保存...' : '正在发布...' })
          if (this.defenseForm.defenseId) {
            defenseApi.updateDefense(this.defenseForm).then(() => {
              loading.close()
              this.$message.success('更新成功')
              this.dialogVisible = false
              this.getDefenseList()
            }).catch(() => {
              loading.close()
            })
          } else {
            defenseApi.addDefense(this.defenseForm).then(() => {
              loading.close()
              this.$message.success('发布成功')
              this.dialogVisible = false
              this.getDefenseList()
            }).catch(() => {
              loading.close()
            })
          }
        }
      })
    },
    deleteDefense(row) {
      this.$confirm('确定删除该答辩安排？此操作不可恢复。', '删除确认', {
        confirmButtonText: '确定删除',
        cancelButtonText: '取消',
        type: 'error',
        iconClass: 'el-icon-warning'
      }).then(() => {
        defenseApi.deleteDefense(row.defenseId).then(() => {
          this.$message.success('删除成功')
          this.getDefenseList()
        })
      })
    },
    clearForm() {
      this.$refs.defenseFormRef && this.$refs.defenseFormRef.resetFields()
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getDefenseList()
    },
    handleCurrentChange(page) {
      this.searchModel.pageNo = page
      this.getDefenseList()
    }
  }
}
</script>

<style scoped>
.defense-publish-container {
  padding: 20px;
  background: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.search-card {
  margin-bottom: 20px;
  border-radius: 8px;
}

.search-header {
  font-size: 16px;
  font-weight: 600;
  color: #409eff;
  margin-bottom: 20px;
  padding-bottom: 10px;
  border-bottom: 1px solid #ebeef5;
}

.search-header i {
  margin-right: 8px;
}

.search-form {
  margin-top: 10px;
}

.search-form >>> .el-form-item {
  margin-bottom: 0;
}

.search-form >>> .el-input {
  width: 220px;
}

.table-card {
  border-radius: 8px;
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.table-header i {
  margin-right: 8px;
  color: #e6a23c;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
}

.date-text,
.time-text,
.location-text {
  color: #606266;
}

.date-text i,
.time-text i,
.location-text i {
  margin-right: 4px;
  color: #409eff;
}

.committee-text {
  color: #606266;
  font-size: 13px;
}

.publish-time {
  color: #909399;
  font-size: 13px;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.defense-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #e6a23c 0%, #f5c76c 100%);
  color: #fff;
  padding: 15px 20px;
}

.defense-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.defense-dialog >>> .el-dialog__close {
  color: #fff;
}

.form-card {
  border-radius: 8px;
}

.full-width {
  width: 100%;
}

.pro-info {
  color: #909399;
  font-size: 12px;
  float: right;
}

.dialog-footer {
  text-align: right;
}

.table-card >>> .el-table th {
  background-color: #fafafa;
  color: #606266;
  font-weight: 600;
}

.table-card >>> .el-table tr:hover > td {
  background-color: #fffaf0;
}
</style>
