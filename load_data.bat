@echo off
setlocal enabledelayedexpansion
color 0A

echo ===================================================
echo     Cargador de Datos de Prueba - Biblioteca
echo ===================================================
echo.

echo [*] Generando script de insercion CQL...

:: Usamos UUIDs fijos para que los prestamos calcen con los libros
(
echo USE biblioteca_demo;
echo.
echo // --- Libro 1 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(a0000000-0000-0000-0000-000000000001, 'LIB-001', 'Halo: The Fall of Reach', 'Eric Nylund', 'Ciencia Ficcion', 'Disponible', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-001', a0000000-0000-0000-0000-000000000001, 'Halo: The Fall of Reach', 'Eric Nylund', 'Ciencia Ficcion', 'Disponible', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 2 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(b0000000-0000-0000-0000-000000000002, 'LIB-002', 'Star Wars: Thrawn', 'Timothy Zahn', 'Ciencia Ficcion', 'Prestado', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-002', b0000000-0000-0000-0000-000000000002, 'Star Wars: Thrawn', 'Timothy Zahn', 'Ciencia Ficcion', 'Prestado', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 3 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(c0000000-0000-0000-0000-000000000003, 'LIB-003', 'Resident Evil: The Umbrella Conspiracy', 'S.D. Perry', 'Terror', 'Disponible', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-003', c0000000-0000-0000-0000-000000000003, 'Resident Evil: The Umbrella Conspiracy', 'S.D. Perry', 'Terror', 'Disponible', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 4 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(d0000000-0000-0000-0000-000000000004, 'LIB-004', 'The Hobbit', 'J.R.R. Tolkien', 'Fantasia', 'Disponible', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-004', d0000000-0000-0000-0000-000000000004, 'The Hobbit', 'J.R.R. Tolkien', 'Fantasia', 'Disponible', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 5 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(e0000000-0000-0000-0000-000000000005, 'LIB-005', '1984', 'George Orwell', 'Distopia', 'Prestado', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-005', e0000000-0000-0000-0000-000000000005, '1984', 'George Orwell', 'Distopia', 'Prestado', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 6 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(f0000000-0000-0000-0000-000000000006, 'LIB-006', 'Neuromancer', 'William Gibson', 'Ciencia Ficcion', 'Disponible', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-006', f0000000-0000-0000-0000-000000000006, 'Neuromancer', 'William Gibson', 'Ciencia Ficcion', 'Disponible', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 7 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(a1000000-0000-0000-0000-000000000007, 'LIB-007', 'El Quijote', 'Miguel de Cervantes', 'Clasico', 'Disponible', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-007', a1000000-0000-0000-0000-000000000007, 'El Quijote', 'Miguel de Cervantes', 'Clasico', 'Disponible', toTimestamp^(now^(^)^)^);
echo.
echo // --- Libro 8 ---
echo INSERT INTO libros ^(libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^(b1000000-0000-0000-0000-000000000008, 'LIB-008', 'Dune', 'Frank Herbert', 'Ciencia Ficcion', 'Prestado', toTimestamp^(now^(^)^)^);
echo INSERT INTO libro_codigos ^(codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion^) VALUES ^('LIB-008', b1000000-0000-0000-0000-000000000008, 'Dune', 'Frank Herbert', 'Ciencia Ficcion', 'Prestado', toTimestamp^(now^(^)^)^);
echo.
echo // --- Prestamos de prueba ---
echo INSERT INTO prestamos ^(libro_id, fecha_prestamo, estudiante, estado, notas^) VALUES ^(b0000000-0000-0000-0000-000000000002, toTimestamp^(now^(^)^), 'Carlos Perez', 'Activo', 'Prestamo regular'^);
echo INSERT INTO prestamos ^(libro_id, fecha_prestamo, estudiante, estado, notas^) VALUES ^(a0000000-0000-0000-0000-000000000001, '2026-05-10 10:00:00', 'Maria Gomez', 'Devuelto', 'Devuelto en buen estado'^);
echo INSERT INTO prestamos ^(libro_id, fecha_prestamo, estudiante, estado, notas^) VALUES ^(e0000000-0000-0000-0000-000000000005, '2026-05-25 14:30:00', 'Juan Rodriguez', 'Activo', 'Prestamo de 7 dias'^);
echo INSERT INTO prestamos ^(libro_id, fecha_prestamo, estudiante, estado, notas^) VALUES ^(b1000000-0000-0000-0000-000000000008, '2026-05-28 09:15:00', 'Sofia Martinez', 'Activo', 'Prestamo para lectura de verano'^);
echo INSERT INTO prestamos ^(libro_id, fecha_prestamo, estudiante, estado, notas^) VALUES ^(d0000000-0000-0000-0000-000000000004, '2026-05-15 11:00:00', 'Ana Lopez', 'Devuelto', 'Entregado en perfecto estado'^);
) > datos_prueba.cql

echo [*] Inyectando datos en Cassandra...
docker cp datos_prueba.cql cassandra-demo:/datos_prueba.cql
docker exec -i cassandra-demo cqlsh -f /datos_prueba.cql

IF !ERRORLEVEL! NEQ 0 (
    echo [!] Hubo un error al insertar los datos.
    del datos_prueba.cql
    pause
    exit /b 1
)

:: Limpieza
del datos_prueba.cql

echo [OK] Datos de prueba cargados exitosamente.
echo Ya puedes ir a la aplicacion web o a la terminal a revisarlos.
echo.
pause