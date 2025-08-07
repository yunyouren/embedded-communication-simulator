<template>
  <div class="data-visualizer">
    <h3>数据可视化 - {{ protocol }} 波形</h3>
    <div class="visualizer-container">
      <div class="signal-display">
        <canvas 
          ref="signalCanvas" 
          :width="canvasWidth" 
          :height="canvasHeight"
          class="signal-canvas"
        ></canvas>
      </div>
      <div class="controls">
        <button @click="clearWaveform">清空波形</button>
        <div class="time-scale">
          <label>时间窗口:</label>
          <select v-model="timeWindow" @change="redrawSignal">
            <option value="5000">5秒</option>
            <option value="10000">10秒</option>
            <option value="30000">30秒</option>
            <option value="60000">1分钟</option>
          </select>
        </div>
        <div class="wave-style">
          <label>波形样式:</label>
          <select v-model="waveStyle" @change="redrawSignal">
            <option value="square">方波</option>
            <option value="pulse">脉冲</option>
            <option value="digital">数字信号</option>
          </select>
        </div>
        <div class="show-annotations">
          <label>
            <input type="checkbox" v-model="showAnnotations" @change="redrawSignal">
            显示信号标注
          </label>
        </div>
      </div>
      <div class="data-stats">
        <div class="stat-item">
          <span class="stat-label">发送:</span>
          <span class="stat-value tx">{{ txCount }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">接收:</span>
          <span class="stat-value rx">{{ rxCount }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">总计:</span>
          <span class="stat-value total">{{ totalCount }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch, defineProps } from 'vue'

const props = defineProps({
  protocol: {
    type: String,
    required: true
  },
  data: {
    type: Array,
    default: () => []
  }
})

const signalCanvas = ref(null)
const canvasWidth = 1200  // 增加宽度
const canvasHeight = 350  // 增加高度以容纳标注
const txCount = ref(0)
const rxCount = ref(0)
const totalCount = ref(0)
const timeWindow = ref(10000)
const waveStyle = ref('square')
const showAnnotations = ref(true)

let ctx = null

onMounted(() => {
  ctx = signalCanvas.value.getContext('2d')
  initCanvas()
})

watch(() => props.data, (newData) => {
  updateStats()
  drawSignal()
}, { deep: true })

watch(() => props.protocol, () => {
  clearWaveform()
})

const initCanvas = () => {
  if (!ctx) return
  
  // 清空画布 - 使用白色背景
  ctx.fillStyle = '#ffffff'
  ctx.fillRect(0, 0, canvasWidth, canvasHeight)
  
  // 绘制网格
  drawGrid()
  
  // 绘制坐标轴标签
  drawAxisLabels()
}

const drawGrid = () => {
  // 主网格线 - 调整为深色以在白背景上可见
  ctx.strokeStyle = '#e0e0e0'
  ctx.lineWidth = 1
  
  // 垂直网格线 (时间轴) - 更密集的网格
  for (let x = 0; x <= canvasWidth; x += 50) {
    ctx.beginPath()
    ctx.moveTo(x, 0)
    ctx.lineTo(x, canvasHeight)
    ctx.stroke()
  }
  
  // 水平网格线 - 更密集的网格
  for (let y = 0; y <= canvasHeight; y += 25) {
    ctx.beginPath()
    ctx.moveTo(0, y)
    ctx.lineTo(canvasWidth, y)
    ctx.stroke()
  }
  
  // 主要分割线 - 更深的颜色
  ctx.strokeStyle = '#c0c0c0'
  ctx.lineWidth = 2
  
  // 中心线
  ctx.beginPath()
  ctx.moveTo(0, canvasHeight / 2)
  ctx.lineTo(canvasWidth, canvasHeight / 2)
  ctx.stroke()
  
  // 四分之一和四分之三线
  ctx.strokeStyle = '#d0d0d0'
  ctx.lineWidth = 1
  ctx.beginPath()
  ctx.moveTo(0, canvasHeight / 4)
  ctx.lineTo(canvasWidth, canvasHeight / 4)
  ctx.stroke()
  
  ctx.beginPath()
  ctx.moveTo(0, canvasHeight * 3 / 4)
  ctx.lineTo(canvasWidth, canvasHeight * 3 / 4)
  ctx.stroke()
}

const drawAxisLabels = () => {
  ctx.fillStyle = '#333333'  // 改为深色文字
  ctx.font = 'bold 14px monospace'
  
  // 电压标签 - 更大更清晰
  ctx.fillText('HIGH', 15, 25)
  ctx.fillText('LOW', 15, canvasHeight - 15)
  
  // 时间标签
  ctx.fillText('时间 →', canvasWidth - 80, canvasHeight - 15)
  
  // 添加刻度标记
  ctx.fillStyle = '#666666'  // 调整刻度文字颜色
  ctx.font = '10px monospace'
  for (let i = 0; i <= 8; i++) {
    const x = (i / 8) * canvasWidth
    const timeMs = (timeWindow.value / 8) * i
    let timeLabel = ''
    if (timeMs < 1000) {
      timeLabel = `${timeMs}ms`
    } else {
      timeLabel = `${(timeMs / 1000).toFixed(1)}s`
    }
    ctx.fillText(timeLabel, x - 15, canvasHeight - 5)
  }
}

const drawSignal = () => {
  if (!ctx || !props.data.length) return
  
  initCanvas()
  
  const currentTime = Date.now()
  const startTime = currentTime - timeWindow.value
  
  // 过滤时间窗口内的数据
  const visibleData = props.data.filter(item => 
    item.timestamp >= startTime && item.timestamp <= currentTime
  )
  
  if (visibleData.length === 0) return
  
  // 绘制发送和接收信号
  drawSignalLine(visibleData.filter(item => item.type === 'tx'), '#00ff41', 'TX', canvasHeight * 0.3)
  drawSignalLine(visibleData.filter(item => item.type === 'rx'), '#00bfff', 'RX', canvasHeight * 0.7)
}

const drawSignalLine = (data, color, label, baseY) => {
  if (data.length === 0) return
  
  const currentTime = Date.now()
  const startTime = currentTime - timeWindow.value
  const highY = baseY - 50
  const lowY = baseY + 50
  
  // 绘制信号标签 - 更大更亮
  ctx.fillStyle = color
  ctx.font = 'bold 16px monospace'
  ctx.fillText(label, 20, baseY - 60)
  
  // 绘制基准线 - 调整颜色以在白背景上可见
  ctx.strokeStyle = '#cccccc'
  ctx.lineWidth = 1
  ctx.setLineDash([5, 5])
  ctx.beginPath()
  ctx.moveTo(0, baseY)
  ctx.lineTo(canvasWidth, baseY)
  ctx.stroke()
  ctx.setLineDash([])
  
  // 计算可用宽度和数据包间距
  const availableWidth = canvasWidth - 100
  const packetSpacing = Math.max(200, availableWidth / Math.max(data.length, 1))
  
  data.forEach((item, dataIndex) => {
    const packetStartX = 50 + dataIndex * packetSpacing
    
    // 解析数据为二进制位
    const binaryData = item.data.split('').map(char => {
      return char.charCodeAt(0).toString(2).padStart(8, '0')
    }).join('')
    
    // 计算每个位的宽度 - 确保足够的空间用于对齐
    const totalBits = 1 + binaryData.length + 1
    const maxPacketWidth = packetSpacing * 0.85
    const bitWidth = Math.min(30, Math.max(20, maxPacketWidth / totalBits))
    
    // 开始绘制连续波形
    ctx.strokeStyle = color
    ctx.lineWidth = 3
    ctx.lineCap = 'square'
    ctx.shadowColor = color
    ctx.shadowBlur = 6
    
    ctx.beginPath()
    
    let currentX = packetStartX
    let currentY = lowY  // 开始时为低电平（空闲状态）
    
    // 移动到起始位置
    ctx.moveTo(currentX, currentY)
    
    // 绘制起始位 (低电平)
    const startBitY = lowY
    ctx.lineTo(currentX, startBitY)  // 垂直线到起始位电平
    ctx.lineTo(currentX + bitWidth, startBitY)  // 水平线保持起始位
    // 精确对齐标注到位的中心
    drawBitAnnotation(currentX + bitWidth/2, lowY, highY, 0, color, '起始位', '', dataIndex + 1, showAnnotations.value, bitWidth)
    currentX += bitWidth
    currentY = startBitY
    
    // 绘制数据位
    for (let i = 0; i < binaryData.length; i++) {
      const bit = parseInt(binaryData[i])
      const bitY = bit ? highY : lowY
      const bitLabel = `D${i % 8}`
      const byteIndex = Math.floor(i / 8) + 1
      
      // 如果电平发生变化，绘制垂直线
      if (bitY !== currentY) {
        ctx.lineTo(currentX, currentY)  // 到达当前位置
        ctx.lineTo(currentX, bitY)      // 垂直线到新电平
      } else {
        ctx.lineTo(currentX, bitY)      // 直接到新位置
      }
      
      ctx.lineTo(currentX + bitWidth, bitY)  // 水平线保持电平
      // 精确对齐标注到位的中心
      drawBitAnnotation(currentX + bitWidth/2, lowY, highY, bit, color, bitLabel, bit.toString(), byteIndex, showAnnotations.value, bitWidth)
      
      currentX += bitWidth
      currentY = bitY
    }
    
    // 绘制停止位 (高电平)
    const stopBitY = highY
    if (stopBitY !== currentY) {
      ctx.lineTo(currentX, currentY)
      ctx.lineTo(currentX, stopBitY)
    } else {
      ctx.lineTo(currentX, stopBitY)
    }
    ctx.lineTo(currentX + bitWidth, stopBitY)
    // 精确对齐标注到位的中心
    drawBitAnnotation(currentX + bitWidth/2, lowY, highY, 1, color, '停止位', '', dataIndex + 1, showAnnotations.value, bitWidth)
    
    // 绘制到空闲状态（高电平）
    currentX += bitWidth
    ctx.lineTo(currentX, stopBitY)
    ctx.lineTo(currentX + 10, stopBitY)  // 短暂的空闲状态
    
    ctx.stroke()
    ctx.shadowBlur = 0
  })
}

// 优化的标注绘制函数，确保底部背景精确对齐
const drawBitAnnotation = (centerX, lowY, highY, bitValue, color, topLabel, middleLabel, byteIndex, showLabels, bitWidth = 20) => {
  if (!showLabels) return
  
  const y = bitValue ? highY : lowY
  
  // 绘制标注 - 调整字体大小以适应位宽
  const fontSize = Math.max(9, Math.min(12, bitWidth * 0.4))
  
  // 保存当前绘图状态
  ctx.save()
  
  // 顶部标注（位类型）- 居中对齐
  ctx.font = `bold ${fontSize}px monospace`
  const topText = topLabel
  const topTextWidth = ctx.measureText(topText).width
  
  if (topTextWidth <= bitWidth + 8) {
    const topX = centerX - topTextWidth / 2
    ctx.fillStyle = 'rgba(255, 255, 255, 0.95)'
    ctx.strokeStyle = '#333333'
    ctx.lineWidth = 1
    ctx.fillRect(topX - 3, highY - 38, topTextWidth + 6, 14)
    ctx.strokeRect(topX - 3, highY - 38, topTextWidth + 6, 14)
    ctx.fillStyle = '#ff6600'
    ctx.fillText(topText, topX, highY - 27)
  }
  
  // 中间标注（位值）- 居中对齐
  if (middleLabel && bitWidth >= 15) {
    ctx.font = `bold ${Math.max(11, fontSize + 2)}px monospace`
    const middleTextWidth = ctx.measureText(middleLabel).width
    if (middleTextWidth <= bitWidth) {
      const middleX = centerX - middleTextWidth / 2
      ctx.fillStyle = 'rgba(255, 255, 255, 0.95)'
      ctx.fillRect(middleX - 3, y - 10, middleTextWidth + 6, 16)
      ctx.strokeRect(middleX - 3, y - 10, middleTextWidth + 6, 16)
      ctx.fillStyle = '#000000'
      ctx.fillText(middleLabel, middleX, y + 3)
    }
  }
  
  // 底部标注（字节序号）- 精确对齐到8位数据的中心
  if (byteIndex && topLabel.startsWith('D') && topLabel.endsWith('0') && bitWidth >= 20) {
    ctx.font = `${Math.max(8, fontSize - 1)}px monospace`
    const bottomText = `字节${byteIndex}`
    const bottomTextWidth = ctx.measureText(bottomText).width
    
    // 计算8位数据的总宽度和中心位置
    const byteWidth = bitWidth * 8  // 8个数据位的总宽度
    const byteCenterX = centerX + (bitWidth * 3.5)  // 8位的中心位置（从D0到D7的中心）
    
    if (bottomTextWidth <= byteWidth + 10) {
      const bottomX = byteCenterX - bottomTextWidth / 2
      
      // 绘制底部背景 - 确保与8位数据对齐
      ctx.fillStyle = 'rgba(255, 255, 255, 0.95)'
      ctx.strokeStyle = '#333333'
      ctx.lineWidth = 1
      
      // 背景框跨越整个字节（8位）
      const backgroundX = centerX - bitWidth / 2
      const backgroundWidth = byteWidth
      const backgroundY = lowY + 18
      const backgroundHeight = 12
      
      ctx.fillRect(backgroundX, backgroundY, backgroundWidth, backgroundHeight)
      ctx.strokeRect(backgroundX, backgroundY, backgroundWidth, backgroundHeight)
      
      // 绘制文字 - 居中在8位数据中间
      ctx.fillStyle = '#0066cc'
      ctx.fillText(bottomText, bottomX, lowY + 27)
    }
  }
  
  // 恢复绘图状态
  ctx.restore()
}

// 删除或注释掉原来的drawBit函数，因为我们现在使用drawBitAnnotation
const clearWaveform = () => {
  initCanvas()
}

const redrawSignal = () => {
  drawSignal()
}

const updateStats = () => {
  txCount.value = props.data.filter(item => item.type === 'tx').length
  rxCount.value = props.data.filter(item => item.type === 'rx').length
  totalCount.value = props.data.length
}
</script>

<style scoped>
.data-visualizer {
  margin-bottom: 20px;
}

.data-visualizer h3 {
  margin-bottom: 15px;
  color: #333;
  font-size: 1.4em;
  font-weight: bold;
}

.visualizer-container {
  border: 2px solid #333;
  border-radius: 10px;
  padding: 20px;
  background: linear-gradient(145deg, #f0f0f0, #ffffff);
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
}

.signal-display {
  margin-bottom: 20px;
  border: 3px solid #333;
  border-radius: 8px;
  overflow: hidden;
}

.signal-canvas {
  width: 100%;
  max-width: 1200px;  /* 更新最大宽度 */
  height: 350px;
  background: #ffffff;
  display: block;
  border: 1px solid #ddd;
}

.controls {
  display: flex;
  align-items: center;
  gap: 20px;
  margin-bottom: 20px;
  padding: 15px;
  background: linear-gradient(145deg, #e6e6e6, #f5f5f5);
  border-radius: 8px;
  border: 1px solid #ddd;
  flex-wrap: wrap;
}

.controls button {
  padding: 10px 20px;
  border: 2px solid #dc3545;
  border-radius: 6px;
  background: linear-gradient(145deg, #ffffff, #f8f9fa);
  color: #dc3545;
  cursor: pointer;
  font-weight: bold;
  transition: all 0.3s ease;
  box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
}

.controls button:hover {
  background: linear-gradient(145deg, #dc3545, #c82333);
  color: white;
  transform: translateY(-1px);
  box-shadow: 0 4px 10px rgba(220, 53, 69, 0.3);
}

.time-scale, .wave-style, .show-annotations {
  display: flex;
  align-items: center;
  gap: 8px;
}

.time-scale label, .wave-style label, .show-annotations label {
  font-size: 14px;
  font-weight: bold;
  color: #333;
  cursor: pointer;
}

.time-scale select, .wave-style select {
  padding: 6px 12px;
  border: 2px solid #007bff;
  border-radius: 6px;
  background: white;
  font-weight: bold;
  cursor: pointer;
}

.show-annotations input[type="checkbox"] {
  margin-right: 5px;
  transform: scale(1.2);
}

.data-stats {
  display: flex;
  justify-content: space-around;
  padding: 20px;
  background: linear-gradient(145deg, #e8f4fd, #f0f8ff);
  border-radius: 8px;
  border: 2px solid #007bff;
}

.stat-item {
  text-align: center;
}

.stat-label {
  display: block;
  font-size: 0.9em;
  color: #495057;
  margin-bottom: 8px;
  font-weight: bold;
  text-transform: uppercase;
}

.stat-value {
  display: block;
  font-size: 1.8em;
  font-weight: bold;
  text-shadow: 1px 1px 2px rgba(0, 0, 0, 0.1);
}

.stat-value.tx {
  color: #00ff41;
}

.stat-value.rx {
  color: #00bfff;
}

.stat-value.total {
  color: #6c757d;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .controls {
    flex-direction: column;
    align-items: stretch;
    gap: 15px;
  }
  
  .data-stats {
    flex-direction: column;
    gap: 15px;
  }
  
  .signal-canvas {
    height: 300px;
  }
}
</style>