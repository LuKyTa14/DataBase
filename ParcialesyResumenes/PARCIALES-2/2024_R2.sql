-- Ejercicio 1: Actualización de estructura y pasaje de datos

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

---

-- Ejercicio 2: Función PostgreSQL --> f_calcular_promedio_facturacion()
create or replace function f_calcular_promedio_facturacion(
    anio int,
    mes int,
    p_marca varchar(50)
) 
returns numeric as $$ 
declare
    v_promedio numeric;
    v_marca varchar(50); 

begin 
    -- Validar marca si es específica
    if p_marca <> '*' then
        select id_marca into v_id_marca
        from marca m
        where m.descripcion = p_marca;

        if v_id_marca is null then 
            raice exepcion 'La marca no existe';
        end if;
    end if;
    
    -- Calcular el promedio
    select avg(sub.total_factura) into v_promedio
        from (
            select
                f.id,
                SUM(df.cantidad * df.precio_unitario) AS total_factura
            from factura f
            join factura_detalle df on f.id = df.id_factura
            join factura_estado fe on f.id = fe.id_factura
            join producto p on p.id = df.id_producto
            join marca m on m.id = p.id_marca
            where 
                e.tipo_estado = 'OK'
                and extract(year from f.fecha_registro)
                and extract(month from f.fecha_registro)
                and (m.descripcion = v_marca or v_marca = '*')
            group by f.id
        ) sub;

    returns v_promedio;
end;
$$ language plpgsql; 

-- Promedio de facturación de todas las marcas en marzo de 2022
SELECT f_calcular_promedio_facturacion(2022, 3, '*');


-- rta (profesor):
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


-- Ejercicio 3: Facturación mensual a clientes