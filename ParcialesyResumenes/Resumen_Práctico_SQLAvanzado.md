# 🧠 Resumen Práctico SQL Avanzado (PostgreSQL)

Este documento resume los conceptos **fundamentales** para trabajar con programación en bases de datos relacionales, con ejemplos basados en la base `gestion` (esquemas `persona`, `producto`, `venta`).

---

## 🔹 Declaración de Variables
Permiten almacenar valores temporales dentro de funciones o procedimientos.

```sql
DECLARE
    v_total NUMERIC(10,2) := 0;
BEGIN
    SELECT SUM(total) INTO v_total FROM venta.factura;
    RAISE NOTICE 'Total facturado: %', v_total;
END;
```

---

## 🔹 Cursores
Procesan resultados fila por fila.

```sql
DO $$
DECLARE
    c_fact CURSOR FOR SELECT numero, total FROM venta.factura;
    v_numero INT; v_total NUMERIC;
BEGIN
    OPEN c_fact;
    LOOP
        FETCH c_fact INTO v_numero, v_total;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'Factura % - Total %', v_numero, v_total;
    END LOOP;
    CLOSE c_fact;
END $$;
```

> ⚠️ Usar solo cuando el procesamiento fila a fila sea necesario.

---

## 🔹 Bloques Anónimos (Batches)
Ejecutan código PL/pgSQL sin crear funciones.

```sql
DO $$
DECLARE v_cantidad INT;
BEGIN
    SELECT COUNT(*) INTO v_cantidad FROM venta.factura WHERE total > 1000;
    IF v_cantidad > 10 THEN
        RAISE NOTICE 'Más de 10 facturas grandes';
    END IF;
END $$;
```

---

## 🔹 Estructuras de Control

### IF-THEN-ELSE
```sql
IF condición THEN
    -- acción
ELSIF otra_condición THEN
    -- otra acción
ELSE
    -- alternativa
END IF;
```

### FOR y WHILE
```sql
FOR r IN SELECT * FROM persona.cliente LOOP
    RAISE NOTICE 'Cliente: %', r.nombre;
END LOOP;

WHILE contador < 10 LOOP
    contador := contador + 1;
END LOOP;
```

---

## 🔹 Secuencias
Generan números únicos (usadas para IDs).

```sql
CREATE SEQUENCE persona.seq_empleado START 1;

INSERT INTO persona.empleado (id, codigo)
VALUES (nextval('persona.seq_empleado'), 'E1001');
```

Funciones útiles:
- `nextval()` → siguiente valor  
- `currval()` → valor actual  
- `setval()` → define valor manual

---

## 🔹 Transacciones

Aseguran integridad y consistencia.

```sql
BEGIN;
UPDATE producto.producto SET stock = stock - 1 WHERE id = 10;
COMMIT;
-- O revertir:
ROLLBACK;
```

### Con manejo de errores:
```sql
BEGIN
    UPDATE venta.factura SET total = total * 1.05;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE NOTICE 'Error detectado';
END;
```

### Propiedades ACID:
Atomicidad · Consistencia · Aislamiento · Durabilidad

---

## 🔹 Claves Alternativas e Índices

### Claves únicas (UNIQUE)
```sql
ALTER TABLE persona.persona_fisica
ADD CONSTRAINT uk_doc UNIQUE (tipo_documento, numero_documento);
```

### Índices parciales
```sql
CREATE UNIQUE INDEX idx_persona_cuil_notnull
ON persona.persona_fisica(cuil)
WHERE cuil IS NOT NULL;
```

**Cuándo crear índices:**
- PRIMARY KEY y UNIQUE → automático.  
- FOREIGN KEY → crear manual para mejor rendimiento.

---

## 🔹 Vistas (Views)

Consultas almacenadas que muestran datos sin duplicarlos.

```sql
CREATE OR REPLACE VIEW venta.vw_facturas_cliente AS
SELECT f.numero, pf.apellido || ', ' || pf.nombre AS cliente, f.total
FROM venta.factura f
JOIN persona.cliente c ON f.id_cliente = c.id
JOIN persona.persona_fisica pf ON c.id_persona = pf.id;
```

Consultar:
```sql
SELECT * FROM venta.vw_facturas_cliente WHERE total > 1000;
```

**Cuándo usarlas:**
- Simplificar consultas complejas  
- Ocultar lógica interna  
- Dar acceso limitado a datos

---

## 🧾 Resumen General

