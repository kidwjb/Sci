import request from '@/utils/request'

export default {
  getUserCreditList(searchModel) {
    return request({
      url: '/credit/userList',
      method: 'get',
      params: {
        userId: searchModel.userId,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  getCurrentScore(userId) {
    return request({
      url: `/credit/current/${userId}`,
      method: 'get'
    })
  },
  deductScore(params) {
    return request({
      url: '/credit/deduct',
      method: 'post',
      data: params
    })
  },
  getStatistics(schoolId) {
    return request({
      url: '/credit/statistics',
      method: 'get',
      params: { schoolId }
    })
  }
}
