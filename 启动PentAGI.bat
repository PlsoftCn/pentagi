@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"
title PentAGI 启动器 - 仅限授权测试环境使用

:menu
cls
echo ============================================================
echo  PentAGI (vxcontrol/pentagi) 启动器
echo  目录: %CD%
echo ------------------------------------------------------------
echo  ！ 本工具会对目标执行真实的扫描与攻击动作
echo  ！ 仅可在你拥有或已取得书面授权的系统/靶场中使用
echo  ！ 对未授权目标使用可能构成违法
echo ============================================================
echo.
echo   [1] 初始化 .env          (复制 .env.example，不覆盖已有)
echo   [2] 构建镜像            (docker compose build)
echo   [3] 启动全部服务        (docker compose up -d)
echo   [4] 查看后端日志        (docker compose logs -f pentagi)
echo   [5] 停止服务            (docker compose down)
echo   [6] 环境自检            (docker / compose / .env 关键项)
echo   [7] 打开 WebUI          (https://localhost:8443)
echo   [8] 打开官方安装器下载页 (Windows amd64)
echo   [0] 退出
echo.
set /p choice=请输入编号后回车: 

if "%choice%"=="1" goto init_env
if "%choice%"=="2" goto build_img
if "%choice%"=="3" goto start_up
if "%choice%"=="4" goto show_logs
if "%choice%"=="5" goto stop_all
if "%choice%"=="6" goto check_env
if "%choice%"=="7" goto open_web
if "%choice%"=="8" goto dl_installer
if "%choice%"=="0" exit /b 0
goto menu

:init_env
echo.
if exist ".env" (
  echo .env 已存在，不覆盖。需要重新生成请先自行备份并删除 .env。
) else (
  copy /y ".env.example" ".env" >nul && echo 已生成 .env
  echo 接下来请编辑 .env：至少填写一个模型服务商的 API Key
  echo   OPEN_AI_KEY / ANTHROPIC_API_KEY / GEMINI_API_KEY / DEEPSEEK_PROVIDER 等
  echo 并确认 PENTAGI_POSTGRES_PASSWORD 已改掉默认值 postgres
)
echo.
pause
goto menu

:build_img
echo.
echo ---- docker compose build（首次较慢，注意国内网络可能拉不到基础镜像）----
docker compose build
echo.
pause
goto menu

:start_up
echo.
echo ---- docker compose up -d ----
docker compose up -d
echo.
echo 启动完成后访问: https://localhost:8443 （自签证书，浏览器需确认继续）
echo.
pause
goto menu

:show_logs
echo.
echo ---- docker compose logs -f pentagi（Ctrl+C 退出）----
docker compose logs -f pentagi
goto menu

:stop_all
echo.
echo ---- docker compose down ----
docker compose down
echo.
pause
goto menu

:check_env
echo.
echo [1] docker:
docker --version 2>nul || echo    未安装 Docker Desktop
echo [2] docker compose:
docker compose version 2>nul || echo    未安装 compose 插件
echo [3] Docker 服务是否运行:
docker info --format "{{.ServerVersion}}" 2>nul || echo    Docker 引擎未运行
echo [4] .env:
if exist ".env" (
  echo    已存在
  findstr /B /C:"OPEN_AI_KEY=" /C:"ANTHROPIC_API_KEY=" /C:"GEMINI_API_KEY=" /C:"PENTAGI_POSTGRES_PASSWORD=" ".env" >nul && echo    ^(请在编辑器里检查这些键是否已填写、口令是否改过^)
) else (
  echo    不存在，请先执行菜单 [1]
)
echo [5] 端口 8443 占用:
netstat -ano | findstr ":8443" >nul && echo    已被占用 || echo    空闲
echo.
pause
goto menu

:open_web
start "" "https://localhost:8443"
goto menu

:dl_installer
start "" "https://pentagi.com/downloads/windows/amd64/installer-latest.zip"
goto menu