| Concepto | Sintaxis base | Uso principal |
|-----------|----------------|----------------|
| Variables | `DECLARE` | Guardar datos temporales |
| Cursores | `DECLARE CURSOR` | Procesar filas una a una |
| Batches | `DO $$ ... $$` | Ejecutar lógica puntual |
| IF/FOR/WHILE | Estructuras PL/pgSQL | Control de flujo |
| Secuencias | `CREATE SEQUENCE` | IDs únicos |
| Transacciones | `BEGIN / COMMIT / ROLLBACK` | Control de cambios |
| Índices | `CREATE INDEX` | Acelerar consultas |
| Vistas | `CREATE VIEW` | Consultas reutilizables |

<div style="page-break-after: always;"></div>

# Teoria: Elementos de Programación

### 🔹 Declaración de Variables

> En el contexto de **PL/pgSQL** (el lenguaje de programación procedural de PostgreSQL), las variables son contenedores con nombre y tipo de dato que se utilizan para **almacenar resultados de consultas**, realizar cálculos intermedios, o controlar la lógica dentro de un bloque de código. Su ámbito está limitado al `DECLARE` de la función, procedimiento o bloque anónimo.

---

### 🔹 Cursores

>  n **Cursor** es una estructura de control que permite **recorrer y procesar el resultado de una consulta fila por fila**. Esto es esencial para tareas procedimentales que no pueden resolverse con una simple sentencia SQL (SET-based logic). El proceso estándar es: `DECLARE` (definir la consulta), `OPEN` (ejecutar la consulta), `FETCH` (obtener cada fila) y `CLOSE` (liberar recursos).

---

### 🔹 Bloques Anónimos (Batches)

> Un **Bloque Anónimo**, introducido con `DO $$...$$;`, es una estructura de código en PL/pgSQL que se ejecuta una sola vez **sin necesidad de ser almacenada** en la base de datos como una función o procedimiento. Son ideales para tareas administrativas puntuales, migración de datos, o *scripts* de prueba donde se necesita lógica de control de flujo.

---

### 🔹 Estructuras de Control

> Las estructuras de control definen el flujo de ejecución del código dentro de los bloques PL/pgSQL. Permiten tomar decisiones (**IF/ELSIF/ELSE**) y repetir tareas (**LOOP/WHILE/FOR**). Esto transforma el SQL puro (lenguaje declarativo) en un lenguaje de programación completo (lenguaje procedural) dentro de la base de datos.

---

### 🔹 Secuencias

> Una **Secuencia** es un objeto de base de datos que **genera números enteros únicos y consecutivos** de manera automática. Su uso principal es garantizar la unicidad de las **Claves Primarias** auto-generadas (IDs) de forma eficiente y segura, incluso bajo alta concurrencia, evitando tener que depender de la lógica de la aplicación o de columnas de tipo `SERIAL`.

---

### 🔹 Transacciones

> Una **Transacción** es una secuencia de operaciones de base de datos que se trata como una **unidad atómica**. O todas las operaciones se completan con éxito (`COMMIT`), o ninguna lo hace y el sistema vuelve al estado inicial (`ROLLBACK`). Esto garantiza la **integridad de los datos** y cumple las **Propiedades ACID** (Atomicidad, Consistencia, Aislamiento, Durabilidad).

---

### 🔹 Claves Alternativas e Índices

> Los **Índices** son estructuras que la base de datos utiliza para **acelerar la recuperación de filas**. Funcionan de manera similar al índice de un libro, permitiendo que el motor localice datos rápidamente sin escanear la tabla completa. Las **Claves Alternativas** (restricción `UNIQUE`) son columnas o combinaciones de columnas que deben ser únicas, y el DBMS crea automáticamente un índice para hacer cumplir esta unicidad. Los **Índices Parciales** (usando `WHERE`) solo se aplican a un subconjunto de las filas, ahorrando espacio y mejorando el rendimiento en consultas filtradas.

---

### 🔹 Vistas (Views)

> Una **Vista** es una **tabla virtual** basada en el resultado de una consulta SQL. No almacena los datos físicamente, sino que su definición (la consulta `SELECT`) se almacena en el diccionario de datos. Cuando se consulta una vista, el DBMS ejecuta su consulta subyacente. Son esenciales para **simplificar consultas complejas**, crear capas de abstracción y **gestionar la seguridad** al restringir qué datos son visibles para diferentes usuarios.
