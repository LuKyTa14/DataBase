# 📖 Conceptos Fundamentales de Bases de Datos

## 1. El Sistema de Base de Datos (SBD)

Un Sistema de Base de Datos (SBD) es una colección organizada de datos interrelacionados, junto con un conjunto de programas que permiten a los usuarios acceder, manipular y administrar esa información.

### Componentes Clave
* **Base de Datos (BD):** La colección de datos en sí misma.
* **Sistema de Gestión de Base de Datos (SGBD/DBMS):** El software que gestiona la BD (ej. PostgreSQL, MySQL). Es la interfaz entre los datos y los usuarios/aplicaciones.
* **Usuarios:** Las personas o programas que interactúan con el SBD.

### Ventajas de usar un SBD
La principal ventaja es el **Control de la Redundancia**, lo que lleva a una **Integridad** y **Consistencia** de los datos mejoradas. Un SBD también permite el **Compartimiento de Datos** y garantiza la **Seguridad** y la **Privacidad** mediante sistemas de control de acceso.

---

## 2. Abstracción de Datos y Esquemas

La abstracción de datos es la capacidad de ocultar los detalles de cómo se almacenan y mantienen los datos, mostrando a los usuarios solo la información relevante a su nivel de interacción. Esto se logra mediante una arquitectura de tres niveles (esquemas):

### Niveles de Esquema
1.  **Nivel Físico (Interno):** Describe **cómo** se almacenan físicamente los datos (bloques, archivos, índices, etc.). Es el nivel más bajo.
2.  **Nivel Lógico (Conceptual):** Describe **qué** datos están almacenados y las relaciones que existen entre ellos (el diseño general de la BD). Es el nivel intermedio y lo define el DBA.
3.  **Nivel de Vistas (Externo):** Describe la parte de la BD que le interesa a un **usuario individual** o aplicación. Cada usuario puede tener una vista diferente, ocultando el resto de los datos y estructuras.

### Independencia de Datos
* **Independencia Lógica:** Permite cambiar el esquema lógico (ej. agregar una columna a una tabla) sin que afecte a las aplicaciones en el nivel de vistas.
* **Independencia Física:** Permite cambiar el esquema físico (ej. mover archivos a otro disco) sin que afecte al esquema lógico o a las aplicaciones.

---

## 3. Modelos de Datos

Un modelo de datos es un conjunto de herramientas conceptuales para describir los datos, las relaciones, la semántica de los datos y las restricciones de consistencia.

### Clasificación de Modelos
1.  **Modelos Lógicos Basados en Objetos:** Se centran en las entidades y las relaciones explícitas (ej. **Modelo Entidad-Relación**).
2.  **Modelos Lógicos Basados en Registros:** Se centran en la estructura lógica de los registros y las claves (ej. **Relacional**, Jerárquico, de Red).
3.  **Modelos Físicos:** Describen cómo se almacenan los datos a nivel de disco.

### Comparativa de Modelos Lógicos Basados en Registros

| Modelo | Estructura de Datos | Fortalezas | Debilidades |
| :--- | :--- | :--- | :--- |
| **Relacional** | Tablas bidimensionales (filas y columnas). Relaciones definidas por **Claves Foráneas (Foreign Keys)**. | Simplicidad, flexibilidad, estandarización (SQL). Máxima independencia lógica. | Menor rendimiento en relaciones muy complejas o volúmenes masivos no transaccionales. |
| **Jerárquico** | Estructura de árbol o jerarquía **uno a muchos (1:N)**. Cada "hijo" tiene un solo "padre". | Eficiente para datos que naturalmente siguen una estructura de árbol. | Rigidez: es difícil representar relaciones complejas (muchos a muchos). |
| **De Red** | Estructura de grafo. Permite un registro "hijo" tener múltiples "padres" (relaciones **muchos a muchos**). | Más flexible que el jerárquico. | Complejidad de diseño y manipulación. |

---

## 4. El Modelo Relacional

El modelo más utilizado actualmente, basado en la noción matemática de **relación** (tabla).

### Terminología Clave
* **Relación (Tabla):** Una estructura bidimensional que contiene filas y columnas.
* **Tupla (Fila / Registro):** Una instancia de la información dentro de la tabla.
* **Atributo (Columna / Campo):** Una propiedad de la entidad (ej. nombre, edad, dirección).
* **Dominio:** El conjunto de valores posibles que puede tomar un atributo.

### Claves y Restricciones
* **Clave Primaria (Primary Key - PK):** Un atributo o conjunto de atributos que **identifica de forma única** a cada tupla en una relación. No puede ser nula.
* **Clave Foránea (Foreign Key - FK):** Un atributo en una relación (Tabla A) que hace referencia a una clave primaria de otra relación (Tabla B). Es el mecanismo para establecer **relaciones**.
* **Restricciones de Integridad:** Reglas que aseguran la consistencia y validez de los datos:
    * **Integridad de Entidad:** La clave primaria no puede ser nula.
    * **Integridad Referencial:** Los valores de la clave foránea deben coincidir con un valor existente en la clave primaria de la tabla referenciada, o ser nulos.