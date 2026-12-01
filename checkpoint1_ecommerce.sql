-- ============================================================================
-- CHECKPOINT 1: ESQUEMA RELACIONAL Y DATOS INICIALES DEL PROYECTO
-- Tema: Sistema de E-commerce (Tienda Online de Tecnología y Periféricos)
-- Motor: PostgreSQL 17+
-- ============================================================================

-- NOTA SOBRE LA BASE DE DATOS:
-- En PostgreSQL, CREATE DATABASE debe ejecutarse de forma independiente antes
-- de correr el resto del script. Si aún no creaste la base de datos, ejecuta
-- únicamente la siguiente línea (quitando los dos guiones iniciales) o créala
-- desde el menú gráfico de pgAdmin 4 con el nombre: proyecto_ecommerce
--
-- CREATE DATABASE proyecto_ecommerce;

-- ============================================================================
-- SECCIÓN 1: DDL (DATA DEFINITION LANGUAGE) - ESTRUCTURA Y RESTRICCIONES
-- ============================================================================

-- Limpieza preventiva para garantizar que el script sea 100% autoejecutable
DROP TABLE IF EXISTS detalle_pedidos, pedidos, productos, usuarios CASCADE;

-- 1. Tabla Padre: usuarios
-- Almacena los clientes registrados en la plataforma de e-commerce.
CREATE TABLE usuarios (
    usuario_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
        CONSTRAINT chk_usuario_email CHECK (email LIKE '%@%.%'),
    telefono VARCHAR(30),
    ciudad VARCHAR(80) NOT NULL,
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabla Padre: productos
-- Almacena el catálogo de productos disponibles para la venta.
CREATE TABLE productos (
    producto_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    categoria VARCHAR(60) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL
        CONSTRAINT chk_producto_precio CHECK (precio > 0),
    stock INT NOT NULL DEFAULT 0
        CONSTRAINT chk_producto_stock CHECK (stock >= 0),
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- 3. Tabla Hija: pedidos
-- Registra cada orden de compra realizada por un usuario (Relación 1:N con usuarios).
CREATE TABLE pedidos (
    pedido_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id INT NOT NULL,
    fecha_pedido TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(30) NOT NULL DEFAULT 'Pendiente'
        CONSTRAINT chk_pedido_estado CHECK (estado IN ('Pendiente', 'Pagado', 'Enviado', 'Entregado', 'Cancelado')),
    total DECIMAL(12, 2) NOT NULL
        CONSTRAINT chk_pedido_total CHECK (total >= 0),
    CONSTRAINT fk_pedidos_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(usuario_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 4. Tabla Intermedia / Detalle: detalle_pedidos
-- Desglosa qué productos y cantidades componen cada pedido (Relación N:M).
CREATE TABLE detalle_pedidos (
    detalle_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL
        CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL
        CONSTRAINT chk_detalle_precio CHECK (precio_unitario > 0),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES pedidos(pedido_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (producto_id)
        REFERENCES productos(producto_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- ============================================================================
-- SECCIÓN 2: DML (DATA MANIPULATION LANGUAGE) - INSERCIÓN DE DATOS DE PRUEBA
-- ============================================================================

-- Inserción de 5 registros en la tabla usuarios (IDs generados: 1 al 5)
INSERT INTO usuarios (nombre, apellido, email, telefono, ciudad) VALUES
    ('Lucía', 'Fernández', 'lucia.fernandez@email.com', '+54 11 4521-8890', 'Buenos Aires'),
    ('Mateo', 'Gómez', 'mateo.gomez@email.com', '+54 351 612-3344', 'Córdoba'),
    ('Sofía', 'Rodríguez', 'sofia.rodriguez@email.com', '+54 341 598-7712', 'Rosario'),
    ('Julián', 'Pérez', 'julian.perez@email.com', '+54 261 489-1102', 'Mendoza'),
    ('Valentina', 'Sosa', 'valentina.sosa@email.com', '+54 223 514-9087', 'Mar del Plata');

-- Inserción de 5 registros en la tabla productos (IDs generados: 1 al 5)
INSERT INTO productos (nombre, categoria, precio, stock) VALUES
    ('Teclado Mecánico RGB Switch Red', 'Periféricos', 85000.00, 25),
    ('Mouse Inalámbrico Gamer Pro', 'Periféricos', 45000.00, 40),
    ('Auriculares Surround 7.1 USB', 'Audio', 62000.00, 18),
    ('Monitor Curvo 27 Pulgadas 165Hz', 'Monitores', 320000.00, 10),
    ('Pad Mouse XL Antideslizante', 'Accesorios', 18000.00, 50);

-- Inserción de 5 registros en la tabla pedidos (IDs generados: 1 al 5)
-- Los totales coinciden exactamente con la suma de sus ítems en detalle_pedidos.
INSERT INTO pedidos (usuario_id, fecha_pedido, estado, total) VALUES
    (1, '2026-11-10 14:30:00', 'Entregado', 130000.00),
    (2, '2026-11-12 10:15:00', 'Enviado', 320000.00),
    (3, '2026-11-15 18:45:00', 'Pagado', 142000.00),
    (1, '2026-11-20 09:20:00', 'Entregado', 36000.00),
    (4, '2026-11-28 21:05:00', 'Pendiente', 45000.00);

-- Inserción de 7 registros en la tabla detalle_pedidos (IDs generados: 1 al 7)
INSERT INTO detalle_pedidos (pedido_id, producto_id, cantidad, precio_unitario) VALUES
    (1, 1, 1, 85000.00),   -- Pedido 1: 1 Teclado Mecánico ($85.000)
    (1, 2, 1, 45000.00),   -- Pedido 1: 1 Mouse Inalámbrico ($45.000) -> Total: $130.000
    (2, 4, 1, 320000.00),  -- Pedido 2: 1 Monitor Curvo ($320.000) -> Total: $320.000
    (3, 3, 2, 62000.00),   -- Pedido 3: 2 Auriculares ($124.000)
    (3, 5, 1, 18000.00),   -- Pedido 3: 1 Pad Mouse ($18.000) -> Total: $142.000
    (4, 5, 2, 18000.00),   -- Pedido 4: 2 Pad Mouse ($36.000) -> Total: $36.000
    (5, 2, 1, 45000.00);   -- Pedido 5: 1 Mouse Inalámbrico ($45.000) -> Total: $45.000