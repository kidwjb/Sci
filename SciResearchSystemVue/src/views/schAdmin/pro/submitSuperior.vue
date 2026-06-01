<template>
  <div>
    <el-card id="search">
      <el-row>
        <el-col :span="20">
          <el-input v-model="searchModel.proName" placeholder="项目名" clearable />
          <el-select v-model="searchModel.proStatusId" placeholder="项目状态" filterable clearable>
            <el-option v-for="item in statusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
          </el-select>
          <el-button type="primary" icon="el-icon-search" round @click="getProjectList">查询</el-button>
        </el-col>
      </el-row>
    </el-card>

    <el-card>
      <el-table :data="projectList" stripe>
        <el-table-column label="序号" width="60">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="proName" label="项目名称" width="200" />
        <el-table-column prop="userName" label="负责人" width="100" />
        <el-table-column prop="proSubject" label="学科" width="100" />
        <el-table-column prop="proLevel" label="项目层次" width="100" />
        <el-table-column prop="statusName" label="状态" width="120">
          <template slot-scope="scope">
            <el-tag :type="scope.row.proStatusId === 13 ? 'success' : 'warning'">{{ scope.row.statusName }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="startDate" label="开始日期" width="110" />
        <el-table-column prop="endDate" label="结束日期" width="110" />
        <el-table-column label="操作" width="150">
          <template slot-scope="scope">
            <el-button v-if="scope.row.proStatusId === 13" type="primary" size="small" @click="submitToSuperior(scope.row)">提交上级</el-button>
            <el-button type="text" @click="viewDetail(scope.row)">查看</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[10, 20, 50, 100]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>
  </div>
</template>

<script>
import { getList, submitSuperior as submitSuperiorApi, getAllStatus } from '@/api/proManage'

export default {
  name: 'SchProSubmitSuperior',
  data() {
    return {
      searchModel: {
        proName: '',
        proStatusId: 13,
        pageNo: 1,
        pageSize: 10
      },
      projectList: [],
      statusList: [],
      total: 0
    }
  },
  created() {
    this.getAllStatus()
    this.getProjectList()
  },
  methods: {
    getAllStatus() {
      getAllStatus().then(res => {
        this.statusList = res.data
      })
    },
    getProjectList() {
      getList(this.searchModel).then(res => {
        this.projectList = res.data.rows
        this.total = res.data.total
      })
    },
    submitToSuperior(row) {
      this.$confirm('确认将此项目提交给上级部门审核?', '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        submitSuperiorApi({ proId: row.proId }).then(() => {
          this.$message.success('提交成功')
          this.getProjectList()
        })
      })
    },
    viewDetail(row) {
      this.$message.info('查看详情功能')
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getProjectList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getProjectList()
    }
  }
}
</script>
