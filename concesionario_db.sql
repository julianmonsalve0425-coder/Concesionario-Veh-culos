-- Base de datos para un concesionario de vehículos
DROP DATABASE IF EXISTS concesionario_db;
CREATE DATABASE concesionario_db;
USE concesionario_db;

-- 1. Tabla de vehículos
-- Aquí guardamos todos los carros que tiene el concesionario
CREATE TABLE vehiculos (
    id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    vin VARCHAR(17) NOT NULL UNIQUE,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    año INT NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    color VARCHAR(30) NOT NULL,
    tipo_combustible VARCHAR(30) NOT NULL,
    tipo_transmision VARCHAR(30) NOT NULL,
    estado_uso ENUM('Nuevo', 'Usado') NOT NULL,
    disponible BOOLEAN DEFAULT TRUE
);

-- 2. Tabla de clientes
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE,
    direccion VARCHAR(150)
);

-- 3. Tabla de vendedores
CREATE TABLE vendedores (
    id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
    numero_empleado VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    fecha_contratacion DATE NOT NULL
);

-- 4. Tabla de ventas
CREATE TABLE ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_vendedor INT NOT NULL,
    fecha_venta DATE NOT NULL,
    total_transaccion DECIMAL(10, 2) NOT NULL,
    metodo_pago VARCHAR(50) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_vendedor) REFERENCES vendedores(id_vendedor)
);

-- 5. Tabla intermedia detalle_ventas
CREATE TABLE detalle_ventas (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_vehiculo INT NOT NULL UNIQUE,
    precio_venta DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
    FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo)
);

-- 6. Tabla de mantenimientos
CREATE TABLE mantenimientos (
    id_mantenimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_vehiculo INT NOT NULL,
    id_cliente INT NULL,
    tipo_servicio ENUM('Preventivo', 'Correctivo') NOT NULL,
    costo DECIMAL(10, 2) NOT NULL,
    fecha_servicio DATE NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- Trigger automático
-- Cuando se inserta un vehículo en detalle_ventas, cambia su estado 'disponible' a FALSE
DELIMITER //

CREATE TRIGGER marcar_vehiculo_no_disponible
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    UPDATE vehiculos
    SET disponible = FALSE
    WHERE id_vehiculo = NEW.id_vehiculo;
END //

DELIMITER ;

-- 2 vehículos (los dos inician con disponible = TRUE)
INSERT INTO vehiculos (vin, marca, modelo, año, precio, color, tipo_combustible, tipo_transmision, estado_uso)
VALUES
    ('1HGCM82633A004352', 'Toyota', 'Corolla', 2024, 24500.00, 'Blanco', 'Gasolina', 'Automática', 'Nuevo'),
    ('JM3KFBDM5N0123456', 'Mazda', 'CX-5', 2023, 28900.00, 'Gris', 'Híbrido', 'Automática', 'Usado');

-- 2 clientes
INSERT INTO clientes (nombre, telefono, email, direccion)
VALUES
    ('Laura Gómez', '3001234567', 'laura@correo.com', 'Calle 45 # 12-30'),
    ('Carlos Pérez', '3109876543', 'carlos@correo.com', 'Carrera 15 # 80-22');

-- 2 vendedores
INSERT INTO vendedores (numero_empleado, nombre, fecha_contratacion)
VALUES
    ('EMP-01', 'Sofía Ramírez', '2022-03-15'),
    ('EMP-02', 'Mateo Herrera', '2023-08-01');

-- 2 ventas
INSERT INTO ventas (id_cliente, id_vendedor, fecha_venta, total_transaccion, metodo_pago)
VALUES
    (1, 1, '2026-10-10', 24000.00, 'Transferencia'),
    (2, 2, '2026-10-12', 28900.00, 'Financiamiento');

-- 2 detalles de venta
-- Al ejecutar esto, el trigger se dispara y pone disponible = 0 (FALSE) en los dos carros
INSERT INTO detalle_ventas (id_venta, id_vehiculo, precio_venta)
VALUES
    (1, 1, 24000.00),
    (2, 2, 28900.00);

-- 2 mantenimientos
-- El primero lleva id_cliente = NULL porque fue antes de vender el carro
-- El segundo sí tiene cliente asignado
INSERT INTO mantenimientos (id_vehiculo, id_cliente, tipo_servicio, costo, fecha_servicio, descripcion)
VALUES
    (1, NULL, 'Preventivo', 150.00, '2026-10-05', 'Revisión general y cambio de aceite antes de exhibir'),
    (2, 2, 'Correctivo', 320.00, '2026-10-14', 'Cambio de pastillas de freno');

-- Consulta rápida para ver que el trigger cambió 'disponible' a 0 (FALSE)
SELECT id_vehiculo, marca, modelo, año, disponible FROM vehiculos;
