# 💻 SQL Dinámico y Control de Concurrencia en BBDD

## 1. SQL Dinámico

El **SQL Dinámico** es una técnica que permite construir y ejecutar sentencias SQL **en tiempo de ejecución**, utilizando variables y cadenas para armar la consulta. A diferencia del SQL estático (predefinido), el dinámico se adapta a parámetros que varían en cada ejecución (ej. filtros, columnas o nombres de tablas).

### Fortalezas y Aplicaciones
* **Flexibilidad y Automatización:** Permite construir consultas a medida y es ideal para automatizar operaciones que involucran muchas tablas o filtros variables.
* **Reducción de Código Repetitivo:** Centraliza la lógica de consulta común, facilitando el mantenimiento.
* **Aplicaciones Comunes:** Generación de **reportes personalizados** (columnas y agregaciones variables), manejo de **consultas condicionales** y automatización de tareas de administración.

### Riesgos y Recomendaciones (Inyección de SQL)
El principal riesgo es la **Inyección de SQL**, que ocurre si los valores de entrada del usuario se concatenan directamente en la consulta dinámica, permitiendo a un atacante introducir código malicioso.

| Recomendación | Acción Clave |
| :--- | :--- |
| **Seguridad** | Usar **parámetros** en lugar de concatenación directa de entradas. |
| **Validación** | **Validar y limitar** las entradas (ej. verificar que sea numérico, o comparar con una lista de nombres de columnas permitidas). |
| **Control** | Encapsular la lógica en **procedimientos/funciones** y asegurar que los usuarios tengan **permisos mínimos**. |

---

## 2. Manejo de Concurrencia y Aislamiento

El **Manejo de Concurrencia** asegura que múltiples transacciones que acceden a los mismos datos simultáneamente no generen inconsistencias. El **Nivel de Aislamiento** define el grado en que una transacción está aislada de otras.

### Problemas Comunes de Concurrencia
* **Dirty Read (Lectura Sucia):** Una transacción lee datos que **otra transacción no ha confirmado** aún.
* **Non-Repeatable Read (Lectura No Repetible):** Una transacción lee datos, y al volver a leerlos encuentra que **han sido modificados** y confirmados por otra transacción.
* **Phantom Read (Lectura Fantasma):** Una transacción consulta un conjunto de datos, y al volver a consultarlo, encuentra que han aparecido **nuevas filas** que cumplen la condición.
* **Lost Update (Actualización Perdida):** Dos transacciones leen y luego actualizan el mismo valor; la última sobrescribe la primera, **perdiendo** el cambio inicial.

### Niveles de Aislamiento Estándar SQL

| Nivel de Aislamiento | Descripción | Problemas que Evita |
| :--- | :--- | :--- |
| **Read Uncommitted** | Lee datos no confirmados (máxima concurrencia). | Ninguno. |
| **Read Committed** (PostgreSQL Default) | Solo lee datos confirmados. | **Dirty Read.** |
| **Repeatable Read** | Asegura que los datos leídos **no cambien** durante la transacción. | Dirty Read, **Non-Repeatable Read.** |
| **Serializable** | El nivel más alto. Ejecuta transacciones de forma **secuencial** (sin interferencia). | Todos: Dirty Read, Non-Repeatable Read, **Phantom Read.** |

* **Bloqueos Generados:** Los niveles altos (Repeatable Read, Serializable) generan **bloqueos más restrictivos** sobre los datos leídos o escritos para garantizar la consistencia, lo que reduce el rendimiento. El nivel por defecto en PostgreSQL es **Read Committed**.

---

## 3. Estrategias de Bloqueo

Existen dos estrategias complementarias a los niveles de aislamiento implementadas a nivel de aplicación o base de datos.

### Comparación: Bloqueo Optimista vs. Pesimista

| Característica | Bloqueo Optimista | Bloqueo Pesimista |
| :--- | :--- | :--- |
| **Estrategia** | **Verifica** si hubo conflicto solo al momento de **actualizar**. | **Bloquea** el recurso desde el momento de la lectura/modificación, **anticipando** el conflicto. |
| **Concurrencia** | **Alta.** Asume que las colisiones son raras. | **Baja.** Impide el acceso a otras transacciones. |
| **Mecanismo** | Uso de un **Campo de Versión** (`version` o `timestamp`) en la tabla. | Mantiene un **Bloqueo Exclusivo** a nivel de BBDD (`FOR UPDATE`). |
| **Uso Ideal** | Aplicaciones de **lectura intensiva** con baja probabilidad de colisión (ej. reportes). | Transacciones **críticas** con alto riesgo de conflicto (ej. sistemas bancarios, inventario). |

* **Nota:** El bloqueo optimista es eficiente en concurrencia pero requiere que la aplicación maneje el reintento en caso de fallo (colisión). El bloqueo pesimista garantiza la integridad máxima pero introduce riesgo de *deadlocks* (bloqueo mutuo).
