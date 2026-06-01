import request from '@/utils/request'

export default {
  getAllProStatusList() {
    return request({ url: '/status/allPro', method: 'get' })
  },
  getAllResStatusList() {
    return request({ url: '/status/allRes', method: 'get' })
  },
  getProStatusExceptDraft() {
    return request({ url: '/status/proExceptDraft', method: 'get' })
  },
  getResStatusExceptDraft() {
    return request({ url: '/status/resExceptDraft', method: 'get' })
  },
  getStatusList(params) {
    return request({ url: '/status/list', method: 'get', params })
  },
  saveStatus(data) {
    if (data.statusId) {
      return request({ url: '/status', method: 'put', data })
    }
    return request({ url: '/status', method: 'post', data })
  },
  deleteStatus(id) {
    return request({ url: `/status/${id}`, method: 'delete' })
  }
}
