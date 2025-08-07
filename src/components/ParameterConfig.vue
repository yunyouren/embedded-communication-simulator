<template>
  <div class="parameter-config">
    <h3>协议参数配置</h3>
    <div class="config-form">
      <!-- UART 配置 -->
      <div v-if="protocol === 'UART'" class="uart-config">
        <div class="form-group">
          <label>波特率:</label>
          <select v-model="config.baudRate" @change="updateConfig">
            <option value="9600">9600</option>
            <option value="19200">19200</option>
            <option value="38400">38400</option>
            <option value="57600">57600</option>
            <option value="115200">115200</option>
          </select>
        </div>
        <div class="form-group">
          <label>数据位:</label>
          <select v-model="config.dataBits" @change="updateConfig">
            <option value="7">7</option>
            <option value="8">8</option>
          </select>
        </div>
        <div class="form-group">
          <label>停止位:</label>
          <select v-model="config.stopBits" @change="updateConfig">
            <option value="1">1</option>
            <option value="2">2</option>
          </select>
        </div>
        <div class="form-group">
          <label>校验位:</label>
          <select v-model="config.parity" @change="updateConfig">
            <option value="none">无</option>
            <option value="odd">奇校验</option>
            <option value="even">偶校验</option>
          </select>
        </div>
      </div>

      <!-- I2C 配置 -->
      <div v-if="protocol === 'I2C'" class="i2c-config">
        <div class="form-group">
          <label>时钟频率:</label>
          <select v-model="config.clockSpeed" @change="updateConfig">
            <option value="100000">100 kHz (标准模式)</option>
            <option value="400000">400 kHz (快速模式)</option>
            <option value="1000000">1 MHz (快速模式+)</option>
          </select>
        </div>
        <div class="form-group">
          <label>从设备地址:</label>
          <input 
            type="text" 
            v-model="config.slaveAddress" 
            @input="updateConfig"
            placeholder="0x48"
            pattern="0x[0-9A-Fa-f]{2}"
          />
        </div>
        <div class="form-group">
          <label>地址位数:</label>
          <select v-model="config.addressBits" @change="updateConfig">
            <option value="7">7位</option>
            <option value="10">10位</option>
          </select>
        </div>
      </div>

      <!-- SPI 配置 -->
      <div v-if="protocol === 'SPI'" class="spi-config">
        <div class="form-group">
          <label>时钟频率:</label>
          <select v-model="config.clockSpeed" @change="updateConfig">
            <option value="1000000">1 MHz</option>
            <option value="5000000">5 MHz</option>
            <option value="10000000">10 MHz</option>
            <option value="20000000">20 MHz</option>
          </select>
        </div>
        <div class="form-group">
          <label>时钟极性 (CPOL):</label>
          <select v-model="config.clockPolarity" @change="updateConfig">
            <option value="0">0 (空闲时低电平)</option>
            <option value="1">1 (空闲时高电平)</option>
          </select>
        </div>
        <div class="form-group">
          <label>时钟相位 (CPHA):</label>
          <select v-model="config.clockPhase" @change="updateConfig">
            <option value="0">0 (第一个边沿采样)</option>
            <option value="1">1 (第二个边沿采样)</option>
          </select>
        </div>
        <div class="form-group">
          <label>位序:</label>
          <select v-model="config.bitOrder" @change="updateConfig">
            <option value="MSB">MSB优先</option>
            <option value="LSB">LSB优先</option>
          </select>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, watch, defineProps, defineEmits } from 'vue'

const props = defineProps({
  protocol: {
    type: String,
    required: true
  },
  modelValue: {
    type: Object,
    default: () => ({})
  }
})

const emit = defineEmits(['update:modelValue', 'change'])

const config = reactive({})

// 默认配置
const defaultConfigs = {
  UART: {
    baudRate: '115200',
    dataBits: '8',
    stopBits: '1',
    parity: 'none'
  },
  I2C: {
    clockSpeed: '400000',
    slaveAddress: '0x48',
    addressBits: '7'
  },
  SPI: {
    clockSpeed: '10000000',
    clockPolarity: '0',
    clockPhase: '0',
    bitOrder: 'MSB'
  }
}

// 先定义 updateConfig 函数
const updateConfig = () => {
  emit('update:modelValue', { ...config })
  emit('change', { ...config })
}

// 监听协议变化，重置配置
watch(() => props.protocol, (newProtocol) => {
  Object.keys(config).forEach(key => {
    delete config[key]
  })
  Object.assign(config, defaultConfigs[newProtocol] || {})
  updateConfig()
}, { immediate: true })
</script>

<style scoped>
.parameter-config {
  margin-bottom: 20px;
}

.parameter-config h3 {
  margin-bottom: 15px;
  color: #333;
}

.config-form {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.form-group label {
  font-weight: bold;
  color: #555;
  font-size: 0.9em;
}

.form-group select,
.form-group input {
  padding: 8px 12px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 0.9em;
}

.form-group select:focus,
.form-group input:focus {
  outline: none;
  border-color: #4a90e2;
  box-shadow: 0 0 0 2px rgba(74, 144, 226, 0.2);
}

.form-group input[type="text"] {
  font-family: monospace;
}
</style>