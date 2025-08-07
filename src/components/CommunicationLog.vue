<template>
  <div class="communication-log">
    <div class="log-header">
      <h3>通信日志</h3>
      <button @click="clearLogs" class="clear-button">清空日志</button>
    </div>
    <div class="log-container">
      <div 
        v-for="log in logs" 
        :key="log.id"
        class="log-entry"
        :class="log.type"
      >
        <div class="log-time">{{ log.timestamp }}</div>
        <div class="log-type">
          <span class="type-badge" :class="log.type">
            {{ log.type === 'send' ? '发送' : '接收' }}
          </span>
        </div>
        <div class="log-protocol">{{ log.protocol }}</div>
        <div class="log-data">
          <div class="data-content">{{ log.data }}</div>
          <div v-if="log.originalData && log.originalData !== log.data" class="original-data">
            原始: {{ log.originalData }} ({{ log.inputFormat }})
          </div>
        </div>
      </div>
      <div v-if="logs.length === 0" class="empty-log">
        暂无通信记录
      </div>
    </div>
  </div>
</template>

<script setup>
import { defineProps, defineEmits } from 'vue'

const props = defineProps({
  logs: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits(['clear'])

const clearLogs = () => {
  emit('clear')
}
</script>

<style scoped>
.communication-log {
  height: 100%;
  display: flex;
  flex-direction: column;
}

.log-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.log-header h3 {
  margin: 0;
  color: #333;
}

.clear-button {
  padding: 6px 12px;
  background-color: #dc3545;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 0.8em;
  transition: background-color 0.2s;
}

.clear-button:hover {
  background-color: #c82333;
}

.log-container {
  flex: 1;
  max-height: 400px;
  overflow-y: auto;
  border: 1px solid #ddd;
  border-radius: 4px;
  background: #f8f9fa;
}

.log-entry {
  display: grid;
  grid-template-columns: 80px 60px 60px 1fr;
  gap: 10px;
  padding: 10px;
  border-bottom: 1px solid #e9ecef;
  font-family: monospace;
  font-size: 0.85em;
  align-items: start;
}

.log-entry:last-child {
  border-bottom: none;
}

.log-entry.send {
  background-color: #d4edda;
}

.log-entry.receive {
  background-color: #d1ecf1;
}

.log-time {
  color: #6c757d;
  font-size: 0.8em;
}

.type-badge {
  padding: 2px 6px;
  border-radius: 3px;
  font-size: 0.7em;
  font-weight: bold;
  color: white;
}

.type-badge.send {
  background-color: #28a745;
}

.type-badge.receive {
  background-color: #17a2b8;
}

.log-protocol {
  font-weight: bold;
  color: #495057;
}

.log-data {
  word-break: break-all;
}

.data-content {
  color: #212529;
  margin-bottom: 4px;
}

.original-data {
  color: #6c757d;
  font-size: 0.8em;
  font-style: italic;
}

.empty-log {
  text-align: center;
  padding: 40px;
  color: #6c757d;
  font-style: italic;
}

/* 滚动条样式 */
.log-container::-webkit-scrollbar {
  width: 6px;
}

.log-container::-webkit-scrollbar-track {
  background: #f1f1f1;
}

.log-container::-webkit-scrollbar-thumb {
  background: #c1c1c1;
  border-radius: 3px;
}

.log-container::-webkit-scrollbar-thumb:hover {
  background: #a8a8a8;
}
</style>