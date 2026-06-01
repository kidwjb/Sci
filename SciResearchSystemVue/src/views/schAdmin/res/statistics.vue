<template>
  <div>
    <el-card id="search">
      <el-row>
        <el-col :span="20">
          <el-input v-model="searchModel.resName" placeholder="成果名" clearable />
          <el-select v-model="searchModel.resultsTypeId" placeholder="成果类别" filterable clearable>
            <el-option v-for="item in resultsTypeList" :key="item.resultsTypeId" :label="item.resultsTypeDesc" :value="item.resultsTypeId" />
          </el-select>
          <el-button type="primary" icon="el-icon-search" round @click="getResList">查询</el-button>
        </el-col>
      </el-row>
    </el-card>
    <el-card>
      <el-table :data="resList" stripe>
        <el-table-column label="序号" width="60">
          <template slot-scope="scope">{{ (searchModel.pageNo - 1) * searchModel.pageSize + scope.$index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="resName" label="成果名称" width="200" />
        <el-table-column prop="resultsTypeDesc" label="成果类别" width="120" />
        <el-table-column prop="statusDesc" label="状态" width="100">
          <template slot-scope="scope">
            <el-tag>{{ scope.row.statusDesc }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="resDesc" label="成果描述" show-overflow-tooltip />
        <el-table-column label="操作" width="100">
          <template slot-scope="scope">
            <el-button type="text" @click="viewDetail(scope.row)">查看</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
        :current-page="searchModel.pageNo"
        :page-sizes="[10, 20, 50]"
        :page-size="searchModel.pageSize"
        layout="total, sizes, prev, pager, next"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </el-card>
  </div>
</template>

<script>
import resultsTypeApi from '@/api/resultsTypeManage'
import resultsApi from '@/api/resultsManage'

export default {
  name: 'SchAdminResStatistics',
  data() {
    return {
      searchModel: {
        resName: '',
        resultsTypeId: null,
        pageNo: 1,
        pageSize: 10
      },
      resList: [],
      resultsTypeList: [],
      total: 0
    }
  },
  created() {
    this.getAllResType()
    this.getResList()
  },
  methods: {
    getAllResType() {
      resultsTypeApi.getAllResultsTypeList().then(res => {
        this.resultsTypeList = res.data
      })
    },
    getResList() {
      resultsApi.getResList(this.searchModel).then(res => {
        this.resList = res.data.records
        this.total = res.data.total
      })
    },
    handleSizeChange(size) {
      this.searchModel.pageSize = size
      this.getResList()
    },
    handleCurrentChange(pageNo) {
      this.searchModel.pageNo = pageNo
      this.getResList()
    },
    viewDetail(row) {
      this.$message.info('查看成果详情: ' + row.resName)
    }
  }
}
</script>
