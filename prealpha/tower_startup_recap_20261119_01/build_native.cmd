@echo off
setlocal
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul
if errorlevel 1 exit /b 1
set "SDK=%~dp0..\..\research\framework_pr63_01\codeware\vendor\RED4ext.SDK"
set "LZ=%~dp0work\lz4\lib"
if not exist "%~dp0work\native-build" mkdir "%~dp0work\native-build"
pushd "%~dp0work\native-build"
cl /nologo /O2 /MT /c "%LZ%\lz4.c" /Fo:lz4.obj
if errorlevel 1 exit /b 1
cl /nologo /std:c++20 /O2 /EHsc /MT /W4 /I"%LZ%" "%~dp0CheckSave.cpp" lz4.obj /Fe:CheckSave.exe
if errorlevel 1 exit /b 1
cl /nologo /std:c++20 /O2 /EHsc /MT /LD /DNOMINMAX /I"%LZ%" /I"%SDK%\include" /I"%SDK%\vendor\D3D12MemAlloc" "%~dp0Plugin.cpp" lz4.obj shell32.lib ole32.lib user32.lib /Fe:PTFR_StartupRecap.dll
if errorlevel 1 exit /b 1
popd
