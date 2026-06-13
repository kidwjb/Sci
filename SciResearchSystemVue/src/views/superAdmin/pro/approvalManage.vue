<template>
  <div class="approval-manage-container">
    <div class="page-header">
      <div class="header-left">
        <i class="el-icon-s-check"></i>
        <h2>审核管理</h2>
        <span class="header-subtitle">上级科研管理部门</span>
      </div>
      <div class="header-stats">
        <div class="stat-item stat-pending">
          <span class="stat-value">{{ projectTotal }}</span>
          <span class="stat-label">待立项</span>
        </div>
        <div class="stat-item stat-pass">
          <span class="stat-value">{{ conclusionTotal }}</span>
          <span class="stat-label">待结题</span>
        </div>
        <div class="stat-item stat-reject">
          <span class="stat-value">{{ extensionTotal }}</span>
          <span class="stat-label">待延期</span>
        </div>
      </div>
    </div>

    <el-card class="main-card">
      <el-tabs v-model="activeTab" type="border-card">
        <!-- 立项审批 -->
        <el-tab-pane label="立项审批" name="projectAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="projectSearch.proName" placeholder="项目名" clearable />
                <el-select v-model="projectSearch.proSchoolId" placeholder="所属学院" filterable clearable>
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getProjectAuditList">查询</el-button>
                <el-button icon="el-icon-refresh" round @click="resetProjectSearch">重置</el-button>
              </el-col>
            </el-row>
          </el-card>
          <!-- 批量操作栏 -->
          <el-card v-if="selectedProjects.length > 0" class="batch-bar">
            <span class="batch-tip"><i class="el-icon-info" /> 已选 <strong>{{ selectedProjects.length }}</strong> 项</span>
            <el-button type="success" size="small" icon="el-icon-check" @click="batchPass">批量通过</el-button>
            <el-button type="warning" size="small" icon="el-icon-video-pause" @click="batchSuspend">批量暂缓</el-button>
            <el-button type="danger" size="small" icon="el-icon-close" @click="batchReject">批量驳回</el-button>
          </el-card>
          <el-card>
            <el-table ref="projectTable" :data="projectList" stripe border v-loading="loading" :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle" @selection-change="handleSelectionChange">
              <el-table-column type="selection" width="50" align="center" />
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (projectSearch.pageNo - 1) * projectSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip />
              <el-table-column prop="proChargeName" label="负责人" min-width="120" align="center" show-overflow-tooltip />
              <el-table-column prop="schoolDesc" label="所属学院" width="140" align="center" show-overflow-tooltip />
              <el-table-column prop="proSubject" label="学科" width="100" align="center" />
              <el-table-column prop="statusDesc" label="状态" min-width="320" align="center">
                <template slot-scope="scope"><el-tag type="warning">{{ scope.row.statusDesc }}</el-tag></template>
              </el-table-column>
              <el-table-column prop="submitTime" label="提交时间" width="180" align="center" />
              <el-table-column label="操作" width="230" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" size="small" @click="viewProjectDetail(scope.row)">查看</el-button>
                  <el-button type="text" size="small" style="color: #67C23A;" @click="passProject(scope.row)">通过</el-button>
                  <el-button type="text" size="small" style="color: #F56C6C;" @click="openRejectDialog(scope.row)">驳回</el-button>
                  <el-button type="text" size="small" style="color: #E6A23C;" @click="openSuspendDialog(scope.row)">暂缓</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="projectSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="projectSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="projectTotal"
              class="pagination"
              @size-change="handleProjectSizeChange"
              @current-change="handleProjectCurrentChange"
            />
          </el-card>
        </el-tab-pane>

        <!-- 结题审核 -->
        <el-tab-pane label="结题审核" name="conclusionAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="conclusionSearch.proName" placeholder="项目名" clearable />
                <el-select v-model="conclusionSearch.proSchoolId" placeholder="所属学院" filterable clearable>
                  <el-option v-for="item in schoolList" :key="item.schoolId" :label="item.schoolName" :value="item.schoolId" />
                </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getConclusionList">查询</el-button>
                <el-button icon="el-icon-refresh" round @click="resetConclusionSearch">重置</el-button>
              </el-col>
            </el-row>
          </el-card>
          <!-- 批量操作栏 -->
          <el-card v-if="selectedConclusions.length > 0" class="batch-bar">
            <span class="batch-tip"><i class="el-icon-info" /> 已选 <strong>{{ selectedConclusions.length }}</strong> 项</span>
            <el-button type="success" size="small" icon="el-icon-check" @click="conclusionBatchPass">批量通过</el-button>
            <el-button type="danger" size="small" icon="el-icon-close" @click="conclusionBatchReject">批量驳回</el-button>
          </el-card>
          <el-card>
            <el-table ref="conclusionTable" :data="conclusionList" stripe border :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle" @selection-change="handleConclusionSelectionChange">
              <el-table-column type="selection" width="50" align="center" />
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (conclusionSearch.pageNo - 1) * conclusionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="200" align="center" show-overflow-tooltip />
              <el-table-column prop="proChargeName" label="负责人" min-width="130" align="center" show-overflow-tooltip />
              <el-table-column prop="schoolDesc" label="所属学院" width="150" align="center" show-overflow-tooltip />
              <el-table-column prop="statusDesc" label="结题状态" width="220" align="center">
                <template slot-scope="scope">
                  <el-tag :type="scope.row.statusDesc === '已结题' ? 'success' : 'info'">{{ scope.row.statusDesc }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="updateTime" label="更新时间" width="160" align="center" />
              <el-table-column label="操作" width="180" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button type="text" @click="viewConclusionDetail(scope.row)">查看</el-button>
                  <el-button v-if="scope.row.statusDesc !== '已结题'" type="text" style="color: #67C23A;" @click="openConclusionPassDialog(scope.row)">通过</el-button>
                  <el-button v-if="scope.row.statusDesc !== '已结题'" type="text" style="color: #F56C6C;" @click="openConclusionRejectDialog(scope.row)">驳回</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="conclusionSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="conclusionSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="conclusionTotal"
              class="pagination"
              @size-change="handleConclusionSizeChange"
              @current-change="handleConclusionCurrentChange"
            />
          </el-card>
        </el-tab-pane>

        <!-- 延期审核 -->
        <el-tab-pane label="延期审核" name="extensionAudit">
          <el-card id="search">
            <el-row>
              <el-col :span="20">
                <el-input v-model="extensionSearch.proName" placeholder="项目名" clearable />
                <el-input v-model="extensionSearch.userName" placeholder="申请人" clearable />
    <el-select v-model="extensionSearch.statusId" placeholder="延期审核状态" filterable clearable>
      <el-option v-for="item in extensionStatusList" :key="item.statusId" :label="item.statusName" :value="item.statusId" />
    </el-select>
                <el-button type="primary" icon="el-icon-search" round @click="getExtensionList">查询</el-button>
                <el-button icon="el-icon-refresh" round @click="resetExtensionSearch">重置</el-button>
              </el-col>
            </el-row>
          </el-card>
          <!-- 批量操作栏 -->
          <el-card v-if="selectedExtensions.length > 0" class="batch-bar">
            <span class="batch-tip"><i class="el-icon-info" /> 已选 <strong>{{ selectedExtensions.length }}</strong> 项</span>
            <el-button type="success" size="small" icon="el-icon-check" @click="extensionBatchPass">批量通过</el-button>
            <el-button type="danger" size="small" icon="el-icon-close" @click="extensionBatchReject">批量驳回</el-button>
          </el-card>
          <el-card>
            <el-table ref="extensionTable" :data="extensionList" stripe border :header-cell-style="tableHeaderStyle" :cell-style="tableCellStyle" @selection-change="handleExtensionSelectionChange">
              <el-table-column type="selection" width="50" :selectable="row => row.extensionStatusId === 13" align="center" />
              <el-table-column label="序号" width="60" align="center">
                <template slot-scope="scope">{{ (extensionSearch.pageNo - 1) * extensionSearch.pageSize + scope.$index + 1 }}</template>
              </el-table-column>
              <el-table-column prop="proName" label="项目名称" min-width="180" align="center" show-overflow-tooltip />
              <el-table-column prop="userName" label="申请人" min-width="100" align="center" show-overflow-tooltip />
              <el-table-column prop="schoolName" label="所属学院" min-width="120" align="center" show-overflow-tooltip />
              <el-table-column prop="originalEndDate" label="原结束日期" width="120" align="center" />
              <el-table-column prop="newEndDate" label="申请延期至" width="120" align="center" />
              <el-table-column prop="extensionReason" label="延期原因" min-width="150" show-overflow-tooltip align="center" />
              <el-table-column prop="statusName" label="状态" width="140" align="center">
                <template slot-scope="scope"><el-tag :type="getExtensionTagType(scope.row.extensionStatusId)">{{ scope.row.statusName }}</el-tag></template>
              </el-table-column>
              <el-table-column label="操作" width="150" align="center" fixed="right">
                <template slot-scope="scope">
                  <el-button v-if="canSuperiorAudit(scope.row)" type="primary" size="small" @click="openAuditDialog(scope.row)">审核</el-button>
                  <el-button type="text" @click="viewExtensionDetail(scope.row)">查看</el-button>
                </template>
              </el-table-column>
            </el-table>
            <el-pagination
              :current-page="extensionSearch.pageNo"
              :page-sizes="[10, 20, 50]"
              :page-size="extensionSearch.pageSize"
              layout="total, sizes, prev, pager, next"
              :total="extensionTotal"
              class="pagination"
              @size-change="handleExtensionSizeChange"
              @current-change="handleExtensionCurrentChange"
            />
          </el-card>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 立项详情弹窗 -->
    <el-dialog
      :title="'项目详情 - ' + projectDetail.proName"
      :visible.sync="projectDialogVisible"
      width="900px"
      :close-on-click-modal="false"
      class="detail-dialog project-detail-dialog"
    >
      <el-tabs v-model="activeDetailTab" type="border-card">
        <!-- 立项申请信息 -->
        <el-tab-pane label="立项申请" name="basic">
          <div class="detail-header">
            <el-tag type="primary" size="medium">
              <i class="el-icon-document"></i> 立项审批阶段
            </el-tag>
            <span class="detail-tip">项目正在申请立项，请审核项目信息</span>
          </div>

          <div class="basic-info-container">
            <el-card class="info-card core-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-collection"></i>
                <span>项目基本信息</span>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-document"></i>项目名称</div>
                <div class="info-value pro-name-value">{{ projectDetail.proName || '暂无' }}</div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-user"></i>项目负责人</div>
                  <div class="info-value">
                    <el-tag size="small" type="primary">{{ projectDetail.proChargeName || '未指定' }}</el-tag>
                  </div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-office-building"></i>所属单位</div>
                  <div class="info-value">{{ projectDetail.schoolDesc || projectDetail.schoolName || '未指定' }}</div>
                </div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-notebook-2"></i>项目学科</div>
                  <div class="info-value">{{ projectDetail.proSubject || '未指定' }}</div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-postcard"></i>成果类别</div>
                  <div class="info-value">{{ projectDetail.resultsTypeDesc || '未指定' }}</div>
                </div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-data-line"></i>项目层次</div>
                  <div class="info-value">{{ projectDetail.proLevel || '未指定' }}</div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-folder-opened"></i>项目类别</div>
                  <div class="info-value">{{ projectDetail.proCategory || '未指定' }}</div>
                </div>
              </div>
            </el-card>

            <el-card class="info-card budget-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-coin"></i>
                <span>项目预算</span>
              </div>
              <div class="budget-display">
                <div class="budget-item">
                  <div class="budget-label">申请预算</div>
                  <div class="budget-value primary">¥ {{ formatDetailBudget(projectDetail.budget) }}</div>
                </div>
              </div>
            </el-card>

            <el-card class="info-card timeline-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-time"></i>
                <span>项目周期</span>
              </div>
              <el-timeline>
                <el-timeline-item :timestamp="formatDetailDate(projectDetail.startDate)" placement="top" type="primary" icon="el-icon-date">
                  <el-card shadow="never" class="timeline-card-item">
                    <h4>预计开始</h4>
                    <p>{{ formatDetailDate(projectDetail.startDate) }}</p>
                  </el-card>
                </el-timeline-item>
                <el-timeline-item :timestamp="formatDetailDate(projectDetail.endDate)" placement="top" type="warning" icon="el-icon-finished">
                  <el-card shadow="never" class="timeline-card-item">
                    <h4>预计结束</h4>
                    <p>{{ formatDetailDate(projectDetail.endDate) }}</p>
                  </el-card>
                </el-timeline-item>
              </el-timeline>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 立项方案 -->
        <el-tab-pane label="项目方案" name="detail">
          <div class="detail-section">
            <h4><i class="el-icon-aim"></i> 立项目的与意义</h4>
            <el-input type="textarea" v-model="projectDetail.purpose" :rows="4" readonly placeholder="暂无立项目的信息" />
          </div>
          <div class="detail-section">
            <h4><i class="el-icon-document"></i> 预期成果</h4>
            <el-input type="textarea" v-model="projectDetail.expectedResult" :rows="4" readonly placeholder="暂无预期成果信息" />
          </div>
          <div class="detail-section">
            <h4><i class="el-icon-data-analysis"></i> 研究方案</h4>
            <el-input type="textarea" v-model="projectDetail.schemeAnalysis" :rows="5" readonly placeholder="暂无研究方案信息" />
          </div>
        </el-tab-pane>

        <!-- 立项材料 -->
        <el-tab-pane label="申报材料" name="files">
          <div class="file-section">
            <el-card class="file-card">
              <div slot="header" class="file-card-header">
                <span><i class="el-icon-paperclip"></i> 项目申报书</span>
              </div>
              <div v-if="projectDetail.proProposalUrl" class="file-item">
                <i class="el-icon-document file-icon"></i>
                <span class="file-name">{{ getDetailFileName(projectDetail.proProposalUrl) }}</span>
                <el-button type="primary" size="small" icon="el-icon-view" @click="previewDetailFile(projectDetail.proProposalUrl)">预览</el-button>
                <el-button type="success" size="small" icon="el-icon-download" @click="downloadDetailFile(projectDetail.proProposalUrl)">下载</el-button>
              </div>
              <el-empty v-else description="暂无申报书" :image-size="80"></el-empty>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 立项审核历史 -->
        <el-tab-pane label="审核历史" name="history">
          <el-timeline v-if="auditHistory.length > 0">
            <el-timeline-item v-for="(item, index) in auditHistory" :key="index" :timestamp="formatDetailDateTime(item.auditTime)" :type="getDetailAuditType(item.auditType)" :hollow="true">
              <el-card shadow="never" class="audit-card">
                <h5>{{ getDetailAuditTitle(item.auditType) }}</h5>
                <p class="audit-info"><i class="el-icon-user"></i>审核人：{{ item.auditorName || '系统' }}</p>
                <p class="audit-info"><i class="el-icon-chat-line-round"></i>审核意见：{{ item.auditOpinion || '无' }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
          <el-empty v-else description="暂无审核记录" :image-size="100"></el-empty>
        </el-tab-pane>
      </el-tabs>
      <div slot="footer" class="dialog-footer">
        <el-button @click="projectDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>

    <!-- 结题详情弹窗 -->
    <el-dialog
      :title="'结题详情 - ' + conclusionDetail.proName"
      :visible.sync="conclusionDialogVisible"
      width="900px"
      :close-on-click-modal="false"
      class="detail-dialog conclusion-detail-dialog"
    >
      <el-tabs v-model="activeConclusionTab" type="border-card">
        <!-- 结题信息 -->
        <el-tab-pane label="结题信息" name="conclusionInfo">
          <div class="detail-header">
            <el-tag :type="getConclusionTagType(conclusionDetail.conclusionStatus)" size="medium">
              <i :class="getConclusionIcon(conclusionDetail.conclusionStatus)"></i>
              {{ conclusionDetail.conclusionStatus || '待结题' }}
            </el-tag>
            <span class="detail-tip">项目结题审核阶段，请审核结题材料</span>
          </div>

          <div class="basic-info-container">
            <el-card class="info-card core-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-finished"></i>
                <span>结题基本信息</span>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-document"></i>项目名称</div>
                <div class="info-value pro-name-value">{{ conclusionDetail.proName || '暂无' }}</div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-user"></i>项目负责人</div>
                  <div class="info-value">
                    <el-tag size="small" type="primary">{{ conclusionDetail.proChargeName || '未指定' }}</el-tag>
                  </div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-office-building"></i>所属单位</div>
                  <div class="info-value">{{ conclusionDetail.schoolDesc || conclusionDetail.schoolName || '未指定' }}</div>
                </div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-date"></i>结题日期</div>
                  <div class="info-value highlight">{{ formatDetailDate(conclusionDetail.conclusionDate) }}</div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-s-flag"></i>结题状态</div>
                  <div class="info-value">
                    <el-tag :type="getConclusionTagType(conclusionDetail.conclusionStatus)" size="small">
                      {{ conclusionDetail.conclusionStatus || '待结题' }}
                    </el-tag>
                  </div>
                </div>
              </div>
            </el-card>

            <el-card class="info-card budget-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-coin"></i>
                <span>经费使用</span>
              </div>
              <div class="budget-display">
                <div class="budget-item">
                  <div class="budget-label">项目预算</div>
                  <div class="budget-value primary">¥ {{ formatDetailBudget(conclusionDetail.budget) }}</div>
                </div>
                <div class="budget-divider"><i class="el-icon-right"></i></div>
                <div class="budget-item">
                  <div class="budget-label">实际使用</div>
                  <div class="budget-value success">¥ {{ formatDetailBudget(conclusionDetail.actualFund) }}</div>
                </div>
              </div>
              <el-progress
                :percentage="getBudgetPercentage(conclusionDetail.budget, conclusionDetail.actualFund)"
                :color="getBudgetColor(conclusionDetail.budget, conclusionDetail.actualFund)"
                :stroke-width="10"
              />
            </el-card>

            <el-card class="info-card opinion-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-chat-line-square"></i>
                <span>结题意见</span>
              </div>
              <div class="opinion-item">
                <div class="opinion-label">意见类型</div>
                <div class="opinion-value">{{ conclusionDetail.conclusionType || '暂无' }}</div>
              </div>
              <div class="opinion-item">
                <div class="opinion-label">结题结论</div>
                <div class="opinion-value">
                  <el-tag v-if="conclusionDetail.conclusionResult" :type="getConclusionResultType(conclusionDetail.conclusionResult)">
                    {{ conclusionDetail.conclusionResult }}
                  </el-tag>
                  <span v-else>待评定</span>
                </div>
              </div>
              <div class="opinion-item full-width">
                <div class="opinion-label">详细意见</div>
                <div class="opinion-content">{{ conclusionDetail.conclusionOpinion || '暂无详细意见' }}</div>
              </div>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 结题材料 -->
        <el-tab-pane label="结题材料" name="conclusionFiles">
          <div class="file-section">
            <el-card class="file-card">
              <div slot="header" class="file-card-header">
                <span><i class="el-icon-s-order"></i> 中期检查报告</span>
              </div>
              <div v-if="conclusionDetail.interInspectUrl" class="file-item">
                <i class="el-icon-document file-icon"></i>
                <span class="file-name">{{ getDetailFileName(conclusionDetail.interInspectUrl) }}</span>
                <el-button type="primary" size="small" icon="el-icon-view" @click="previewDetailFile(conclusionDetail.interInspectUrl)">预览</el-button>
                <el-button type="success" size="small" icon="el-icon-download" @click="downloadDetailFile(conclusionDetail.interInspectUrl)">下载</el-button>
              </div>
              <el-empty v-else description="暂无中期检查报告" :image-size="80"></el-empty>
            </el-card>

            <el-card class="file-card">
              <div slot="header" class="file-card-header">
                <span><i class="el-icon-finished"></i> 项目结项书</span>
              </div>
              <div v-if="conclusionDetail.proEndfileUrl" class="file-item">
                <i class="el-icon-document file-icon"></i>
                <span class="file-name">{{ getDetailFileName(conclusionDetail.proEndfileUrl) }}</span>
                <el-button type="primary" size="small" icon="el-icon-view" @click="previewDetailFile(conclusionDetail.proEndfileUrl)">预览</el-button>
                <el-button type="success" size="small" icon="el-icon-download" @click="downloadDetailFile(conclusionDetail.proEndfileUrl)">下载</el-button>
              </div>
              <el-empty v-else description="暂无结项书" :image-size="80"></el-empty>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 审核历史 -->
        <el-tab-pane label="审核历史" name="conclusionHistory">
          <el-timeline v-if="conclusionAuditHistory.length > 0">
            <el-timeline-item v-for="(item, index) in conclusionAuditHistory" :key="index" :timestamp="formatDetailDateTime(item.auditTime)" :type="getDetailAuditType(item.auditType)" :hollow="true">
              <el-card shadow="never" class="audit-card">
                <h5>{{ getDetailAuditTitle(item.auditType) }}</h5>
                <p class="audit-info"><i class="el-icon-user"></i>审核人：{{ item.auditorName || '系统' }}</p>
                <p class="audit-info"><i class="el-icon-chat-line-round"></i>审核意见：{{ item.auditOpinion || '无' }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
          <el-empty v-else description="暂无审核记录" :image-size="100"></el-empty>
        </el-tab-pane>
      </el-tabs>
      <div slot="footer" class="dialog-footer">
        <el-button @click="conclusionDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>

    <!-- 延期详情弹窗 -->
    <el-dialog
      :title="'延期详情 - ' + extensionDetail.proName"
      :visible.sync="extensionDialogVisible"
      width="900px"
      :close-on-click-modal="false"
      class="detail-dialog extension-detail-dialog"
    >
      <el-tabs v-model="activeExtensionTab" type="border-card">
        <!-- 延期申请信息 -->
        <el-tab-pane label="延期申请" name="extensionInfo">
          <div class="detail-header">
            <el-tag :type="getExtensionTagType(extensionDetail.extensionStatusId)" size="medium">
              <i :class="getExtensionIcon(extensionDetail.extensionStatusId)"></i>
              {{ extensionDetail.statusName || '待审核' }}
            </el-tag>
            <span class="detail-tip">项目延期申请，请审核延期理由</span>
          </div>

          <div class="basic-info-container">
            <el-card class="info-card core-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-time"></i>
                <span>延期基本信息</span>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-document"></i>项目名称</div>
                <div class="info-value pro-name-value">{{ extensionDetail.proName || '暂无' }}</div>
              </div>
              <div class="info-grid">
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-user"></i>申请人</div>
                  <div class="info-value">
                    <el-tag size="small" type="primary">{{ extensionDetail.userName || '未指定' }}</el-tag>
                  </div>
                </div>
                <div class="info-item">
                  <div class="info-label"><i class="el-icon-office-building"></i>所属单位</div>
                  <div class="info-value">{{ extensionDetail.schoolName || '未指定' }}</div>
                </div>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-edit"></i>延期原因</div>
                <div class="info-value reason-value">{{ extensionDetail.extensionReason || '暂无延期原因' }}</div>
              </div>
            </el-card>

            <el-card class="info-card timeline-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-date"></i>
                <span>时间变更对比</span>
              </div>
              <div class="timeline-comparison">
                <div class="timeline-original">
                  <div class="timeline-title">
                    <el-tag type="info" size="small">原计划</el-tag>
                  </div>
                  <div class="timeline-content">
                    <p><strong>开始日期：</strong>{{ formatDetailDate(extensionDetail.originalStartDate) }}</p>
                    <p><strong>结束日期：</strong>{{ formatDetailDate(extensionDetail.originalEndDate) }}</p>
                  </div>
                </div>
                <div class="timeline-arrow">
                  <i class="el-icon-right"></i>
                </div>
                <div class="timeline-new">
                  <div class="timeline-title">
                    <el-tag type="warning" size="small">申请延期</el-tag>
                  </div>
                  <div class="timeline-content">
                    <p><strong>开始日期：</strong>{{ formatDetailDate(extensionDetail.newStartDate) }}</p>
                    <p><strong>结束日期：</strong>{{ formatDetailDate(extensionDetail.newEndDate) }}</p>
                  </div>
                </div>
              </div>
              <div class="extension-duration">
                <el-tag type="danger" size="medium">
                  <i class="el-icon-warning"></i>
                  延期时长：{{ calculateExtensionDays(extensionDetail.originalEndDate, extensionDetail.newEndDate) }} 天
                </el-tag>
              </div>
            </el-card>

            <el-card class="info-card audit-card" shadow="hover">
              <div slot="header" class="card-header-custom">
                <i class="el-icon-s-check"></i>
                <span>审核意见</span>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-user"></i>审核状态</div>
                <div class="info-value">
                  <el-tag :type="getExtensionTagType(extensionDetail.extensionStatusId)" size="small">
                    {{ extensionDetail.statusName || '待审核' }}
                  </el-tag>
                </div>
              </div>
              <div class="info-item full-width">
                <div class="info-label"><i class="el-icon-chat-line-round"></i>上级意见</div>
                <div class="info-value">{{ extensionDetail.superiorAuditComment || '暂无审核意见' }}</div>
              </div>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 项目相关材料 -->
        <el-tab-pane label="项目相关材料" name="extensionFiles">
          <div class="file-section">
            <el-card class="file-card">
              <div slot="header" class="file-card-header">
                <span><i class="el-icon-document"></i> 项目申报书</span>
              </div>
              <div v-if="extensionDetail.proProposalUrl" class="file-item">
                <i class="el-icon-document file-icon"></i>
                <span class="file-name">{{ getDetailFileName(extensionDetail.proProposalUrl) }}</span>
                <el-button type="primary" size="small" icon="el-icon-view" @click="previewDetailFile(extensionDetail.proProposalUrl)">预览</el-button>
                <el-button type="success" size="small" icon="el-icon-download" @click="downloadDetailFile(extensionDetail.proProposalUrl)">下载</el-button>
              </div>
              <el-empty v-else description="暂无申报书" :image-size="80"></el-empty>
            </el-card>

            <el-card class="file-card">
              <div slot="header" class="file-card-header">
                <span><i class="el-icon-document-checked"></i> 中期检查报告</span>
              </div>
              <div v-if="extensionDetail.interInspectUrl" class="file-item">
                <i class="el-icon-document-checked file-icon"></i>
                <span class="file-name">{{ getDetailFileName(extensionDetail.interInspectUrl) }}</span>
                <el-button type="primary" size="small" icon="el-icon-view" @click="previewDetailFile(extensionDetail.interInspectUrl)">预览</el-button>
                <el-button type="success" size="small" icon="el-icon-download" @click="downloadDetailFile(extensionDetail.interInspectUrl)">下载</el-button>
              </div>
              <el-empty v-else description="暂无中期检查报告" :image-size="80"></el-empty>
            </el-card>
          </div>
        </el-tab-pane>

        <!-- 审核历史 -->
        <el-tab-pane label="审核历史" name="extensionHistory">
          <el-timeline v-if="extensionAuditHistory.length > 0">
            <el-timeline-item v-for="(item, index) in extensionAuditHistory" :key="index" :timestamp="formatDetailDateTime(item.auditTime)" :type="getDetailAuditType(item.auditType)" :hollow="true">
              <el-card shadow="never" class="audit-card">
                <h5>{{ getDetailAuditTitle(item.auditType) }}</h5>
                <p class="audit-info"><i class="el-icon-user"></i>审核人：{{ item.auditorName || '系统' }}</p>
                <p class="audit-info"><i class="el-icon-chat-line-round"></i>审核意见：{{ item.auditOpinion || '无' }}</p>
              </el-card>
            </el-timeline-item>
          </el-timeline>
          <el-empty v-else description="暂无审核记录" :image-size="100"></el-empty>
        </el-tab-pane>
      </el-tabs>
      <div slot="footer" class="dialog-footer">
        <el-button @click="extensionDialogVisible = false">关 闭</el-button>
      </div>
    </el-dialog>

    <!-- 通过结题弹窗 -->
    <el-dialog title="通过结题" :visible.sync="conclusionPassDialogVisible" width="600px" :close-on-click-modal="false">
      <el-form ref="conclusionPassFormRef" :model="conclusionPassForm" :rules="conclusionPassRules" label-width="100px">
        <el-form-item label="项目名称">{{ conclusionPassForm.proName }}</el-form-item>
        <el-form-item label="结题结论" prop="conclusionResult">
          <el-radio-group v-model="conclusionPassForm.conclusionResult">
            <el-radio label="优秀">优秀</el-radio>
            <el-radio label="良好">良好</el-radio>
            <el-radio label="合格">合格</el-radio>
            <el-radio label="不合格">不合格</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="审核意见" prop="conclusionOpinion">
          <el-input v-model="conclusionPassForm.conclusionOpinion" type="textarea" :rows="4" placeholder="请输入结题审核意见" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="conclusionPassDialogVisible = false">取消</el-button>
        <el-button type="success" :loading="conclusionPassLoading" @click="submitConclusionPass">确认通过</el-button>
      </span>
    </el-dialog>

    <!-- 驳回结题弹窗 -->
    <el-dialog title="驳回结题" :visible.sync="conclusionRejectDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="conclusionRejectFormRef" :model="conclusionRejectForm" :rules="conclusionRejectRules" label-width="90px">
        <el-form-item label="项目名称">
          <span class="form-static-text">{{ conclusionRejectForm.proName }}</span>
        </el-form-item>
        <el-form-item label="驳回理由" prop="reason">
          <el-input v-model="conclusionRejectForm.reason" type="textarea" :rows="4" placeholder="请输入驳回理由，将反馈给申报人" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="conclusionRejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="submitConclusionReject">确认驳回</el-button>
      </span>
    </el-dialog>

    <!-- 批量通过结题弹窗 -->
    <el-dialog title="批量通过结题" :visible.sync="conclusionBatchPassDialogVisible" width="600px" :close-on-click-modal="false">
      <el-form ref="conclusionBatchPassFormRef" :model="conclusionBatchPassForm" :rules="conclusionBatchPassRules" label-width="100px">
        <el-form-item label="通过数量">
          <el-tag type="success">{{ selectedConclusions.length }} 个项目</el-tag>
        </el-form-item>
        <el-form-item label="结题结论" prop="conclusionResult">
          <el-radio-group v-model="conclusionBatchPassForm.conclusionResult">
            <el-radio label="优秀">优秀</el-radio>
            <el-radio label="良好">良好</el-radio>
            <el-radio label="合格">合格</el-radio>
            <el-radio label="不合格">不合格</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="审核意见" prop="conclusionOpinion">
          <el-input v-model="conclusionBatchPassForm.conclusionOpinion" type="textarea" :rows="4" placeholder="请输入统一结题审核意见（选填）" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="conclusionBatchPassDialogVisible = false">取消</el-button>
        <el-button type="success" :loading="conclusionBatchPassLoading" @click="submitConclusionBatchPass">确认批量通过</el-button>
      </span>
    </el-dialog>

    <!-- 批量驳回结题弹窗 -->
    <el-dialog title="批量驳回结题" :visible.sync="conclusionBatchRejectDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="conclusionBatchRejectFormRef" :model="conclusionBatchRejectForm" :rules="conclusionBatchRejectRules" label-width="90px">
        <el-form-item label="驳回数量">
          <el-tag type="danger">{{ selectedConclusions.length }} 个项目</el-tag>
        </el-form-item>
        <el-form-item label="驳回理由" prop="reason">
          <el-input v-model="conclusionBatchRejectForm.reason" type="textarea" :rows="4" placeholder="请输入统一驳回理由" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="conclusionBatchRejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="submitConclusionBatchReject">确认批量驳回</el-button>
      </span>
    </el-dialog>

    <!-- 延期审核弹窗 -->
    <el-dialog title="延期审核" :visible.sync="auditDialogVisible" width="500px">
      <el-form ref="auditFormRef" :model="auditForm" :rules="rules" label-width="100px">
        <el-form-item label="审核结果" prop="extensionStatusId">
          <el-radio-group v-model="auditForm.extensionStatusId">
            <el-radio :label="28">通过</el-radio>
            <el-radio :label="14">驳回</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="审核意见" prop="superiorAuditComment">
          <el-input v-model="auditForm.superiorAuditComment" type="textarea" :rows="3" placeholder="请输入审核意见（驳回时必填）" />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="auditDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitAudit">提交</el-button>
      </span>
    </el-dialog>

    <!-- 批量通过延期弹窗 -->
    <el-dialog title="批量通过延期" :visible.sync="extensionBatchPassDialogVisible" width="500px" :close-on-click-modal="false">
      <el-form ref="extensionBatchPassFormRef" :model="extensionBatchPassForm" :rules="extensionBatchPassRules" label-width="100px">
        <el-form-item label="通过数量">
          <el-tag type="success">{{ selectedExtensions.length }} 个延期申请</el-tag>
        </el-form-item>
        <el-form-item label="审核意见" prop="superiorAuditComment">
          <el-input v-model="extensionBatchPassForm.superiorAuditComment" type="textarea" :rows="3" placeholder="请输入统一审核意见（选填）" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="extensionBatchPassDialogVisible = false">取消</el-button>
        <el-button type="success" :loading="extensionBatchPassLoading" @click="submitExtensionBatchPass">确认批量通过</el-button>
      </span>
    </el-dialog>

    <!-- 批量驳回延期弹窗 -->
    <el-dialog title="批量驳回延期" :visible.sync="extensionBatchRejectDialogVisible" width="500px" :close-on-click-modal="false">
      <el-form ref="extensionBatchRejectFormRef" :model="extensionBatchRejectForm" :rules="extensionBatchRejectRules" label-width="100px">
        <el-form-item label="驳回数量">
          <el-tag type="danger">{{ selectedExtensions.length }} 个延期申请</el-tag>
        </el-form-item>
        <el-form-item label="驳回理由" prop="superiorAuditComment">
          <el-input v-model="extensionBatchRejectForm.superiorAuditComment" type="textarea" :rows="3" placeholder="请输入统一驳回理由，将反馈给申报人" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="extensionBatchRejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="submitExtensionBatchReject">确认批量驳回</el-button>
      </span>
    </el-dialog>

    <!-- 驳回理由弹窗 -->
    <el-dialog title="驳回项目" :visible.sync="rejectDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="rejectFormRef" :model="rejectForm" :rules="rejectRules" label-width="90px">
        <el-form-item label="项目名称">
          <span class="form-static-text">{{ rejectForm.proName }}</span>
        </el-form-item>
        <el-form-item label="驳回理由" prop="reason">
          <el-input v-model="rejectForm.reason" type="textarea" :rows="4" placeholder="请输入驳回理由，将反馈给申报人" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="rejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="submitReject">确认驳回</el-button>
      </span>
    </el-dialog>

    <!-- 暂缓理由弹窗 -->
    <el-dialog title="暂缓立项" :visible.sync="suspendDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="suspendFormRef" :model="suspendForm" :rules="suspendRules" label-width="90px">
        <el-form-item label="项目名称">
          <span class="form-static-text">{{ suspendForm.proName }}</span>
        </el-form-item>
        <el-form-item label="暂缓说明" prop="reason">
          <el-input v-model="suspendForm.reason" type="textarea" :rows="4" placeholder="请说明暂缓原因及需要补充的材料" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="suspendDialogVisible = false">取消</el-button>
        <el-button type="warning" @click="submitSuspend">确认暂缓</el-button>
      </span>
    </el-dialog>

    <!-- 批量驳回理由弹窗 -->
    <el-dialog title="批量驳回" :visible.sync="batchRejectDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="batchRejectFormRef" :model="batchRejectForm" :rules="batchRejectRules" label-width="90px">
        <el-form-item label="驳回数量">
          <el-tag type="danger">{{ selectedProjects.length }} 个项目</el-tag>
        </el-form-item>
        <el-form-item label="驳回理由" prop="reason">
          <el-input v-model="batchRejectForm.reason" type="textarea" :rows="4" placeholder="请输入统一驳回理由" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="batchRejectDialogVisible = false">取消</el-button>
        <el-button type="danger" @click="submitBatchReject">确认批量驳回</el-button>
      </span>
    </el-dialog>

    <!-- 批量暂缓理由弹窗 -->
    <el-dialog title="批量暂缓" :visible.sync="batchSuspendDialogVisible" width="480px" :close-on-click-modal="false">
      <el-form ref="batchSuspendFormRef" :model="batchSuspendForm" :rules="batchSuspendRules" label-width="90px">
        <el-form-item label="暂缓数量">
          <el-tag type="warning">{{ selectedProjects.length }} 个项目</el-tag>
        </el-form-item>
        <el-form-item label="暂缓说明" prop="reason">
          <el-input v-model="batchSuspendForm.reason" type="textarea" :rows="4" placeholder="请输入统一暂缓原因，将反馈给申报人" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <span slot="footer">
        <el-button @click="batchSuspendDialogVisible = false">取消</el-button>
        <el-button type="warning" @click="submitBatchSuspend">确认批量暂缓</el-button>
      </span>
    </el-dialog>

    <!-- 文件在线预览弹窗 -->
    <el-dialog :title="previewTitle" :visible.sync="previewVisible" width="80%" top="3vh" :close-on-click-modal="false" @closed="previewContent = ''">
      <div v-loading="previewLoading" class="preview-container">
        <div v-if="!previewLoading && previewContent" class="preview-content" v-html="previewContent" />
        <div v-if="!previewLoading && !previewContent" class="preview-empty">
          <i class="el-icon-loading" /> 预览失败，请重试
        </div>
      </div>
      <div slot="footer">
        <el-button @click="previewVisible = false">关 闭</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import projectApi from '@/api/proManage'
import schoolApi from '@/api/schoolManage'
import statusApi from '@/api/statusManage'
import conclusionApi from '@/api/conclusionManage'
import extensionApi from '@/api/extensionManage'
import mammoth from 'mammoth'

export default {
  name: 'SuperAdminApprovalManage',
  components: {
    ProjectDetail: () => import('@/views/schAdmin/pro/audit.vue')
  },
  data() {
    return {
      activeTab: 'projectAudit',
      schoolList: [],
      statusList: [],
      loading: false,
      projectDialogVisible: false,
      conclusionDialogVisible: false,
      extensionDialogVisible: false,
      conclusionPassDialogVisible: false,
      conclusionRejectDialogVisible: false,
      auditDialogVisible: false,
      currentProjectId: null,
      dialogTitle: '项目详情',
      activeDetailTab: 'basic',
      activeConclusionTab: 'conclusionInfo',
      activeExtensionTab: 'extensionInfo',
      projectDetail: {},
      conclusionDetail: {},
      extensionDetail: {},
      auditHistory: [],
      conclusionAuditHistory: [],
      extensionAuditHistory: [],
      projectSearch: { proName: '', proSchoolId: null, pageNo: 1, pageSize: 10 },
      projectList: [],
      projectTotal: 0,
      conclusionSearch: { proName: '', proSchoolId: null, pageNo: 1, pageSize: 10 },
      conclusionList: [],
      conclusionTotal: 0,
      extensionSearch: { proName: '', userName: '', statusId: null, pageNo: 1, pageSize: 10 },
      extensionList: [],
      extensionTotal: 0,
      conclusionPassForm: { proId: null, proName: '', conclusionResult: '', conclusionOpinion: '' },
      conclusionPassLoading: false,
      conclusionPassRules: {
        conclusionResult: [{ required: true, message: '请选择结题结论', trigger: 'change' }],
        conclusionOpinion: [{ required: true, message: '请输入审核意见', trigger: 'blur' }]
      },
      conclusionRejectDialogVisible: false,
      conclusionRejectForm: { proId: null, proName: '', reason: '' },
      conclusionRejectRules: { reason: [{ required: true, message: '请输入驳回理由', trigger: 'blur' }] },
      // 结题批量操作
      selectedConclusions: [],
      conclusionBatchPassDialogVisible: false,
      conclusionBatchPassLoading: false,
      conclusionBatchPassForm: { conclusionResult: '', conclusionOpinion: '' },
      conclusionBatchPassRules: {
        conclusionResult: [{ required: true, message: '请选择结题结论', trigger: 'change' }]
      },
      conclusionBatchRejectDialogVisible: false,
      conclusionBatchRejectForm: { reason: '' },
      conclusionBatchRejectRules: { reason: [{ required: true, message: '请输入驳回理由', trigger: 'blur' }] },
      // 延期批量操作
      selectedExtensions: [],
      extensionBatchPassDialogVisible: false,
      extensionBatchPassLoading: false,
      extensionBatchPassForm: { superiorAuditComment: '' },
      extensionBatchPassRules: {},
      extensionBatchRejectDialogVisible: false,
      extensionBatchRejectForm: { superiorAuditComment: '' },
      extensionBatchRejectRules: { superiorAuditComment: [{ required: true, message: '请输入驳回理由', trigger: 'blur' }] },
      auditForm: { proId: null, extensionStatusId: null, superiorAuditComment: '' },
      // 驳回
      rejectDialogVisible: false,
      rejectForm: { proId: null, proName: '', reason: '' },
      rejectRules: { reason: [{ required: true, message: '请输入驳回理由', trigger: 'blur' }] },
      // 暂缓
      suspendDialogVisible: false,
      suspendForm: { proId: null, proName: '', reason: '' },
      suspendRules: { reason: [{ required: true, message: '请输入暂缓说明', trigger: 'blur' }] },
      // 批量操作
      selectedProjects: [],
      batchRejectDialogVisible: false,
      batchRejectForm: { reason: '' },
      batchRejectRules: { reason: [{ required: true, message: '请输入驳回理由', trigger: 'blur' }] },
      batchSuspendDialogVisible: false,
      batchSuspendForm: { reason: '' },
      batchSuspendRules: { reason: [{ required: true, message: '请输入暂缓说明', trigger: 'blur' }] },
      // 文件预览
      previewVisible: false,
      previewTitle: '在线预览',
      previewContent: '',
      previewLoading: false,
      rules: {
        extensionStatusId: [{ required: true, message: '请选择审核结果', trigger: 'change' }]
      }
    }
  },
  created() {
    this.getAllSchool()
    this.getAllStatus()
    this.getProjectAuditList()
    this.getConclusionList()
    this.getExtensionList()
  },
  computed: {
    extensionStatusList() {
      return this.statusList.filter(s => [12, 13, 14, 28].includes(s.statusId))
    }
  },
  methods: {
    tableHeaderStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center; background-color: #ecf5ff; color: #409EFF; font-weight: 500;'
    },
    tableCellStyle({ row, column, rowIndex, columnIndex }) {
      return 'text-align: center;'
    },
    getAllSchool() {
      schoolApi.getAllSchool().then(res => { this.schoolList = res.data.filter(s => s.schoolName !== '学校') })
    },
    getAllStatus() {
      statusApi.getAllProStatusList().then(res => { this.statusList = res.data })
    },
    getProjectAuditList() {
      projectApi.getSuperiorAuditList(this.projectSearch).then(res => {
        this.projectList = res.data.records
        this.projectTotal = res.data.total
      })
    },
    handleProjectSizeChange(size) { this.projectSearch.pageSize = size; this.getProjectAuditList() },
    handleProjectCurrentChange(pageNo) { this.projectSearch.pageNo = pageNo; this.getProjectAuditList() },
    getConclusionList() {
      projectApi.getSuperiorConclusionList(this.conclusionSearch).then(res => {
        this.conclusionList = res.data.records
        this.conclusionTotal = res.data.total
      })
    },
    handleConclusionSizeChange(size) { this.conclusionSearch.pageSize = size; this.getConclusionList() },
    handleConclusionCurrentChange(pageNo) { this.conclusionSearch.pageNo = pageNo; this.getConclusionList() },
    getExtensionList() {
      extensionApi.getExtensionList(this.extensionSearch).then(res => {
        this.extensionList = res.data.records
        this.extensionTotal = res.data.total
      })
    },
    handleExtensionSizeChange(size) { this.extensionSearch.pageSize = size; this.getExtensionList() },
    handleExtensionCurrentChange(pageNo) { this.extensionSearch.pageNo = pageNo; this.getExtensionList() },
    resetExtensionSearch() {
      this.extensionSearch = { proName: '', userName: '', statusId: null, pageNo: 1, pageSize: 10 }
      this.getExtensionList()
    },
    handleExtensionSelectionChange(val) {
      this.selectedExtensions = val
    },
    getStatusType(statusId) {
      const map = { 13: 'warning', 28: 'success', 14: 'danger' }
      return map[statusId] || 'info'
    },
    canSuperiorAudit(row) {
      return row.extensionStatusId === 13
    },
    viewProjectDetail(row) {
      this.currentProjectId = row.proId
      this.activeDetailTab = 'basic'
      projectApi.getProById(row.proId).then(res => {
        this.projectDetail = res.data || {}
        this.auditHistory = res.data.auditHistory || []
      }).catch(() => {
        this.$message.error('加载项目详情失败')
      })
      this.projectDialogVisible = true
    },
    viewConclusionDetail(row) {
      this.currentProjectId = row.proId
      this.activeConclusionTab = 'conclusionInfo'
      conclusionApi.getConclusionDetail(row.proId).then(res => {
        this.conclusionDetail = res.data || {}
        this.conclusionAuditHistory = res.data.auditHistory || []
      }).catch(() => {
        this.$message.error('加载结题详情失败')
      })
      this.conclusionDialogVisible = true
    },
    viewExtensionDetail(row) {
      this.currentProjectId = row.proId
      this.activeExtensionTab = 'extensionInfo'
      extensionApi.getExtensionByProId(row.proId).then(res => {
        this.extensionDetail = res.data || {}
        this.extensionAuditHistory = res.data.auditHistory || []
      }).catch(() => {
        this.$message.error('加载延期详情失败')
      })
      this.extensionDialogVisible = true
    },
    // ========== 立项审批方法 ==========
    resetProjectSearch() {
      this.projectSearch = { proName: '', proSchoolId: null, pageNo: 1, pageSize: 10 }
      this.getProjectAuditList()
    },
    handleSelectionChange(val) {
      this.selectedProjects = val
    },
    passProject(row) {
      this.$confirm('确认通过该项目立项申请？项目将正式立项。', '审批通过', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'success' })
        .then(() => {
          projectApi.passProject(row.proId).then(() => {
            this.$message.success('审批通过，项目已立项')
            this.getProjectAuditList()
          })
        })
    },
    openRejectDialog(row) {
      this.rejectForm = { proId: row.proId, proName: row.proName, reason: '' }
      this.rejectDialogVisible = true
      this.$nextTick(() => { this.$refs.rejectFormRef && this.$refs.rejectFormRef.clearValidate() })
    },
    submitReject() {
      this.$refs.rejectFormRef.validate(valid => {
        if (valid) {
          projectApi.rejectProject(this.rejectForm.proId, this.rejectForm.reason).then(() => {
            this.$message.success('已驳回该项目')
            this.rejectDialogVisible = false
            this.getProjectAuditList()
          })
        }
      })
    },
    openSuspendDialog(row) {
      this.suspendForm = { proId: row.proId, proName: row.proName, reason: '' }
      this.suspendDialogVisible = true
      this.$nextTick(() => { this.$refs.suspendFormRef && this.$refs.suspendFormRef.clearValidate() })
    },
    submitSuspend() {
      this.$refs.suspendFormRef.validate(valid => {
        if (valid) {
          projectApi.suspendProject(this.suspendForm.proId, this.suspendForm.reason).then(() => {
            this.$message.success('项目已暂缓立项')
            this.suspendDialogVisible = false
            this.getProjectAuditList()
          })
        }
      })
    },
    // 批量操作
    batchPass() {
      this.$confirm(`确认通过选中的 ${this.selectedProjects.length} 个项目？`, '批量通过', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'success' })
        .then(() => {
          const ids = this.selectedProjects.map(r => r.proId)
          projectApi.batchPassProject(ids).then(() => {
            this.$message.success(`已批量通过 ${ids.length} 个项目`)
            this.$refs.projectTable.clearSelection()
            this.getProjectAuditList()
          })
        })
    },
    batchReject() {
      this.batchRejectForm = { reason: '' }
      this.batchRejectDialogVisible = true
      this.$nextTick(() => { this.$refs.batchRejectFormRef && this.$refs.batchRejectFormRef.clearValidate() })
    },
    submitBatchReject() {
      this.$refs.batchRejectFormRef.validate(valid => {
        if (valid) {
          const ids = this.selectedProjects.map(r => r.proId)
          projectApi.batchRejectProject(ids).then(() => {
            this.$message.success(`已批量驳回 ${ids.length} 个项目`)
            this.batchRejectDialogVisible = false
            this.$refs.projectTable.clearSelection()
            this.getProjectAuditList()
          })
        }
      })
    },
    batchSuspend() {
      this.batchSuspendForm = { reason: '' }
      this.batchSuspendDialogVisible = true
      this.$nextTick(() => { this.$refs.batchSuspendFormRef && this.$refs.batchSuspendFormRef.clearValidate() })
    },
    submitBatchSuspend() {
      this.$refs.batchSuspendFormRef.validate(valid => {
        if (valid) {
          const ids = this.selectedProjects.map(r => r.proId)
          projectApi.batchSuspendProject(ids).then(() => {
            this.$message.success(`已批量暂缓 ${ids.length} 个项目`)
            this.batchSuspendDialogVisible = false
            this.$refs.projectTable.clearSelection()
            this.getProjectAuditList()
          })
        }
      })
    },
    // ========== 文件预览 ==========
    previewDetailFile(url) {
      if (!url) return
      const ext = url.substring(url.lastIndexOf('.')).toLowerCase()
      if (ext !== '.docx' && ext !== '.doc') {
        window.open(url, '_blank')
        return
      }
      this.previewTitle = '在线预览 - 文档'
      this.previewContent = ''
      this.previewVisible = true
      this.previewLoading = true
      fetch(url)
        .then(res => res.arrayBuffer())
        .then(buffer => mammoth.convertToHtml({ arrayBuffer: buffer }))
        .then(result => {
          this.previewContent = result.value
          this.previewLoading = false
        })
        .catch(() => {
          this.previewContent = ''
          this.previewLoading = false
          this.$message.error('文件预览失败，请尝试下载后查看')
        })
    },
    downloadDetailFile(url) {
      if (url) {
        const link = document.createElement('a')
        link.href = url
        link.download = this.getDetailFileName(url)
        link.click()
      }
    },
    // ========== 结题审核方法 ==========
    openConclusionPassDialog(row) {
      this.conclusionPassForm = { proId: row.proId, proName: row.proName, conclusionResult: '', conclusionOpinion: '' }
      this.conclusionPassDialogVisible = true
      this.$nextTick(() => { this.$refs.conclusionPassFormRef && this.$refs.conclusionPassFormRef.clearValidate() })
    },
    submitConclusionPass() {
      this.$refs.conclusionPassFormRef.validate(valid => {
        if (!valid) return
        this.conclusionPassLoading = true
        const opinionData = {
          proId: this.conclusionPassForm.proId,
          proName: this.conclusionPassForm.proName,
          conclusionType: '上级意见',
          conclusionResult: this.conclusionPassForm.conclusionResult,
          conclusionOpinion: this.conclusionPassForm.conclusionOpinion
        }
        conclusionApi.addOpinion(opinionData).then(() => {
          return conclusionApi.finalizeProject(this.conclusionPassForm.proId)
        }).then(() => {
          this.$message.success('结题审核通过，项目已结题')
          this.conclusionPassDialogVisible = false
          this.getConclusionList()
        }).finally(() => {
          this.conclusionPassLoading = false
        })
      })
    },
    openConclusionRejectDialog(row) {
      this.conclusionRejectForm = { proId: row.proId, proName: row.proName, reason: '' }
      this.conclusionRejectDialogVisible = true
      this.$nextTick(() => { this.$refs.conclusionRejectFormRef && this.$refs.conclusionRejectFormRef.clearValidate() })
    },
    submitConclusionReject() {
      this.$refs.conclusionRejectFormRef.validate(valid => {
        if (valid) {
          conclusionApi.rejectConclusion(this.conclusionRejectForm.proId, this.conclusionRejectForm.reason).then(() => {
            this.$message.success('已驳回结题申请')
            this.conclusionRejectDialogVisible = false
            this.getConclusionList()
          })
        }
      })
    },
    resetConclusionSearch() {
      this.conclusionSearch = { proName: '', proSchoolId: null, pageNo: 1, pageSize: 10 }
      this.getConclusionList()
    },
    handleConclusionSelectionChange(val) {
      this.selectedConclusions = val
    },
    conclusionBatchPass() {
      this.conclusionBatchPassForm = { conclusionResult: '', conclusionOpinion: '' }
      this.conclusionBatchPassDialogVisible = true
      this.$nextTick(() => { this.$refs.conclusionBatchPassFormRef && this.$refs.conclusionBatchPassFormRef.clearValidate() })
    },
    submitConclusionBatchPass() {
      this.$refs.conclusionBatchPassFormRef.validate(valid => {
        if (!valid) return
        const ids = this.selectedConclusions.map(r => r.proId)
        this.conclusionBatchPassLoading = true
        const promises = ids.map(id =>
          conclusionApi.addOpinion({
            proId: id,
            conclusionType: '上级意见',
            conclusionResult: this.conclusionBatchPassForm.conclusionResult,
            conclusionOpinion: this.conclusionBatchPassForm.conclusionOpinion
          }).then(() =>
            conclusionApi.finalizeProject(id)
          )
        )
        Promise.all(promises).then(() => {
          this.$message.success(`已批量通过 ${ids.length} 个项目结题`)
          this.conclusionBatchPassDialogVisible = false
          this.$refs.conclusionTable.clearSelection()
          this.getConclusionList()
        }).finally(() => {
          this.conclusionBatchPassLoading = false
        })
      })
    },
    conclusionBatchReject() {
      this.conclusionBatchRejectForm = { reason: '' }
      this.conclusionBatchRejectDialogVisible = true
      this.$nextTick(() => { this.$refs.conclusionBatchRejectFormRef && this.$refs.conclusionBatchRejectFormRef.clearValidate() })
    },
    submitConclusionBatchReject() {
      this.$refs.conclusionBatchRejectFormRef.validate(valid => {
        if (valid) {
          const ids = this.selectedConclusions.map(r => r.proId)
          const promises = ids.map(id =>
            conclusionApi.rejectConclusion(id, this.conclusionBatchRejectForm.reason)
          )
          Promise.all(promises).then(() => {
            this.$message.success(`已批量驳回 ${ids.length} 个项目结题`)
            this.conclusionBatchRejectDialogVisible = false
            this.$refs.conclusionTable.clearSelection()
            this.getConclusionList()
          })
        }
      })
    },
    openAuditDialog(row) {
      this.auditForm = { extensionId: row.extensionId, proId: row.proId, extensionStatusId: null, superiorAuditComment: '' }
      this.auditDialogVisible = true
      this.$nextTick(() => { this.$refs.auditFormRef && this.$refs.auditFormRef.clearValidate() })
    },
    submitAudit() {
      this.$refs.auditFormRef.validate(valid => {
        if (!valid) return
        extensionApi.superiorAudit(this.auditForm).then(() => {
          this.$message.success('审核成功')
          this.auditDialogVisible = false
          this.getExtensionList()
        })
      })
    },
    // ========== 延期批量操作 ==========
    extensionBatchPass() {
      this.extensionBatchPassForm = { superiorAuditComment: '' }
      this.extensionBatchPassDialogVisible = true
      this.$nextTick(() => { this.$refs.extensionBatchPassFormRef && this.$refs.extensionBatchPassFormRef.clearValidate() })
    },
    submitExtensionBatchPass() {
      this.extensionBatchPassLoading = true
      const promises = this.selectedExtensions.map(row =>
        extensionApi.superiorAudit({
          extensionId: row.extensionId,
          proId: row.proId,
          extensionStatusId: 28,
          superiorAuditComment: this.extensionBatchPassForm.superiorAuditComment
        })
      )
      Promise.all(promises).then(() => {
        this.$message.success(`已批量通过 ${this.selectedExtensions.length} 个延期申请`)
        this.extensionBatchPassDialogVisible = false
        this.$refs.extensionTable.clearSelection()
        this.getExtensionList()
      }).finally(() => {
        this.extensionBatchPassLoading = false
      })
    },
    extensionBatchReject() {
      this.extensionBatchRejectForm = { superiorAuditComment: '' }
      this.extensionBatchRejectDialogVisible = true
      this.$nextTick(() => { this.$refs.extensionBatchRejectFormRef && this.$refs.extensionBatchRejectFormRef.clearValidate() })
    },
    submitExtensionBatchReject() {
      this.$refs.extensionBatchRejectFormRef.validate(valid => {
        if (!valid) return
        const promises = this.selectedExtensions.map(row =>
          extensionApi.superiorAudit({
            extensionId: row.extensionId,
            proId: row.proId,
            extensionStatusId: 14,
            superiorAuditComment: this.extensionBatchRejectForm.superiorAuditComment
          })
        )
        Promise.all(promises).then(() => {
          this.$message.success(`已批量驳回 ${this.selectedExtensions.length} 个延期申请`)
          this.extensionBatchRejectDialogVisible = false
          this.$refs.extensionTable.clearSelection()
          this.getExtensionList()
        })
      })
    },
    getDetailStatusType(statusId) {
      const types = {
        1: 'info',
        2: 'warning',
        3: 'success',
        8: 'warning',
        9: 'success',
        10: 'danger',
        24: 'info',
        25: 'warning',
        26: 'success',
        27: 'danger',
        11: 'success'
      }
      return types[statusId] || 'info'
    },
    formatDetailBudget(value) {
      if (!value) return '0'
      return Number(value).toLocaleString()
    },
    formatDetailDate(date) {
      if (!date) return '未设置'
      const d = new Date(date)
      return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0')
    },
    formatDetailDateTime(dateTime) {
      if (!dateTime) return '未设置'
      const d = new Date(dateTime)
      return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0') + ' ' + String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0')
    },
    getDetailFileName(url) {
      if (!url) return ''
      return url.split('/').pop() || '文件'
    },
    getDetailAuditType(type) {
      const typeMap = {
        'pass': 'success',
        'reject': 'danger',
        'submit': 'primary',
        'extension_submit': 'primary',
        'conclusion_submit': 'primary',
        'project_submit': 'primary',
        'project_reject': 'danger',
        'school_audit': 'warning',
        'superior_audit': 'success',
        'conclusion_opinion': 'info',
        'default': 'info'
      }
      return typeMap[type] || 'info'
    },
    getDetailAuditTitle(type) {
      const titleMap = {
        'pass': '✓ 审核通过',
        'reject': '✗ 审核驳回',
        'submit': '↑ 提交申请',
        'extension_submit': '↑ 提交延期申请',
        'conclusion_submit': '↑ 提交结题申请',
        'project_submit': '↑ 提交立项申请',
        'project_reject': '✗ 立项驳回',
        'school_audit': '校 学校审核',
        'superior_audit': '✦ 上级审核',
        'conclusion_opinion': '● 结题审核意见',
        'default': '● 状态更新'
      }
      return titleMap[type] || '状态更新'
    },
    parseMembers(members) {
      if (!members) return []
      if (typeof members === 'string') {
        return members.split(/[,，;；、]/).filter(m => m.trim())
      }
      return []
    },
    getMemberType(index) {
      const types = ['primary', 'success', 'warning', 'info', 'danger']
      return types[index % types.length]
    },
    getBudgetPercentage(budget, actual) {
      if (!budget || budget === 0) return 0
      const percentage = ((actual || 0) / budget) * 100
      return Math.min(Math.round(percentage), 100)
    },
    getBudgetColor(budget, actual) {
      const percentage = this.getBudgetPercentage(budget, actual)
      if (percentage < 50) return '#E6A23C'
      if (percentage < 80) return '#409EFF'
      return '#67C23A'
    },
    getConclusionTagType(status) {
      const typeMap = {
        '已结项': 'success',
        '未结项': 'info',
        '待审核': 'warning'
      }
      return typeMap[status] || 'info'
    },
    getConclusionIcon(status) {
      const iconMap = {
        '已结项': 'el-icon-circle-check',
        '未结项': 'el-icon-circle-close',
        '待审核': 'el-icon-question'
      }
      return iconMap[status] || 'el-icon-info'
    },
    getConclusionResultType(result) {
      const typeMap = {
        '优秀': 'success',
        '良好': 'primary',
        '合格': 'warning',
        '不合格': 'danger'
      }
      return typeMap[result] || 'info'
    },
    getExtensionTagType(statusId) {
      const typeMap = {
        12: 'info',
        13: 'warning',
        28: 'success',
        14: 'danger'
      }
      return typeMap[statusId] || 'info'
    },
    getExtensionIcon(statusId) {
      const iconMap = {
        12: 'el-icon-time',
        13: 'el-icon-question',
        28: 'el-icon-circle-check',
        14: 'el-icon-circle-close'
      }
      return iconMap[statusId] || 'el-icon-info'
    },
    calculateExtensionDays(originalDate, newDate) {
      if (!originalDate || !newDate) return 0
      const original = new Date(originalDate)
      const newD = new Date(newDate)
      const diff = newD.getTime() - original.getTime()
      return Math.ceil(diff / (1000 * 60 * 60 * 24))
    }
  }
}
</script>

