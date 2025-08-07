<template>
  <div class="app">
    <h1>测试页面</h1>
    <p>如果您能看到这个文字，说明Vue正常工作</p>
    <button @click="showAlert">点击测试</button>
  </div>
</template>

<script setup>
const showAlert = () => {
  alert('Vue组件正常工作！')
}
</script>

<style scoped>
.app {
  padding: 20px;
  text-align: center;
}

h1 {
  color: #007bff;
  margin-bottom: 20px;
}

button {
  padding: 10px 20px;
  background-color: #007bff;
  color: white;
  border: none;
  border-radius: 5px;
  cursor: pointer;
}
</style>