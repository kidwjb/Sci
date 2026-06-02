import request from '@/utils/request'

export default {
  getSciExtensionList(searchModel) {
    return request({
      url: '/extension/sciList',
      method: 'get',
      params: {
        userId: searchModel.userId || null,
        proName: searchModel.proName || '',
        statusId: searchModel.statusId || null,
        pageNo: searchModel.pageNo || 1,
        pageSize: searchModel.pageSize || 10
      }
    })
  },
  getSchoolExtensionList(searchModel) {
    return request({
      url: '/extension/schoolList',
      method: 'get',
      params: {
        proName: searchModel.proName || '',
        userName: searchModel.userName || '',
        statusId: searchModel.statusId || null,
        pageNo: searchModel.pageNo || 1,
        pageSize: searchModel.pageSize || 10
      }
    })
  },
  getExtensionList(searchModel) {
    return request({
      url: '/extension/list',
      method: 'get',
      params: {
        proName: searchModel.proName || '',
        userName: searchModel.userName || '',
        statusId: searchModel.statusId || null,
        pageNo: searchModel.pageNo || 1,
        pageSize: searchModel.pageSize || 10
      }
    })
  },
  getExtensionByProId(proId) {
    return request({
      url: `/extension/byPro/${proId}`,
      method: 'get'
    })
  },
  getExtensionById(extensionId) {
    return request({
      url: `/extension/${extensionId}`,
      method: 'get'
    })
  },
  addExtension(extension) {
    return request({
      url: '/extension',
      method: 'post',
      data: extension
    })
  },
  updateExtension(extension) {
    return request({
      url: '/extension',
      method: 'put',
      data: extension
    })
  },
  deleteExtension(extensionId) {
    return request({
      url: `/extension/${extensionId}`,
      method: 'delete'
    })
  },
  superiorAudit(auditForm) {
    return request({
      url: '/extension/superiorAudit',
      method: 'post',
      data: auditForm
    })
  },
  schoolAudit(auditForm) {
    return request({
      url: '/extension/schoolAudit',
      method: 'post',
      data: auditForm
    })
  }
}
