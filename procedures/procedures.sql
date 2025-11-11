CREATE PROCEDURE sp_Usuario_Login
    @Email NVARCHAR(100),
    @Contrasena NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        UsuarioId,
        Email,
        NombreCompleto,
        RolId,
        Activo
    FROM
        dbo.Usuarios
    WHERE
        Email = @Email
        AND Contrasena = @Contrasena
        AND Activo = 1;
END
GO

CREATE TYPE dbo.DetalleVentaTipo AS TABLE (
    ProductoId INT,
    PrecioUnitario DECIMAL(10,2),
    Cantidad INT,
    Iva DECIMAL(10,2),
    TotalLinea DECIMAL(10,2)
);
GO


CREATE PROCEDURE sp_Venta_Registrar
    @UsuarioId INT,
    @CreadoPor NVARCHAR(100),
    @Detalles dbo.DetalleVentaTipo READONLY 
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @VentaId INT;
    DECLARE @TotalVentaCalculado DECIMAL(10,2);

    SELECT @TotalVentaCalculado = SUM(TotalLinea) FROM @Detalles;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Ventas
            (UsuarioId, FechaVenta, TotalVenta, FechaCreacion, CreadoPor)
        VALUES
            (@UsuarioId, GETDATE(), @TotalVentaCalculado, GETDATE(), @CreadoPor);

        SET @VentaId = SCOPE_IDENTITY();

        INSERT INTO dbo.DetalleVentas
            (VentaId, ProductoId, PrecioUnitario, Cantidad, Iva, TotalLinea, FechaCreacion, CreadoPor)
        SELECT
            @VentaId,
            ProductoId,
            PrecioUnitario,
            Cantidad,
            Iva,
            TotalLinea,
            GETDATE(),
            @CreadoPor
        FROM
            @Detalles;

        UPDATE p
        SET
            p.Stock = p.Stock - d.Cantidad
        FROM
            dbo.Productos p
        JOIN
            @Detalles d ON p.ProductoId = d.ProductoId;

        COMMIT TRANSACTION;

        SELECT @VentaId AS VentaIdCreada;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
    
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);

    END CATCH
END
GO

CREATE PROCEDURE sp_Productos_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Productos;
END
GO

CREATE PROCEDURE sp_Productos_Crear
    @Nombre NVARCHAR(200),
    @Precio DECIMAL(10,2),
    @Stock INT,
    @CreadoPor NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO dbo.Productos
        (Nombre, Precio, Stock, FechaCreacion, CreadoPor)
    VALUES
        (@Nombre, @Precio, @Stock, GETDATE(), @CreadoPor);
    
    SELECT SCOPE_IDENTITY() AS NuevoProductoId;
END
GO

CREATE PROCEDURE sp_Productos_ObtenerPorId
    @ProductoId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Productos WHERE ProductoId = @ProductoId;
END
GO

CREATE PROCEDURE sp_Productos_Actualizar
    @ProductoId INT,
    @Nombre NVARCHAR(200),
    @Precio DECIMAL(10,2),
    @Stock INT,
    @ModificadoPor NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE dbo.Productos
    SET
        Nombre = @Nombre,
        Precio = @Precio,
        Stock = @Stock,
        FechaModificacion = GETDATE(),
        ModificadoPor = @ModificadoPor
    WHERE
        ProductoId = @ProductoId;
END
GO

CREATE PROCEDURE sp_Reporte_ProductosMasVendidos
    @CantidadTop INT = 10 
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@CantidadTop)
        p.ProductoId,
        p.Nombre,
        SUM(dv.Cantidad) AS TotalVendido
    FROM
        dbo.DetalleVentas dv
    JOIN
        dbo.Productos p ON dv.ProductoId = p.ProductoId
    GROUP BY
        p.ProductoId, p.Nombre
    ORDER BY
        TotalVendido DESC;
END
GO

CREATE PROCEDURE sp_Reporte_VentasPorFechas
    @FechaInicio DATE,
    @FechaFin DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FechaFinCorregida DATETIME = DATEADD(DAY, 1, CAST(@FechaFin AS DATETIME));

    SELECT
        v.VentaId,
        v.FechaVenta,
        u.NombreCompleto,
        u.Email AS EmailUsuario,
        v.TotalVenta
    FROM
        dbo.Ventas v
    JOIN
        dbo.Usuarios u ON v.UsuarioId = u.UsuarioId
    WHERE
        v.FechaVenta >= @FechaInicio 
        AND v.FechaVenta < @FechaFinCorregida
    ORDER BY
        v.FechaVenta DESC;
END
GO



CREATE PROCEDURE sp_Usuarios_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Usuarios;
END
GO

CREATE PROCEDURE sp_Usuarios_ObtenerPorId
    @UsuarioId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Usuarios WHERE UsuarioId = @UsuarioId;
END
GO

CREATE PROCEDURE sp_Usuarios_Crear
    @Email NVARCHAR(100),
    @Contrasena NVARCHAR(200),
    @NombreCompleto NVARCHAR(500),
    @RolId INT,
    @Activo BIT,
    @CreadoPor NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO dbo.Usuarios
        (Email, Contrasena, NombreCompleto, RolId, Activo, FechaCreacion, CreadoPor)
    VALUES
        (@Email, @Contrasena, @NombreCompleto, @RolId, @Activo, GETDATE(), @CreadoPor);
    
    SELECT SCOPE_IDENTITY() AS NuevoUsuarioId;
END
GO

CREATE PROCEDURE sp_Usuarios_Actualizar
    @UsuarioId INT,
    @Email NVARCHAR(100),
    @NombreCompleto NVARCHAR(500),
    @RolId INT,
    @Activo BIT,
    @ModificadoPor NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE dbo.Usuarios
    SET
        Email = @Email,
        NombreCompleto = @NombreCompleto,
        RolId = @RolId,
        Activo = @Activo,
        FechaModificacion = GETDATE(),
        ModificadoPor = @ModificadoPor
    WHERE
        UsuarioId = @UsuarioId;
END
GO

CREATE PROCEDURE sp_Usuarios_Eliminar
    @UsuarioId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DELETE FROM dbo.Usuarios
    WHERE UsuarioId = @UsuarioId;
END
GO

CREATE PROCEDURE sp_Usuario_ObtenerPorEmail
    @Email NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        UsuarioId,
        Email,
        Contrasena,
        NombreCompleto,
        RolId,
        Activo
    FROM
        dbo.Usuarios
    WHERE
        Email = @Email AND Activo = 1;
END
GO