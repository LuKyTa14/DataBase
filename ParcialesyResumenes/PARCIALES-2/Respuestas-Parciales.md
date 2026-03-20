# Parcial 2024

**1. ¿Se necesitan permisos específicos para que un usuario ejecute un trigger en una base de datos? Justificar la respuesta. Si corresponde, indicar el comando para otorgar estos permisos.**

No se otorgan permisos de ejecución para los **triggers** a los usuarios, ya que los triggers no se ejecutan directamente por acción de un usuario, sino como consecuencia automática de un evento específico (como una inserción, actualización o eliminación).

Debido a esta naturaleza, los triggers se disparan automáticamente cuando ocurre el evento definido, independientemente de quién realice la operación que activa el trigger. Por lo tanto, **no existe un comando para otorgar permisos de ejecución sobre triggers**, ya que su activación no depende de una invocación explícita por parte del usuario.

---

**2. ¿Qué es un cursor y para qué se utiliza? Describir su utilidad y mencionar las principales sentencias vinculadas al uso de cursores en PostgreSQL o SQL Server.**

Un **cursor** es un objeto de base de datos que permite manipular filas de datos de una consulta de forma individual (fila por fila). Son útiles para operaciones complejas en las que cada fila necesita ser procesada secuencialmente, y no pueden abordarse adecuadamente con una simple operación de conjunto.

**Definición conceptual:** Un cursor es una estructura que representa el contexto de ejecución de una consulta `SELECT`, manteniendo un puntero al conjunto de filas que se están procesando.

**Utilidad de los cursores:**

- **Procesamiento de datos fila por fila:** útiles cuando se necesita realizar operaciones secuenciales o lógicas en cada fila de una consulta. Por ejemplo, para ejecutar cálculos complejos o actualizaciones en cada registro de un conjunto de datos.
- **Operaciones que no se pueden realizar en conjunto:** Cuando el procesamiento en bloque no es adecuado, los cursores permiten aplicar condiciones o transformaciones únicas en cada fila de manera controlada.
- **Iteración controlada en entornos críticos:** Si una operación en varias filas depende de resultados individuales, los cursores facilitan la lógica y la consistencia.

**Sentencias principales (PostgreSQL / SQL Server):**

| Sentencia | Descripción |
| :--- | :--- |
| **DECLARE** | Define un cursor asociado a una consulta específica. |
| **OPEN** | Abre el cursor, preparando los datos seleccionados para su recorrido. |
| **FETCH** | Recupera la siguiente fila del cursor, permitiendo procesar cada fila una por una. |
| **CLOSE** | Cierra el cursor y libera los recursos asociados. |
| **DEALLOCATE** | (Solo en SQL Server) Libera completamente el cursor de la memoria. |

---

**3. ¿Qué es un tablespace en PostgreSQL? Explicar para qué sirve. Crear un tablespace en una carpeta del disco “E:” para guardar los datos, y otro en el disco “F:” para almacenar los índices. Aparte de ambas sentencias de creación, poner un ejemplo de cada caso, para mover una tabla y un índice a su tablespace correspondiente.**

Los **tablespaces** permiten a los administradores definir *ubicaciones físicas personalizadas* dentro del sistema de archivos para almacenar objetos de la base de datos. Esto *brinda flexibilidad y control sobre la distribución de datos*, optimizando el uso del hardware
disponible.

Por ejemplo:
- Un **índice muy utilizado** puede ubicarse en un disco rápido y de alta disponibilidad.
- Una **tabla histórica o de bajo** uso puede almacenarse en un sistema más lento y económico.

Además, si la partición donde se encuentra el clúster se queda sin espacio, el DBA puede crear un nuevo tablespace en otra partición ycontinuar operando sin interrumpir el servicio.

***Sentencias de Creación y Ejemplos (PostgreSQL):***
```sql
-- 1. Creación de Tablespace para Datos
CREATE TABLESPACE PGDatos LOCATION 'e:/PG/DatosPostgreSQL';

-- 2. Creación de Tablespace para Índices
CREATE TABLESPACE PGIndices LOCATION 'f:/PG/IndicesPostgreSQL';

-- 3. Creación de objetos de ejemplo
CREATE TABLE tabla (codigo smallint);
CREATE INDEX idx_tabla ON tabla(codigo);

-- 4. Mover una tabla al tablespace de datos
ALTER TABLE tabla SET TABLESPACE PGDatos;

-- 5. Mover un índice al tablespace de índices
ALTER INDEX idx_tabla SET TABLESPACE PGIndices;
```

