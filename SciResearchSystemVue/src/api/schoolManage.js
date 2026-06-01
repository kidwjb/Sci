import request from '@/utils/request'

export const getAllSchoolList = () => {
  return request({
    url: '/school/all',
    method: 'get'
  })
}

export const getAllSchool = () => {
  return request({
    url: '/school/all',
    method: 'get'
  })
}

export const getAllSchoolExceptCollege = () => {
  return request({
    url: '/school/allExCo',
    method: 'get'
  })
}

export const getCollege = () => {
  return request({
    url: '/school/college',
    method: 'get'
  })
}

export const getSchoolList = (searchModel) => {
  return request({
    url: '/school/list',
    method: 'get',
    params: {
      schoolName: searchModel.schoolName,
      schoolDesc: searchModel.schoolDesc,
      pageNo: searchModel.pageNo,
      pageSize: searchModel.pageSize
    }
  })
}

export const addSchool = (school) => {
  return request({
    url: '/school',
    method: 'post',
    data: school
  })
}

export const updateSchool = (school) => {
  return request({
    url: '/school',
    method: 'put',
    data: school
  })
}

export const saveSchool = (school) => {
  if (school.schoolId == null || school.schoolId === undefined) {
    return addSchool(school)
  }
  return updateSchool(school)
}

export const getSchoolById = (id) => {
  return request({
    url: `/school/${id}`,
    method: 'get'
  })
}

export const deleteSchoolById = (id) => {
  return request({
    url: `/school/${id}`,
    method: 'delete'
  })
}

export default {
  getAllSchoolList,
  getAllSchool,
  getAllSchoolExceptCollege,
  getCollege,
  getSchoolList,
  addSchool,
  updateSchool,
  saveSchool,
  getSchoolById,
  deleteSchoolById
}
