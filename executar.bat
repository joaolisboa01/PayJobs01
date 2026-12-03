@echo off
title PayJobs
setlocal

rem ==================== CONFIGURE AQUI ====================
rem Usuario e senha do MySQL (a senha fica entre o = e a ultima aspas)
set "DB_USER=root"
set "DB_PASSWORD=12345678"
rem ========================================================

echo.
echo === PayJobs ===
echo.

cd /d "%~dp0backend"
if errorlevel 1 (
  echo ERRO: a pasta "backend" nao foi encontrada ao lado deste arquivo.
  goto fim
)

echo [1/4] Java instalado:
java -version >nul 2>&1
if errorlevel 1 (
  echo ERRO: Java nao encontrado. Instale o JDK 17 ou superior.
  goto fim
)
java -version

echo.
echo [2/4] Maven instalado:
call mvn -version >nul 2>&1
if errorlevel 1 (
  echo ERRO: Maven nao encontrado no PATH, ou o JAVA_HOME esta incorreto. Veja o README.
  goto fim
)
echo OK

echo.
echo [3/4] Arquivos do projeto:
if not exist "pom.xml" (
  echo ERRO: backend\pom.xml nao encontrado. O arquivo precisa se chamar exatamente pom.xml.
  goto fim
)
if not exist "dados\pom.xml" (
  echo ERRO: backend\dados\pom.xml nao encontrado.
  goto fim
)
if not exist "api\pom.xml" (
  echo ERRO: backend\api\pom.xml nao encontrado.
  goto fim
)
if not exist "dados\src\main\java\br\payjobs\dados\SolicitacaoDao.java" (
  echo ERRO: os arquivos .java de "dados" devem ficar em dados\src\main\java\br\payjobs\dados\
  goto fim
)
if not exist "api\src\main\java\br\payjobs\api\Aplicacao.java" (
  echo ERRO: os arquivos .java de "api" devem ficar em api\src\main\java\br\payjobs\api\
  goto fim
)
if not exist "..\frontend\index.html" (
  echo ERRO: frontend\index.html nao encontrado.
  goto fim
)
echo OK

echo.
echo [4/4] Iniciando. Quando aparecer "Started Aplicacao", abra http://localhost:8080
echo (a primeira vez baixa bibliotecas e pode demorar alguns minutos)
echo Para parar: Ctrl + C
echo.
call mvn -pl api -am spring-boot:run

echo.
echo O sistema foi encerrado. Se houve erro, leia as mensagens acima.

:fim
echo.
pause
endlocal
