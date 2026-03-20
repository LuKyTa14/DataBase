# 💻 El Lenguaje Estructurado de Consulta (SQL)

SQL es un lenguaje que permite **definir estructuras**, **manipular datos** y **gestionar la seguridad**.

## 1. Componentes Principales de SQL

SQL es un lenguaje amplio que permite definir estructuras, manipular datos, consultar y gestionar la seguridad.

| Componente | Significado | Función |
| :--- | :--- | :--- |
| **DDL** | **D**ata **D**efinition **L**anguage | Crea, modifica o elimina **estructuras** de la BBDD (tablas, índices, vistas). |
| **DML** | **D**ata **M**anipulation **L**anguage | Inserta, actualiza, borra y **consulta datos** dentro de las tablas. |
| **DCL** | **D**ata **C**ontrol **L**anguage | Define **permisos y restricciones** de seguridad (usuarios y accesos). |


## 2. Elementos Fundamentales de SQL

### 2.1. Catálogo o Diccionario de Datos
Es una **base de datos interna del sistema** que contiene **metadatos** (información sobre las estructuras, vistas, índices, restricciones y usuarios). 

Se consulta mediante `SELECT`, pero el **usuario común no puede modificarlo** directamente.

### 2.2. Tipos de Datos y Operadores
| Tipo de Dato | Ejemplos | Nota |
| :--- | :--- | :--- |
| **Cadenas** | `CHAR`, `VARCHAR` | No admiten operaciones aritméticas. |
| **Numéricos** | `INTEGER`, `DECIMAL`, `SMALLINT` | Admiten operaciones algebraicas. |
| **Fecha** | `DATE` | N/A |

* **Operadores Básicos:** `+`, `-`, `*`, `/`.
* **Conectores Lógicos:** `AND`, `OR`, `NOT`.

### 2.3. Predicados (Condiciones)
Un predicado es una condición que se evalúa como verdadero, falso o desconocido (ej. en la cláusula `WHERE`).
* **Comparación:** `=`, `<>`, `>`, `<`, `<=`, `>=`
* **Rango:** `BETWEEN ... AND ...`
* **Inclusión:** `IN` (verifica si un valor pertenece a un conjunto).
* **Patrones:** `LIKE` (busca coincidencias en cadenas con comodines).


## 3. DDL: Lenguaje de Definición de Datos (Sintaxis)

| Comando | Función y Sintaxis Esencial | Restricciones Comunes |
| :--- | :--- | :--- |
| **`CREATE TABLE`** | Crea la estructura de una tabla. `CREATE TABLE nombre_tabla (columna TIPO_DATO [RESTRICCIÓN], ...);` | **`PRIMARY KEY`** (único, no nulo), **`FOREIGN KEY`** (relación con otra tabla), `NOT NULL`, `UNIQUE`, `DEFAULT`, `CHECK`. |
| **`ALTER TABLE`** | Modifica la estructura de una tabla existente. | Ejemplo: `ALTER TABLE tabla ADD COLUMN nueva_columna TIPO_DATO;` |
| **`DROP`** | Elimina objetos permanentemente. | `DROP DATABASE nombre_bd;`, `DROP TABLE nombre_tabla;` |


## 4. DML: Lenguaje de Manejo de Datos (Sintaxis)

| Comando | Función y Sintaxis Esencial | Nota Importante |
| :--- | :--- | :--- |
| **`INSERT`** | Agrega nuevas filas (datos). | `INSERT INTO tabla (col1, col2) VALUES (valor1, valor2);` |
| **`UPDATE`** | Modifica valores de filas existentes. | `UPDATE tabla SET columna = valor WHERE condicion;` (**Si se omite `WHERE`, actualiza todas las filas**). |
| **`DELETE`** | Elimina filas basándose en una condición. | `DELETE FROM tabla WHERE condicion;` |
| **`TRUNCATE`** | Elimina **todas** las filas rápidamente. | Es mucho más rápido que `DELETE` sin `WHERE`, pero es **irreversible** (no guarda log). |


## 5. `SELECT`: Consultas y Recuperación de Datos

### 5.1. Estructura y Cláusulas

| Cláusula | Función | Se Aplica a... |
| :--- | :--- | :--- |
| **`SELECT`** | Lista las columnas a mostrar (Proyección). | Columnas / Expresiones. |
| **`FROM`** | Indica la tabla(s) de origen de los datos. | Tablas. |
| **`WHERE`** | Filtra las **filas** individuales. | Filas (antes del agrupamiento). |
| **`GROUP BY`** | Agrupa filas por valor de columna para usar funciones agregadas. | Columnas. |
| **`HAVING`** | Filtra los **grupos** creados por `GROUP BY`. | Grupos. |
| **`ORDER BY`**| Define el orden final de los resultados (`ASC` o `DESC`). | Columnas. |

### 5.2. Vinculación de Tablas (JOINS)

* **`INNER JOIN` (`JOIN`)** : Devuelve solo las filas que tienen **coincidencia** en ambas tablas.
* **`LEFT JOIN`**: Devuelve **todas** las filas de la tabla **izquierda** y las coincidencias de la derecha (NULL si no hay coincidencia).
* **`RIGHT JOIN`**: Devuelve **todas** las filas de la tabla **derecha** y las coincidencias de la izquierda (NULL si no hay coincidencia).
* **`FULL JOIN`**: Devuelve **todas** las filas de ambas tablas, completando con NULL donde no hay match.

**Producto Cartesiano**: Ocurre si no se especifica una condición de unión (Todas las filas de A combinadas con todas las filas de B).

### 5.3. Elementos Avanzados
* **Funciones Agregadas:** Se aplican a un conjunto de filas y devuelven un valor único (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`).
* **Alias:** Nombres temporales asignados a tablas o columnas (`SELECT columna AS alias FROM tabla AS t`).
* **Subconsultas:** Consultas anidadas dentro de otras (`WHERE`, `FROM` o `SELECT`).


## 6. DCL: Lenguaje de Control de Datos (Sintaxis)

| Comando | Función y Sintaxis Esencial |
| :--- | :--- |
| **`GRANT`** | Otorga privilegios de acceso. `GRANT tipo_de_permiso ON objeto_o_tabla TO usuario_o_rol;` |
| **`REVOKE`** | Elimina privilegios previamente otorgados. `REVOKE tipo_de_permiso ON objeto_o_tabla FROM usuario_o_rol;` |
| **`COMMIT`** | Confirma una transacción, haciendo permanentes los cambios. |
| **`ROLLBACK`**| Deshace una transacción no confirmada (revierte los cambios). |