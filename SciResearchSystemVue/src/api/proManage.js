import request from '@/utils/request'
import axios from 'axios'
import { serverIp } from '@/serverConfig'

export const getProList = (searchModel) => {
  return request({
    url: '/pro/list',
    method: 'get',
    params: {
      proName: searchModel.proName,
      proChargeId: searchModel.proChargeId,
      proSchoolId: searchModel.proSchoolId,
      proSubject: searchModel.proSubject,
      resultsTypeId: searchModel.resultsTypeId,
      proStatusId: searchModel.proStatusId,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}

export const getAllProList = (pageNo, pageSize) => {
  return request({
    url: '/pro/allList',
    method: 'get',
    params: { pageNo, pageSize }
  })
}
export const getProAuditList = (searchModel) => {
  return request({
    url: '/pro/auditList',
    method: 'get',
    params: {
      proName: searchModel.proName,
      proChargeId: searchModel.proChargeId,
      proSchoolId: searchModel.proSchoolId,
      proSubject: searchModel.proSubject,
      resultsTypeId: searchModel.resultsTypeId,
      proStatusId: searchModel.proStatusId,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}
export const getSciProList = (searchModel) => {
  return request({
    url: '/pro/sciList',
    method: 'get',
    params: {
      proName: searchModel.proName,
      proChargeId: searchModel.proChargeId,
      proSchoolId: searchModel.proSchoolId,
      proSubject: searchModel.proSubject,
      resultsTypeId: searchModel.resultsTypeId,
      proStatusId: searchModel.proStatusId,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}
export const addPro = (pro) => {
  return request({
    url: '/pro',
    method: 'post',
    data: pro
  })
}
export const updatePro = (pro) => {
  return request({
    url: '/pro',
    method: 'put',
    data: pro
  })
}

export const updateProPost = (pro) => {
  return request({
    url: '/pro/update',
    method: 'post',
    data: pro
  })
}

export const savePro = (pro) => {
  if (pro.proId == null || pro.proId === undefined) {
    return addPro(pro)
  }
  return updateProPost(pro)
}
export const getProById = (id) => {
  return request({
    url: `/pro/${id}`,
    method: 'get'
  })
}
export const deleteProById = (id) => {
  return request({
    url: `/pro/${id}`,
    method: 'delete'
  })
}
export const getExcelFile = (excelModel) => {
  const url = `http://${serverIp}:9999/pro/exportExcel?proChargeId=${encodeURIComponent(excelModel.proChargeId)}&proSchoolId=${encodeURIComponent(excelModel.proSchoolId)}&proStatusId=${encodeURIComponent(excelModel.proStatusId)}`
  return axios.get(url, { responseType: 'blob' })
}
export const getAllStatus = () => {
  return request({
    url: '/status/allPro',
    method: 'get'
  })
}

export const getList = (searchModel) => {
  return request({
    url: '/pro/list',
    method: 'get',
    params: {
      proName: searchModel.proName,
      proChargeId: searchModel.proChargeId,
      proSchoolId: searchModel.proSchoolId,
      proSubject: searchModel.proSubject,
      resultsTypeId: searchModel.resultsTypeId,
      proStatusId: searchModel.proStatusId,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}

export const submitSuperior = (proId) => {
  return request({
    url: `/pro/submitSuperior/${proId}`,
    method: 'put'
  })
}

export const rejectProject = (proId, reason) => {
  return request({
    url: `/pro/reject/${proId}`,
    method: 'put',
    params: { reason }
  })
}

export const getExtensionList = (searchModel) => {
  return request({
    url: '/pro/extensionList',
    method: 'get',
    params: {
      proName: searchModel.proName,
      userName: searchModel.userName,
      statusId: searchModel.statusId,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}

export const superiorAudit = (auditForm) => {
  return request({
    url: '/pro/superiorAudit',
    method: 'post',
    data: auditForm
  })
}

export const passProject = (proId) => {
  return request({
    url: `/pro/pass/${proId}`,
    method: 'put'
  })
}

export const getSuperiorAuditList = (searchModel) => {
  return request({
    url: '/pro/superiorAuditList',
    method: 'get',
    params: {
      proName: searchModel.proName || '',
      proSchoolId: searchModel.proSchoolId || null,
      pageNo: searchModel.pageNo || 1,
      pageSize: searchModel.pageSize || 10
    }
  })
}

export const getSuperiorConclusionList = (searchModel) => {
  return request({
    url: '/pro/superiorConclusionList',
    method: 'get',
    params: {
      proName: searchModel.proName || '',
      proSchoolId: searchModel.proSchoolId || null,
      pageNo: searchModel.pageNo || 1,
      pageSize: searchModel.pageSize || 10
    }
  })
}

export default {
  getProList,
  getProAuditList,
  getSciProList,
  addPro,
  updatePro,
  savePro,
  getProById,
  deleteProById,
  getExcelFile,
  getAllStatus,
  getList,
  submitSuperior,
  getExtensionList,
  superiorAudit,
  passProject,
  rejectProject,
  getSuperiorAuditList,
  getSuperiorConclusionList
}
