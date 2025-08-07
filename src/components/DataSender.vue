<template>
  <div class="data-sender">
    <h3>数据发送</h3>
    <div class="sender-container">
      <div class="input-format-selector">
        <label>输入格式:</label>
        <select v-model="inputFormat" @change="validateData">
          <option value="text">文本</option>
          <option value="hex">十六进制</option>
          <option value="binary">二进制</option>
          <option value="decimal">十进制</option>
          <option value="octal">八进制</option>
        </select>
        <span class="format-hint">{{ formatHint }}</span>
      </div>
      <div class="data-input">
        <textarea
          v-model="dataToSend"
          @input="validateData"
          :placeholder="inputPlaceholder"
          rows="4"
        ></textarea>
        <span v-if="error" class="error-message">{{ error }}</span>
        <div v-if="convertedData" class="converted-preview">
          <strong>转换后数据:</strong> {{ convertedData }}
        </div>
      </div>
      <div class="send-controls">
        <div class="rate-limit">
          <label>发送间隔(ms):</label>
          <input 
            type="number" 
            v-model="sendInterval" 
            min="100" 
            max="5000" 
            step="100"
          />
        </div>
        <button 
          @click="sendData"
          :disabled="!canSend"
          class="send-button"
        >
          {{ isSending ? '发送中...' : '发送数据' }}
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'

