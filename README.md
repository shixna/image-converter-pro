# Image Converter Pro

## 图片格式转换工具

一个基于 Vue 3 + Vite 的现代化在线图片格式转换和压缩工具。

![Vue 3](https://img.shields.io/badge/Vue-3.4-brightgreen)
![Vite](https://img.shields.io/badge/Vite-5.0-646CFF)
![License](https://img.shields.io/badge/License-MIT-blue)

## demo体验

Image Converter Pro：https://nimble-kringle-1ead98.netlify.app/

## 功能特性

### 🎯 核心功能
- ✅ 多格式支持：WebP / JPEG / PNG
- ✅ 点击上传图片
- ✅ 拖拽上传图片
- ✅ 支持批量上传和转换
- ✅ 可调节图片质量（1-100%，智能吸附到5%倍数）
- ✅ 实时预览转换后的图片
- ✅ 显示文件大小对比和压缩率

### 🖼️ 查看功能
- ✅ 点击图片全屏查看
- ✅ 左右切换浏览（按钮/键盘）
- ✅ 图片计数器显示
- ✅ ESC 键快速关闭

### 📊 展示模式
- ✅ 卡片视图（网格布局）
- ✅ 列表视图（紧凑布局）
- ✅ 一键切换显示模式

### 💾 下载功能
- ✅ 单个下载
- ✅ 批量下载全部
- ✅ 清空全部转换记录

### 🎨 界面设计
- ✅ 现代化渐变 UI
- ✅ 流畅的动画效果
- ✅ 响应式设计，支持移动端
- ✅ 完全在浏览器端处理，隐私安全

## 安装依赖

```bash
npm install
```

## 运行项目

```bash
npm run dev
```

项目将在 http://localhost:3000 启动。

## 构建项目

```bash
npm run build
```

## 技术栈

- Vue 3 - 渐进式 JavaScript 框架
- Vite - 下一代前端构建工具
- Canvas API - 图片处理和格式转换

## 使用说明

1. **选择输出格式**：WebP（推荐）/ JPEG / PNG
2. **调节图片质量**：使用滑块调节（默认 80%）
3. **上传图片**：点击或拖拽图片到上传区域
4. **实时转换**：等待转换完成，查看压缩效果
5. **切换视图**：在卡片视图和列表视图间切换
6. **查看大图**：点击图片全屏查看，支持左右切换
7. **下载图片**：单个下载或批量下载全部

## 格式说明

- **WebP**: 现代高效格式，体积小，质量高（推荐）
- **JPEG**: 通用格式，兼容性好，适合照片
- **PNG**: 无损格式，支持透明背景

## 浏览器支持

支持所有现代浏览器（Chrome、Firefox、Safari、Edge 等）。

## 📦 在线部署

### 🌍 部署平台

#### Vercel（海外访问）
- 在线访问：https://image-converter-pro-orpin.vercel.app/
- ⚠️ **注意**：Vercel 在中国大陆访问可能受限

#### 🇨🇳 国内部署方案
如果 Vercel 无法访问，请查看 **[国内部署指南.md](./国内部署指南.md)**，提供以下方案：

| 平台 | 国内访问 | 难度 | 推荐指数 |
|------|---------|------|---------|
| **Cloudflare Pages** | ⭐⭐⭐⭐ | 简单 | ⭐⭐⭐⭐⭐ |
| **Gitee Pages** | ⭐⭐⭐⭐⭐ | 中等 | ⭐⭐⭐⭐⭐ |
| **Netlify** | ⭐⭐⭐ | 简单 | ⭐⭐⭐⭐ |
| **GitHub Pages** | ⭐⭐⭐ | 中等 | ⭐⭐⭐ |
| **腾讯云 CloudBase** | ⭐⭐⭐⭐⭐ | 较难 | ⭐⭐⭐⭐ |

### 🚀 快速部署

#### Cloudflare Pages（推荐）
```bash
# 1. 推送代码到 GitHub
git push origin main

# 2. 访问 https://pages.cloudflare.com/
# 3. 连接 GitHub 仓库并部署
```

#### Gitee Pages（国内最快）
```bash
# Windows 用户
deploy-to-gitee.bat

# Mac/Linux 用户
bash deploy-to-gitee.sh
```

#### 使用 GitHub Actions 自动部署
本项目已配置好以下自动部署流程：
- `.github/workflows/deploy-cloudflare.yml` - Cloudflare Pages
- `.github/workflows/deploy-github-pages.yml` - GitHub Pages

只需推送代码到 main 分支即可自动部署！

详细步骤请查看：
- **国内部署**：[国内部署指南.md](./国内部署指南.md)
- **Vercel 部署**：[部署说明.md](./部署说明.md)

## 📁 项目结构

```
image-converter-pro/
├── src/
│   ├── App.vue           # 主应用组件
│   ├── main.js           # 应用入口
│   └── style.css         # 全局样式
├── .github/
│   └── workflows/        # GitHub Actions 自动部署
├── index.html            # HTML 模板
├── package.json          # 项目配置
├── vite.config.js        # Vite 配置
├── vercel.json           # Vercel 配置
├── netlify.toml          # Netlify 配置
├── 国内部署指南.md       # 国内部署详细说明
└── 部署说明.md           # Vercel 部署说明
```