<div style="page-break-after: always;"></div>

# Recuperatorio 2024

#### Ejercicio 5: SQL Dinámico.
```sql
CREATE TABLE inventario.inventario (
    id bigint NOT NULL,
    id_producto bigint NOT NULL,
    cantidad integer NOT NULL,
    fecha_actualizacion timestamp NOT NULL DEFAULT NOW(),
    CONSTRAINT inventario_pk PRIMARY KEY (id),
    CONSTRAINT inventario_producto_fk FOREIGN KEY (id_producto) REFERENCES producto.producto (id)
);
```
**a. Ejemplo con aislamiento Serializable:**
El nivel de aislamiento Serializable en PostgreSQL garantiza que las transacciones concurrentes se ejecuten como si fueran secuenciales, evitando fenómenos como lecturas sucias, lecturas no repetibles o phantom reads.
Escenario práctico: Dos clientes compran el mismo producto al mismo tiempo. Queremos evitar que ambos vean stock suficiente y confirmen la venta duplicada.

```sql
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Consultar stock actual
SELECT cantidad 
FROM inventario.inventario 
WHERE id_producto = 100;

-- Supongamos que hay 5 unidades
-- Intentar descontar 2
UPDATE inventario.inventario
SET cantidad = cantidad - 2,
    fecha_actualizacion = NOW()
WHERE id_producto = 100;

COMMIT;
```
**b. Ejemplo con bloqueo pesimista:**
El bloqueo pesimista consiste en bloquear explícitamente la fila para que nadie más pueda leerla o modificarla hasta que termine la transacción

```sql
BEGIN;
-- Bloquear la fila del producto
SELECT cantidad 
FROM inventario.inventario
WHERE id_producto = 100
FOR UPDATE;
-- Ahora nadie más puede modificar esta fila hasta que termine la transacción

-- Descontar stock
UPDATE inventario.inventario
SET cantidad = cantidad - 2,
    fecha_actualizacion = NOW()
WHERE id_producto = 100;

COMMIT;
```

**c. ¿Qué bloqueos se generan?**
- Serializable:
PostgreSQL usa bloqueos más “lógicos”: crea dependencias entre transacciones y, si detecta conflicto, aborta una de ellas. No bloquea filas inmediatamente, sino que aplica control de concurrencia multiversión (MVCC) y chequea al final si la ejecución fue equivalente a serial.
- Pesimista (FOR UPDATE):
Se genera un bloqueo de fila (row-level lock). Nadie más puede modificar esa fila hasta que termine la transacción

**d. ¿Cuándo se liberan los bloqueos?**
- Serializable:
Los bloqueos y verificaciones se mantienen hasta el COMMIT o ROLLBACK. Si hay conflicto, la transacción falla al intentar confirmar.
- Pesimista:
El bloqueo de fila se libera también al COMMIT o ROLLBACK.
- Diferencia clave:
En Serializable, puede que no haya bloqueo físico inmediato, pero sí un chequeo al final que puede abortar la transacción. En pesimista, el bloqueo es inmediato y evita que otros accedan a la fila hasta que termines.

***✅ En resumen:***
- Serializable: asegura consistencia “como si fuera secuencial”, pero puede abortar transacciones en conflicto.
- Pesimista: bloquea filas explícitamente, garantizando que nadie más las toque hasta que termines.
- En ambos casos los bloqueos se liberan al finalizar la transacción, pero el mecanismo es distinto.

---
#### Ejercicio 6: SQL Dinámico.

```sql
DECLARE 
    @fechaInicio DATE = '2022-01-01',@fechaFin DATE = '2022-12-31', @fecha DATE, @sql VARCHAR(300);
SET @fecha = @fechaInicio;
WHILE (@fecha <= @fechaFin)
BEGIN
    SET @sql = 'ALTER TABLE #ventas_por_producto ADD [' + CAST(YEAR(@fecha) AS VARCHAR(4)) + '-' + RIGHT('0' + CAST(MONTH(@fecha) AS VARCHAR(2)), 2) + '] NUMERIC(38, 2) NULL;';
    EXEC(@sql);
    SET @fecha = DATEADD(MONTH, 1, @fecha);
END;
```

