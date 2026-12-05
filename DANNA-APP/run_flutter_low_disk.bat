@echo off
setlocal
set "GRADLE_USER_HOME=E:\Gradle"
set "TEMP=E:\Temp"
set "TMP=E:\Temp"
set "GRADLE_OPTS=-Xmx1024m -XX:MaxMetaspaceSize=384m -Dfile.encoding=UTF-8"
if not exist "E:\Gradle" mkdir "E:\Gradle"
if not exist "E:\Temp" mkdir "E:\Temp"
echo Starting Flutter without a clean/pub step (keeps the Gradle and Kotlin build cache).
call flutter run --no-pub %*
endlocal
