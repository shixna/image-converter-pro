<template>
  <div class="container">
    <div class="header">
      <h1>🖼️ 图片格式转换</h1>
      <p>支持点击上传或拖拽上传图片，快速转换为 WebP / JPEG / PNG 格式</p>
    </div>

    <!-- 转换设置 -->
    <div class="conversion-settings">
      <!-- 格式选择 -->
      <div class="format-control">
        <label>输出格式:</label>
        <div class="format-options">
          <button
            v-for="fmt in formats"
            :key="fmt.value"
            class="format-btn"
            :class="{ active: outputFormat === fmt.value }"
            @click="outputFormat = fmt.value"
            :title="fmt.description"
          >
            {{ fmt.label }}
          </button>
        </div>
      </div>

      <!-- 质量控制 -->
      <div class="quality-control">
        <label>
          图片质量: <span class="quality-value">{{ quality }}%</span>
        </label>
        <input
          type="range"
          min="1"
          max="100"
          v-model.number="tempQuality"
          @input="handleQualityInput"
          @change="handleQualityChange"
          class="quality-slider"
        />
      </div>
    </div>

    <!-- 上传区域 -->
    <div
      class="upload-area"
      :class="{ 'drag-over': isDragging }"
      @click="triggerFileInput"
      @dragover.prevent="handleDragOver"
      @dragleave.prevent="handleDragLeave"
      @drop.prevent="handleDrop"
    >
      <div class="upload-icon">📁</div>
      <h2>上传图片</h2>
      <p>点击此区域选择图片，或将图片拖拽到这里</p>
      <button class="upload-btn" @click.stop="triggerFileInput">
        选择图片
      </button>
      <input
        ref="fileInput"
        type="file"
        class="file-input"
        accept="image/*"
        multiple
        @change="handleFileSelect"
      />
    </div>

    <!-- 进度条 -->
    <div v-if="isProcessing" class="progress-container">
      <div class="progress-info">
        <span class="progress-text" :title="currentFileName">
          正在转换: {{ currentFileName }}
        </span>
        <span class="progress-percentage">
          {{ progressPercentage }}%
        </span>
      </div>
      <div class="progress-bar-wrapper">
        <div
          class="progress-bar"
          :style="{ width: progressPercentage + '%' }"
        ></div>
      </div>
      <div class="progress-status">
        已完成 {{ processedCount }} / {{ totalCount }} 张图片
      </div>
    </div>

    <!-- 预览区域 -->
    <div v-if="convertedImages.length > 0" class="preview-section">
      <!-- 批量操作和视图切换 -->
      <div class="preview-header">
        <div class="batch-actions">
          <button 
            class="batch-btn download-all-btn" 
            @click="downloadAll"
            :disabled="isDownloading"
          >
            {{ isDownloading ? '正在打包...' : '下载全部 (ZIP)' }}
          </button>
          <button class="batch-btn clear-all-btn" @click="clearAll">
            清空全部
          </button>
        </div>
        <div class="view-switcher">
          <button 
            class="view-btn" 
            :class="{ active: viewMode === 'grid' }"
            @click="viewMode = 'grid'"
            title="卡片视图"
          >
            🔲
          </button>
          <button 
            class="view-btn" 
            :class="{ active: viewMode === 'list' }"
            @click="viewMode = 'list'"
            title="列表视图"
          >
            ☰
          </button>
        </div>
      </div>

      <!-- 卡片视图 -->
      <div v-if="viewMode === 'grid'" class="preview-grid">
        <div
          v-for="(image, index) in convertedImages"
          :key="index"
          class="preview-item"
        >
          <img 
            :src="image.webpUrl" 
            :alt="image.name" 
            class="preview-image" 
            @click="openImageViewer(image)"
          />
          <div class="preview-info">
            <div class="preview-name" :title="image.name">{{ image.name }}</div>
            <div class="preview-size">
              <span>原始: {{ formatSize(image.originalSize) }}</span>
              <span>{{ image.format?.toUpperCase() || 'WebP' }}: {{ formatSize(image.webpSize) }}</span>
            </div>
            <div class="size-reduction">
              减少: {{ image.reduction }}%
            </div>
          </div>
          <div class="preview-actions">
            <button class="download-btn" @click="downloadImage(image)">
              下载
            </button>
            <button class="delete-btn" @click="deleteImage(index)">
              删除
            </button>
          </div>
        </div>
      </div>

      <!-- 列表视图 -->
      <div v-else class="preview-list">
        <div
          v-for="(image, index) in convertedImages"
          :key="index"
          class="list-item"
        >
          <img 
            :src="image.webpUrl" 
            :alt="image.name" 
            class="list-image"
            @click="openImageViewer(image)"
          />
          <div class="list-info">
            <div class="list-name" :title="image.name">{{ image.name }}</div>
            <div class="list-details">
              <span class="list-size">原始: {{ formatSize(image.originalSize) }}</span>
              <span class="list-arrow">→</span>
              <span class="list-size">{{ image.format?.toUpperCase() || 'WebP' }}: {{ formatSize(image.webpSize) }}</span>
              <span class="list-reduction">减少 {{ image.reduction }}%</span>
            </div>
          </div>
          <div class="list-actions">
            <button class="list-btn download-btn" @click="downloadImage(image)">
              下载
            </button>
            <button class="list-btn delete-btn" @click="deleteImage(index)">
              删除
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 图片查看器 -->
    <Transition name="viewer">
      <div v-if="viewerImage" class="image-viewer" @click="closeImageViewer">
        <div class="viewer-overlay"></div>
        <div class="viewer-content" @click.stop>
          <!-- 左右切换按钮 -->
          <button 
            v-if="currentImageIndex > 0" 
            class="viewer-nav viewer-prev" 
            @click="previousImage"
            title="上一张 (←)"
          >
            ❮
          </button>
          <button 
            v-if="currentImageIndex < convertedImages.length - 1" 
            class="viewer-nav viewer-next" 
            @click="nextImage"
            title="下一张 (→)"
          >
            ❯
          </button>

          <div class="viewer-image-container">
            <button class="viewer-close" @click="closeImageViewer">
              ✕
            </button>
            <img :src="viewerImage.webpUrl" :alt="viewerImage.name" class="viewer-image" />
          </div>
          
          <div class="viewer-info">
            <div class="viewer-counter">
              {{ currentImageIndex + 1 }} / {{ convertedImages.length }}
            </div>
            <div class="viewer-filename">{{ viewerImage.name }}</div>
            <div class="viewer-details">
              <span>原始大小: {{ formatSize(viewerImage.originalSize) }}</span>
              <span class="viewer-separator">|</span>
              <span>{{ viewerImage.format?.toUpperCase() || 'WebP' }} 大小: {{ formatSize(viewerImage.webpSize) }}</span>
              <span class="viewer-separator">|</span>
              <span class="viewer-reduction">减少: {{ viewerImage.reduction }}%</span>
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import JSZip from 'jszip'

