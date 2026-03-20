# 🧩 Guía de Roles, Usuarios y Permisos en PostgreSQL

## Roles, Usuarios y Grupos

### 📌 Concepto
En PostgreSQL, **todo usuario es un rol**, y un rol puede tener o no privilegio de *LOGIN*.
- Si tiene `LOGIN`, puede conectarse a la base (es un usuario).
- Si no tiene `LOGIN`, sirve como *grupo de roles* (para organizar permisos).

---

### 🧱 Crear roles y usuarios

```sql
-- Rol sin login (grupo)
CREATE ROLE desarrollador;

-- Usuario con login
CREATE ROLE afernandez WITH LOGIN PASSWORD 'Pass123';

-- Usuario superusuario
CREATE ROLE dba_mariaalvarez WITH SUPERUSER LOGIN PASSWORD 'PassMaria';
```

✅ **Cuándo usar:**
- Roles sin login → agrupar permisos.
- Usuarios con login → personas o aplicaciones que se conectan.

---

### 👥 Asignar usuarios a roles (grupos)

```sql
GRANT desarrollador TO afernandez;
```

🔹 Un usuario puede pertenecer a varios grupos.  
🔹 Los permisos del grupo se heredan automáticamente.

---

### 🧹 Eliminar o desactivar usuarios

```sql
-- Revocar de grupo
REVOKE desarrollador FROM afernandez;

-- Revocar conexión
REVOKE CONNECT ON DATABASE gestion_prod FROM afernandez;

-- Eliminar usuario
DROP ROLE afernandez;

-- O solo deshabilitar (más seguro)
ALTER ROLE afernandez WITH NOLOGIN;
```

---

## Permisos sobre Bases, Esquemas y Tablas

PostgreSQL tiene **niveles de permisos**:
1. Base de datos  
2. Esquema  
3. Tablas (y secuencias)

---

### 🏛️ Permisos sobre la base de datos

```sql
GRANT CONNECT ON DATABASE gestion_dev TO desarrollador;
REVOKE CONNECT ON DATABASE gestion_dev FROM mperez;
```

📘 Permite (o no) que el rol se conecte a la base.

---

### 📂 Permisos sobre esquemas

```sql
GRANT USAGE ON SCHEMA persona TO desarrollador;  -- acceder
GRANT CREATE ON SCHEMA persona TO desarrollador; -- crear objetos
```

📘 Sin `USAGE`, aunque tengas permisos sobre tablas, **no podés acceder al esquema**.

---

### 📋 Permisos sobre tablas

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA persona, producto, venta
TO appventas;
```

🔹 `SELECT` → leer datos  
🔹 `INSERT` → agregar filas  
🔹 `UPDATE` → modificar  
🔹 `DELETE` → borrar  
🔹 `TRUNCATE` → vaciar tabla  
🔹 `REFERENCES` → crear claves foráneas  
🔹 `TRIGGER` → crear disparadores  

---

### 🔢 Permisos sobre secuencias (IDs autoincrementales)

```sql
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA persona, producto, venta TO desarrollador;
```

Sin esto, el usuario no puede usar columnas tipo `SERIAL` o `GENERATED`.

---

## Permisos por defecto (para futuras tablas)

```sql
ALTER DEFAULT PRIVILEGES IN SCHEMA persona, producto, venta
GRANT ALL ON TABLES TO desarrollador;

ALTER DEFAULT PRIVILEGES IN SCHEMA persona, producto, venta
GRANT ALL ON SEQUENCES TO desarrollador;
```

📘 Así, cualquier tabla nueva hereda los permisos automáticamente.

---

## Revocar permisos

```sql
REVOKE INSERT, UPDATE, DELETE ON persona.persona FROM appventas;
REVOKE CONNECT ON DATABASE gestion_prod FROM mperez;
```

---

## Orden y buenas prácticas

💡 **Orden recomendado:**
1. Crear roles y usuarios  
2. Conceder acceso a la base (`CONNECT`)  
3. Dar permisos de esquema (`USAGE`, `CREATE`)  
4. Dar permisos de tabla y secuencia  
5. Configurar *default privileges*  

---

## 🧠 Resumen mental rápido

| Nivel | Comando base | Qué permite hacer |
|-------|---------------|------------------|
| Base de datos | `GRANT CONNECT ON DATABASE ...` | Conectarse |
| Esquema | `GRANT USAGE, CREATE ON SCHEMA ...` | Acceder o crear objetos |
| Tablas | `GRANT SELECT, INSERT, UPDATE, DELETE ...` | Manipular datos |
| Secuencias | `GRANT ALL PRIVILEGES ON SEQUENCES ...` | Usar IDs automáticos |
| Futuro | `ALTER DEFAULT PRIVILEGES ...` | Permisos automáticos |
| Revocar | `REVOKE ... FROM ...` | Quitar permisos |

---

## 🧑‍💻 Ejemplo completo típico

```sql
-- Acceso base
GRANT CONNECT ON DATABASE gestion_dev TO desarrollador;

-- Esquemas
GRANT USAGE, CREATE ON SCHEMA persona, producto, venta TO desarrollador;

-- Tablas y secuencias actuales
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA persona, producto, venta TO desarrollador;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA persona, producto, venta TO desarrollador;

-- Tablas y secuencias futuras
ALTER DEFAULT PRIVILEGES IN SCHEMA persona, producto, venta
GRANT ALL PRIVILEGES ON TABLES TO desarrollador;

ALTER DEFAULT PRIVILEGES IN SCHEMA persona, producto, venta
GRANT ALL PRIVILEGES ON SEQUENCES TO desarrollador;
```

---