**a. ¿Qué hace este fragmento de código? ¿Cuál es el nombre que asigna a las columnas?**

- Declara un rango de fechas (@fechaInicio a @fechaFin).
- Recorre mes a mes con un WHILE.
- En cada iteración construye dinámicamente un ALTER TABLE que agrega una columna nueva a la tabla temporal #ventas_por_producto.
- El nombre de la columna se arma concatenando año-mes en formato YYYY-MM.
- Ejemplo: 2022-01, 2022-02, … 2022-12.

**En resumen:** va creando una columna por cada mes dentro del rango de fechas, con nombre YYYY-MM.

**b. ¿Cuántas columnas se generarán si @fechaInicio y @fechaFin van desde '2000-06-01' a '2024-11-20'? ¿Cuál es el nombre de la primera y de la última columna generadas?**

Necesitamos contar los meses entre junio 2000 y noviembre 2024 inclusive.
- De junio 2000 a diciembre 2000 → 7 meses.
- De 2001 a 2023 completos → 23 años × 12 meses = 276 meses.
- De enero 2024 a noviembre 2024 → 11 meses.

**Total = 7 + 276 + 11 = 294 columnas**

**Respuestas:**
- El código agrega dinámicamente columnas a la tabla #ventas_por_producto, una por cada mes del rango, con nombres en formato YYYY-MM.
- Se generarán 294 columnas. La primera se llama 2000-06 y la última 2024-11.

---

#### Ejercicio 7: Administración de bases de datos
**Mencione al menos cuatro tipos de usuarios de bases de datos. Describa sus características; indique diferencias.**

Dentro de un sistema de gestión de bases de datos existen distintos tipos de usuarios, cada uno con conocimientos, permisos y responsabilidades diferentes. Entre ellos podemos mencionar:

1. **Usuario Naif**
- *Características*: Son usuarios finales sin conocimientos técnicos ni de SQL. Acceden a la base de datos únicamente a través de aplicaciones diseñadas para tareas específicas.
- *Diferencia*: Su interacción es indirecta y totalmente guiada por la aplicación, sin acceso directo a consultas.
  - Ejemplo: Un cajero bancario que utiliza la interfaz del sistema para realizar una transferencia.
2. **Usuario Ocasional**
- *Características*: Poseen conocimientos básicos de SQL y se conectan al servidor de bases de datos por períodos breves, con permisos limitados.
- *Diferencia*: A diferencia del usuario naif, sí tienen acceso directo a la base, pero de forma restringida y temporal.
  - Ejemplo: Un empleado que realiza consultas puntuales en una base de datos no crítica.
3. **Usuario Sofisticado**
- *Características*: Son analistas o profesionales técnicos que utilizan herramientas avanzadas de análisis (como OLAP) para visualizar y resumir información desde distintas perspectivas.
- *Diferencia*: No suelen programar aplicaciones, pero dominan el uso de consultas complejas y herramientas de análisis.
  - Ejemplo: Un analista de negocio que genera reportes multidimensionales.
4. **DBA (Database Administrator)**
- *Características*: Responsable de mantener, proteger y optimizar el sistema de bases de datos. Garantiza disponibilidad, integridad, seguridad y rendimiento. Supervisa la estructura física, usuarios y copias de seguridad.
- *Diferencia*: A diferencia de los demás perfiles, el DBA tiene control total sobre la base y es el encargado de su operación y seguridad.
  - Ejemplo: El administrador que gestiona permisos, realiza backups y monitorea el rendimiento del servidor.



<div style="page-break-after: always;"></div>

# Parcial 24
#### Ejercicio 1: Actualización de precios
```sql
do $$
declare 
	v_proveedor integer := 1742;  -- codigo_provedor
begin
	begin
 		-- Ajustar precios en un 15%
		update producto.producto p
		set precio_unitario = precio_unitario * 1.15
		from persona.proveedor pr
		where p.id_proveedor = pr.id and v_proveedor = pr.codigo;
	
		RAISE NOTICE 'Precios actualizados para proveedor %', v_proveedor;
	
		EXCEPTION
	        WHEN OTHERS THEN
	            RAISE WARNING 'Ocurrió un error al actualizar precios del proveedor %', v_proveedor;
	end;
end;
$$ language plpgsql;
```
#### Ejercicio 2: Consulta de ventas por sucursal
```sql
select
	s.codigo as codigo_sucursal,
	s.descripcion as nombre_sucursal,
	coalesce(p.descripcion, 'Provincia Desconocida') as provincia,
	coalesce(l.descripcion, 'Localidad Desconocida') as localidad,
	sum(f.total) as total_facturado
from venta.factura f 
join persona.empleado e on f.id_empleado = e.id 
join persona.sucursal s on e.id_sucursal = s.id
join persona.localidad l on s.id_localidad = l.id 
join persona.provincia p on l.id_provincia = p.id
where f.fecha_registro is not null
group by s.codigo, s.descripcion, provincia, localidad
order by total_facturado desc;
```
<div style="page-break-after: always;"></div>