const fileInput = ref(null)
const isDragging = ref(false)
const isProcessing = ref(false)
const quality = ref(80)
const tempQuality = ref(80)
const convertedImages = ref([])

// 输出格式
const outputFormat = ref('webp')
const formats = [
  { value: 'webp', label: 'WebP', description: '现代高效格式，体积小' },
  { value: 'jpeg', label: 'JPEG', description: '通用格式，兼容性好' },
  { value: 'png', label: 'PNG', description: '无损格式，支持透明' }
]

// 进度条相关状态
const progressPercentage = ref(0)
const processedCount = ref(0)
const totalCount = ref(0)
const currentFileName = ref('')

// 下载状态
const isDownloading = ref(false)

// 图片查看器相关状态
const viewerImage = ref(null)
const currentImageIndex = ref(0)

// 视图模式状态
const viewMode = ref('grid') // 'grid' 或 'list'

// 触发文件输入
const triggerFileInput = () => {
  fileInput.value.click()
}

// 处理质量滑块输入（拖动时）
const handleQualityInput = (e) => {
  quality.value = parseInt(e.target.value)
}

// 处理质量滑块改变（松开时）
const handleQualityChange = (e) => {
  const value = parseInt(e.target.value)
  const snapThreshold = 2 // 吸附阈值
  
  // 找到最近的5%倍数
  const nearestSnap = Math.round(value / 5) * 5
  
  // 如果在吸附阈值范围内，就吸附到5%倍数
  if (Math.abs(value - nearestSnap) <= snapThreshold && nearestSnap >= 5 && nearestSnap <= 100) {
    quality.value = nearestSnap
    tempQuality.value = nearestSnap
  } else {
    quality.value = value
    tempQuality.value = value
  }
}

// 处理拖拽进入
const handleDragOver = () => {
  isDragging.value = true
}

// 处理拖拽离开
const handleDragLeave = () => {
  isDragging.value = false
}

// 处理拖拽放下
const handleDrop = (e) => {
  isDragging.value = false
  const files = Array.from(e.dataTransfer.files)
  processFiles(files)
}

// 处理文件选择
const handleFileSelect = (e) => {
  const files = Array.from(e.target.files)
  processFiles(files)
  // 清空input，允许重复选择同一文件
  e.target.value = ''
}

// 处理文件
const processFiles = async (files) => {
  const imageFiles = files.filter((file) => file.type.startsWith('image/'))

  if (imageFiles.length === 0) {
    alert('请选择图片文件')
    return
  }

  isProcessing.value = true
  totalCount.value = imageFiles.length
  processedCount.value = 0
  progressPercentage.value = 0

  for (let i = 0; i < imageFiles.length; i++) {
    const file = imageFiles[i]
    currentFileName.value = file.name
    await convertToWebP(file)
    processedCount.value = i + 1
    progressPercentage.value = Math.round(((i + 1) / imageFiles.length) * 100)
  }

  isProcessing.value = false
  currentFileName.value = ''
}

