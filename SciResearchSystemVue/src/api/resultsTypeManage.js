import request from '@/utils/request'

export default {
  getAllResultsTypeList() {
    return request({ url: '/resType/all', method: 'get' })
  },
  getResultsTypeList(params) {
    return request({ url: '/resType/list', method: 'get', params })
  },
  saveResultsType(data) {
    if (data.resultsTypeId) {
      return request({ url: '/resType', method: 'put', data })
    }
    return request({ url: '/resType', method: 'post', data })
  },
  deleteResultsType(id) {
    return request({ url: `/resType/${id}`, method: 'delete' })
  }
}
