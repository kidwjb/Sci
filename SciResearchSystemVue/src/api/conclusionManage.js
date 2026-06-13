import request from '@/utils/request'

export default {
  getConclusionList(searchModel) {
    return request({
      url: '/conclusion/list',
      method: 'get',
      params: {
        proId: searchModel.proId,
        proName: searchModel.proName,
        conclusionStatus: searchModel.conclusionStatus,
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
  getConclusionDetail(proId) {
    return request({
      url: `/conclusion/detail/${proId}`,
      method: 'get'
    })
  },
  addOpinion(opinion) {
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
  },
  finalizeProject(proId) {
    return request({
      url: `/conclusion/finalize/${proId}`,
      method: 'put'
    })
  },
  rejectConclusion(proId, reason) {
    return request({
      url: `/conclusion/reject/${proId}`,
      method: 'put',
      params: { reason }
    })
  }
}