#### Ejercicio 3: Creacion de vista para DW
```sql
CREATE OR REPLACE VIEW public.vista_facturacion_2022 AS
	SELECT
		c.codigo AS codigo_cliente,
		f.numero AS numero_factura,
		EXTRACT(YEAR FROM f.fecha_registro) AS año,
		EXTRACT(MONTH FROM f.fecha_registro) AS mes,
		EXTRACT(DAY FROM f.fecha_registro) AS dia,
		f.total AS total_facturado,
		p.codigo AS codigo_producto,
		fd.cantidad AS cantidad_vendida,
		fd.precio_unitario AS precio_unitario,
		p.costo_unitario AS costo_producto
	FROM venta.factura AS f
	JOIN persona.cliente AS c ON f.id_cliente = c.id
	JOIN venta.factura_detalle AS fd ON f.id = fd.id_factura
	JOIN producto.producto AS p ON fd.id_producto = p.id
	WHERE EXTRACT(YEAR FROM f.fecha_registro) > 2021
	and f.fecha_registro is not null
	order by numero_factura desc;
```

# Recuperatorio 24

#### Ejercicio 1: Actualización de estructura y pasaje de datos
```sql
  -- 1. Crear tabla factura estado
create table factura_estado (
  id bigint not null,
  id_factura bigint not null,
  item_estado integer not null,
  fechaHora_estado time not null,
  tipo_estado varchar(10) not null,
  observacion_estado varchar(255) null,

  constraint pk_factura_estado primary key (id),
  constraint fk1_factura_estado foreign key (id_factura) references factura(id)
  constraint chk_tipo_factura check(tipo_estado in ('ET', 'OK', 'AN')),
);

-- 2. Trasladar los datos
-- Estado inicial (ET)
INSERT INTO factura_estado (id_factura, item_estado, fechaHora_estado, tipo_estado)
SELECT id, 1, fecha_registro, 'ET'
FROM factura;

-- Estado confirmado (OK)
INSERT INTO factura_estado (id_factura, item_estado, fechaHora_estado, tipo_estado)
SELECT id, 2, fecha_confirmacion, 'OK'
FROM factura
WHERE fecha_confirmacion IS NOT NULL;

-- Estado anulado (AN)
INSERT INTO factura_estado (id_factura, item_estado, fechaHora_estado, tipo_estado)
SELECT id, 2, fecha_anulacion, 'AN'
FROM factura
WHERE fecha_anulacion IS NOT NULL;

-- 3. Agregar id_estado_factura a la tabla Factura 
alter table factura 
  add column id_estado_actual bigint,
  constraint fk3_factura foreign key (id_estado_actual) reference factura_estado(id);

update factura f
  set f.id_estado_actual = fe.id
  from factura_estado fe
  where fe.id = (
      select fe2.id
      from factura_estado fe2
      where fe2.id_factura = f.id
      order by fe2.fechaHora_estado desc
      limit 1 -- va a mostrar la ultima acutalizacion y esta actualizacion la guardamos en id_estado_actual
  )

-- 4. Eliminar informacion redundante
alter table factura
  drop column fecha_anulacion,
  drop column fecha_confirmacion;
```

