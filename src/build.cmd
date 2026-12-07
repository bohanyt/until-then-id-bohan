@echo off
rem Membangun PemasangUntilThenID.exe dari src\Pemasang.cs dengan kompiler C# bawaan Windows
rem (.NET Framework 4, ada di setiap Windows 10/11). Tidak perlu memasang apa pun.
setlocal
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" echo csc.exe tidak ketemu & exit /b 1
"%CSC%" /nologo /target:winexe /platform:anycpu /optimize+ /warn:4 /win32manifest:"%~dp0app.manifest" /r:System.Windows.Forms.dll /r:System.Drawing.dll /out:"%~dp0..\PemasangUntilThenID.exe" "%~dp0Pemasang.cs"
exit /b %errorlevel%
