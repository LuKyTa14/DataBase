# 📚 Administración y Aspectos Internos de BBDD

## 1. Entornos de Desarrollo

| Entorno | Propósito Principal | Criterio Clave |
| :--- | :--- | :--- |
| **Desarrollo** | Creación y pruebas iniciales del código de la aplicación. | Debe **replicar** la configuración de Producción. |
| **Prueba (QA)** | Verificación de funcionalidad, estabilidad y cumplimiento de requisitos. | Pruebas **controladas** por desarrolladores/usuarios. |
| **Producción** | Entorno **accesible a los usuarios finales** (sistema en operación real). | Mínimos inconvenientes si el proceso previo fue correcto. |


## 2. Tipos de Usuarios de una BBDD

| Perfil | Conocimiento y Acceso | Rol Específico |
| :--- | :--- | :--- |
| **Naif** | Sin conocimientos técnicos ni de SQL. | Accede indirectamente a través de la **aplicación final**. |
| **Ocasional** | Conocimientos **básicos de SQL**; permisos limitados. | Realiza consultas o exploraciones puntuales. |
| **Especializado** | Avanzados. Desarrollan aplicaciones de BBDD **no convencionales** (CAD, sistemas expertos). | Maneja datos complejos (imágenes, audio). |
| **Sofisticado** | Analistas o técnicos. Dominan herramientas de análisis (**OLAP**). | Realiza consultas avanzadas para resumir información. |
| **Desarrollador** | Programa aplicaciones para interactuar con la BBDD. | Permisos varían según el entorno (Dev, Test, Prod). |
| **Aplicación** | **Usuario técnico** creado solo para la conexión de una *app*. | Acceso restringido a las operaciones que la aplicación requiere. |
| **Diseñador** | Define modelos (**conceptual, lógico, físico**); crea esquemas iniciales. | Entrega el modelo al DBA para la implementación. |
| **DBA** | **Administrador** de Base de Datos. | Responsable de **mantener, proteger y optimizar** el sistema. |
| **SysAdmin** | Administrador de Sistemas. | Se ocupa de **hardware, SO y recursos** (memoria, almacenamiento). |

## 3. Tareas y Funciones del DBA

El DBA es responsable de la disponibilidad, integridad, seguridad y rendimiento de la BBDD.

* **Instalación y Configuración:** Instalar, actualizar y aplicar parches al software DBMS.
* **Estructura y Almacenamiento:** Crear estructuras, gestionar *tablespaces* y planificar el espacio.
* **Seguridad:** Gestionar **usuarios y permisos** (acceso y control).
* **Operación:** Ejecutar y verificar **copias de seguridad** y scripts SQL.
* **Rendimiento:** Monitorear y **optimizar el rendimiento** (*tuning*).


## 4. Configuración y Tuning del DBMS

El *Tuning* busca optimizar rendimiento, estabilidad y seguridad mediante ajustes en:

* **Memoria:** Definir *Buffers*, memoria para ordenamiento y *pools* de conexión.
* **Almacenamiento:** Definir ubicación de archivos de datos/logs y **Tablespaces** (ubicaciones físicas personalizadas para objetos).
* **Red:** Definir IP, protocolos, puertos y límites de conexión.

### Archivos de Configuración (PostgreSQL)

| Archivo | Contenido | Impacto de Cambios |
| :-- | :-- | :-- |
| `postgresql.conf` | Parámetros principales (memoria, rutas, rendimiento). | Requiere **reiniciar o recargar** el servicio. |
| `pg_hba.conf` | Reglas de **autenticación y acceso** (seguridad). | Requiere **reiniciar o recargar** el servicio. |


## 5. Roles y Seguridad

* **Roles:** En PostgreSQL, usuarios, grupos y roles son equivalentes. El rol es el dueño de los objetos.
* **Buena Práctica:** Aplicar el **Principio de Privilegios Mínimos**.
    * Crear **Roles por tipo de uso** (ej: `readonly`, `readwrite`).
    * Asignar estos roles a los usuarios (ej: `app_user`).
    * **Evitar usar el superusuario** para tareas de aplicación.


## 6. Tipos de Copias de Seguridad (Backup)

| Tipo | Contenido de la Copia | Restauración | Eficiencia |
| :--- | :--- | :--- | :--- |
| **FULL** | **Toda** la base de datos en cada ejecución. | **Solo** el último archivo Full. | Más rápida restauración, mayor consumo de tiempo/espacio en copia. |
| **DIFERENCIAL** | Cambios **desde la última copia FULL**. | Última Full **+ Última Diferencial**. | Menor tiempo/espacio en copia que Full. |
| **INCREMENTAL**| Cambios **desde el último backup** (Full o Incremental). | Última Full **+ TODOS** los Incrementales posteriores. | **Más eficiente** en espacio y más rápida en copia. Más lenta y compleja restauración. |