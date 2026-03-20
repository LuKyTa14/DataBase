
# **PARCIAL 2024**
### 1. *Describa los tres niveles de abstracción de datos de un sistema de base de datos. Proporcione un ejemplo para cada nivel, mostrando cómo los mismos datos pueden verse de manera diferente según el nivel de abstracción.*
1) Nivel físico (interno): Cómo se guardan realmente los datos en disco (archivos, índices, estructuras de almacenamiento).
2) Nivel lógico (conceptual): Describe la estructura de la base de datos completa, sin preocuparse de cómo se guarda físicamente.
3) Nivel externo (vista): Cómo los usuarios finales ven los datos según sus necesidades.

Interno = cómo se guarda | Conceptual = qué existe | Externo = qué ve cada usuario.

### 2. *¿Qué significa el acrónimo ACID? ¿Cuándo un gestor de base de datos se considera ACID Compliant?*
ACID describe las propiedades que garantizan la confiabilidad de las transacciones en bases de datos:
**A – Atomicity (Atomicidad)**: La transacción se ejecuta toda o nada.
**C – Consistency (Consistencia)**: Al terminar, la BD pasa de un estado válido a otro válido.
**I – Isolation (Aislamiento)**: Transacciones concurrentes no interfieren entre sí.
**D – Durability (Durabilidad)**: Una vez confirmada, la transacción persiste aunque haya fallos.
Un gestor es ACID Compliant cuando asegura que todas las transacciones cumplen estas cuatro propiedades, garantizando integridad y fiabilidad en entornos multiusuario.

### 3. *¿Para qué utiliza el sistema de gestión de bases de datos el diccionario de datos al ejecutar una sentencia de definición de estructura (DDL)?*
El diccionario de datos contiene metadatos sobre la estructura de la base de datos (tablas, columnas, tipos de datos, restricciones, usuarios, etc.).
Cuando se ejecuta una sentencia DDL (Data Definition Language), como CREATE TABLE, ALTER TABLE o DROP TABLE, el DBMS lo usa para:
- Validar la definición (que los nombres de tablas/columnas no estén duplicados, que los tipos de datos sean correctos).
- Registrar cambios en la estructura dentro del diccionario de datos.
- Mantener consistencia de metadatos para futuras operaciones (por ejemplo, saber que una tabla nueva existe y qué columnas tiene).

En resumen el diccionario de datos se actualiza y consulta para garantizar que las sentencias DDL modifiquen la estructura de la BD de forma correcta y controlada.


# **RECUPERATORIO 2024**
### 1. *¿Qué es el manejador de bases de datos? ¿Cuáles son sus principales tareas?*
Es el software intermediario entre los datos físicos y los programas/usuarios. Coordina el acceso, manipulación e integridad de la información para que el sistema sea seguro y eficiente.
Sus principales funciones son:
- Interacción con archivos → Traduce sentencias DML a comandos de bajo nivel; gestiona almacenamiento y recuperación.
- Integridad → Aplica reglas y restricciones (ej: saldo mínimo en cuenta).
- Seguridad → Controla accesos y permisos de usuarios.
- Respaldo y recuperación → Protege ante fallos con logs, replicación, copias.
- Control de concurrencia → Maneja accesos simultáneos evitando inconsistencias.


### 2. *Definir las restricciones de “Primary key” y “Unique”. Describir similitudes y diferencias*
Primary Key (Clave primaria): Es un campo (o conjunto de campos) que identifica de manera única cada fila en una tabla.
- No puede ser nulo (NOT NULL).
- Solo puede haber una clave primaria por tabla.

Unique (Única): Es una restricción que asegura que los valores en una columna (o conjunto de columnas) no se repitan.
- Sí puede aceptar valores nulos (dependiendo del DBMS).
- Una tabla puede tener varias restricciones UNIQUE.

**Similitudes**
-- Ambos garantizan que no haya valores duplicados.
-- Ambos ayudan a mantener la integridad de los datos.

**Diferencias**
-- La Primary Key no acepta nulos; el Unique normalmente sí.
-- Solo puede haber una Primary Key por tabla, pero se pueden definir múltiples Unique.
-- La Primary Key suele usarse como identificador principal de la fila, mientras que Unique solo asegura unicidad.

### 3. *¿Para qué usa el sistema de gestión de bases de datos el diccionario de datos al ejecutar una sentencia de manejo de datos (DML)?*
El diccionario de datos es un repositorio interno del DBMS que contiene metadatos: información sobre la estructura y definición de la base de datos (tablas, columnas, tipos de datos, restricciones, índices, usuarios, permisos, etc.).

