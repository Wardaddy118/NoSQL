@echo off
setlocal enabledelayedexpansion

:: =====================================================
:: VERIFICAR QUE EL SCRIPT CORRE COMO ADMINISTRADOR
:: =====================================================
net session >nul 2>&1
IF !ERRORLEVEL! NEQ 0 (
    echo.
    echo [!] Este script debe ejecutarse como Administrador.
    echo [!] Haz clic derecho en el archivo y selecciona "Ejecutar como administrador".
    echo.
    pause
    exit /b 1
)

:: =====================================================
:: 0. FIX AUTOMATICO: Permisos de Docker Desktop
:: =====================================================
echo [*] Verificando permisos de sistema para Docker...

IF EXIST "C:\ProgramData\DockerDesktop" (
    takeown /F "C:\ProgramData\DockerDesktop" /A /R /D Y >nul 2>nul
    icacls "C:\ProgramData\DockerDesktop" /setowner "Administrators" /T /C /Q >nul 2>nul
    icacls "C:\ProgramData\DockerDesktop" /grant "Administrators":(OI)(CI)F /T /C /Q >nul 2>nul
    echo [OK] Permisos de DockerDesktop corregidos.
)

:: =====================================================
:: 1. Verificacion de requisitos (Docker y .NET)
:: =====================================================
echo [*] Verificando Docker...
docker --version >nul 2>&1
IF !ERRORLEVEL! NEQ 0 (
    echo [!] Docker no esta instalado o no responde. Por favor instalalo.
    pause
    exit /b 1
)
echo [OK] Docker encontrado.

echo [*] Verificando Docker Engine...
docker info >nul 2>&1
IF !ERRORLEVEL! NEQ 0 (
    echo [*] Docker Engine no esta activo, intentando iniciar Docker Desktop...

    IF EXIST "C:\Program Files\Docker\Docker\Docker Desktop.exe" (
        start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    ) ELSE IF EXIST "%LOCALAPPDATA%\Programs\Docker\Docker\Docker Desktop.exe" (
        start "" "%LOCALAPPDATA%\Programs\Docker\Docker\Docker Desktop.exe"
    ) ELSE (
        echo [!] No se encontro Docker Desktop en rutas conocidas.
        echo [!] Abralo manualmente y vuelva a ejecutar este script.
        pause
        exit /b 1
    )

    echo [*] Esperando que Docker Engine arranque ^(hasta 60 segundos^)...
    set DOCKER_INTENTOS=0
    :WAIT_DOCKER
    timeout /t 5 /nobreak >nul
    docker info >nul 2>&1
    IF !ERRORLEVEL! EQU 0 goto DOCKER_LISTO
    set /a DOCKER_INTENTOS+=1
    IF !DOCKER_INTENTOS! GEQ 12 (
        echo.
        echo [!] Docker Desktop no respondio a tiempo.
        echo [!] Espere a que el icono de la ballena en la barra de tareas este verde y vuelva a ejecutar.
        pause
        exit /b 1
    )
    echo     Esperando... ^(!DOCKER_INTENTOS!/12^)
    goto WAIT_DOCKER
    :DOCKER_LISTO
)
echo [OK] Docker Engine operativo.
echo.

:: =====================================================
:: 2. Verificar .NET SDK
:: =====================================================
WHERE dotnet >nul 2>nul
IF !ERRORLEVEL! NEQ 0 (
    echo [!] .NET SDK no esta instalado.
    echo [!] Descarguelo desde: https://dotnet.microsoft.com/download
    pause
    exit /b 1
)
echo [OK] .NET SDK encontrado.
echo.

:: =====================================================
:: 3. Verificar puerto 9042
:: =====================================================
echo [*] Verificando disponibilidad del puerto 9042...
netstat -an | find "9042" | find "LISTENING" >nul 2>nul
IF !ERRORLEVEL! EQU 0 (
    echo [!] El puerto 9042 ya esta en uso por otro proceso.
    echo [!] Cierre cualquier instancia previa de Cassandra o libere el puerto e intente de nuevo.
    pause
    exit /b 1
)
echo [OK] Puerto 9042 disponible.
echo.

:: =====================================================
:: 4. Iniciar Cassandra
:: =====================================================
echo [*] Verificando contenedor Cassandra...

docker inspect cassandra-demo >nul 2>nul
IF !ERRORLEVEL! EQU 0 (
    echo [*] Contenedor existente encontrado, iniciando...
    docker start cassandra-demo >nul
) ELSE (
    echo [*] Creando contenedor Cassandra...
    docker run -d ^
        --name cassandra-demo ^
        -p 9042:9042 ^
        cassandra:4.0

    IF !ERRORLEVEL! NEQ 0 (
        echo [!] Error creando el contenedor Cassandra.
        pause
        exit /b 1
    )
)
echo [OK] Contenedor iniciado.
echo.

