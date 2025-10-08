@echo off
:: =======================================================
::   Git Branch Cleanup Script
::   Deletes all local branches except the ones you keep
::   Author: Raja Mydheen
:: =======================================================

:: === CONFIGURATION ===
set "REPO_PATH=C:\Working Folder\UserMgmt"
set "KEEP_BRANCHES=dev 25.3-HF"   :: space-separated list of branches to keep

echo =======================================================
echo Cleaning up unused Git branches
echo Repository: %REPO_PATH%
echo Branches to keep: %KEEP_BRANCHES%
echo =======================================================
echo.

:: Change directory to repo
cd /d "%REPO_PATH%" || (
    echo ERROR: Repository path not found!
    pause
    exit /b
)

:: Ensure git is available
git --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git is not installed or not in PATH.
    pause
    exit /b
)

:: Fetch and prune remote branches
echo Fetching and pruning remotes...
git fetch --prune >nul 2>&1

:: Loop through local branches
for /f "tokens=*" %%b in ('git branch --format="%%(refname:short)"') do (
    call :CheckAndDelete "%%b"
)

echo.
echo ✅ Cleanup complete!
pause
exit /b

:CheckAndDelete
setlocal enabledelayedexpansion
set "BRANCH=%~1"

:: Skip current branch
for /f "tokens=*" %%c in ('git branch --show-current') do (
    if /I "!BRANCH!"=="%%c" (
        echo Skipping current branch: !BRANCH!
        endlocal
        exit /b
    )
)

:: Check if branch is in KEEP list
set "KEEP=0"
for %%k in (%KEEP_BRANCHES%) do (
    if /I "!BRANCH!"=="%%k" set "KEEP=1"
)

if "!KEEP!"=="1" (
    echo Keeping branch: !BRANCH!
) else (
    echo Deleting branch: !BRANCH!
    git branch -D "!BRANCH!" >nul 2>&1
    if errorlevel 1 (
        echo ⚠️  Failed to delete branch: !BRANCH!
    )
)

endlocal
exit /b