Cuando se ejecuta una sentencia DML (Data Manipulation Language), como INSERT, UPDATE o DELETE, el DBMS consulta el diccionario de datos para:
- Verificar la estructura de la tabla (qué columnas existen, tipos de datos, restricciones).
- Aplicar reglas de integridad (Primary Key, Foreign Key, Unique, etc.).
- Comprobar permisos del usuario que ejecuta la sentencia.
- Actualizar estadísticas y metadatos relacionados con la operación realizada.
En resumen, el diccionario de datos actúa como “guía” del DBMS para ejecutar correctamente las operaciones sobre los datos.


# **PARCIAL 2023**
### 1. *Indique y describa cuáles son los niveles de abstracción de la información en los sistemas de bases de datos.*
Una base de datos presenta 3 niveles de abstracción, en función de cómo se accede y administra la información. En nivel más bajo corresponde al nivel físico, y describe la forma en la que el sistema operativo almacena físicamente los datos. El nivel medio corresponde al nivel conceptual, en donde se describen las relaciones entre los datos almacenados, y el nivel alto corresponde al nivel de visión, en donde el usuario interactúa con la información a través de múltiples vistas para la base de datos.

### 2. *Indique qué objetos de un modelo conceptual se transforman en tablas dentro de una base de datos.*
Las entidades de un MCD serán las que se transforman en tablas en el MFD, y también las relaciones de muchos a muchos(m-n), ya que a partir de una ocurrencia de una no se puede determinar la ocurrencia de la otra en la relación. Por ejemplo, en el mcd anterior, entre ACTUACIÓN y PERSONA a partir de una persona no puedo determinar la actuación correspondiente, ni viceversa; por lo tanto, se crea una tabla que exprese el vínculo entre esas entidades.

### 3. *Defina qué es el diccionario de datos de una base de datos e indique cómo se puede manipular para insertar nuevos datos, modificarlos o eliminarlos.*
El diccionario de datos es el “repositorio” del DBMS, es decir, el lugar en donde se almacena la información sobre la estructura de la base de datos (metadatos). El diccionario se encarga de guardar información sobre la estructura de la base de datos (tablas, claves primarias y ajenas, índices, vistas, etc) y de gestionar a los usuarios y sus permisos para garantizar la seguridad y la integridad de los datos almacenados. Para modificar, insertar o eliminar datos se utilizan los comandos de DML update, insert y drop respectivamente.

# **RECUPERATORIO 2023**
### 1. *¿Qué es una clave subrogada?*
Una clave subrogada (o surrogate key) es un identificador único artificial, generado por el sistema, que se utiliza como clave primaria en una tabla.
- No tiene un significado propio en el mundo real, solo sirve para identificar registros.
- Suele implementarse con campos autonuméricos (IDENTITY en SQL Server, SERIAL en PostgreSQL, AUTO_INCREMENT en MySQL) o mediante UUIDs.
- Se utiliza cuando no hay un atributo natural que sirva como clave primaria o cuando las claves naturales son demasiado grandes/compuestas.

Ejemplo: en una tabla de empleados, en vez de usar (DNI, País, FechaNacimiento) como clave compuesta, se crea un campo EmpleadoID autoincremental.

### 2. *¿Qué tipo de páginas constituye el último nivel de un índice clustered?*
Un índice clustered organiza físicamente los datos de la tabla en disco siguiendo el orden de la clave del índice.
- En su estructura tipo árbol-B o árbol-B+, los nodos internos contienen claves de búsqueda y punteros.
- El último nivel (hojas) no apunta a filas de tabla, sino que contiene directamente los datos completos de la tabla

Por eso se dice que en un índice clustered, la tabla está “indexada” en sí misma.

### 3. *¿Qué ocurre si una restricción DEFAULT contradice una de CHECK?*
La restricción DEFAULT asigna un valor automático a una columna cuando no se especifica en un INSERT.
La restricción CHECK valida que los valores cumplan una condición lógica definida.
Si el valor por defecto (DEFAULT) viola la condición impuesta por CHECK, entonces:
- El DBMS rechazará la inserción cuando intente usar ese valor por defecto.
- En la práctica, el DEFAULT nunca se podrá aplicar porque siempre será invalidado por el CHECK.

