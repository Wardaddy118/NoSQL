@echo off
setlocal enabledelayedexpansion

:: =====================================================
:: 0. FIX AUTOMATICO: Permisos de Docker Desktop
:: =====================================================
echo [*] Verificando permisos de sistema para Docker...

IF EXIST "C:\ProgramData\DockerDesktop" (
    :: Toma la propiedad de la carpeta para el grupo Administradores
    takeown /F "C:\ProgramData\DockerDesktop" /A /R /D Y >nul 2>nul
    
    :: Asigna Control Total al grupo Administradores
    icacls "C:\ProgramData\DockerDesktop" /setowner "Administrators" /T /C /Q >nul 2>nul
    icacls "C:\ProgramData\DockerDesktop" /grant "Administrators":(OI)(CI)F /T /C /Q >nul 2>nul
    
    echo [OK] Permisos de DockerDesktop corregidos.
)

:: =====================================================
:: 1. Verificacion de requisitos (Docker y .NET)
:: =====================================================
echo [*] Verificando Docker...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Docker no esta instalado o no responde. Por favor instalalo.
    pause
    exit /b 1
)
echo [OK] Docker encontrado.

:: Verificar Docker Engine

docker info >nul 2>nul

IF %ERRORLEVEL% NEQ 0 (
    echo.
    echo [!] Docker Desktop esta instalado pero Docker Engine no esta iniciado.
    echo [!] Abra Docker Desktop y espere a que termine de cargar.
    pause
    exit /b 1
)

echo [OK] Docker Engine operativo.
echo.

:: =====================================================
:: 2. Verificar .NET SDK
:: =====================================================

WHERE dotnet >nul 2>nul

IF %ERRORLEVEL% NEQ 0 (
    echo [!] .NET SDK no esta instalado.
    echo [!] Descarguelo desde:
    echo https://dotnet.microsoft.com/download
    pause
    exit /b 1
)

echo [OK] .NET SDK encontrado.
echo.

:: =====================================================
:: 3. Iniciar Cassandra
:: =====================================================

echo [*] Verificando contenedor Cassandra...

docker inspect cassandra-demo >nul 2>nul

IF %ERRORLEVEL% EQU 0 (
    echo [*] Contenedor existente encontrado.
    docker start cassandra-demo >nul
) ELSE (
    echo [*] Creando contenedor Cassandra...

    docker run -d ^
        --name cassandra-demo ^
        -p 9042:9042 ^
        cassandra:4.0

    :: AQUI ESTA EL CAMBIO (usar ! en lugar de %)
    IF !ERRORLEVEL! NEQ 0 (
        echo [!] Error creando el contenedor Cassandra.
        pause
        exit /b 1
    )
)

echo [OK] Contenedor iniciado.
echo.

:: =====================================================
:: 4. Esperar Cassandra
:: =====================================================

echo [*] Esperando que Cassandra este lista...

:WAIT_CASSANDRA

docker exec cassandra-demo cqlsh -e "DESCRIBE KEYSPACES" >nul 2>nul

IF %ERRORLEVEL% NEQ 0 (
    timeout /t 5 /nobreak >nul
    goto WAIT_CASSANDRA
)

echo [OK] Cassandra lista.
echo.

:: =====================================================
:: 5. Crear estructura BD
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
:: 6. Ejecutar aplicacion ASP.NET
:: =====================================================

echo [*] Buscando el proyecto ASP.NET...

:: Primero, nos ubicamos donde esta el archivo .bat
cd /d "%~dp0"

:: Validar si el proyecto esta en esta misma carpeta
IF EXIST "*.csproj" (
    echo [*] Proyecto encontrado en la carpeta actual.
) ELSE (
    :: Si no esta aqui, buscamos en las subcarpetas
    set "ENCONTRADO=0"
    FOR /D %%d IN (*) DO (
        IF EXIST "%%d\*.csproj" (
            cd /d "%%d"
            set "ENCONTRADO=1"
            echo [*] Proyecto encontrado en la carpeta: %%d
            goto :RESTORE_PROJECT
        )
    )
    
    :: Si despues de buscar no hay nada, tiramos error
    IF "!ENCONTRADO!"=="0" (
        echo [!] No se encontro ningun archivo .csproj del proyecto ASP.NET.
        echo [!] Asegurese de que este script este junto a los archivos del proyecto.
        pause
        exit /b 1
    )
)

:RESTORE_PROJECT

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