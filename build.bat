@echo off
setlocal enabledelayedexpansion
pushd "%~dp0"

set "MSBUILD_EXE="
where msbuild >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "MSBUILD_EXE=msbuild"
) else (
    set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
    if exist "!VSWHERE!" (
        for /f "usebackq tokens=*" %%i in (`"!VSWHERE!" -latest -products * -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe`) do (
            set "MSBUILD_EXE=%%i"
        )
    )
)

if "!MSBUILD_EXE!"=="" (
    echo [!] MSBuild not found. Install Visual Studio Build Tools or run from a Developer Command Prompt.
    popd
    exit /b 1
)

echo [*] Building Bin2C...
"!MSBUILD_EXE!" Source\Utils\Bin2C\Bin2C.vcxproj /m /p:Configuration=Release /p:Platform=x64 /p:PlatformToolset=v145 /v:minimal
if %ERRORLEVEL% NEQ 0 (
    echo [!] Bin2C build failed!
    set "RC=%ERRORLEVEL%"
    popd
    exit /b !RC!
)

echo [*] Generating embedded provider database...
Source\Utils\Bin2C\output\x64\Release\Bin2C.exe -i Source\Tanikaze\data\kdu.db -oh Source\Tanikaze\kdu_db_data.h -oc Source\Tanikaze\kdu_db_data.c -a g_KduDbData -s g_KduDbSize
if %ERRORLEVEL% NEQ 0 (
    echo [!] Database generation failed!
    set "RC=%ERRORLEVEL%"
    popd
    exit /b !RC!
)

echo [*] Building KDU static libraries...
"!MSBUILD_EXE!" Source\KDU.sln /m /p:Configuration=Release /p:Platform=x64 /t:Build /p:PlatformToolset=v145 /v:minimal
if %ERRORLEVEL% NEQ 0 (
    echo [!] KDU build failed!
    set "RC=%ERRORLEVEL%"
    popd
    exit /b !RC!
)

if not exist bin\include\Shared mkdir bin\include\Shared
if not exist bin\lib mkdir bin\lib

copy /Y Source\Hamakaze\output\x64\Release\Hamakaze.lib bin\lib\ > nul
copy /Y Source\Taigei\output\x64\Release\Taigei.lib bin\lib\ > nul
copy /Y Source\Tanikaze\output\x64\Release\Tanikaze.lib bin\lib\ > nul

copy /Y Source\Hamakaze\hamakaze.h bin\include\ > nul
copy /Y Source\Taigei\taigei.h bin\include\ > nul
copy /Y Source\Tanikaze\tanikaze.h bin\include\ > nul
copy /Y Source\Shared\kdulog.h bin\include\Shared\ > nul
copy /Y Source\Shared\kdubase.h bin\include\Shared\ > nul

echo.
echo ========================================================
echo Build complete.
echo Output headers placed in: bin\include
echo Output libraries placed in: bin\lib
echo ========================================================
popd
exit /b 0
