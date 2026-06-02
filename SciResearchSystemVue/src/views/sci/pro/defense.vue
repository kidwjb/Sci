<template>
  <div class="defense-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <div class="header-content">
        <h2><i class="el-icon-mic"></i> 我的答辩安排</h2>
        <p class="subtitle">查看和管理您的答辩安排信息</p>
      </div>
    </div>

    <!--页面标题-->
    <el-card class="table-card" shadow="hover">
      <div slot="header" class="card-header">
        <span><i class="el-icon-mic" /> 我的答辩安排</span>
        <span class="total-count">共 {{ total }} 条记录</span>
      </div>
      <el-table :data="defenseList" stripe border highlight-current-row class="pro-table">
        <el-table-column label="序号" width="70" align="center">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
        <el-table-column prop="defenseDate" label="答辩日期" width="120" align="center">
          <template slot-scope="scope">
            <i class="el-icon-calendar" /> {{ scope.row.defenseDate }}
          </template>
        </el-table-column>
        <el-table-column prop="defenseTime" label="答辩时间" width="100" align="center">
          <template slot-scope="scope">
            <el-tag type="warning" size="small">{{ scope.row.defenseTime }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="defenseLocation" label="答辩地点" width="150" align="center">
          <template slot-scope="scope">
            <i class="el-icon-location" /> {{ scope.row.defenseLocation }}
          </template>
        </el-table-column>
        <el-table-column prop="defenseCommittee" label="答辩委员会" min-width="150" show-overflow-tooltip align="center" />
        <el-table-column prop="defenseResult" label="答辩结果" width="100" align="center">
          <template slot-scope="scope">
            <el-tag v-if="scope.row.defenseResult" :type="getResultType(scope.row.defenseResult)">
              <i :class="getResultIcon(scope.row.defenseResult)" /> {{ scope.row.defenseResult }}
            </el-tag>
            <el-tag v-else type="info" size="small">
              <i class="el-icon-time" /> 待答辩
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center" fixed="right">
          <template slot-scope="scope">
            <el-button type="primary" icon="el-icon-view" size="mini" @click="viewDetail(scope.row)">详情</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!--分页-->
    <el-pagination
      :current-page="searchModel.pageNo"
      :page-sizes="[5, 10, 20, 50]"
      :page-size="searchModel.pageSize"
      layout="total, sizes, prev, pager, next, jumper"
      :total="total"
      @size-change="handleSizeChange"
      @current-change="handleCurrentChange"
    />

    <!--答辩详情对话框-->
    <el-dialog title="答辩详情" :visible.sync="detailDialogVisible" width="650px" class="detail-dialog">
      <el-descriptions :column="2" border class="detail-descriptions">
        <el-descriptions-item label="项目名称" :span="2">{{ detailForm.proName }}</el-descriptions-item>
        <el-descriptions-item label="答辩日期">
          <i class="el-icon-calendar" /> {{ detailForm.defenseDate }}
        </el-descriptions-item>
        <el-descriptions-item label="答辩时间">
          <el-tag type="warning" size="small">{{ detailForm.defenseTime }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="答辩地点">
          <i class="el-icon-location" /> {{ detailForm.defenseLocation }}
        </el-descriptions-item>
        <el-descriptions-item label="答辩时长">{{ detailForm.defenseDuration || '20-30分钟' }}</el-descriptions-item>
        <el-descriptions-item label="答辩委员会" :span="2">{{ detailForm.defenseCommittee }}</el-descriptions-item>
        <el-descriptions-item label="答辩须知" :span="2">
          <div class="notice-content">{{ detailForm.defenseNotice || '请提前15分钟到达答辩地点做好准备' }}</div>
        </el-descriptions-item>
        <el-descriptions-item v-if="detailForm.defenseResult" label="答辩结果">
          <el-tag :type="getResultType(detailForm.defenseResult)" size="medium">
            <i :class="getResultIcon(detailForm.defenseResult)" /> {{ detailForm.defenseResult }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item v-if="detailForm.defenseScore" label="答辩评分">
          <el-rate v-model="detailForm.defenseScore" disabled text-color="#ff9900" />
        </el-descriptions-item>
        <el-descriptions-item v-if="detailForm.defenseComment" label="答辩评语" :span="2">
          <div class="comment-content">{{ detailForm.defenseComment }}</div>
        </el-descriptions-item>
      </el-descriptions>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="detailDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import defenseApi from '@/api/defenseManage'

export default {
  data() {
    return {
      searchModel: {
        userId: this.$store.state.user.userId,
        pageNo: 1,
        pageSize: 10
      },
      defenseList: [],
      total: 0,
      detailDialogVisible: false,
      detailForm: {}
    }
  },
  mounted() {
    this.getDefenseList()
  },
  methods: {
    getDefenseList() {
      defenseApi.getSciDefenseList(this.searchModel).then(res => {
        this.defenseList = res.data.rows
        this.total = res.data.total
      })
    },
    viewDetail(row) {
      this.detailForm = { ...row }
      this.detailDialogVisible = true
    },
    getResultType(result) {
      const typeMap = {
        '优秀': 'success',
        '通过': 'success',
        '良好': 'warning',
        '合格': 'info',
        '不通过': 'danger'
      }
      return typeMap[result] || 'info'
    },
    getResultIcon(result) {
      const iconMap = {
        '优秀': 'el-icon-star-on',
        '通过': 'el-icon-circle-check',
        '良好': 'el-icon-circle-check',
        '合格': 'el-icon-check',
        '不通过': 'el-icon-circle-close'
      }
      return iconMap[result] || 'el-icon-question'
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.searchModel.pageNo = 1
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
.defense-container {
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

.table-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.table-card /deep/ .el-card__header {
  padding: 12px 20px;
  background-color: #f5f7fa;
}

.table-card /deep/ .el-card__header {
  padding: 12px 20px;
  background-color: #f5f7fa;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header span:first-child {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 8px;
}

.card-header i {
  margin-right: 8px;
  color: #409EFF;
}

.total-count {
  font-size: 13px;
  color: #909399;
}

.pro-table {
  font-size: 13px;
}

.pro-table /deep/ .el-table__header th {
  background-color: #f5f7fa;
  color: #606266;
  font-weight: 600;
}

.pro-table /deep/ .cell {
  padding-left: 8px;
  padding-right: 8px;
}

.pro-table /deep/ .el-tag {
  display: inline-flex;
  align-items: center;
}

.pro-table /deep/ .el-tag i {
  margin-right: 4px;
}

.detail-dialog /deep/ .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
  padding: 15px 20px;
}

.detail-dialog /deep/ .el-dialog__title {
  color: #fff;
  font-size: 16px;
  font-weight: 600;
}

.detail-dialog /deep/ .el-dialog__close {
  color: #fff;
}

.detail-dialog /deep/ .el-dialog__body {
  padding: 20px;
}

.detail-descriptions {
  font-size: 14px;
}

.detail-descriptions /deep/ .el-descriptions-item__label {
  font-weight: 600;
  color: #606266;
}

.notice-content,
.comment-content {
  padding: 8px 12px;
  background-color: #f5f7fa;
  border-radius: 4px;
  line-height: 1.6;
}

.dialog-footer {
  text-align: right;
}

.dialog-footer /deep/ .el-button {
  padding: 9px 20px;
}
</style>
