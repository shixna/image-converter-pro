#!/bin/bash

# Gitee Pages 部署脚本
# 使用方法: bash deploy-to-gitee.sh

echo "🚀 开始部署到 Gitee Pages..."

# 1. 构建项目
echo "📦 正在构建项目..."
npm run build

if [ $? -ne 0 ]; then
    echo "❌ 构建失败！"
    exit 1
fi

echo "✅ 构建成功！"

# 2. 进入构建目录
cd dist

# 3. 初始化 git（如果还没有）
if [ ! -d ".git" ]; then
    git init
    git checkout -b gh-pages
fi

# 4. 添加所有文件
git add -A

# 5. 提交
git commit -m "Deploy to Gitee Pages - $(date '+%Y-%m-%d %H:%M:%S')"

# 6. 推送到 Gitee
# 请替换下面的地址为你自己的 Gitee 仓库地址
GITEE_REPO="https://gitee.com/your-username/image-converter-pro.git"

echo "📤 正在推送到 Gitee..."
git push -f $GITEE_REPO gh-pages:gh-pages

if [ $? -ne 0 ]; then
    echo "❌ 推送失败！请检查："
    echo "  1. Gitee 仓库地址是否正确"
    echo "  2. 是否有推送权限"
    echo "  3. 网络连接是否正常"
    cd ..
    exit 1
fi

echo "✅ 推送成功！"

# 7. 返回项目根目录
cd ..

echo ""
echo "🎉 部署完成！"
echo "📝 接下来的步骤："
echo "  1. 访问你的 Gitee 仓库"
echo "  2. 进入 '服务' -> 'Gitee Pages'"
echo "  3. 选择 'gh-pages' 分支"
echo "  4. 点击 '启动' 或 '更新'"
echo ""