Ejemplo:
    `Edad INT DEFAULT -1 CHECK (Edad >= 0);`
Si se inserta un registro sin especificar Edad, el DEFAULT (-1) intenta aplicarse, pero el CHECK lo bloquea.

# **PARCIAL 2019**
### 1. *Indique y describa cuáles son los niveles de abstracción de la información en los sistemas de bases de datos.*
### 2. *Indique qué objetos de un modelo conceptual se transforman en tablas de una base de datos.*
### 3. *Defina qué es el diccionario de datos de una base de datos e indique cómo se puede manipular para insertar nuevos datos, modificarlos o eliminarlos.*

        Son las mismas que el Parcial 2023 

# **PARCIAL 2025**
### 1. *Indicar y describir los niveles de abstracción de la información en los sistemas de bases de datos.*
1. **Nivel físico** (interno): Describe cómo se almacenan realmente los datos en el disco, incluyendo archivos, índices y estructuras de almacenamiento.
2. **Nivel lógico** (conceptual): Representa la estructura completa de la base de datos sin preocuparse por el almacenamiento físico, es decir, define qué datos existen y cómo se relacionan.
3. **Nivel externo** (vista): Define cómo los usuarios finales acceden y ven los datos según sus necesidades particulares.
**Resumen sencillo:**
    - **Interno**: cómo se guarda.
    - **Conceptual**: qué datos existen.
    - **Externo**: qué ve cada usuario.

### 2. *Indicar cuáles son los modelos conceptuales que se transforman en tablas dentro de una base de datos.*
Las **entidades** de un Modelo Conceptual de Datos (MCD) se transforman en tablas en el Modelo Físico de Datos (MFD).
Las **relaciones de tipo muchos a muchos (m:n)** también se transforman en tablas intermedias, porque no se puede determinar la correspondencia de las ocurrencias solo desde una de las entidades.
Ejemplo: Si hay una relación entre ACTUACIÓN y PERSONA de tipo m:n, se crea una tabla que exprese esta relación, ya que a partir de una persona no se puede determinar todas sus actuaciones y viceversa.

### 3. *¿Cuáles son los comandos que permiten insertar, modificar o eliminar elementos en el diccionario de datos?*
**INSERT**: Agrega nuevos elementos al diccionario de datos (por ejemplo, nuevas tablas o registros).
**UPDATE**: Modifica elementos existentes en el diccionario de datos (por ejemplo, cambiar atributos de una tabla).
**DELETE**: Elimina elementos del diccionario de datos (por ejemplo, borrar tablas o atributos).

**Nota**: *En muchos sistemas, el diccionario de datos es gestionado internamente, y estos comandos se usan principalmente a través de sentencias DDL (Data Definition Language) como CREATE, ALTER y DROP.*

# **TEMAS PREGUNTAS**
### Bloque 1 – Niveles de abstracción y modelado
1. Indique y describa cuáles son los niveles de abstracción de la información en los sistemas de bases de datos.
2. Indique qué objetos de un modelo conceptual se transforman en tablas de una base de datos.
3. Describa los tres niveles de abstracción de datos de un sistema de base de datos. Proporcione un ejemplo para cada nivel, mostrando cómo los mismos datos pueden verse de manera diferente según el nivel de abstracción.

### Bloque 2 – Diccionario de datos
1. Defina qué es el diccionario de datos de una base de datos e indique cómo se puede manipular para insertar nuevos datos, modificarlos o eliminarlos.
2. ¿Para qué utiliza el sistema de gestión de bases de datos el diccionario de datos al ejecutar una sentencia de manejo de datos (DML)?
3. ¿Para qué utiliza el sistema de gestión de bases de datos el diccionario de datos al ejecutar una sentencia de definición de estructura (DDL)?

### Bloque 3 – Claves y restricciones
1. ¿Qué es una clave subrogada?
2. Defina las restricciones Primary Key y Unique. Describa similitudes y diferencias.
3. ¿Qué ocurre si una restricción DEFAULT contradice una de CHECK?

### Bloque 4 – Índices
1. ¿Qué tipo de páginas constituye el último nivel de un índice clustered?

###  Bloque 5 – Propiedades y cumplimiento
1. ¿Qué significa el acrónimo ACID? ¿Cuándo un gestor de base de datos se considera ACID Compliant?

### Bloque 6 – Gestión de bases de datos
1. ¿Qué es el manejador de bases de datos? Indique cuáles son sus principales tareas.