// 转换图片格式
const convertToWebP = (file) => {
  return new Promise((resolve) => {
    const reader = new FileReader()

    reader.onload = (e) => {
      const img = new Image()

      img.onload = () => {
        // 创建canvas
        const canvas = document.createElement('canvas')
        canvas.width = img.width
        canvas.height = img.height

        const ctx = canvas.getContext('2d')
        
        // PNG格式需要处理透明背景
        if (outputFormat.value === 'jpeg') {
          // JPEG不支持透明，填充白色背景
          ctx.fillStyle = '#FFFFFF'
          ctx.fillRect(0, 0, canvas.width, canvas.height)
        }
        
        ctx.drawImage(img, 0, 0)

        // 根据选择的格式转换
        const mimeType = `image/${outputFormat.value}`
        const extension = outputFormat.value === 'jpeg' ? 'jpg' : outputFormat.value
        
        canvas.toBlob(
          (blob) => {
            const convertedUrl = URL.createObjectURL(blob)
            const originalSize = file.size
            const convertedSize = blob.size
            const reduction = (
              ((originalSize - convertedSize) / originalSize) *
              100
            ).toFixed(2)

            convertedImages.value.unshift({
              name: file.name.replace(/\.[^/.]+$/, `.${extension}`),
              originalName: file.name,
              webpUrl: convertedUrl,
              blob: blob,
              originalSize: originalSize,
              webpSize: convertedSize,
              reduction: reduction,
              format: outputFormat.value
            })

            resolve()
          },
          mimeType,
          quality.value / 100
        )
      }

      img.src = e.target.result
    }

    reader.readAsDataURL(file)
  })
}

// 格式化文件大小
const formatSize = (bytes) => {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB'
  return (bytes / (1024 * 1024)).toFixed(2) + ' MB'
}

// 下载单个图片
const downloadImage = (image) => {
  const link = document.createElement('a')
  link.href = image.webpUrl
  link.download = image.name
  link.click()
}

// 下载全部（打包成ZIP）
const downloadAll = async () => {
  if (convertedImages.value.length === 0) return
  
  isDownloading.value = true
  
  try {
    const zip = new JSZip()
    
    // 将所有图片添加到 ZIP
    convertedImages.value.forEach((image, index) => {
      // 使用 blob 数据添加到 zip
      zip.file(image.name, image.blob)
    })
    
    // 生成 ZIP 文件
    const zipBlob = await zip.generateAsync({ 
      type: 'blob',
      compression: 'DEFLATE',
      compressionOptions: {
        level: 6
      }
    })
    
    // 下载 ZIP 文件
    const link = document.createElement('a')
    const url = URL.createObjectURL(zipBlob)
    link.href = url
    
    // 生成文件名（带时间戳）
    const timestamp = new Date().toISOString().slice(0, 19).replace(/:/g, '-')
    const formatLabel = outputFormat.value.toUpperCase()
    link.download = `converted-images-${formatLabel}-${timestamp}.zip`
    
    link.click()
    
    // 清理 URL
    setTimeout(() => {
      URL.revokeObjectURL(url)
    }, 100)
  } catch (error) {
    console.error('打包下载失败:', error)
    alert('打包下载失败，请重试')
  } finally {
    isDownloading.value = false
  }
}

// 删除单个图片
const deleteImage = (index) => {
  URL.revokeObjectURL(convertedImages.value[index].webpUrl)
  convertedImages.value.splice(index, 1)
}

// 清空全部
const clearAll = () => {
  if (confirm('确定要清空所有图片吗？')) {
    convertedImages.value.forEach((image) => {
      URL.revokeObjectURL(image.webpUrl)
    })
    convertedImages.value = []
  }
}

// 打开图片查看器
const openImageViewer = (image) => {
  currentImageIndex.value = convertedImages.value.findIndex(img => img === image)
  viewerImage.value = image
  document.body.style.overflow = 'hidden'
}

// 关闭图片查看器
const closeImageViewer = () => {
  viewerImage.value = null
  document.body.style.overflow = ''
}

// 上一张图片
const previousImage = () => {
  if (currentImageIndex.value > 0) {
    currentImageIndex.value--
    viewerImage.value = convertedImages.value[currentImageIndex.value]
  }
}

// 下一张图片
const nextImage = () => {
  if (currentImageIndex.value < convertedImages.value.length - 1) {
    currentImageIndex.value++
    viewerImage.value = convertedImages.value[currentImageIndex.value]
  }
}

// 监听键盘事件
const handleKeydown = (e) => {
  if (!viewerImage.value) return
  
  switch(e.key) {
    case 'Escape':
      closeImageViewer()
      break
    case 'ArrowLeft':
      previousImage()
      break
    case 'ArrowRight':
      nextImage()
      break
  }
}

// 添加和移除键盘监听
onMounted(() => {
  window.addEventListener('keydown', handleKeydown)
})

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeydown)
})
</script>

