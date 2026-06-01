<template>
  <div id="app">
    <router-view />
  </div>
</template>

<script>
export default {
  name: 'App'
}
</script>

<style>
.app-main {
  padding: 10px;
}

.el-card {
  margin-bottom: 10px;
}

.search-select-popper {
  max-width: 300px !important;
}
.search-select-popper .el-select-dropdown__item {
  max-width: 280px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>
