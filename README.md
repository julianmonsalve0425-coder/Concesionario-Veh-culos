# Documentación Técnica: Base de Datos Concesionario de Vehículos

Informe técnico del script [concesionario_db.sql](concesionario_db.sql) para la gestión de inventario, ventas y mantenimientos de un concesionario de vehículos en MySQL.

---

## 1. Justificación del Diseño

El modelo se organizó en **6 tablas** (`vehiculos`, `clientes`, `vendedores`, `ventas`, `detalle_ventas` y `mantenimientos`) para separar cada parte del negocio de forma ordenada y evitar repetir información. Los datos fijos de los carros, los compradores y los asesores se guardan en tablas independientes, mientras que las operaciones diarias (ventas y servicios de taller) se conectan con ellos usando llaves foráneas.

En este diseño destacan dos decisiones clave:
- **Creación de `detalle_ventas`:** Se separó la venta en dos tablas (`ventas` para los datos generales y `detalle_ventas` para los carros vendidos) con el fin de permitir que un cliente compre varios vehículos en una misma factura sin tener que duplicar la fecha, el cliente ni el vendedor.
- **Uso de `NULL` en `mantenimientos.id_cliente`:** Este campo permite valores nulos porque un carro que todavía está en el inventario del concesionario puede entrar al taller para revisión o alistamiento antes de tener un dueño asignado.

---

## 2. Diagramas del Modelo de Datos

### 2.1 Diagrama UML Entidad-Relación (Modelo Lógico)

![Diagrama UML](DiagramaUML.png)

```mermaid
classDiagram
    class vehiculos {
        +INT id_vehiculo [PK]
        +VARCHAR vin [UK]
        +VARCHAR marca
        +VARCHAR modelo
        +INT año
        +DECIMAL precio
        +VARCHAR color
        +VARCHAR tipo_combustible
        +VARCHAR tipo_transmision
        +ENUM estado_uso
        +BOOLEAN disponible
    }

    class clientes {
        +INT id_cliente [PK]
        +VARCHAR nombre
        +VARCHAR telefono
        +VARCHAR email [UK]
        +VARCHAR direccion
    }

    class vendedores {
        +INT id_vendedor [PK]
        +VARCHAR numero_empleado [UK]
        +VARCHAR nombre
        +DATE fecha_contratacion
    }

    class ventas {
        +INT id_venta [PK]
        +INT id_cliente [FK]
        +INT id_vendedor [FK]
        +DATE fecha_venta
        +DECIMAL total_transaccion
        +VARCHAR metodo_pago
    }

    class detalle_ventas {
        +INT id_detalle [PK]
        +INT id_venta [FK]
        +INT id_vehiculo [FK, UK]
        +DECIMAL precio_venta
    }

    class mantenimientos {
        +INT id_mantenimiento [PK]
        +INT id_vehiculo [FK]
        +INT id_cliente [FK, NULL]
        +ENUM tipo_servicio
        +DECIMAL costo
        +DATE fecha_servicio
        +VARCHAR descripcion
    }

    clientes "1" -- "0..*" ventas : realiza
    vendedores "1" -- "0..*" ventas : atiende
    ventas "1" *-- "1..*" detalle_ventas : incluye
    vehiculos "1" -- "0..1" detalle_ventas : figura en
    vehiculos "1" -- "0..*" mantenimientos : recibe
    clientes "0..1" -- "0..*" mantenimientos : solicita
```

### 2.2 Diagrama EER en MySQL Workbench (Modelo Físico)

![Diagrama EER MySQL Workbench](diagramaEER.png)

---

## 3. Diccionario de Datos

### Tabla `vehiculos`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_vehiculo` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador interno del vehículo |
| `vin` | `VARCHAR(17)` | `UNIQUE`, `NOT NULL` | Número de chasis único del vehículo |
| `marca` | `VARCHAR(50)` | `NOT NULL` | Marca del fabricante |
| `modelo` | `VARCHAR(50)` | `NOT NULL` | Línea o modelo del vehículo |
| `año` | `INT` | `NOT NULL` | Año de fabricación |
| `precio` | `DECIMAL(10, 2)` | `NOT NULL` | Precio de lista del vehículo |
| `color` | `VARCHAR(30)` | `NOT NULL` | Color exterior |
| `tipo_combustible` | `VARCHAR(30)` | `NOT NULL` | Tipo de combustible o energía |
| `tipo_transmision` | `VARCHAR(30)` | `NOT NULL` | Tipo de caja (Manual, Automática, etc.) |
| `estado_uso` | `ENUM('Nuevo', 'Usado')` | `NOT NULL` | Condición del vehículo |
| `disponible` | `BOOLEAN` | `DEFAULT TRUE` | Indica si está disponible para la venta |

### Tabla `clientes`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_cliente` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador único del cliente |
| `nombre` | `VARCHAR(100)` | `NOT NULL` | Nombre completo del cliente |
| `telefono` | `VARCHAR(20)` | `NOT NULL` | Número de contacto |
| `email` | `VARCHAR(100)` | `UNIQUE` | Correo electrónico sin duplicados |
| `direccion` | `VARCHAR(150)` | — | Dirección de residencia |