<style scoped>
.approval-manage-container {
  padding: 20px;
  background: #e8f4fd;
  min-height: calc(100vh - 84px);
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 24px;
  background: #fff;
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

.header-subtitle {
  padding: 4px 12px;
  background: #409eff;
  border-radius: 20px;
  font-size: 12px;
  color: #fff;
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
  background: #87ceeb;
}

.stat-item:hover {
  transform: translateY(-2px);
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #fff;
}

.stat-label {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.9);
  margin-top: 4px;
}

.stat-pending { background: #b0c4de; }
.stat-pass { background: #98d8c8; }
.stat-reject { background: #ffb6b6; }

.main-card {
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
  overflow: hidden;
}

.main-card >>> .el-tabs__header {
  background: #f0f9ff;
  margin: 0;
}

.main-card >>> .el-tabs__item {
  height: 50px;
  line-height: 50px;
  font-size: 14px;
  transition: all 0.3s;
}

.main-card >>> .el-tabs__item:hover {
  color: #409eff;
}

.main-card >>> .el-tabs__item.is-active {
  color: #409eff;
  font-weight: 600;
}

.main-card >>> .el-tabs__nav-wrap::after {
  height: 0;
}

.main-card >>> .el-tabs__content {
  padding: 0;
}

.pagination {
  margin-top: 20px;
  text-align: right;
}

.el-col { margin-bottom: 10px; }
.el-input, .el-select { margin-right: 10px; width: 180px; }

/* 项目详情弹窗样式 */
.basic-info-container {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
  padding: 8px;
}

.info-card {
  border-radius: 8px;
  transition: all 0.3s;
}

.info-card:hover {
  transform: translateY(-2px);
}

.core-card {
  grid-column: 1 / -1;
}

.card-header-custom {
  display: flex;
  align-items: center;
  gap: 8px;
  font-weight: 600;
  color: #303133;
}

.card-header-custom i {
  font-size: 18px;
  color: #409EFF;
}

.info-item {
  margin-bottom: 16px;
}

.info-item:last-child {
  margin-bottom: 0;
}

.info-label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #909399;
  margin-bottom: 8px;
  font-weight: 500;
}

.info-label i {
  font-size: 14px;
  color: #409EFF;
}

.info-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
  line-height: 1.6;
}

.pro-name-value {
  font-size: 16px;
  color: #409EFF;
  font-weight: 600;
  padding: 8px 12px;
  background: linear-gradient(135deg, #ecf5ff 0%, #f0f9ff 100%);
  border-radius: 6px;
  border-left: 3px solid #409EFF;
}

.info-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

.status-item {
  padding-top: 12px;
  border-top: 1px dashed #ebeef5;
}

.timeline-card {
  grid-column: 1 / -1;
}

.timeline-card-item {
  background: #fafafa;
}

.timeline-card-item h4 {
  margin: 0 0 4px 0;
  font-size: 13px;
  color: #909399;
}

.timeline-card-item p {
  margin: 0;
  font-size: 15px;
  color: #303133;
  font-weight: 600;
}

.budget-card {
  grid-column: 1 / -1;
}

.budget-display {
  display: flex;
  align-items: center;
  justify-content: space-around;
  margin-bottom: 20px;
  padding: 16px 0;
}

.budget-item {
  text-align: center;
  flex: 1;
}

.budget-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 8px;
}

.budget-value {
  font-size: 24px;
  font-weight: 700;
  font-family: 'Monaco', 'Menlo', monospace;
}

.budget-value.primary {
  color: #409EFF;
}

.budget-value.success {
  color: #67C23A;
}

.budget-divider {
  padding: 0 16px;
  color: #dcdfe6;
  font-size: 20px;
}

.members-card {
  grid-column: 1 / -1;
}

.members-display {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

.member-tag {
  padding: 8px 16px;
  font-size: 14px;
  border-radius: 20px;
  transition: all 0.3s;
}

.member-tag:hover {
  transform: scale(1.05);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
}

.member-tag i {
  margin-right: 6px;
}

.detail-section {
  margin-bottom: 24px;
}

.detail-section:last-child {
  margin-bottom: 0;
}

.detail-section h4 {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 12px 0;
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.detail-section h4 i {
  font-size: 18px;
  color: #409EFF;
}

.file-section {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 16px;
}

.file-card {
  border-radius: 8px;
}

.file-card-header {
  display: flex;
  align-items: center;
  font-weight: 600;
  color: #303133;
}

.file-card-header i {
  margin-right: 8px;
  color: #409EFF;
  font-size: 18px;
}

.file-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
}

.file-icon {
  font-size: 32px;
  color: #409EFF;
}

.file-name {
  flex: 1;
  font-size: 14px;
  color: #606266;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.audit-card {
  background: #fafafa;
}

.audit-card h5 {
  margin: 0 0 8px 0;
  font-size: 15px;
  color: #303133;
  font-weight: 600;
}

.audit-info {
  margin: 4px 0;
  font-size: 13px;
  color: #606266;
  display: flex;
  align-items: center;
  gap: 6px;
}

.audit-info i {
  color: #409EFF;
}

.dialog-footer {
  text-align: center;
  padding: 12px 0;
}

/* 详情头部样式 */
.detail-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
  padding: 12px 16px;
  background: linear-gradient(135deg, #f0f9ff 0%, #e8f4fd 100%);
  border-radius: 8px;
  border-left: 4px solid #409EFF;
}

.detail-tip {
  font-size: 13px;
  color: #606266;
  flex: 1;
}

/* 结题意见样式 */
.opinion-card {
  grid-column: 1 / -1;
}

.opinion-item {
  margin-bottom: 16px;
  padding-bottom: 16px;
  border-bottom: 1px solid #ebeef5;
}

.opinion-item:last-child {
  margin-bottom: 0;
  padding-bottom: 0;
  border-bottom: none;
}

.opinion-label {
  font-size: 13px;
  color: #909399;
  margin-bottom: 8px;
  font-weight: 500;
}

.opinion-value {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

.opinion-content {
  font-size: 14px;
  color: #606266;
  line-height: 1.8;
  padding: 12px;
  background: #fafafa;
  border-radius: 6px;
  border-left: 3px solid #409EFF;
}

/* 延期时间对比样式 */
.timeline-comparison {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 16px;
  background: #f5f7fa;
  border-radius: 8px;
}

.timeline-original,
.timeline-new {
  flex: 1;
  padding: 12px;
  background: #fff;
  border-radius: 6px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.timeline-title {
  margin-bottom: 12px;
  text-align: center;
}

.timeline-content {
  font-size: 13px;
}

.timeline-content p {
  margin: 8px 0;
  color: #606266;
}

.timeline-content strong {
  color: #303133;
}

.timeline-arrow {
  font-size: 24px;
  color: #409EFF;
  flex-shrink: 0;
}

.extension-duration {
  margin-top: 16px;
  text-align: center;
  padding: 12px;
  background: #fef0f0;
  border-radius: 6px;
}

.extension-duration .el-tag {
  font-size: 14px;
}

.reason-value {
  padding: 12px;
  background: #fef9f3;
  border-radius: 6px;
  border-left: 3px solid #E6A23C;
  line-height: 1.8;
}

/* 弹窗特定样式 */
.project-detail-dialog .el-dialog__header {
  background: linear-gradient(135deg, #409EFF 0%, #66b1ff 100%);
}

.project-detail-dialog .el-dialog__title {
  color: #fff;
  font-weight: 600;
}

.conclusion-detail-dialog .el-dialog__header {
  background: linear-gradient(135deg, #67C23A 0%, #85ce61 100%);
}

.conclusion-detail-dialog .el-dialog__title {
  color: #fff;
  font-weight: 600;
}

.extension-detail-dialog .el-dialog__header {
  background: linear-gradient(135deg, #E6A23C 0%, #ebb563 100%);
}

.extension-detail-dialog .el-dialog__title {
  color: #fff;
  font-weight: 600;
}

.highlight {
  color: #409EFF;
  font-weight: 600;
}

.info-item.full-width {
  grid-column: 1 / -1;
}

/* 批量操作栏 */
.batch-bar {
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 16px;
  background: #fdf6ec;
  border: 1px solid #faecd8;
  border-radius: 6px;
}

.batch-tip {
  font-size: 14px;
  color: #E6A23C;
}

.batch-tip strong {
  color: #F56C6C;
  font-size: 16px;
}

.batch-tip i {
  margin-right: 4px;
}

/* 表单静态文本 */
.form-static-text {
  font-size: 14px;
  color: #303133;
  font-weight: 500;
}

/* 文件预览弹窗 */
.preview-container {
  min-height: 400px;
  padding: 0 20px;
}

.preview-content {
  padding: 20px 10px;
  font-size: 14px;
  color: #303133;
  line-height: 1.8;
  word-break: break-all;
}

.preview-content >>> h1 { font-size: 22px; margin: 16px 0 10px; border-bottom: 2px solid #409eff; padding-bottom: 8px; }
.preview-content >>> h2 { font-size: 19px; margin: 14px 0 8px; border-bottom: 1px solid #dcdfe6; padding-bottom: 6px; }
.preview-content >>> h3 { font-size: 16px; margin: 12px 0 6px; }
.preview-content >>> p { margin: 8px 0; text-indent: 2em; }
.preview-content >>> table { border-collapse: collapse; width: 100%; margin: 10px 0; }
.preview-content >>> table td, .preview-content >>> table th { border: 1px solid #dcdfe6; padding: 8px 12px; }
.preview-content >>> table th { background: #f5f7fa; font-weight: 600; }
.preview-content >>> img { max-width: 100%; height: auto; }

.preview-empty {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 400px;
  color: #909399;
  font-size: 14px;
}
</style>