#### Ejercicio 2: Función PostgreSQL --> f_calcular_promedio_facturacion()
```sql
CREATE OR REPLACE FUNCTION public.f_calcular_promedio_facturacion(p_anio integer, p_mes integer, p_marca character varying)
 RETURNS numeric
 LANGUAGE plpgsql
AS $$
DECLARE
    v_promedio_facturacion NUMERIC;
    v_marca_id BIGINT;
BEGIN
    -- Validar si se especificó una marca específica
    IF p_marca <> '*' THEN
        -- Verificar si la marca existe en la tabla producto.marca
        SELECT id INTO v_marca_id
        FROM producto.marca
        WHERE descripcion = p_marca;

        -- Si no existe, lanzar un error
        IF NOT FOUND THEN
            RAISE EXCEPTION 'La marca especificada no existe.';
        END IF;

        -- Calcular el promedio de facturación SOLO para productos de la marca específica
        SELECT AVG(fd.cantidad * fd.precio_unitario) INTO v_promedio_facturacion
        FROM venta.factura f
        JOIN venta.factura_detalle fd ON f.id = fd.id_factura
        JOIN producto.producto p ON fd.id_producto = p.id
        JOIN venta.factura_estado fe ON f.id_estado_actual = fe.id
        WHERE EXTRACT(YEAR FROM f.fecha_registro) = p_anio
          AND EXTRACT(MONTH FROM f.fecha_registro) = p_mes
          AND p.id_marca = v_marca_id
          AND fe.tipo_estado = 'OK'; -- Solo facturas confirmadas
    ELSE
        -- Calcular el promedio considerando todas las marcas
        SELECT AVG(total) INTO v_promedio_facturacion
        FROM venta.factura f
        JOIN venta.factura_estado fe ON f.id_estado_actual = fe.id
        WHERE EXTRACT(YEAR FROM f.fecha_registro) = p_anio
          AND EXTRACT(MONTH FROM f.fecha_registro) = p_mes
          AND fe.tipo_estado = 'OK'; -- Solo facturas confirmadas
    END IF;

    -- Retornar el promedio calculado (o 0 si no hay datos)
    RETURN COALESCE(v_promedio_facturacion, 0);
END;
$$;
-- Promedio de facturación de todas las marcas en marzo de 2022
SELECT f_calcular_promedio_facturacion(2022, 7, '*');
```

#### Ejercicio 3:  Facturación mensual a clientes
```sql
select 
	c.id as codigo_cliente,
	coalesce(pf.nombre || ' ' || pf.apellido, pj.denominacion) as nombre_cliente,
	extract(month from f.fecha_registro) as mes,
	sum(f.total) as total_facturado
from venta.factura f
join persona.cliente c on c.id = f.id_cliente
join persona.persona p on p.id = c.id_persona
left join persona.persona_fisica pf on p.id = pf.id_persona
left join persona.persona_juridica pj on p.id = pj.id_persona
where extract(year from f.fecha_registro) = 2023
group by c.id, pf.nombre, pf.apellido, pj.denominacion, mes
having sum(f.total) > (
			select avg(sub.promedio_mensual)*0.5 from (
				select 
					extract(month from f1.fecha_registro) as mes_prom,
					avg(f1.total) as promedio_mensual
				from venta.factura f1
				where extract(year from f1.fecha_registro) = 2023
				group by mes_prom
				) sub)
order by total_facturado desc;

-- Promedio mensual facturacion en 2023 (se puede probar para ver el promedio)
select avg(sub.promedio_mensual)*0.5 as prom50porciento from (
select 
	extract(month from f1.fecha_registro) as mes_prom,
	avg(f1.total) as promedio_mensual
from venta.factura f1
where extract(year from f1.fecha_registro) = 2023
group by mes_prom
) sub;
```

#### Ejercicio 4: Actualización de precios
```sql
create table producto.historial_precios(
	id BIGSERIAL not null primary key,
	id_producto bigint not null,
	fecha_hora TIMESTAMP not null,
	precio_anterior numeric not null,
	
	constraint fk_historial_precios foreign key (id_producto) references producto.producto(id)
);

-- funcion y creacion del trigger
CREATE OR REPLACE FUNCTION public.fun_registrar_cambio_precio()
 RETURNS trigger
AS $$
BEGIN
	IF NEW.precio_unitario <> OLD.precio_unitario THEN
	    -- Registrar el cambio de precio en la tabla historial_precios
	    INSERT INTO producto.historial_precios (id_producto, fecha_hora, precio_anterior)
	    VALUES (
	        NEW.id,                           -- Identificador del producto
	        CURRENT_TIMESTAMP,                -- Fecha y hora actual
	        OLD.precio_unitario               -- Precio anterior
	    );
	END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER tg_registrar_cambio_precio ON producto.producto;

create trigger tg_registrar_cambio_precio
before update of precio_unitario on producto.producto
for each row 
execute function public.fun_registrar_cambio_precio();
```