### Tabla `vendedores`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_vendedor` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador único del vendedor |
| `numero_empleado` | `VARCHAR(20)` | `UNIQUE`, `NOT NULL` | Código interno del asesor |
| `nombre` | `VARCHAR(100)` | `NOT NULL` | Nombre completo del vendedor |
| `fecha_contratacion` | `DATE` | `NOT NULL` | Fecha de ingreso a la empresa |

### Tabla `ventas`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_venta` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador de la factura o venta |
| `id_cliente` | `INT` | `FK`, `NOT NULL` | Referencia al cliente comprador |
| `id_vendedor` | `INT` | `FK`, `NOT NULL` | Referencia al vendedor que atiende |
| `fecha_venta` | `DATE` | `NOT NULL` | Fecha de la transacción |
| `total_transaccion` | `DECIMAL(10, 2)` | `NOT NULL` | Valor total pagado en la venta |
| `metodo_pago` | `VARCHAR(50)` | `NOT NULL` | Medio de pago utilizado |

### Tabla `detalle_ventas`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_detalle` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador de la línea de detalle |
| `id_venta` | `INT` | `FK`, `NOT NULL` | Venta a la que pertenece el detalle |
| `id_vehiculo` | `INT` | `FK`, `UNIQUE`, `NOT NULL` | Vehículo vendido (único por venta) |
| `precio_venta` | `DECIMAL(10, 2)` | `NOT NULL` | Precio final acordado por el vehículo |

### Tabla `mantenimientos`
| Campo | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_mantenimiento` | `INT` | `PK`, `AUTO_INCREMENT` | Identificador del servicio de taller |
| `id_vehiculo` | `INT` | `FK`, `NOT NULL` | Vehículo que recibe el mantenimiento |
| `id_cliente` | `INT` | `FK`, `NULL` | Cliente dueño (opcional si está en stock) |
| `tipo_servicio` | `ENUM('Preventivo', 'Correctivo')` | `NOT NULL` | Categoría del mantenimiento |
| `costo` | `DECIMAL(10, 2)` | `NOT NULL` | Costo del servicio realizado |
| `fecha_servicio` | `DATE` | `NOT NULL` | Fecha en la que se realizó |
| `descripcion` | `VARCHAR(255)` | `NOT NULL` | Detalle del trabajo efectuado |

---

## 4. Relaciones UML y Cardinalidades

- **`clientes` (`1`) — (`0..*`) `ventas`:** Un cliente puede realizar cero o muchas ventas (`0..*`), y cada venta pertenece obligatoriamente a un único cliente (`1`).
- **`vendedores` (`1`) — (`0..*`) `ventas`:** Un vendedor puede atender cero o muchas ventas (`0..*`), y cada venta es atendida por un único vendedor (`1`).
- **`ventas` (`1`) \*— (`1..*`) `detalle_ventas`:** Relación de composición (`*--`), ya que el detalle no existe sin su venta; cada venta incluye uno o más detalles (`1..*`) y cada detalle pertenece a una venta (`1`).
- **`vehiculos` (`1`) — (`0..1`) `detalle_ventas`:** Un vehículo puede estar en cero detalles si aún no se vende o en máximo uno cuando se vende (`0..1`), y cada detalle corresponde a un vehículo (`1`).
- **`vehiculos` (`1`) — (`0..*`) `mantenimientos`:** Un vehículo puede tener cero o muchos mantenimientos (`0..*`), y cada mantenimiento corresponde a un único vehículo (`1`).
- **`clientes` (`0..1`) — (`0..*`) `mantenimientos`:** Un cliente puede solicitar cero o muchos mantenimientos (`0..*`), mientras que un mantenimiento tiene cero o un cliente (`0..1`) porque los autos en inventario aún no tienen dueño.

---

## 5. Restricciones y Reglas de Negocio

- **Control de duplicados (`UNIQUE`):** El campo `vin` en `vehiculos` es `UNIQUE` para impedir que se registre dos veces el mismo chasis. Además, `id_vehiculo` en `detalle_ventas` también es `UNIQUE` para asegurar que un mismo vehículo no se pueda vender dos veces, y `email` y `numero_empleado` evitan registros repetidos de clientes y vendedores.
- **Integridad de relaciones (`FOREIGN KEY`):** Las llaves foráneas en `ventas`, `detalle_ventas` y `mantenimientos` obligan a que cualquier cliente, vendedor o vehículo referenciado exista previamente en su tabla principal, evitando datos huérfanos.
- **Validación de opciones (`ENUM`):** Los campos `estado_uso` (`'Nuevo'`, `'Usado'`) y `tipo_servicio` (`'Preventivo'`, `'Correctivo'`) restringen el texto ingresado únicamente a las opciones permitidas por el negocio.
- **Actualización automática de inventario (`TRIGGER`):** El trigger `marcar_vehiculo_no_disponible` se ejecuta automáticamente después de cada `INSERT` en `detalle_ventas` (`AFTER INSERT`) y actualiza el campo `disponible` a `FALSE` en la tabla `vehiculos` para el vehículo recién vendido (`NEW.id_vehiculo`).
