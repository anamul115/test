@echo off
setlocal enabledelayedexpansion

echo [1/8] Installing dependencies...
call npm ci
if errorlevel 1 goto :error

echo [2/8] Generating minified assets...
call npm run minify:css
if errorlevel 1 goto :error
call npm run minify:js
if errorlevel 1 goto :error

echo [3/8] Generating sitemap...
call node scripts/generate-sitemap.js
if errorlevel 1 goto :error

echo [4/8] Initializing database and seeds...
call npm run seed
if errorlevel 1 goto :error

echo [5/8] Restarting PM2 process...
call pm2 describe an-it-solution >nul 2>&1
if errorlevel 1 (
  call pm2 start ecosystem.config.js
) else (
  call pm2 restart an-it-solution
)
if errorlevel 1 goto :error

echo [6/8] Saving PM2 process list...
call pm2 save
if errorlevel 1 goto :error

echo [7/8] Enabling PM2 startup on Windows...
call pm2-startup install

echo [8/8] Deployment complete.
goto :eof

:error
echo Deployment failed. Check logs above.
exit /b 1
