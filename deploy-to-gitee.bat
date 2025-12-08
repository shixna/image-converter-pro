@echo off
chcp 65001 >nul
REM Gitee Pages 部署脚本 (Windows版本)
REM 使用方法: 双击运行或在命令行执行 deploy-to-gitee.bat

echo 🚀 开始部署到 Gitee Pages...
echo.

REM 1. 构建项目
echo 📦 正在构建项目...
call npm run build

if %errorlevel% neq 0 (
    echo ❌ 构建失败！
    pause
    exit /b 1
)

echo ✅ 构建成功！
echo.

REM 2. 进入构建目录
cd dist

REM 3. 初始化 git（如果还没有）
if not exist ".git" (
    git init
    git checkout -b gh-pages
)

REM 4. 添加所有文件
git add -A

REM 5. 提交
git commit -m "Deploy to Gitee Pages - %date% %time%"

REM 6. 推送到 Gitee
REM 请替换下面的地址为你自己的 Gitee 仓库地址
set GITEE_REPO=https://gitee.com/your-username/image-converter-pro.git

echo 📤 正在推送到 Gitee...
git push -f %GITEE_REPO% gh-pages:gh-pages

if %errorlevel% neq 0 (
    echo ❌ 推送失败！请检查：
    echo   1. Gitee 仓库地址是否正确
    echo   2. 是否有推送权限
    echo   3. 网络连接是否正常
    cd ..
    pause
    exit /b 1
)

echo ✅ 推送成功！
echo.

REM 7. 返回项目根目录
cd ..

echo.
echo 🎉 部署完成！
echo 📝 接下来的步骤：
echo   1. 访问你的 Gitee 仓库
echo   2. 进入 '服务' -^> 'Gitee Pages'
echo   3. 选择 'gh-pages' 分支
echo   4. 点击 '启动' 或 '更新'
echo.
pause

