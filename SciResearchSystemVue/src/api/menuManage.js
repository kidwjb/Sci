import request from '@/utils/request'

export default {
  getAllMenu() {
    return request({
      url: '/menu/all',
      method: 'get'
    })
  },
  saveMenu(data) {
    if (data.menuId) {
      return request({ url: '/menu', method: 'put', data })
    }
    return request({ url: '/menu', method: 'post', data })
  },
  deleteMenu(id) {
    return request({ url: `/menu/${id}`, method: 'delete' })
  }
}
