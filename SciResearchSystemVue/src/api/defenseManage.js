import request from '@/utils/request'

export default {
  getDefenseList(searchModel) {
    return request({
      url: '/defense/list',
      method: 'get',
      params: {
        proName: searchModel.proName,
        defenseDate: searchModel.defenseDate,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  getSciDefenseList(searchModel) {
    return request({
      url: '/defense/sciList',
      method: 'get',
      params: {
        userId: searchModel.userId,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  addDefense(defense) {
    return request({
      url: '/defense/add',
      method: 'post',
      data: defense
    })
  },
  updateDefense(defense) {
    return request({
      url: '/defense/update',
      method: 'put',
      data: defense
    })
  },
  addDefenseResult(defense) {
    return request({
      url: '/defense/result',
      method: 'put',
      data: defense
    })
  },
  deleteDefense(defenseId) {
    return request({
      url: `/defense/${defenseId}`,
      method: 'delete'
    })
  },
  getDefenseById(defenseId) {
    return request({
      url: `/defense/${defenseId}`,
      method: 'get'
    })
  }
}
