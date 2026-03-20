# 🧠 Guía Completa de SQL Avanzado — Triggers, Funciones, Joins y Comandos Básicos

## 📘 Introducción
Esta guía resume los principales conceptos y ejemplos prácticos de SQL utilizados en los ejercicios de gestión de base de datos en **PostgreSQL**.  
Incluye el uso de **triggers**, **funciones almacenadas**, **joins**, **consultas avanzadas**, **restricciones** y **comandos fundamentales**.

---

## Triggers (Disparadores)

### 🧩 ¿Qué es un Trigger?
Un **trigger** es un bloque de código que se ejecuta automáticamente ante un evento específico sobre una tabla (como `INSERT`, `UPDATE` o `DELETE`).  
Se usa para validar datos, registrar auditorías o mantener consistencia lógica entre tablas.

### 📚 Sintaxis General
```sql
CREATE OR REPLACE FUNCTION nombre_funcion()
RETURNS TRIGGER AS $$
BEGIN
    -- Lógica o validaciones
    RETURN NEW;  -- o RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER nombre_trigger
BEFORE INSERT OR UPDATE ON nombre_tabla
FOR EACH ROW
EXECUTE FUNCTION nombre_funcion();
```

### 💡 Ejemplo: Validar descuentos en facturas
```sql
CREATE OR REPLACE FUNCTION validar_descuento_factura()
RETURNS TRIGGER AS $$
DECLARE
    porcentaje_descuento NUMERIC(5, 2);
    descuento_maximo NUMERIC(38, 2);
BEGIN
    IF NEW.id_promocion IS NULL THEN
        IF NEW.descuento > 0 THEN
            RAISE EXCEPTION 'No se permite aplicar descuento sin promoción asociada.';
        END IF;
    ELSE
        SELECT p.porcentaje_descuento INTO porcentaje_descuento
        FROM venta.promocion p
        WHERE p.id = NEW.id_promocion;

        descuento_maximo := (NEW.total * porcentaje_descuento / 100);

        IF NEW.descuento > descuento_maximo THEN
            RAISE EXCEPTION 'El descuento % excede el máximo permitido %', NEW.descuento, descuento_maximo;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validar_descuento_factura
BEFORE INSERT OR UPDATE ON venta.factura
FOR EACH ROW
EXECUTE FUNCTION validar_descuento_factura();
```

---

## Funciones Almacenadas

### 🧩 ¿Qué son?
Son bloques de código SQL reutilizables que se pueden ejecutar como una sola instrucción.  
En PostgreSQL se definen con `CREATE FUNCTION` y pueden **devolver valores** o **tablas completas**.

### 📚 Sintaxis General
```sql
CREATE OR REPLACE FUNCTION nombre_funcion(parametros)
RETURNS tipo_retorno AS $$
BEGIN
    -- Bloque de instrucciones
    RETURN resultado;
END;
$$ LANGUAGE plpgsql;
```

### 💡 Ejemplo: Función para gestión de permisos dinámicos
```sql
CREATE OR REPLACE FUNCTION gestionar_permisos(
    v_usuario TEXT,
    v_accion TEXT,  -- 'Conceder' o 'Revocar'
    v_tipo_app TEXT -- 'RRHH', 'VENTAS', 'COMPRAS'
) RETURNS VOID AS $$
DECLARE
    v_sql TEXT;
    v_esquema TEXT;
    v_tabla TEXT;
BEGIN
    IF v_accion NOT IN ('Conceder', 'Revocar') THEN
        RAISE EXCEPTION 'Acción inválida.';
    END IF;

    FOR v_esquema, v_tabla IN
        SELECT table_schema, table_name
        FROM information_schema.tables
        WHERE table_schema IN ('persona', 'producto', 'venta', 'compra')
    LOOP
        v_sql := '';

        IF v_tipo_app = 'RRHH' AND v_esquema = 'persona' THEN
            v_sql := FORMAT('%s INSERT, UPDATE, DELETE ON %I.%I %s %I;',
                CASE WHEN v_accion = 'Conceder' THEN 'GRANT' ELSE 'REVOKE' END,
                v_esquema, v_tabla,
                CASE WHEN v_accion = 'Conceder' THEN 'TO' ELSE 'FROM' END,
                v_usuario);
        END IF;

        IF v_sql != '' THEN
            EXECUTE v_sql;
        END IF;
    END LOOP;
END;
$$ LANGUAGE plpgsql;
```

---

## JOINS — Combinación de Tablas

### 📘 Tipos principales
| Tipo | Descripción |
|------|--------------|
| **INNER JOIN** | Devuelve filas que coinciden en ambas tablas. |
| **LEFT JOIN** | Devuelve todas las filas de la izquierda, y las coincidentes de la derecha. |
| **RIGHT JOIN** | Devuelve todas las filas de la derecha, y las coincidentes de la izquierda. |
| **FULL JOIN** | Devuelve todas las filas, coincidan o no. |

### 💡 Ejemplo a — Empleados con personal a cargo
```sql
SELECT
    j.codigo AS codigo_jefe,
    pf.nombre || ' ' || pf.apellido AS nombre_jefe,
    COUNT(*) AS cantidad_empleados_a_cargo
FROM persona.empleado j
JOIN persona.empleado e ON j.id = e.id_jefe
JOIN persona.persona_fisica pf ON j.id_persona_fisica = pf.id
GROUP BY j.codigo, pf.nombre, pf.apellido
ORDER BY j.codigo;
```

