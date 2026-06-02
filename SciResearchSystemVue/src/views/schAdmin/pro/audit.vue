<!-- eslint-disable vue/html-closing-bracket-newline -->
<!-- eslint-disable vue/html-indent -->
<!-- eslint-disable vue/max-attributes-per-line -->
<template>
  <div class="audit-container">
    <!-- 页面标题 + 统计数字 -->
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-s-check"></i>
        <h2>项目审核管理</h2>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-total" :class="{ active: activeTab === 'declaration' || activeTab === 'interim' || activeTab === 'conclusion' || activeTab === 'extension' }">
          <span class="stat-value">{{ currentStats.pending }}</span>
          <span class="stat-label">{{ currentStats.pendingLabel }}</span>
        </div>
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ currentStats.today }}</span>
          <span class="stat-label">今日提交</span>
        </div>
        <div class="stat-item stat-progress">
          <span class="stat-value">{{ currentStats.passed }}</span>
          <span class="stat-label">本月通过</span>
        </div>
        <div class="stat-item stat-completed">
          <span class="stat-value">{{ currentStats.rejected }}</span>
          <span class="stat-label">本月驳回</span>
        </div>
      </div>
    </div>

    <!-- 主审核Tab -->
    <el-card class="main-card" shadow="never">
      <el-tabs v-model="activeTab" type="border-card" @tab-click="handleTabClick">
        <!-- 申报审核 -->
        <el-tab-pane label="申报审核" name="declaration">
          <el-card class="search-card" shadow="never">
            <el-collapse>
              <el-collapse-item title="高级筛选" name="search">
                <el-form :inline="true" :model="declSearchModel" class="search-form">
                  <el-row :gutter="16">
                    <el-col :span="8">
                      <el-form-item label="项目名称">
                        <el-input v-model="declSearchModel.proName" placeholder="请输入项目名称" clearable size="small" />
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目负责人">
                        <el-select v-model="declSearchModel.proChargeId" placeholder="请选择负责人" filterable clearable size="small">
                          <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                        </el-select>
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目学科">
                        <el-input v-model="declSearchModel.proSubject" placeholder="请输入学科" clearable size="small" />
                      </el-form-item>
                    </el-col>
                  </el-row>
                  <el-row :gutter="16">
                    <el-col :span="24" style="text-align: right; padding-right: 40px;">
                      <el-button type="primary" icon="el-icon-search" size="small" @click="getDeclList">查询</el-button>
                      <el-button icon="el-icon-refresh" size="small" @click="resetDeclSearch">重置</el-button>
                    </el-col>
                  </el-row>
                </el-form>
              </el-collapse-item>
            </el-collapse>
          </el-card>

          <!-- 批量操作 -->
          <el-card class="table-toolbar" shadow="never" v-if="declSelectedProjects.length > 0">
            <div class="selection-info">
              <span>已选择 <el-tag type="primary">{{ declSelectedProjects.length }}</el-tag> 项</span>
              <el-button type="success" size="small" icon="el-icon-check" @click="declBatchPass">批量通过</el-button>
              <el-button type="danger" size="small" icon="el-icon-close" @click="declBatchReject">批量驳回</el-button>
              <el-button type="text" icon="el-icon-delete" @click="declClearSelection">清空选择</el-button>
            </div>
          </el-card>

          <!-- 表格列表 -->
          <el-card class="table-card" shadow="never">
            <div slot="header" class="table-header">
              <span><i class="el-icon-document" /> 申报审核列表</span>
            </div>
            <el-table :data="declProList" stripe border v-loading="declLoading" @selection-change="declSelectionChange">
              <el-table-column type="selection" width="50" align="center" />
              <el-table-column label="序号" width="80" align="center"><template slot-scope="scope">{{ (declSearchModel.pageNo - 1) * declSearchModel.pageSize + scope.$index + 1 }}</template></el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip>
                <template slot-scope="scope">
                  <el-tooltip :content="scope.row.proName" placement="top" :open-delay="300">
                    <span class="pro-name-cell">{{ scope.row.proName }}</span>
                  </el-tooltip>
                </template>
              </el-table-column>
              <el-table-column prop="proChargeName" label="负责人" width="120" align="center" />
              <el-table-column prop="schoolDesc" label="所属学院" width="140" align="center" show-overflow-tooltip />
              <el-table-column prop="proSubject" label="学科" width="120" align="center" />
              <el-table-column prop="statusDesc" label="项目状态" width="250" align="center">
                <template slot-scope="scope">
                  <el-tag :type="getStatusType(scope.row.proStatusId)" effect="dark" size="small">
                    <i :class="getStatusIcon(scope.row.proStatusId)" /> {{ scope.row.statusDesc }}
                  </el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="budget" label="预算(元)" width="110" align="center"><template slot-scope="scope"><span class="budget-text">{{ formatBudget(scope.row.budget) }}</span></template></el-table-column>
              <el-table-column prop="submitTime" label="提交时间" width="160" align="center" />
              <el-table-column label="操作" width="200" fixed="right" align="center">
                <template slot-scope="scope">
                  <el-button type="text" size="small" icon="el-icon-view" @click="openDeclDetail(scope.row)">详情</el-button>
                  <el-divider direction="vertical" />
                  <el-button type="text" size="small" icon="el-icon-upload2" class="pass-btn" @click="declSubmitHigher(scope.row)">通过</el-button>
                  <el-button type="text" size="small" icon="el-icon-close" class="reject-btn" @click="openDeclReject(scope.row)">驳回</el-button>
                </template>
              </el-table-column>
            </el-table>
            <div class="pagination-wrapper"><el-pagination :current-page="declSearchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="declSearchModel.pageSize" layout="total, sizes, prev, pager, next, jumper" :total="declTotal" @size-change="declSizeChange" @current-change="declPageChange" background /></div>
          </el-card>
        </el-tab-pane>

        <!-- 中期检查 -->
        <el-tab-pane label="中期检查" name="interim">
          <el-card class="search-card" shadow="never">
            <el-collapse>
              <el-collapse-item title="高级筛选" name="search">
                <el-form :inline="true" :model="declSearchModel" class="search-form">
                  <el-row :gutter="16">
                    <el-col :span="8">
                      <el-form-item label="项目名称">
                        <el-input v-model="declSearchModel.proName" placeholder="请输入项目名称" clearable size="small" />
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目负责人">
                        <el-select v-model="declSearchModel.proChargeId" placeholder="请选择负责人" filterable clearable size="small">
                          <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                        </el-select>
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目学科">
                        <el-input v-model="declSearchModel.proSubject" placeholder="请输入学科" clearable size="small" />
                      </el-form-item>
                    </el-col>
                  </el-row>
                  <el-row :gutter="16">
                    <el-col :span="24" style="text-align: right; padding-right: 40px;">
                      <el-button type="primary" icon="el-icon-search" size="small" @click="getDeclList">查询</el-button>
                      <el-button icon="el-icon-refresh" size="small" @click="resetDeclSearch">重置</el-button>
                    </el-col>
                  </el-row>
                </el-form>
              </el-collapse-item>
            </el-collapse>
          </el-card>

          <el-card class="table-toolbar" shadow="never" v-if="interimSelectedProjects.length > 0">
            <div class="selection-info">
              <span>已选择 <el-tag type="primary">{{ interimSelectedProjects.length }}</el-tag> 项</span>
              <el-button type="success" size="small" icon="el-icon-check" @click="interimBatchPass">批量通过</el-button>
              <el-button type="danger" size="small" icon="el-icon-close" @click="interimBatchReject">批量驳回</el-button>
              <el-button type="text" icon="el-icon-delete" @click="interimClearSelection">清空选择</el-button>
            </div>
          </el-card>

          <el-card class="table-card" shadow="never">
            <div slot="header" class="table-header">
              <span><i class="el-icon-document" /> 中期检查列表</span>
            </div>
            <el-table :data="interimProList" stripe border v-loading="interimLoading" @selection-change="interimSelectionChange">
              <el-table-column type="selection" width="50" align="center" />
              <el-table-column label="序号" width="70" align="center"><template slot-scope="scope">{{ (interimSearchModel.pageNo - 1) * interimSearchModel.pageSize + scope.$index + 1 }}</template></el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip />
              <el-table-column prop="proChargeName" label="负责人" width="100" align="center" />
              <el-table-column prop="schoolDesc" label="所属单位" width="140" align="center" show-overflow-tooltip />
              <el-table-column prop="proSubject" label="学科" width="120" align="center" />
              <el-table-column prop="statusDesc" label="状态" width="250" align="center"><template slot-scope="scope"><el-tag :type="getStatusType(scope.row.proStatusId)" size="small" effect="light">{{ scope.row.statusDesc }}</el-tag></template></el-table-column>
              <el-table-column prop="budget" label="预算(元)" width="110" align="center"><template slot-scope="scope"><span class="budget-text">{{ formatBudget(scope.row.budget) }}</span></template></el-table-column>
              <el-table-column prop="submitTime" label="提交时间" width="160" align="center" />
              <el-table-column label="操作" width="200" fixed="right" align="center">
                <template slot-scope="scope">
                  <el-button type="text" size="small" icon="el-icon-view" @click="openInterimDetail(scope.row)">详情</el-button>
                  <el-divider direction="vertical" />
                  <el-button type="text" size="small" icon="el-icon-check" class="pass-btn" @click="interimPass(scope.row)">通过</el-button>
                  <el-button type="text" size="small" icon="el-icon-close" class="reject-btn" @click="openInterimReject(scope.row)">驳回</el-button>
                </template>
              </el-table-column>
            </el-table>
            <div class="pagination-wrapper"><el-pagination :current-page="interimSearchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="interimSearchModel.pageSize" layout="total, sizes, prev, pager, next, jumper" :total="interimTotal" @size-change="interimSizeChange" @current-change="interimPageChange" background /></div>
          </el-card>
        </el-tab-pane>

        <!-- 结题审核 -->
        <el-tab-pane label="结题审核" name="conclusion">
          <el-card class="search-card" shadow="never">
            <el-collapse>
              <el-collapse-item title="高级筛选" name="search">
                <el-form :inline="true" :model="declSearchModel" class="search-form">
                  <el-row :gutter="16">
                    <el-col :span="8">
                      <el-form-item label="项目名称">
                        <el-input v-model="declSearchModel.proName" placeholder="请输入项目名称" clearable size="small" />
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目负责人">
                        <el-select v-model="declSearchModel.proChargeId" placeholder="请选择负责人" filterable clearable size="small">
                          <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                        </el-select>
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目学科">
                        <el-input v-model="declSearchModel.proSubject" placeholder="请输入学科" clearable size="small" />
                      </el-form-item>
                    </el-col>
                  </el-row>
                  <el-row :gutter="16">
                    <el-col :span="24" style="text-align: right; padding-right: 40px;">
                      <el-button type="primary" icon="el-icon-search" size="small" @click="getDeclList">查询</el-button>
                      <el-button icon="el-icon-refresh" size="small" @click="resetDeclSearch">重置</el-button>
                    </el-col>
                  </el-row>
                </el-form>
              </el-collapse-item>
            </el-collapse>
          </el-card>

          <el-card class="table-card" shadow="never">
            <div slot="header" class="table-header">
              <span><i class="el-icon-document-checked" /> 结题审核列表</span>
              <span class="total-count">共 {{ conclTotal }} 条待审核项目</span>
            </div>
            <el-table :data="conclProList" stripe border v-loading="conclLoading">
              <el-table-column type="index" label="序号" width="60" align="center" />
              <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
              <el-table-column prop="proChargeName" label="项目负责人" width="100" align="center" />
              <el-table-column prop="schoolDesc" label="所属学院" width="120" align="center" />
              <el-table-column prop="budget" label="项目预算(元)" width="120" align="center"><template slot-scope="scope"><span class="budget-text">{{ scope.row.budget | formatMoney }}</span></template></el-table-column>
              <el-table-column prop="statusDesc" label="项目状态" width="250" align="center"><template slot-scope="scope"><el-tag :type="getConclStatusType(scope.row.proStatusId)" size="small">{{ scope.row.statusDesc }}</el-tag></template></el-table-column>
              <el-table-column label="结题材料" width="120" align="center">
                <template slot-scope="scope">
                  <el-button v-if="scope.row.proEndfileUrl" type="text" size="small" @click="viewConclMaterials(scope.row)"><i class="el-icon-paperclip"></i> 查看材料</el-button>
                  <span v-else class="no-material">暂无材料</span>
                </template>
              </el-table-column>
              <el-table-column label="操作" width="200" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" size="small" icon="el-icon-view" @click="openConclDetail(scope.row)">详情</el-button>
                  <el-button v-if="scope.row.proStatusId === 16" type="text" size="small" icon="el-icon-edit" class="pass-btn" @click="openConclAudit(scope.row)">审核</el-button>
                  <el-button v-if="scope.row.proStatusId === 17" type="text" size="small" icon="el-icon-upload2" class="submit-btn" @click="submitConclToHigher(scope.row)">上报</el-button>
                  <el-button type="info" size="small" icon="el-icon-document" @click="viewConclOpinion(scope.row.proId)">意见</el-button>
                </template>
              </el-table-column>
            </el-table>
            <div class="pagination-wrapper"><el-pagination :current-page="conclSearchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="conclSearchModel.pageSize" layout="total, sizes, prev, pager, next, jumper" :total="conclTotal" @size-change="conclSizeChange" @current-change="conclPageChange" /></div>
          </el-card>
        </el-tab-pane>

        <!-- 延期审核 -->
        <el-tab-pane label="延期审核" name="extension">
          <el-card class="search-card" shadow="never">
            <el-collapse>
              <el-collapse-item title="高级筛选" name="search">
                <el-form :inline="true" :model="declSearchModel" class="search-form">
                  <el-row :gutter="16">
                    <el-col :span="8">
                      <el-form-item label="项目名称">
                        <el-input v-model="declSearchModel.proName" placeholder="请输入项目名称" clearable size="small" />
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目负责人">
                        <el-select v-model="declSearchModel.proChargeId" placeholder="请选择负责人" filterable clearable size="small">
                          <el-option v-for="item in userList" :key="item.userId" :label="item.username" :value="item.userId" />
                        </el-select>
                      </el-form-item>
                    </el-col>
                    <el-col :span="8">
                      <el-form-item label="项目学科">
                        <el-input v-model="declSearchModel.proSubject" placeholder="请输入学科" clearable size="small" />
                      </el-form-item>
                    </el-col>
                  </el-row>
                  <el-row :gutter="16">
                    <el-col :span="24" style="text-align: right; padding-right: 40px;">
                      <el-button type="primary" icon="el-icon-search" size="small" @click="getDeclList">查询</el-button>
                      <el-button icon="el-icon-refresh" size="small" @click="resetDeclSearch">重置</el-button>
                    </el-col>
                  </el-row>
                </el-form>
              </el-collapse-item>
            </el-collapse>
          </el-card>

          <el-card class="table-card" shadow="never">
            <div slot="header" class="table-header">
              <span><i class="el-icon-time" /> 延期审核列表</span>
              <span class="total-count">共 {{ extTotal }} 条申请</span>
            </div>
            <el-table :data="extList" stripe border v-loading="extLoading">
              <el-table-column type="index" label="序号" width="60" align="center" />
              <el-table-column prop="proName" label="项目名称" min-width="180" show-overflow-tooltip align="center" />
              <el-table-column prop="userName" label="申请人" width="100" align="center" />
              <el-table-column prop="schoolName" label="所属学院" width="130" align="center" />
              <el-table-column label="延期时间" width="220" align="center">
                <template slot-scope="scope">
                  <div class="date-range">
                    <span class="original-date"><i class="el-icon-date"></i> {{ scope.row.originalEndDate }}</span>
                    <i class="el-icon-arrow-right arrow-icon"></i>
                    <span class="new-date"><i class="el-icon-calendar"></i> {{ scope.row.newEndDate }}</span>
                  </div>
                </template>
              </el-table-column>
              <el-table-column prop="extensionReason" label="延期原因" min-width="150" show-overflow-tooltip align="center"><template slot-scope="scope"><el-tooltip :content="scope.row.extensionReason" placement="top"><span class="reason-text">{{ scope.row.extensionReason }}</span></el-tooltip></template></el-table-column>
              <el-table-column prop="statusName" label="审核状态" width="120" align="center"><template slot-scope="scope"><el-tag :type="getExtStatusType(scope.row.extensionStatusId)" size="small" effect="plain">{{ scope.row.statusName }}</el-tag></template></el-table-column>
              <el-table-column label="操作" width="180" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button v-if="scope.row.extensionStatusId === 25" type="primary" size="small" icon="el-icon-edit" @click="openExtAudit(scope.row)">审核</el-button>
                  <el-button type="info" size="small" icon="el-icon-view" @click="viewExtDetail(scope.row)">查看详情</el-button>
                </template>
              </el-table-column>
            </el-table>
            <div class="pagination-wrapper"><el-pagination :current-page="extSearchModel.pageNo" :page-sizes="[5,10,20,50]" :page-size="extSearchModel.pageSize" layout="total, sizes, prev, pager, next, jumper" :total="extTotal" @size-change="extSizeChange" @current-change="extPageChange" /></div>
          </el-card>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- ========== 申报审核 详情对话框 ========== -->
    <el-dialog :title="declDialogTitle" :visible.sync="declDialogVisible" width="900px" :close-on-click-modal="false" @close="declClearForm" class="detail-dialog" style="left: 180px; top: -50px;">
      <div class="detail-content">
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-info"></i><span>基本信息</span></div>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                <div class="info-value"><el-tag size="small" type="info">{{ declProForm.proChargeName }}</el-tag></div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-office-building"></i> 所属单位</div>
                <div class="info-value">{{ declProForm.schoolDesc }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                <div class="info-value">{{ declProForm.proSubject }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                <div class="info-value">{{ declProForm.members || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                <div class="info-value budget">{{ formatBudget(declProForm.budget) }} 元</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-s-order"></i> 项目状态</div>
                <div class="info-value"><el-tag :type="getStatusType(declProForm.proStatusId)" effect="dark" size="small"><i :class="getStatusIcon(declProForm.proStatusId)" /> {{ declProForm.statusDesc }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-date"></i> 提交时间</div>
                <div class="info-value">{{ declProForm.submitTime || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-document"></i><span>项目详情</span></div>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-target"></i> 预期目标</div><div class="detail-content-text">{{ declProForm.purpose || '暂无' }}</div></div>
          <el-divider></el-divider>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-trophy"></i> 预期结果</div><div class="detail-content-text">{{ declProForm.expectedResult || '暂无' }}</div></div>
          <el-divider></el-divider>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-data-analysis"></i> 方案分析</div><div class="detail-content-text">{{ declProForm.schemeAnalysis || '暂无' }}</div></div>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-folder-opened"></i><span>申报材料</span></div>
          <div class="file-section">
            <div class="file-item" v-if="declProForm.proProposalUrl">
              <div class="file-icon project-file"><i class="el-icon-document"></i></div>
              <div class="file-info">
                <div class="file-name">项目申报书</div>
                <div class="file-status"><i class="el-icon-check"></i> 已上传</div>
              </div>
              <el-button type="primary" size="small" icon="el-icon-download" @click="download(declProForm.proProposalUrl)">下载</el-button>
            </div>
            <el-empty v-else description="暂无附件" :image-size="60" />
          </div>
        </el-card>

      </div>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="declDialogVisible=false">关 闭</el-button></div>
    </el-dialog>

    <!-- 申报审核 驳回对话框 -->
    <el-dialog title="驳回项目" :visible.sync="declRejectVisible" width="500px" :close-on-click-modal="false">
      <el-form :model="declRejectForm" :rules="declRejectRules" ref="declRejectFormRef" label-width="100px">
        <el-form-item label="项目名称"><span class="reject-project-name">{{ declRejectForm.proName }}</span></el-form-item>
        <el-form-item label="驳回原因" prop="rejectReason"><el-input type="textarea" v-model="declRejectForm.rejectReason" :rows="4" placeholder="请输入驳回原因，以便教师修改" maxlength="500" show-word-limit /></el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer"><el-button @click="declRejectVisible=false">取 消</el-button><el-button type="danger" @click="declConfirmReject">确认驳回</el-button></div>
    </el-dialog>

    <!-- ========== 中期检查 详情对话框 ========== -->
    <el-dialog :title="interimDialogTitle" :visible.sync="interimDialogVisible" width="900px" :close-on-click-modal="false" @close="interimClearForm" class="detail-dialog">
      <div class="detail-content">
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-info"></i><span>基本信息</span></div>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                <div class="info-value"><el-tag size="small" type="info">{{ interimProForm.proChargeName }}</el-tag></div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-office-building"></i> 所属单位</div>
                <div class="info-value">{{ interimProForm.schoolDesc }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                <div class="info-value">{{ interimProForm.proSubject }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                <div class="info-value">{{ interimProForm.members || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                <div class="info-value budget">{{ formatBudget(interimProForm.budget) }} 元</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-s-order"></i> 项目状态</div>
                <div class="info-value"><el-tag :type="getStatusType(interimProForm.proStatusId)" effect="dark" size="small"><i :class="getStatusIcon(interimProForm.proStatusId)" /> {{ interimProForm.statusDesc }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-date"></i> 提交时间</div>
                <div class="info-value">{{ interimProForm.submitTime || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-document"></i><span>项目详情</span></div>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-target"></i> 预期目标</div><div class="detail-content-text">{{ interimProForm.purpose || '暂无' }}</div></div>
          <el-divider></el-divider>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-trophy"></i> 预期结果</div><div class="detail-content-text">{{ interimProForm.expectedResult || '暂无' }}</div></div>
          <el-divider></el-divider>
          <div class="detail-section"><div class="detail-title"><i class="el-icon-data-analysis"></i> 方案分析</div><div class="detail-content-text">{{ interimProForm.schemeAnalysis || '暂无' }}</div></div>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-paperclip"></i><span>中期检查报告</span></div>
          <div class="file-section">
            <div class="file-item" v-if="interimProForm.interInspectUrl">
              <div class="file-icon project-file"><i class="el-icon-document"></i></div>
              <div class="file-info">
                <div class="file-name">{{ interimGetFileName(interimProForm.interInspectUrl) }}</div>
                <div class="file-status"><i class="el-icon-check"></i> 已上传</div>
              </div>
              <el-button type="primary" size="small" icon="el-icon-download" @click="download(interimProForm.interInspectUrl)">下载</el-button>
            </div>
            <el-empty v-else description="暂无中期检查报告" :image-size="60" />
          </div>
        </el-card>

        <el-card class="detail-card" shadow="hover" v-if="interimAuditHistory.length > 0">
          <div slot="header" class="card-header-custom"><i class="el-icon-time"></i><span>审核历史</span></div>
          <el-timeline>
            <el-timeline-item v-for="(item,index) in interimAuditHistory" :key="index" :timestamp="item.auditTime" :type="item.auditType==='pass'?'success':'danger'" hollow>
              <el-card shadow="never"><h5>{{ item.auditType==='pass'?'审核通过':'审核驳回' }}</h5><p class="audit-info">审核人：{{ item.auditorName }}</p><p class="audit-info">审核意见：{{ item.auditOpinion || '无' }}</p></el-card>
            </el-timeline-item>
          </el-timeline>
        </el-card>
      </div>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="interimDialogVisible=false">关 闭</el-button></div>
    </el-dialog>

    <!-- 中期检查 驳回对话框 -->
    <el-dialog title="驳回项目" :visible.sync="interimRejectVisible" width="500px" :close-on-click-modal="false">
      <el-form :model="interimRejectForm" :rules="interimRejectRules" ref="interimRejectFormRef" label-width="100px">
        <el-form-item label="项目名称"><span class="reject-project-name">{{ interimRejectForm.proName }}</span></el-form-item>
        <el-form-item label="驳回原因" prop="rejectReason"><el-input type="textarea" v-model="interimRejectForm.rejectReason" :rows="4" placeholder="请输入驳回原因，以便教师修改" maxlength="500" show-word-limit /></el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer"><el-button @click="interimRejectVisible=false">取 消</el-button><el-button type="danger" @click="interimConfirmReject">确认驳回</el-button></div>
    </el-dialog>

    <!-- ========== 结题审核 对话框 ========== -->
    <el-dialog title="项目结题审核" :visible.sync="conclAuditVisible" width="900px" class="audit-dialog" :close-on-click-modal="false">
      <div class="detail-content">
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-info"></i><span>项目基本信息</span></div>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-tickets"></i> 项目名称</div>
                <div class="info-value project-name">{{ conclAuditForm.proName }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                <div class="info-value"><el-tag size="small" type="info">{{ conclAuditForm.proChargeName }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-office-building"></i> 所属学院</div>
                <div class="info-value">{{ conclAuditForm.schoolDesc }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                <div class="info-value budget">¥ {{ formatBudget(conclAuditForm.budget) }} 元</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20" v-if="conclAuditForm.proEndfileUrl">
            <el-col :span="24">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-paperclip"></i> 结题材料</div>
                <div class="info-value">
                  <el-link type="primary" :href="conclAuditForm.proEndfileUrl" target="_blank">
                    <i class="el-icon-document"></i> {{ declGetFileName(conclAuditForm.proEndfileUrl) }}
                  </el-link>
                </div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-edit-outline"></i><span>审核信息</span></div>
          <el-form ref="conclAuditFormRef" :model="conclAuditForm" :rules="conclRules" label-width="100px">
            <el-form-item label="审核结果" prop="proStatusId">
              <el-radio-group v-model="conclAuditForm.proStatusId" class="audit-result-group">
                <el-radio :label="17"><span class="radio-label pass"><i class="el-icon-circle-check"></i> 审核通过</span></el-radio>
                <el-radio :label="22"><span class="radio-label reject"><i class="el-icon-circle-close"></i> 审核不通过</span></el-radio>
              </el-radio-group>
            </el-form-item>
            <el-form-item label="结题评分" prop="conclusionScore">
              <el-input-number v-model="conclAuditForm.conclusionScore" :min="0" :max="100" :step="1" size="medium" />
              <span class="score-hint">（0-100分）</span>
            </el-form-item>
            <el-form-item label="审核意见" prop="conclusionContent">
              <el-input v-model="conclAuditForm.conclusionContent" type="textarea" :rows="4" placeholder="请输入详细的审核意见..." maxlength="500" show-word-limit />
            </el-form-item>
          </el-form>
        </el-card>
      </div>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="conclAuditVisible=false">取 消</el-button><el-button type="primary" icon="el-icon-check" @click="submitConclAudit">提交审核</el-button></div>
    </el-dialog>

    <!-- 结题审核 - 详情对话框 -->
    <el-dialog title="项目结题详情" :visible.sync="conclDetailVisible" width="900px" class="detail-dialog" :close-on-click-modal="false">
      <div class="detail-content">
        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-info"></i><span>基本信息</span></div>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user"></i> 项目负责人</div>
                <div class="info-value"><el-tag size="small" type="info">{{ conclDetailForm.proChargeName }}</el-tag></div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-office-building"></i> 所属单位</div>
                <div class="info-value">{{ conclDetailForm.schoolDesc }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-reading"></i> 学科分类</div>
                <div class="info-value">{{ conclDetailForm.proSubject }}</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-user-solid"></i> 项目成员</div>
                <div class="info-value">{{ conclDetailForm.members || '暂无' }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-coin"></i> 项目预算</div>
                <div class="info-value budget">{{ formatBudget(conclDetailForm.budget) }} 元</div>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="info-item">
                <div class="info-label"><i class="el-icon-s-order"></i> 项目状态</div>
                <div class="info-value"><el-tag :type="getStatusType(conclDetailForm.proStatusId)" effect="dark" size="small"><i :class="getStatusIcon(conclDetailForm.proStatusId)" /> {{ conclDetailForm.statusDesc }}</el-tag></div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="detail-card" shadow="hover">
          <div slot="header" class="card-header-custom"><i class="el-icon-document"></i><span>结题材料</span></div>
          <div class="file-section">
            <div class="file-item" v-if="conclDetailForm.proEndfileUrl">
              <div class="file-icon project-file"><i class="el-icon-document"></i></div>
              <div class="file-info">
                <div class="file-name">{{ declGetFileName(conclDetailForm.proEndfileUrl) }}</div>
                <div class="file-status"><i class="el-icon-check"></i> 已上传</div>
              </div>
              <el-button type="primary" size="small" icon="el-icon-view" @click="viewConclMaterials(conclDetailForm)">查看</el-button>
            </div>
            <el-empty v-else description="暂无结题材料" :image-size="60" />
          </div>
        </el-card>

        <el-card class="detail-card" shadow="hover" v-if="conclDetailOpinionList.length > 0">
          <div slot="header" class="card-header-custom"><i class="el-icon-chat-dot-square"></i><span>审核意见</span></div>
          <el-timeline>
            <el-timeline-item v-for="(item,index) in conclDetailOpinionList" :key="index" :timestamp="item.auditTime" placement="top" :type="getConclOpinionType(item.conclusionResult)">
              <el-card shadow="hover">
                <el-descriptions :column="3" size="small">
                  <el-descriptions-item label="意见类型"><el-tag size="small">{{ item.conclusionType }}</el-tag></el-descriptions-item>
                  <el-descriptions-item label="评分"><span class="score-value">{{ item.conclusionScore || 0 }} 分</span></el-descriptions-item>
                  <el-descriptions-item label="审核人">{{ item.auditorName || '系统' }}</el-descriptions-item>
                </el-descriptions>
                <div class="opinion-content" v-if="item.conclusionContent"><strong>意见：</strong>{{ item.conclusionContent }}</div>
              </el-card>
            </el-timeline-item>
          </el-timeline>
        </el-card>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button icon="el-icon-close" @click="conclDetailVisible=false">关 闭</el-button>
        <el-button v-if="conclDetailForm.proStatusId === 16" type="primary" icon="el-icon-edit" @click="openConclAuditFromDetail">审 核</el-button>
        <el-button v-if="conclDetailForm.proStatusId === 17" type="success" icon="el-icon-upload2" @click="submitConclToHigher(conclDetailForm)">上报上级</el-button>
      </div>
    </el-dialog>

    <!-- 结题意见记录 -->
    <el-dialog title="结题意见记录" :visible.sync="conclOpinionVisible" width="900px" class="opinion-dialog">
      <div class="opinion-timeline" v-if="conclOpinionList.length > 0">
        <el-timeline>
          <el-timeline-item v-for="(item,index) in conclOpinionList" :key="index" :timestamp="item.auditTime" placement="top" :type="getConclOpinionType(item.conclusionResult)">
            <el-card shadow="hover">
              <el-descriptions :column="3" size="small">
                <el-descriptions-item label="意见类型"><el-tag size="small">{{ item.conclusionType }}</el-tag></el-descriptions-item>
                <el-descriptions-item label="审核结论"><el-tag :type="getConclOpinionTagType(item.conclusionResult)" size="small">{{ item.conclusionResult || '待定' }}</el-tag></el-descriptions-item>
                <el-descriptions-item label="评分"><span class="score-value">{{ item.conclusionScore || 0 }} 分</span></el-descriptions-item>
              </el-descriptions>
              <div class="opinion-content" v-if="item.conclusionContent"><strong>意见内容：</strong>{{ item.conclusionContent }}</div>
              <div class="auditor-info"><i class="el-icon-user"></i> 审核人：{{ item.auditorName || '系统' }}</div>
            </el-card>
          </el-timeline-item>
        </el-timeline>
      </div>
      <el-empty v-else description="暂无审核意见记录" />
    </el-dialog>

    <!-- ========== 延期审核 对话框 ========== -->
    <el-dialog title="延期审核" :visible.sync="extAuditVisible" width="600px" class="audit-dialog" :close-on-click-modal="false">
      <el-card class="project-info-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-info"></i><span>项目基本信息</span></div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ extAuditForm.proName }}</el-descriptions-item>
          <el-descriptions-item label="申请人">{{ extAuditForm.userName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ extAuditForm.schoolName }}</el-descriptions-item>
          <el-descriptions-item label="原结束日期"><span class="original-text">{{ extAuditForm.originalEndDate }}</span></el-descriptions-item>
        </el-descriptions>
        <div class="extension-preview">
          <div class="preview-label"><i class="el-icon-warning"></i> 申请延期至：</div>
          <div class="preview-value">{{ extAuditForm.newEndDate }}</div>
        </div>
      </el-card>
      <el-card class="audit-form-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-edit-outline"></i><span>审核信息</span></div>
        <el-form ref="extAuditFormRef" :model="extAuditForm" :rules="extRules" label-width="100px">
          <el-form-item label="审核结果" prop="extensionStatusId">
            <el-radio-group v-model="extAuditForm.extensionStatusId">
              <el-radio :label="26"><span class="radio-label pass"><i class="el-icon-circle-check"></i> 通过</span></el-radio>
              <el-radio :label="27"><span class="radio-label reject"><i class="el-icon-circle-close"></i> 不通过</span></el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="审核意见" prop="schoolAuditComment">
            <el-input v-model="extAuditForm.schoolAuditComment" type="textarea" :rows="4" placeholder="请输入审核意见..." maxlength="300" show-word-limit />
          </el-form-item>
        </el-form>
      </el-card>
      <div slot="footer" class="dialog-footer"><el-button icon="el-icon-close" @click="extAuditVisible=false">取消</el-button><el-button type="primary" icon="el-icon-check" @click="submitExtAudit">提交审核</el-button></div>
    </el-dialog>

    <!-- 延期详情 -->
    <el-dialog title="延期详情" :visible.sync="extDetailVisible" width="700px" class="detail-dialog">
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-document"></i><span>项目信息</span></div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="项目名称">{{ extDetailInfo.proName }}</el-descriptions-item>
          <el-descriptions-item label="申请人">{{ extDetailInfo.userName }}</el-descriptions-item>
          <el-descriptions-item label="所属学院">{{ extDetailInfo.schoolName }}</el-descriptions-item>
          <el-descriptions-item label="项目预算">¥ {{ extDetailInfo.budget | formatMoney }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-time"></i><span>延期信息</span></div>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="原结束日期"><span class="original-text"><i class="el-icon-date"></i> {{ extDetailInfo.originalEndDate }}</span></el-descriptions-item>
          <el-descriptions-item label="申请延期至"><span class="new-text"><i class="el-icon-calendar"></i> {{ extDetailInfo.newEndDate }}</span></el-descriptions-item>
          <el-descriptions-item label="延期时长"><el-tag type="warning" size="small">{{ calculateExtDuration(extDetailInfo.originalEndDate, extDetailInfo.newEndDate) }}</el-tag></el-descriptions-item>
          <el-descriptions-item label="延期原因">{{ extDetailInfo.extensionReason }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
      <el-card class="detail-card" shadow="hover">
        <div slot="header" class="card-header"><i class="el-icon-circle-check"></i><span>审核结果</span></div>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="审核状态"><el-tag :type="getExtStatusType(extDetailInfo.extensionStatusId)" size="small">{{ extDetailInfo.statusName }}</el-tag></el-descriptions-item>
          <el-descriptions-item label="审核意见" v-if="extDetailInfo.schoolAuditComment">{{ extDetailInfo.schoolAuditComment }}</el-descriptions-item>
          <el-descriptions-item label="审核时间" v-if="extDetailInfo.schoolAuditTime">{{ formatExtTime(extDetailInfo.schoolAuditTime) }}</el-descriptions-item>
        </el-descriptions>
      </el-card>
    </el-dialog>
  </div>
</template>

<script>
import schoolApi from '@/api/schoolManage'
import proApi from '@/api/proManage'
import resTypeApi from '@/api/resultsTypeManage'
import statusApi from '@/api/statusManage'
import userApi from '@/api/userManage'
import conclusionApi from '@/api/conclusionManage'
import extensionApi from '@/api/extensionManage'

import store from '@/store'

export default {
  filters: {
    formatMoney(value) {
      if (!value) return '0.00'
      return Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2 })
    }
  },
  data() {
    return {
      activeTab: 'declaration',
      declTotal: 0,
      declLoading: false,
      declSelectedProjects: [],
      declSearchModel: { pageNo: 1, pageSize: 10, proStatusId: '2', proSchoolId: null },
      declProList: [],
      declTodayCount: 0,
      declPassedCount: 0,
      declRejectedCount: 0,
      declDialogVisible: false,
      declDialogTitle: '项目详情',
      declActiveTab: 'basic',
      declProForm: {},
      declAuditHistory: [],
      declRejectVisible: false,
      declRejectForm: { proId: null, proName: '', rejectReason: '' },
      declRejectRules: { rejectReason: [{ required: true, message: '请输入驳回原因', trigger: 'blur' }] },

      // === 中期检查 ===
      interimTotal: 0,
      interimLoading: false,
      interimSelectedProjects: [],
      interimSearchModel: { pageNo: 1, pageSize: 10, proStatusId: 9, proSchoolId: null },
      interimProList: [],
      interimTodayCount: 0,
      interimPassedCount: 0,
      interimRejectedCount: 0,
      interimDialogVisible: false,
      interimDialogTitle: '项目详情',
      interimActiveTab: 'basic',
      interimProForm: {},
      interimAuditHistory: [],
      interimRejectVisible: false,
      interimRejectForm: { proId: null, proName: '', rejectReason: '' },
      interimRejectRules: { rejectReason: [{ required: true, message: '请输入驳回原因', trigger: 'blur' }] },

      // === 结题审核 ===
      conclTotal: 0,
      conclLoading: false,
      conclSearchModel: { proName: '', proStatusId: '16', pageNo: 1, pageSize: 10 },
      conclProList: [],
      conclStatusList: [],
      conclTodayCount: 0,
      conclPassedCount: 0,
      conclAuditVisible: false,
      conclAuditForm: { proId: null, proName: '', proChargeName: '', schoolDesc: '', budget: 0, proEndfileUrl: '', proStatusId: 20, conclusionContent: '', conclusionScore: 0, userId: this.$store.state.user.userId },
      conclOpinionList: [],
      conclOpinionVisible: false,
      conclDetailVisible: false,
      conclDetailForm: {},
      conclDetailOpinionList: [],
      currentConclRow: null,
      conclRules: { proStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }], conclusionContent: [{ required: true, message: '请输入审核意见', trigger: 'blur' }] },

      // === 延期审核 ===
      extTotal: 0,
      extLoading: false,
      extSearchModel: { proName: '', userName: '', statusId: null, pageNo: 1, pageSize: 10 },
      extList: [],
      extStatusList: [],
      extTodayCount: 0,
      extPassedCount: 0,
      extAuditVisible: false,
      extDetailVisible: false,
      extAuditForm: { extensionId: null, proName: '', userName: '', schoolName: '', originalEndDate: '', newEndDate: '', extensionStatusId: 26, schoolAuditComment: '', schoolAuditorId: this.$store.state.user.userId },
      extDetailInfo: {},
      extRules: { extensionStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }], schoolAuditComment: [{ required: true, message: '请输入审核意见', trigger: 'blur' }] },

      // 共享数据
      schoolList: [],
      resultsTypeList: [],
      statusList: [],
      userList: []
    }
  },
  computed: {
    currentStats() {
      switch (this.activeTab) {
        case 'declaration':
          return { pending: this.declTotal, today: this.declTodayCount, passed: this.declPassedCount, rejected: this.declRejectedCount, pendingLabel: '待审核项目' }
        case 'interim':
          return { pending: this.interimTotal, today: this.interimTodayCount, passed: this.interimPassedCount, rejected: this.interimRejectedCount, pendingLabel: '待审核项目' }
        case 'conclusion':
          return { pending: this.conclTotal, today: this.conclTodayCount, passed: this.conclPassedCount, rejected: 0, pendingLabel: '待审核项目' }
        case 'extension':
          return { pending: this.extTotal, today: this.extTodayCount, passed: this.extPassedCount, rejected: 0, pendingLabel: '待审核申请' }
        default:
          return { pending: 0, today: 0, passed: 0, rejected: 0, pendingLabel: '待审核' }
      }
    }
  },
  created() {
    this.getAllSchoolList()
    this.getAllResultsTypeList()
    this.getAllProStatusList()
    this.getAllUserList()
    this.getDeclList()
  },
  methods: {
    handleTabClick(tab) {
      if (tab.name === 'declaration' && this.declProList.length === 0) { this.declSearchModel.proStatusId = '2'; this.getDeclList() }
      if (tab.name === 'interim' && this.interimProList.length === 0) this.getInterimList()
      if (tab.name === 'conclusion' && this.conclProList.length === 0) { this.conclSearchModel.proStatusId = '16'; this.getConclList(); this.getConclStatusList() }
      if (tab.name === 'extension' && this.extList.length === 0) { this.getExtList(); this.getExtStatusList() }
    },
    getUserInfo() {
      this.getDeclList()
    },
    getAllSchoolList() { schoolApi.getAllSchoolList().then(r => { this.schoolList = r.data }) },
    getAllResultsTypeList() { resTypeApi.getAllResultsTypeList().then(r => { this.resultsTypeList = r.data }) },
    getAllProStatusList() { statusApi.getAllProStatusList().then(r => { this.statusList = r.data }) },
    getAllUserList() { userApi.getAllUserList().then(r => { this.userList = r.data }) },
    formatBudget(value) { if (!value) return '0'; return Number(value).toLocaleString() },
    getStatusType(statusId) { const t = { 1: 'info', 2: 'warning', 3: 'warning', 4: 'primary', 5: 'danger', 6: 'success', 7: 'success', 8: 'warning', 9: 'success', 10: 'danger', 11: 'success', 12: 'info', 13: 'danger', 19: 'warning', 20: 'primary', 21: 'success', 22: 'danger' }; return t[statusId] || 'info' },
    getStatusIcon(statusId) { const iconMap = { 1: 'el-icon-edit', 2: 'el-icon-upload2', 3: 'el-icon-time', 4: 'el-icon-check', 5: 'el-icon-document', 6: 'el-icon-refresh', 7: 'el-icon-circle-check', 8: 'el-icon-medal', 9: 'el-icon-close', 10: 'el-icon-remove', 11: 'el-icon-circle-check', 12: 'el-icon-document', 13: 'el-icon-warning', 19: 'el-icon-time', 20: 'el-icon-check', 21: 'el-icon-circle-check', 22: 'el-icon-close' }; return iconMap[statusId] || 'el-icon-info' },
    getCurrentDateTime() { const d = new Date(); return `${d.getFullYear()}-${('0'+(d.getMonth()+1)).slice(-2)}-${('0'+d.getDate()).slice(-2)} ${('0'+d.getHours()).slice(-2)}:${('0'+d.getMinutes()).slice(-2)}:${('0'+d.getSeconds()).slice(-2)}` },

    // ========== 申报审核 ==========
    getDeclList() {
      this.declLoading = true
      proApi.getProAuditList(this.declSearchModel).then(r => {
        this.declProList = r.data.rows
        this.declTotal = r.data.total
        this.declTodayCount = r.data.todayCount || 0
        this.declPassedCount = r.data.passedCount || 0
        this.declRejectedCount = r.data.rejectedCount || 0
        this.declLoading = false
      }).catch(() => { this.declLoading = false })
    },
    declSizeChange(s) { this.declSearchModel.pageSize = s; this.getDeclList() },
    declPageChange(p) { this.declSearchModel.pageNo = p; this.getDeclList() },
    declSelectionChange(s) { this.declSelectedProjects = s },
    declClearSelection() { this.declSelectedProjects = [] },
    resetDeclSearch() { this.declSearchModel = { pageNo: 1, pageSize: 10, proStatusId: '2', proSchoolId: this.declSearchModel.proSchoolId }; this.getDeclList() },
    openDeclDetail(row) {
      this.declDialogTitle = '项目详情 - ' + row.proName
      proApi.getProById(row.proId).then(r => { this.declProForm = r.data; this.declAuditHistory = r.data.auditHistory || [] })
      this.declActiveTab = 'basic'
      this.declDialogVisible = true
    },
    declClearForm() { this.declProForm = {}; this.declAuditHistory = [] },
    declSubmitHigher(row) {
      this.$confirm(`是否确认将项目【${row.proName}】提交至上级科研管理部门进行立项审批？`, '提交上级', { confirmButtonText: '确认提交', cancelButtonText: '取消', type: 'success' }).then(() => {
        proApi.updatePro({ proId: row.proId, proStatusId: 4 }).then(() => {
          this.$message.success('项目已提交至上级，等待立项审批');
          this.getDeclList()
        })
      }).catch(() => {})
    },
    declReject(row) {
      this.$confirm(`是否确认驳回项目【${row.proName}】？驳回后项目将退回给申请人修改。`, '驳回确认', { confirmButtonText: '确认驳回', cancelButtonText: '取消', type: 'warning' }).then(() => {
        proApi.updatePro({ proId: row.proId, proStatusId: 3, rejectReason: '校级审核不通过' }).then(() => {
          this.$message.success('项目已驳回');
          this.getDeclList()
        })
      }).catch(() => {})
    },
    openDeclReject(row) { this.declRejectForm = { proId: row.proId, proName: row.proName, rejectReason: '' }; this.declRejectVisible = true },
    declConfirmReject() {
      this.$refs.declRejectFormRef.validate(valid => {
        if (valid) {
          this.$confirm(`是否确认驳回项目【${this.declRejectForm.proName}】？驳回后项目将退回给申请人修改。`, '驳回确认', { confirmButtonText: '确认驳回', cancelButtonText: '取消', type: 'warning' }).then(() => {
            proApi.updatePro({ proId: this.declRejectForm.proId, proStatusId: 3, rejectReason: this.declRejectForm.rejectReason }).then(() => {
              this.$message.success('项目已驳回');
              this.declRejectVisible = false;
              this.getDeclList()
            })
          }).catch(() => {})
        }
      })
    },
    declBatchSubmitHigher() {
      if (this.declSelectedProjects.length === 0) return
      this.$confirm(`是否确认将选中的 ${this.declSelectedProjects.length} 个项目提交至上级科研管理部门进行立项审批？`, '批量提交', { confirmButtonText: '确认提交', cancelButtonText: '取消', type: 'success' }).then(() => {
        Promise.all(this.declSelectedProjects.map(i => proApi.updatePro({ proId: i.proId, proStatusId: 4 }))).then(() => {
          this.$message.success('批量提交成功，等待上级审批');
          this.declClearSelection();
          this.getDeclList()
        })
      }).catch(() => {})
    },
    declBatchReject() {
      if (this.declSelectedProjects.length === 0) return
      this.$prompt('请输入驳回原因（可选）', '批量驳回', { confirmButtonText: '确认驳回', cancelButtonText: '取消', inputPlaceholder: '请输入驳回原因', inputValidator: v => true }).then(({ value }) => {
        Promise.all(this.declSelectedProjects.map(i => proApi.updatePro({ proId: i.proId, proStatusId: 3, rejectReason: value || '校级审核不通过' }))).then(() => {
          this.$message.success('批量驳回成功');
          this.declClearSelection();
          this.getDeclList()
        })
      }).catch(() => {})
    },
    declGetFileName(url) { if (!url) return ''; return url.split('/').pop() || '申报书' },
    download(url) { window.open(url); this.$message.success('下载成功') },

    // ========== 中期检查 ==========
    getInterimList() {
      this.interimLoading = true
      proApi.getProAuditList(this.interimSearchModel).then(r => {
        this.interimProList = r.data.rows
        this.interimTotal = r.data.total
        this.interimTodayCount = r.data.todayCount || 0
        this.interimPassedCount = r.data.passedCount || 0
        this.interimRejectedCount = r.data.rejectedCount || 0
        this.interimLoading = false
      }).catch(() => { this.interimLoading = false })
    },
    interimSizeChange(s) { this.interimSearchModel.pageSize = s; this.getInterimList() },
    interimPageChange(p) { this.interimSearchModel.pageNo = p; this.getInterimList() },
    interimSelectionChange(s) { this.interimSelectedProjects = s },
    interimClearSelection() { this.interimSelectedProjects = [] },
    resetInterimSearch() { this.interimSearchModel = { pageNo: 1, pageSize: 10, proStatusId: 9, proSchoolId: this.interimSearchModel.proSchoolId }; this.getInterimList() },
    openInterimDetail(row) {
      this.interimDialogTitle = '项目详情 - ' + row.proName
      proApi.getProById(row.proId).then(r => { this.interimProForm = r.data; this.interimAuditHistory = r.data.auditHistory || [] })
      this.interimActiveTab = 'basic'
      this.interimDialogVisible = true
    },
    interimClearForm() { this.interimProForm = {}; this.interimAuditHistory = [] },
    interimPass(row) {
      this.$confirm('确认通过该项目中期检查?', '审核确认', { confirmButtonText: '确认通过', cancelButtonText: '取消', type: 'success' }).then(() => {
        proApi.updatePro({ proId: row.proId, proStatusId: 10, submitTimeString: this.getCurrentDateTime() }).then(() => { this.$message.success('中期检查已通过'); this.getInterimList() })
      }).catch(() => {})
    },
    openInterimReject(row) { this.interimRejectForm = { proId: row.proId, proName: row.proName, rejectReason: '' }; this.interimRejectVisible = true },
    interimConfirmReject() {
      this.$refs.interimRejectFormRef.validate(valid => {
        if (valid) {
          proApi.updatePro({ proId: this.interimRejectForm.proId, proStatusId: 11, submitTimeString: '', rejectReason: this.interimRejectForm.rejectReason }).then(() => {
            this.$message.success('已驳回'); this.interimRejectVisible = false; this.getInterimList()
          })
        }
      })
    },
    interimBatchPass() {
      if (this.interimSelectedProjects.length === 0) return
      this.$confirm(`确认批量通过选中的 ${this.interimSelectedProjects.length} 个项目?`, '批量审核', { confirmButtonText: '确认通过', cancelButtonText: '取消', type: 'success' }).then(() => {
        Promise.all(this.interimSelectedProjects.map(i => proApi.updatePro({ proId: i.proId, proStatusId: 10, submitTimeString: this.getCurrentDateTime() }))).then(() => { this.$message.success('批量通过成功'); this.interimClearSelection(); this.getInterimList() })
      }).catch(() => {})
    },
    interimBatchReject() {
      if (this.interimSelectedProjects.length === 0) return
      this.$prompt('请输入驳回原因', '批量驳回', { confirmButtonText: '确认驳回', cancelButtonText: '取消', inputPlaceholder: '请输入驳回原因', inputValidator: v => !!v || '请输入驳回原因' }).then(({ value }) => {
        Promise.all(this.interimSelectedProjects.map(i => proApi.updatePro({ proId: i.proId, proStatusId: 11, submitTimeString: '', rejectReason: value }))).then(() => { this.$message.success('批量驳回成功'); this.interimClearSelection(); this.getInterimList() })
      }).catch(() => {})
    },
    interimGetFileName(url) { if (!url) return ''; return url.split('/').pop() || '中期检查报告' },

    // ========== 结题审核 ==========
    getConclList() {
      this.conclLoading = true
      proApi.getProAuditList(this.conclSearchModel).then(r => {
        this.conclProList = r.data.rows
        this.conclTotal = r.data.total
        this.conclLoading = false
      }).catch(() => { this.conclLoading = false })
    },
    getConclStatusList() {
      statusApi.getStatusList().then(r => { this.conclStatusList = r.data.filter(s => s.statusType === 'project' && s.statusName.includes('结题')) })
    },
    conclSizeChange(s) { this.conclSearchModel.pageSize = s; this.getConclList() },
    conclPageChange(p) { this.conclSearchModel.pageNo = p; this.getConclList() },
    resetConclSearch() { this.conclSearchModel = { proName: '', proStatusId: '16', pageNo: 1, pageSize: 10 }; this.getConclList() },
    getConclStatusType(id) { const t = { 19: 'warning', 20: 'primary', 21: 'success', 22: 'danger' }; return t[id] || 'info' },
    openConclAudit(row) {
      this.conclAuditForm = { proId: row.proId, proName: row.proName, proChargeName: row.proChargeName, schoolDesc: row.schoolDesc, budget: row.budget, proEndfileUrl: row.proEndfileUrl, proStatusId: 17, conclusionContent: '', conclusionScore: 0, userId: this.$store.state.user.userId }
      this.conclAuditVisible = true
    },
    viewConclMaterials(row) { if (row.proEndfileUrl) window.open(row.proEndfileUrl, '_blank') },
    viewConclOpinion(proId) {
      conclusionApi.getConclusionByProId(proId).then(r => { this.conclOpinionList = r.data.rows || []; this.conclOpinionVisible = true })
    },
    submitConclAudit() {
      this.$refs.conclAuditFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交审核...' })
          proApi.updatePro({ proId: this.conclAuditForm.proId, proStatusId: this.conclAuditForm.proStatusId }).then(() => {
            conclusionApi.addConclusion({
              proId: this.conclAuditForm.proId, userId: this.conclAuditForm.userId,
              userSchoolId: this.$store.state.user.userSchoolId, conclusionType: '学校意见',
              conclusionContent: this.conclAuditForm.conclusionContent, conclusionScore: this.conclAuditForm.conclusionScore,
              auditorId: this.$store.state.user.userId
            }).then(() => { loading.close(); this.$message.success('审核成功'); this.conclAuditVisible = false; this.getConclList() }).catch(() => { loading.close() })
          }).catch(() => { loading.close() })
        }
      })
    },
    getConclOpinionType(r) { const t = { '优秀': 'success', '良好': 'primary', '合格': 'warning', '不合格': 'danger' }; return t[r] || 'info' },
    getConclOpinionTagType(r) { const t = { '优秀': 'success', '良好': '', '合格': 'warning', '不合格': 'danger' }; return t[r] || 'info' },

    openConclDetail(row) {
      this.currentConclRow = row
      this.conclDetailForm = {}
      this.conclDetailOpinionList = []
      proApi.getProById(row.proId).then(r => {
        this.conclDetailForm = r.data
        conclusionApi.getConclusionByProId(row.proId).then(res => {
          this.conclDetailOpinionList = res.data.rows || []
        })
      })
      this.conclDetailVisible = true
    },
    openConclAuditFromDetail() {
      this.conclDetailVisible = false
      this.openConclAudit(this.currentConclRow)
    },
    submitConclToHigher(row) {
      this.$confirm('确认将此项目结题材料上报至上级科研管理部门?', '上报确认', {
        confirmButtonText: '确认上报',
        cancelButtonText: '取消',
        type: 'info'
      }).then(() => {
        const loading = this.$loading({ text: '正在上报...' })
        proApi.updatePro({ proId: row.proId, proStatusId: 18, submitTimeString: this.getCurrentDateTime() }).then(() => {
          loading.close()
          this.$message.success('已成功上报至上级部门')
          this.getConclList()
        }).catch(() => { loading.close() })
      })
    },

    // ========== 延期审核 ==========
    getExtList() {
      this.extLoading = true
      extensionApi.getSchoolExtensionList(this.extSearchModel).then(r => {
        this.extList = r.data.rows
        this.extTotal = r.data.total
        this.extLoading = false
      }).catch(() => { this.extLoading = false })
    },
    getExtStatusList() {
      statusApi.getStatusList().then(r => { this.extStatusList = r.data.filter(s => s.statusType === 'project' && s.statusName.includes('延期')) })
    },
    extSizeChange(s) { this.extSearchModel.pageSize = s; this.getExtList() },
    extPageChange(p) { this.extSearchModel.pageNo = p; this.getExtList() },
    resetExtSearch() { this.extSearchModel = { proName: '', userName: '', statusId: null, pageNo: 1, pageSize: 10 }; this.getExtList() },
    getExtStatusType(id) { const t = { 25: 'warning', 26: 'success', 27: 'danger' }; return t[id] || 'info' },
    openExtAudit(row) {
      this.extAuditForm = { extensionId: row.extensionId, proName: row.proName, userName: row.userName, schoolName: row.schoolName, originalEndDate: row.originalEndDate, newEndDate: row.newEndDate, extensionStatusId: 26, schoolAuditComment: '', schoolAuditorId: this.$store.state.user.userId }
      this.extAuditVisible = true
    },
    submitExtAudit() {
      this.$refs.extAuditFormRef.validate(valid => {
        if (valid) {
          const loading = this.$loading({ text: '正在提交审核...' })
          extensionApi.schoolAudit(this.extAuditForm).then(() => { loading.close(); this.$message.success('审核成功'); this.extAuditVisible = false; this.getExtList() }).catch(() => { loading.close() })
        }
      })
    },
    viewExtDetail(row) { this.extDetailInfo = { ...row }; this.extDetailVisible = true },
    calculateExtDuration(start, end) {
      if (!start || !end) return '-'
      const diff = Math.ceil((new Date(end) - new Date(start)) / (1000 * 60 * 60 * 24))
      if (diff <= 0) return '-'
      if (diff <= 30) return `${diff} 天`
      return `${Math.floor(diff / 30)} 个月 ${diff % 30} 天`
    },
    formatExtTime(time) { if (!time) return '-'; return time.substring(0, 16) }
  }
}
</script>

<style scoped>
.audit-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: linear-gradient(135deg, #ecf5ff 0%, #d9ecff 100%);
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.header-left i {
  font-size: 28px;
  color: #409eff;
}

.header-left h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #1a5f7a;
}

.header-stats {
  display: flex;
  gap: 20px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 12px 20px;
  border-radius: 8px;
  min-width: 80px;
  transition: transform 0.3s;
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #409EFF;
}

.stat-label {
  font-size: 12px;
  color: #606266;
  margin-top: 4px;
}

.stat-total { background: #ecf5ff; }
.stat-pending { background: #fdf6ec; }
.stat-progress { background: #f0f9eb; }
.stat-completed { background: #e1f3d8; }

.main-card {
  border-radius: 8px;
}

.search-card {
  margin-bottom: 16px;
  border-radius: 8px;
}

.search-row {
  margin-bottom: 15px;
  align-items: center;
}

.search-row:last-child {
  margin-bottom: 0;
}

.search-label {
  display: inline-block;
  width: 80px;
  font-size: 14px;
  color: #606266;
  text-align: right;
  padding-right: 12px;
}

.button-group {
  text-align: left;
}

.button-row {
  margin-top: 5px;
}

.table-toolbar {
  margin-bottom: 16px;
  border-radius: 8px;
  padding: 10px 15px;
}

.selection-info {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 14px;
  color: #606266;
}

.table-card {
  border-radius: 8px;
}

.table-header {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  display: flex;
  align-items: center;
}

.table-header i {
  margin-right: 8px;
  color: #409eff;
}

.total-count {
  font-size: 13px;
  color: #909399;
  font-weight: normal;
  margin-left: 12px;
}

.budget-text {
  color: #e6a23c;
  font-weight: 500;
}

.no-material {
  color: #c0c4cc;
  font-size: 12px;
}

.date-range {
  display: flex;
  align-items: center;
  justify-content: center;
}

.original-date {
  color: #909399;
  font-size: 13px;
}

.new-date {
  color: #409eff;
  font-weight: 500;
}

.arrow-icon {
  margin: 0 8px;
  color: #67c23a;
}

.reason-text {
  color: #606266;
  font-size: 13px;
}

.pagination-wrapper {
  margin-top: 20px;
  text-align: right;
}

.pass-btn {
  color: #67c23a !important;
}

.reject-btn {
  color: #f56c6c !important;
}

.detail-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
  padding: 15px 20px;
}

.detail-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.detail-dialog >>> .el-dialog__close {
  color: #fff;
}

.detail-dialog >>> .el-dialog__body {
  padding: 20px;
  background-color: #f5f7fa;
}

.detail-content {
  max-height: 55vh;
  overflow-y: auto;
}

.detail-card {
  margin-bottom: 20px;
  border-radius: 8px;
  border: none;
}

.detail-card:last-child {
  margin-bottom: 0;
}

.detail-card >>> .el-card__header {
  background: linear-gradient(135deg, #f5f7fa 0%, #ecf5ff 100%);
  padding: 12px 20px;
  border-bottom: 1px solid #ebeef5;
}

.card-header-custom {
  display: flex;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header-custom i {
  margin-right: 8px;
  color: #409eff;
  font-size: 16px;
}

.info-item {
  margin-bottom: 15px;
}

.info-item:last-child {
  margin-bottom: 0;
}

.info-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 6px;
  display: flex;
  align-items: center;
}

.info-label i {
  margin-right: 6px;
  color: #409eff;
}

.info-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
  padding: 6px 0;
}

.info-value.budget {
  color: #e6a23c;
  font-weight: 600;
  font-size: 15px;
}

.detail-title {
  font-size: 14px;
  color: #303133;
  font-weight: 600;
  margin-bottom: 10px;
  display: flex;
  align-items: center;
}

.detail-title i {
  margin-right: 6px;
  color: #409eff;
}

.detail-content-text {
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
  padding: 10px 12px;
  background: #f5f7fa;
  border-radius: 4px;
  border: 1px solid #ebeef5;
}

.detail-section {
  margin-bottom: 15px;
}

.file-section {
  padding: 5px 0;
}

.file-section h4 {
  margin: 0 0 12px 0;
  font-size: 14px;
  color: #303133;
  font-weight: 600;
}

.file-section h4 i {
  margin-right: 6px;
  color: #409eff;
}

.file-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 14px;
  background: #f5f7fa;
  border-radius: 6px;
  border: 1px solid #ebeef5;
  transition: all 0.3s;
}

.file-item:hover {
  background: #ecf5ff;
  border-color: #b3d8ff;
}

.file-icon {
  width: 44px;
  height: 44px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 22px;
}

.file-icon.project-file {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
}

.file-info {
  flex: 1;
  min-width: 0;
}

.file-info .file-name {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
  margin-bottom: 4px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.file-status {
  font-size: 12px;
  color: #67c23a;
}

.file-status i {
  margin-right: 4px;
}

.file-status.no-file {
  color: #c0c4cc;
}

.reject-project-name {
  color: #f56c6c;
  font-weight: 500;
}

.table-card >>> .el-table th {
  background-color: #fafafa;
  color: #606266;
  font-weight: 600;
}

.table-card >>> .el-table tr:hover > td {
  background-color: #ecf5ff;
}

/* 结题审核样式 */
.audit-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  color: #fff;
  padding: 15px 20px;
}

.audit-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.audit-dialog >>> .el-dialog__close {
  color: #fff;
}

.project-info-card,
.audit-form-card {
  margin-bottom: 15px;
  border-radius: 8px;
}

.card-header {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.card-header i {
  margin-right: 8px;
  color: #409eff;
}

.material-section {
  margin-top: 15px;
  padding: 12px;
  background: #f0f9eb;
  border-radius: 4px;
  border: 1px solid #e1f3d8;
}

.material-section i {
  margin-right: 5px;
}

.audit-result-group >>> .el-radio {
  margin-right: 30px;
}

.radio-label {
  font-size: 15px;
  padding-left: 5px;
}

.radio-label i {
  margin-right: 5px;
}

.radio-label.pass {
  color: #67c23a;
}

.radio-label.reject {
  color: #f56c6c;
}

.score-hint {
  margin-left: 10px;
  color: #909399;
  font-size: 13px;
}

.opinion-dialog >>> .el-dialog__header {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  color: #fff;
  padding: 15px 20px;
}

.opinion-dialog >>> .el-dialog__title {
  color: #fff;
  font-size: 18px;
  font-weight: 600;
}

.opinion-dialog >>> .el-dialog__close {
  color: #fff;
}

.opinion-timeline {
  padding: 20px;
}

.opinion-content {
  margin-top: 15px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 4px;
  line-height: 1.6;
  color: #606266;
}

.auditor-info {
  margin-top: 10px;
  color: #909399;
  font-size: 13px;
}

.auditor-info i {
  margin-right: 5px;
}

.score-value {
  color: #e6a23c;
  font-weight: 600;
  font-size: 16px;
}

/* 延期审核样式 */
.extension-preview {
  margin-top: 15px;
  padding: 12px;
  background: #ecf5ff;
  border-radius: 4px;
  border: 1px solid #b3d8ff;
}

.preview-label {
  color: #606266;
  font-size: 13px;
  margin-bottom: 5px;
}

.preview-label i {
  margin-right: 4px;
}

.preview-value {
  font-size: 18px;
  font-weight: 600;
  color: #409eff;
}

.original-text {
  color: #909399;
}

.original-text i {
  margin-right: 4px;
}

.new-text {
  color: #409eff;
  font-weight: 500;
}

.new-text i {
  margin-right: 4px;
}

.detail-card {
  margin-bottom: 15px;
  border-radius: 8px;
}

@media (max-width: 1200px) {
  .page-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 15px;
  }

  .header-stats {
    flex-wrap: wrap;
    gap: 12px;
  }

  .button-col.float-left {
    margin-left: 0;
    text-align: left;
  }

  .button-col.float-right {
    margin-left: auto;
    text-align: right;
  }
}
</style>
