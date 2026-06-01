import request from '@/utils/request'

export default {
  getConclusionList(searchModel) {
    return request({
      url: '/conclusion/list',
      method: 'get',
      params: {
        proId: searchModel.proId,
        conclusionType: searchModel.conclusionType,
        pageNo: searchModel.pageNo,
        pageSize: searchModel.pageSize
      }
    })
  },
  getConclusionByProId(proId) {
    return request({
      url: `/conclusion/byPro/${proId}`,
      method: 'get'
    })
  },
  addConclusion(opinion) {
    return request({
      url: '/conclusion/add',
      method: 'post',
      data: opinion
    })
  },
  updateConclusion(opinion) {
    return request({
      url: '/conclusion/update',
      method: 'put',
      data: opinion
    })
  },
  deleteConclusion(opinionId) {
    return request({
      url: `/conclusion/${opinionId}`,
      method: 'delete'
    })
  },
  getConclusionById(opinionId) {
    return request({
      url: `/conclusion/${opinionId}`,
      method: 'get'
    })
  }
}