:: =====================================================
:: 5. Esperar Cassandra (con timeout de 3 minutos)
:: =====================================================
echo [*] Esperando que Cassandra este lista (puede tardar hasta 3 minutos)...

set INTENTOS=0
set MAX_INTENTOS=36

:WAIT_CASSANDRA
docker exec cassandra-demo cqlsh -e "DESCRIBE KEYSPACES" >nul 2>nul
IF !ERRORLEVEL! EQU 0 goto CASSANDRA_LISTA

set /a INTENTOS+=1
IF !INTENTOS! GEQ !MAX_INTENTOS! (
    echo.
    echo [!] Cassandra no respondio despues de 3 minutos.
    echo [!] Revise que el contenedor este corriendo con: docker logs cassandra-demo
    pause
    exit /b 1
)

set /a PROGRESO=INTENTOS*100/MAX_INTENTOS
echo     Intento !INTENTOS!/!MAX_INTENTOS! (!PROGRESO!%%)...
timeout /t 5 /nobreak >nul
goto WAIT_CASSANDRA

:CASSANDRA_LISTA
echo [OK] Cassandra lista.
echo.

:: =====================================================
:: 6. Crear estructura BD
:: =====================================================
echo [*] Generando script CQL...

(
echo CREATE KEYSPACE IF NOT EXISTS biblioteca_demo WITH replication = {'class':'SimpleStrategy','replication_factor':1};
echo USE biblioteca_demo;
echo.
echo CREATE TABLE IF NOT EXISTS libros ^(
echo     libro_id uuid PRIMARY KEY,
echo     codigo text,
echo     titulo text,
echo     autor text,
echo     categoria text,
echo     estado text,
echo     fecha_creacion timestamp
echo ^);
echo.
echo CREATE TABLE IF NOT EXISTS libro_codigos ^(
echo     codigo text PRIMARY KEY,
echo     libro_id uuid,
echo     titulo text,
echo     autor text,
echo     categoria text,
echo     estado text,
echo     fecha_creacion timestamp
echo ^);
echo.
echo CREATE TABLE IF NOT EXISTS prestamos ^(
echo     libro_id uuid,
echo     fecha_prestamo timestamp,
echo     estudiante text,
echo     estado text,
echo     notas text,
echo     PRIMARY KEY ^(libro_id, fecha_prestamo^)
echo ^) WITH CLUSTERING ORDER BY ^(fecha_prestamo DESC^);
) > init_db.cql

echo [*] Copiando script al contenedor...
docker cp init_db.cql cassandra-demo:/init_db.cql
IF !ERRORLEVEL! NEQ 0 (
    echo [!] Error copiando script al contenedor.
    del init_db.cql
    pause
    exit /b 1
)

echo [*] Ejecutando script...
docker exec -i cassandra-demo cqlsh -f /init_db.cql
IF !ERRORLEVEL! NEQ 0 (
    echo [!] Error configurando Cassandra.
    del init_db.cql
    pause
    exit /b 1
)

del init_db.cql
echo [OK] Base de datos configurada.
echo.

:: =====================================================
:: 7. Cargar datos de prueba
:: =====================================================
echo [*] Cargando datos de prueba...

cd /d "%~dp0"
IF EXIST "load_data.bat" (
    call load_data.bat
    IF !ERRORLEVEL! NEQ 0 (
        echo [!] Error cargando datos de prueba.
        pause
        exit /b 1
    )
) ELSE (
    echo [!] No se encontro load_data.bat, saltando carga de datos.
)
echo.

:: =====================================================
:: 8. Ejecutar aplicacion ASP.NET
:: =====================================================
echo [*] Buscando el proyecto ASP.NET...

cd /d "%~dp0"

set "PROYECTO_DIR="

IF EXIST "*.csproj" (
    set "PROYECTO_DIR=%~dp0"
    echo [*] Proyecto encontrado en la carpeta actual.
) ELSE (
    FOR /D %%d IN (*) DO (
        IF EXIST "%%d\*.csproj" (
            IF NOT DEFINED PROYECTO_DIR (
                set "PROYECTO_DIR=%~dp0%%d"
                echo [*] Proyecto encontrado en la carpeta: %%d
            )
        )
    )
)

IF NOT DEFINED PROYECTO_DIR (
    echo [!] No se encontro ningun archivo .csproj del proyecto ASP.NET.
    echo [!] Asegurese de que este script este junto a los archivos del proyecto.
    pause
    exit /b 1
)

cd /d "!PROYECTO_DIR!"

echo [*] Restaurando dependencias...
dotnet restore
IF !ERRORLEVEL! NEQ 0 (
    echo [!] Error durante restore.
    pause
    exit /b 1
)

echo [*] Compilando el proyecto...
dotnet build
IF !ERRORLEVEL! NEQ 0 (
    echo [!] Error de compilacion.
    pause
    exit /b 1
)

echo.
echo [OK] Todo listo.
echo [*] Levantando la aplicacion web...
echo.

dotnet run

pause