### 💡 Ejemplo b — Empleados con su jefe directo
```sql
SELECT
    e.codigo,
    pf.nombre || ' ' || pf.apellido AS empleado,
    j.codigo AS codigo_jefe,
    pf2.nombre || ' ' || pf2.apellido AS jefe
FROM persona.empleado e
LEFT JOIN persona.empleado j ON e.id_jefe = j.id
JOIN persona.persona_fisica pf ON e.id_persona_fisica = pf.id
LEFT JOIN persona.persona_fisica pf2 ON j.id_persona_fisica = pf2.id
ORDER BY e.codigo;
```

---

## Restricciones y Unicidad

### 🔐 Clave Alternativa
```sql
ALTER TABLE producto ADD COLUMN codigo_nemo VARCHAR(20);
ALTER TABLE producto ADD CONSTRAINT uk_codigo_nemo UNIQUE (codigo_nemo);
```

💡 En PostgreSQL, una **clave única** permite valores `NULL`, mientras que en SQL Server se necesita una **restricción filtrada**.

---

## Función de Ranking — Productos con Mayor Facturación Neta

```sql
CREATE OR REPLACE FUNCTION f_ranking_productos_netos(p_anio INTEGER)
RETURNS TABLE (
    codigo_producto INT,
    descripcion TEXT,
    total_facturado NUMERIC,
    total_descuentos NUMERIC,
    total_neto NUMERIC,
    cantidad_facturas INT
) AS $$
BEGIN
RETURN QUERY
SELECT
    p.codigo,
    p.descripcion,
    SUM(df.precio_unitario * df.cantidad),
    SUM(df.descuento),
    SUM(df.precio_unitario * df.cantidad - df.descuento),
    COUNT(DISTINCT f.id)
FROM venta.factura f
JOIN venta.factura_detalle df ON f.id = df.id_factura
JOIN producto.producto p ON df.id_producto = p.id
JOIN venta.factura_estado fe ON f.id = fe.id_factura
WHERE fe.tipo_estado = 'Confirmado'
  AND EXTRACT(YEAR FROM f.fecha) = p_anio
GROUP BY p.codigo, p.descripcion
ORDER BY total_neto DESC
LIMIT 10;
END;
$$ LANGUAGE plpgsql;
```

---

## Consultas SQL Complejas (Subconsultas y Filtros)

### 💡 Ejemplo — Promociones aplicadas en misma localidad
```sql
SELECT
    pre.descripcion AS provincia,
    le.descripcion AS localidad,
    pfe.apellido || ', ' || pfe.nombre AS empleado,
    COALESCE(pfc.apellido || ', ' || pfc.nombre, pj.denominacion) AS cliente,
    f.numero, f.total, f.descuento
FROM venta.factura f
JOIN persona.empleado e ON f.id_empleado = e.id
JOIN persona.persona_fisica pfe ON e.id_persona_fisica = pfe.id
JOIN persona.persona pe ON pe.id = pfe.id_persona
JOIN persona.cliente c ON f.id_cliente = c.id
JOIN persona.persona pc ON c.id_persona = pc.id
LEFT JOIN persona.persona_fisica pfc ON pc.id = pfc.id_persona
LEFT JOIN persona.persona_juridica pj ON pc.id = pj.id_persona
JOIN persona.localidad le ON pe.id_localidad = le.id
JOIN persona.provincia pre ON le.id_provincia = pre.id
JOIN persona.localidad lc ON pc.id_localidad = lc.id
JOIN venta.promocion pr ON pr.id = f.id_promocion
JOIN venta.factura_estado fe ON fe.id = f.id_estado_actual
WHERE fe.tipo_estado = 'OK'
  AND le.id = lc.id
  AND pr.porcentaje_descuento = (SELECT MAX(p2.porcentaje_descuento) FROM venta.promocion p2)
ORDER BY pre.descripcion, le.descripcion, empleado, cliente, f.numero;
```

---

## Chuleta de Comandos SQL Básicos

| Acción | Comando | Ejemplo |
|--------|----------|----------|
| Crear Base | `CREATE DATABASE` | `CREATE DATABASE gestion;` |
| Crear Tabla | `CREATE TABLE` | `CREATE TABLE persona (...);` |
| Insertar | `INSERT INTO` | `INSERT INTO persona VALUES (...);` |
| Seleccionar | `SELECT ... FROM` | `SELECT * FROM producto;` |
| Filtrar | `WHERE` | `SELECT * FROM producto WHERE precio > 100;` |
| Unir Tablas | `JOIN` | `SELECT * FROM a JOIN b ON a.id=b.id;` |
| Agrupar | `GROUP BY` | `SELECT tipo, COUNT(*) FROM ventas GROUP BY tipo;` |
| Ordenar | `ORDER BY` | `SELECT * FROM ventas ORDER BY fecha DESC;` |
| Actualizar | `UPDATE` | `UPDATE producto SET precio=100 WHERE id=1;` |
| Eliminar | `DELETE` | `DELETE FROM producto WHERE id=5;` |
| Crear Índice | `CREATE INDEX` | `CREATE INDEX idx_nombre ON tabla(campo);` |
| Crear Vista | `CREATE VIEW` | `CREATE VIEW v_productos AS SELECT * FROM producto;` |
| Crear Función | `CREATE FUNCTION` | Ver ejemplos anteriores |
| Crear Trigger | `CREATE TRIGGER` | Ver ejemplos anteriores |

---

## 🧩 Conclusión
Esta guía cubre los aspectos esenciales del SQL avanzado en **PostgreSQL**, combinando teoría, práctica y ejemplos reales.  
Dominar estos temas te permite diseñar bases de datos seguras, consistentes y eficientes 🚀
