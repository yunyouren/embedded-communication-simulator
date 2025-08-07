<template>
  <div class="protocol-selector">
    <h3>通信协议选择</h3>
    <div class="protocol-options">
      <div 
        v-for="protocol in protocols" 
        :key="protocol.name"
        class="protocol-option"
        :class="{ active: selectedProtocol === protocol.name }"
        @click="selectProtocol(protocol.name)"
      >
        <div class="protocol-icon">{{ protocol.icon }}</div>
        <div class="protocol-info">
          <h4>{{ protocol.name }}</h4>
          <p>{{ protocol.description }}</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, defineEmits, defineProps } from 'vue'

const props = defineProps({
  modelValue: {
    type: String,
    default: 'UART'
  }
})

const emit = defineEmits(['update:modelValue', 'change'])

const selectedProtocol = ref(props.modelValue)

const protocols = [
  {
    name: 'UART',
    icon: '📡',
    description: '通用异步收发传输器，常用于串口通信'
  },
  {
    name: 'I2C',
    icon: '🔗',
    description: '两线制串行总线，用于连接微控制器及其外围设备'
  },
  {
    name: 'SPI',
    icon: '⚡',
    description: '串行外设接口，高速同步串行通信协议'
  }
]

const selectProtocol = (protocol) => {
  selectedProtocol.value = protocol
  emit('update:modelValue', protocol)
  emit('change', protocol)
}
</script>

<style scoped>
.protocol-selector {
  margin-bottom: 20px;
}

.protocol-selector h3 {
  margin-bottom: 15px;
  color: #333;
}

.protocol-options {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.protocol-option {
  display: flex;
  align-items: center;
  padding: 15px;
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
  background: white;
}

.protocol-option:hover {
  border-color: #4a90e2;
  box-shadow: 0 2px 8px rgba(74, 144, 226, 0.2);
}

.protocol-option.active {
  border-color: #4a90e2;
  background: #f0f7ff;
  box-shadow: 0 2px 8px rgba(74, 144, 226, 0.3);
}

.protocol-icon {
  font-size: 2em;
  margin-right: 15px;
}

.protocol-info h4 {
  margin: 0 0 5px 0;
  color: #333;
  font-size: 1.1em;
}

.protocol-info p {
  margin: 0;
  color: #666;
  font-size: 0.9em;
  line-height: 1.4;
}
</style>