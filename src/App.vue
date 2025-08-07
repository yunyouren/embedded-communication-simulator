<template>
  <div class="app">
    <header class="app-header">
      <h1>嵌入式通信模拟器</h1>
      <p>支持 UART、I2C、SPI 等通信协议的模拟和测试</p>
    </header>
    
    <main class="app-main">
      <div class="control-panel">
        <ProtocolSelector 
          v-model="selectedProtocol" 
          @change="onProtocolChange"
        />
        
        <ParameterConfig 
          :protocol="selectedProtocol"
          v-model="protocolConfig"
          @change="onConfigChange"
        />
        
        <DataSender 
          :protocol="selectedProtocol"
          :config="protocolConfig"
          @send="onDataSend"
        />
      </div>
      
      <div class="display-panel">
        <DataVisualizer 
          :protocol="selectedProtocol"
          :data="visualData"
        />
        
        <CommunicationLog 
          :logs="communicationLogs"
          @clear="clearLogs"
        />
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import ProtocolSelector from './components/ProtocolSelector.vue'
import ParameterConfig from './components/ParameterConfig.vue'
import DataSender from './components/DataSender.vue'
import DataVisualizer from './components/DataVisualizer.vue'
import CommunicationLog from './components/CommunicationLog.vue'

const selectedProtocol = ref('UART')
const protocolConfig = reactive({})
const visualData = ref([])
const communicationLogs = ref([])

const onProtocolChange = (protocol) => {
  selectedProtocol.value = protocol
  Object.keys(protocolConfig).forEach(key => {
    delete protocolConfig[key]
  })
}

const onConfigChange = (config) => {
  Object.assign(protocolConfig, config)
}

const onDataSend = (data) => {
  communicationLogs.value.unshift({
    id: Date.now(),
    timestamp: new Date().toLocaleTimeString(),
    type: 'send',
    protocol: data.protocol,
    data: data.data,
    originalData: data.originalData,
    inputFormat: data.inputFormat
  })
  
  visualData.value = [...visualData.value, {
    timestamp: Date.now(),
    data: data.data,
    type: 'tx'
  }]
  
  setTimeout(() => {
    const response = generateResponse(data)
    communicationLogs.value.unshift({
      id: Date.now() + 1,
      timestamp: new Date().toLocaleTimeString(),
      type: 'receive',
      protocol: data.protocol,
      data: response
    })
    
    visualData.value = [...visualData.value, {
      timestamp: Date.now(),
      data: response,
      type: 'rx'
    }]
  }, 100 + Math.random() * 500)
}

const generateResponse = (sentData) => {
  switch (sentData.protocol) {
    case 'UART':
      return `Echo: ${sentData.data}`
    case 'I2C':
      return 'ACK'
    case 'SPI':
      return '0xFF'
    default:
      return 'OK'
  }
}

const clearLogs = () => {
  communicationLogs.value = []
  visualData.value = []
}
</script>

<style>
/* 移除scoped，改为全局样式 */
.app {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
}

.app-header {
  text-align: center;
  margin-bottom: 30px;
  color: white;
}

.app-header h1 {
  font-size: 2.5em;
  margin-bottom: 10px;
  text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
}

.app-header p {
  font-size: 1.2em;
  opacity: 0.9;
}

.app-main {
  display: flex;
  flex-direction: column;
  gap: 20px;
  max-width: 1400px;
  margin: 0 auto;
}

.control-panel,
.display-panel {
  background: white;
  border-radius: 10px;
  padding: 20px;
  box-shadow: 0 10px 30px rgba(0,0,0,0.2);
}

/* 组件样式 */
.protocol-selector,
.parameter-config,
.data-sender,
.data-visualizer,
.communication-log {
  margin-bottom: 20px;
  padding: 15px;
  border: 1px solid #e0e0e0;
  border-radius: 8px;
  background: #f9f9f9;
}

.protocol-selector h3,
.parameter-config h3,
.data-sender h3,
.data-visualizer h3,
.communication-log h3 {
  margin-top: 0;
  margin-bottom: 15px;
  color: #333;
  font-size: 1.2em;
}

/* 协议选择器 */
.protocol-options {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.protocol-option {
  display: flex;
  align-items: center;
  padding: 12px;
  border: 2px solid #ddd;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
  background: white;
  min-width: 200px;
}

.protocol-option:hover {
  border-color: #007bff;
  background: #f0f8ff;
}

.protocol-option.active {
  border-color: #007bff;
  background: #e3f2fd;
}

.protocol-icon {
  font-size: 2em;
  margin-right: 10px;
}

.protocol-info h4 {
  margin: 0 0 5px 0;
  color: #333;
}

.protocol-info p {
  margin: 0;
  color: #666;
  font-size: 0.9em;
}

/* 表单样式 */
.config-form {
  background: white;
  padding: 15px;
  border-radius: 6px;
}

.form-group {
  margin-bottom: 15px;
}

.form-group label {
  display: block;
  margin-bottom: 5px;
  font-weight: bold;
  color: #333;
}

.form-group select,
.form-group input {
  width: 100%;
  padding: 8px 12px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 14px;
}

/* 数据发送器 */
.sender-container {
  background: white;
  padding: 15px;
  border-radius: 6px;
}

.input-format-selector {
  margin-bottom: 15px;
}

.input-format-selector label {
  display: inline-block;
  margin-right: 10px;
  font-weight: bold;
}

.input-format-selector select {
  padding: 5px 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.format-hint {
  margin-left: 10px;
  color: #666;
  font-size: 0.9em;
}

.data-input {
  margin-bottom: 15px;
}

.data-input textarea {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-family: monospace;
  resize: vertical;
}

.error-message {
  color: #dc3545;
  font-size: 0.9em;
  margin-top: 5px;
  display: block;
}

.converted-preview {
  margin-top: 10px;
  padding: 8px;
  background: #f8f9fa;
  border-radius: 4px;
  font-family: monospace;
  font-size: 0.9em;
}

.send-controls {
  display: flex;
  align-items: center;
  gap: 15px;
}

.rate-limit label {
  margin-right: 5px;
}

.rate-limit input {
  width: 80px;
  padding: 5px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

button {
  padding: 8px 16px;
  border: 1px solid #007bff;
  border-radius: 4px;
  background-color: #007bff;
  color: white;
  cursor: pointer;
  font-size: 14px;
  transition: all 0.3s ease;
}

button:hover {
  background-color: #0056b3;
}

button:disabled {
  background-color: #6c757d;
  border-color: #6c757d;
  cursor: not-allowed;
}

/* 响应式设计 */
@media (min-width: 768px) {
  .app-main {
    flex-direction: column;  /* 改为单栏布局 */
  }
  
  .control-panel,
  .display-panel {
    flex: none;  /* 移除flex拉伸 */
  }
}

@media (max-width: 768px) {
  .app-header h1 {
    font-size: 2em;
  }
  
  .protocol-options {
    flex-direction: column;
  }
  
  .protocol-option {
    min-width: auto;
  }
  
  .send-controls {
    flex-direction: column;
    align-items: stretch;
  }
}
</style>