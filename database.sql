IF NOT EXISTS (
    SELECT name 
    FROM sys.databases 
    WHERE name = N'Compras_BC_DB'
)
BEGIN
    PRINT 'Creando base de datos...';
    CREATE DATABASE [Compras_BC_DB];
    PRINT 'Base de datos creada correctamente.';
END
ELSE
BEGIN
    PRINT 'La base de datos ya existe.';
END
GO

USE [Compras_BC_DB]
GO