const props = defineProps({
  protocol: {
    type: String,
    required: true
  },
  config: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['send'])

const dataToSend = ref('')
const inputFormat = ref('text')
const error = ref('')
const isSending = ref(false)
const sendInterval = ref(1000)
const lastSendTime = ref(0)
const convertedData = ref('')

const canSend = computed(() => {
  return !error.value && dataToSend.value.trim() && !isSending.value
})

const inputPlaceholder = computed(() => {
  const placeholders = {
    text: '输入文本数据，如: Hello World',
    hex: '输入十六进制数据，如: 48656C6C6F',
    binary: '输入二进制数据，如: 0100100001100101',
    decimal: '输入十进制数据，用空格分隔，如: 72 101 108 108 111',
    octal: '输入八进制数据，用空格分隔，如: 110 145 154 154 157'
  }
  return placeholders[inputFormat.value] || '输入要发送的数据'
})

const formatHint = computed(() => {
  const hints = {
    text: '直接输入文本字符',
    hex: '每2个字符代表1个字节',
    binary: '每8位代表1个字节',
    decimal: '0-255的数字，空格分隔',
    octal: '0-377的八进制数，空格分隔'
  }
  return hints[inputFormat.value] || ''
})

// 数据格式转换函数
const convertInputToBytes = (input, format) => {
  const data = input.trim()
  if (!data) return ''
  
  try {
    switch (format) {
      case 'text':
        return data
        
      case 'hex':
        // 移除空格和非十六进制字符
        const hexClean = data.replace(/[^0-9A-Fa-f]/g, '')
        if (hexClean.length % 2 !== 0) {
          throw new Error('十六进制数据必须是偶数个字符')
        }
        // 转换为字符串
        let result = ''
        for (let i = 0; i < hexClean.length; i += 2) {
          const byte = parseInt(hexClean.substr(i, 2), 16)
          result += String.fromCharCode(byte)
        }
        return result
        
      case 'binary':
        const binClean = data.replace(/[^01]/g, '')
        if (binClean.length % 8 !== 0) {
          throw new Error('二进制数据必须是8的倍数位')
        }
        let binResult = ''
        for (let i = 0; i < binClean.length; i += 8) {
          const byte = parseInt(binClean.substr(i, 8), 2)
          binResult += String.fromCharCode(byte)
        }
        return binResult
        
      case 'decimal':
        const decNumbers = data.split(/\s+/).filter(n => n)
        let decResult = ''
        for (const num of decNumbers) {
          const byte = parseInt(num, 10)
          if (isNaN(byte) || byte < 0 || byte > 255) {
            throw new Error('十进制数必须在0-255范围内')
          }
          decResult += String.fromCharCode(byte)
        }
        return decResult
        
      case 'octal':
        const octNumbers = data.split(/\s+/).filter(n => n)
        let octResult = ''
        for (const num of octNumbers) {
          const byte = parseInt(num, 8)
          if (isNaN(byte) || byte < 0 || byte > 255) {
            throw new Error('八进制数必须在0-377范围内')
          }
          octResult += String.fromCharCode(byte)
        }
        return octResult
        
      default:
        return data
    }
  } catch (err) {
    throw err
  }
}

const validateData = () => {
  const data = dataToSend.value.trim()
  
  if (!data) {
    error.value = ''
    convertedData.value = ''
    return
  }

  try {
    // 首先验证输入格式
    switch (inputFormat.value) {
      case 'text':
        if (data.length > 1024) {
          error.value = '数据长度不能超过1024字节'
          return
        }
        break
        
      case 'hex':
        const hexClean = data.replace(/[^0-9A-Fa-f]/g, '')
        if (!hexClean) {
          error.value = '必须包含有效的十六进制字符'
          return
        }
        if (hexClean.length % 2 !== 0) {
          error.value = '十六进制数据必须是偶数个字符'
          return
        }
        break
        
      case 'binary':
        const binClean = data.replace(/[^01]/g, '')
        if (!binClean) {
          error.value = '必须包含有效的二进制字符(0或1)'
          return
        }
        if (binClean.length % 8 !== 0) {
          error.value = '二进制数据必须是8的倍数位'
          return
        }
        break
        
      case 'decimal':
        const decNumbers = data.split(/\s+/).filter(n => n)
        for (const num of decNumbers) {
          const byte = parseInt(num, 10)
          if (isNaN(byte) || byte < 0 || byte > 255) {
            error.value = '十进制数必须在0-255范围内'
            return
          }
        }
        break
        
      case 'octal':
        const octNumbers = data.split(/\s+/).filter(n => n)
        for (const num of octNumbers) {
          if (!/^[0-7]+$/.test(num)) {
            error.value = '八进制数只能包含0-7的数字'
            return
          }
          const byte = parseInt(num, 8)
          if (byte > 255) {
            error.value = '八进制数必须在0-377范围内'
            return
          }
        }
        break
    }
    
    // 转换数据并显示预览
    const converted = convertInputToBytes(data, inputFormat.value)
    convertedData.value = converted
    
    // 根据协议进行额外验证
    switch (props.protocol) {
      case 'UART':
        if (converted.length > 1024) {
          error.value = '转换后数据长度不能超过1024字节'
        } else {
          error.value = ''
        }
        break
        
      case 'I2C':
        // I2C通常需要地址+数据格式，这里简化处理
        if (converted.length > 256) {
          error.value = 'I2C数据长度不能超过256字节'
        } else {
          error.value = ''
        }
        break
        
      case 'SPI':
        // SPI数据长度检查
        if (converted.length > 512) {
          error.value = 'SPI数据长度不能超过512字节'
        } else {
          error.value = ''
        }
        break
    }
    
  } catch (err) {
    error.value = err.message
    convertedData.value = ''
  }
}

const sendData = async () => {
  if (!canSend.value) return
  
  const now = Date.now()
  if (now - lastSendTime.value < sendInterval.value) {
    error.value = `请等待${Math.ceil((sendInterval.value - (now - lastSendTime.value)) / 1000)}秒`
    return
  }
  
  isSending.value = true
  lastSendTime.value = now
  
  try {
    // 转换数据
    const convertedDataToSend = convertInputToBytes(dataToSend.value.trim(), inputFormat.value)
    
    emit('send', {
      protocol: props.protocol,
      config: props.config,
      data: convertedDataToSend,
      originalData: dataToSend.value.trim(),
      inputFormat: inputFormat.value
    })
    dataToSend.value = ''
    convertedData.value = ''
  } catch (err) {
    error.value = '发送失败：' + err.message
  } finally {
    isSending.value = false
  }
}
</script>

<style scoped>
.data-sender {
  margin-bottom: 20px;
}

.data-sender h3 {
  margin-bottom: 15px;
  color: #333;
}

.sender-container {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.input-format-selector {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 10px;
  padding: 10px;
  background-color: #f8f9fa;
  border-radius: 4px;
}

.input-format-selector label {
  font-weight: bold;
  color: #333;
}

.input-format-selector select {
  padding: 5px 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  background-color: white;
}

.format-hint {
  font-size: 0.9em;
  color: #666;
  font-style: italic;
}

.data-input {
  position: relative;
}

textarea {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  resize: vertical;
  font-family: monospace;
}

textarea:focus {
  outline: none;
  border-color: #4a90e2;
}

.error-message {
  color: #e74c3c;
  font-size: 0.8em;
  margin-top: 5px;
  display: block;
}

.converted-preview {
  margin-top: 8px;
  padding: 8px;
  background-color: #e8f4fd;
  border-left: 3px solid #4a90e2;
  font-family: monospace;
  font-size: 0.9em;
  word-break: break-all;
}

.send-controls {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.rate-limit {
  display: flex;
  align-items: center;
  gap: 10px;
}

.rate-limit input {
  width: 80px;
  padding: 5px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.send-button {
  padding: 10px 20px;
  background-color: #4a90e2;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  transition: background-color 0.2s;
}

.send-button:hover:not(:disabled) {
  background-color: #357abd;
}

.send-button:disabled {
  background-color: #ccc;
  cursor: not-allowed;
}
</style>