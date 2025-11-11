CREATE TABLE dbo.RolesUsuario(
	RolId INT IDENTITY(1,1) PRIMARY KEY,
	NombreRol NVARCHAR(50) NOT NULL UNIQUE,
	DescripcionRol NVARCHAR(200) NULL,
	FechaCreacion DATETIME DEFAULT GETDATE(),
	CreadoPor NVARCHAR(100),
	FechaModificacion DATETIME,
	ModificadoPor NVARCHAR(100)
);
GO

CREATE TABLE dbo.Usuarios(
	UsuarioId INT IDENTITY(1,1) PRIMARY KEY,
	Email NVARCHAR(100) NOT NULL UNIQUE,
	Contrasena NVARCHAR(200) NOT NULL,
	NombreCompleto NVARCHAR(500),
	RolId INT NOT NULL,
	Activo BIT DEFAULT 1, -- 0 (inactivo) 1 (activo)
	FechaCreacion DATETIME DEFAULT GETDATE(),
	CreadoPor NVARCHAR(100),
	FechaModificacion DATETIME,
	ModificadoPor NVARCHAR(100)
);
GO

CREATE TABLE dbo.Productos(
	ProductoId INT IDENTITY(1,1) PRIMARY KEY,
	Nombre NVARCHAR(200) NOT NULL,
	Precio DECIMAL(10,2) NOT NULL,
	Stock INT NOT NULL DEFAULT 0,
	FechaCreacion DATETIME DEFAULT GETDATE(),
	CreadoPor NVARCHAR(100),
	FechaModificacion DATETIME,
	ModificadoPor NVARCHAR(100)
);
GO

CREATE TABLE dbo.Ventas(
	VentaId INT IDENTITY(1,1) PRIMARY KEY,
	UsuarioId INT NOT NULL,
	FechaVenta DATETIME DEFAULT GETDATE(),
	TotalVenta DECIMAL(10,2) NOT NULL,
	FechaCreacion DATETIME DEFAULT GETDATE(),
	CreadoPor NVARCHAR(100),
	FechaModificacion DATETIME,
	ModificadoPor NVARCHAR(100)
);
GO

CREATE TABLE dbo.DetalleVentas(
	DetalleVentaId INT IDENTITY(1,1) PRIMARY KEY,
	VentaId INT NOT NULL, 
	ProductoId INT NOT NULL, 
	PrecioUnitario DECIMAL(10,2) NOT NULL,
	Cantidad INT NOT NULL,
	Iva DECIMAL(10,2) NOT NULL DEFAULT 0,
	TotalLinea DECIMAL(10,2) NOT NULL,
	FechaCreacion DATETIME DEFAULT GETDATE(),
	CreadoPor NVARCHAR(100)
);
GO
	
-- FK: Usuarios.RolId -> RolesUsuario.RolId
ALTER TABLE dbo.Usuarios
ADD CONSTRAINT FK_Usuarios_RolesUsuario
FOREIGN KEY (RolId) REFERENCES dbo.RolesUsuario(RolId)
ON DELETE NO ACTION
ON UPDATE NO ACTION;
GO

-- FK: Ventas.UsuarioId -> Usuarios.UsuarioId
ALTER TABLE dbo.Ventas
ADD CONSTRAINT FK_Ventas_Usuarios
FOREIGN KEY (UsuarioId) REFERENCES dbo.Usuarios(UsuarioId)
ON DELETE NO ACTION
ON UPDATE NO ACTION;
GO

-- FK: DetalleVentas.VentaId -> Ventas.VentaId (con borrado en cascada)
ALTER TABLE dbo.DetalleVentas
ADD CONSTRAINT FK_DetalleVentas_Ventas
FOREIGN KEY (VentaId) REFERENCES dbo.Ventas(VentaId)
ON DELETE CASCADE
ON UPDATE NO ACTION;
GO

-- FK: DetalleVentas.ProductoId -> Productos.ProductoId
ALTER TABLE dbo.DetalleVentas
ADD CONSTRAINT FK_DetalleVentas_Productos
FOREIGN KEY (ProductoId) REFERENCES dbo.Productos(ProductoId)
ON DELETE NO ACTION
ON UPDATE NO ACTION;
GO

CREATE NONCLUSTERED INDEX IX_Usuarios_RolId
ON dbo.Usuarios(RolId);
GO

CREATE NONCLUSTERED INDEX IX_Usuarios_NombreCompleto
ON dbo.Usuarios(NombreCompleto);
GO

CREATE NONCLUSTERED INDEX IX_Productos_Nombre
ON dbo.Productos(Nombre);
GO

CREATE NONCLUSTERED INDEX IX_Productos_Precio
ON dbo.Productos(Precio);
GO

CREATE NONCLUSTERED INDEX IX_Ventas_UsuarioId
ON dbo.Ventas(UsuarioId);
GO

CREATE NONCLUSTERED INDEX IX_Ventas_FechaVenta
ON dbo.Ventas(FechaVenta DESC);
GO

CREATE NONCLUSTERED INDEX IX_DetalleVentas_VentaId
ON dbo.DetalleVentas(VentaId);
GO

CREATE NONCLUSTERED INDEX IX_DetalleVentas_ProductoId
ON dbo.DetalleVentas(ProductoId);
GO