import request from '@/utils/request'

export default {
  getSciExtensionList(searchModel) {
    return request({
      url: '/extension/sciList',
      method: 'get',
      params: {
        userId: searchModel.userId,
        proName: searchModel.proName,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  getSchoolExtensionList(searchModel) {
    return request({
      url: '/extension/schoolList',
      method: 'get',
      params: {
        proName: searchModel.proName,
        userName: searchModel.userName,
        statusId: searchModel.statusId,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  addExtension(extension) {
    return request({
      url: '/extension/add',
      method: 'post',
      data: extension
    })
  },
  schoolAudit(extension) {
    return request({
      url: '/extension/schoolAudit',
      method: 'put',
      data: extension
    })
  },
  superiorAudit(extension) {
    return request({
      url: '/extension/superiorAudit',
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
  getExtensionById(extensionId) {
    return request({
      url: `/extension/${extensionId}`,
      method: 'get'
    })
  }
}
