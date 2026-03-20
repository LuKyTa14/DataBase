-- Pregunta 1
SELECT
  pr.descripcion      AS provincia,
  l.descripcion       AS localidad,
  s.codigo            AS sucursal_codigo,
  s.descripcion       AS sucursal,
  pf.apellido,
  pf.nombre
FROM persona.sucursal s
JOIN persona.localidad l ON l.id  = s.id_localidad 
JOIN persona.provincia pr ON pr.id = l.id_provincia 
LEFT JOIN persona.empleado e ON e.id_sucursal = s.id
LEFT JOIN persona.persona_fisica pf ON pf.id = e.id_persona_fisica 
ORDER BY
  pr.descripcion,
  l.descripcion,
  s.descripcion,
  pf.apellido,
  pf.nombre;


-- Pregunta 2
SELECT
  c.codigo                       AS cliente_codigo,
  per.tipo                       AS persona_tipo,  -- 'FISICA' | 'JURIDICA'
  per.codigo                     AS persona_codigo,
  per.fecha_alta                 AS persona_fecha_alta,
  per.email,
  per.domicilio,
  loc.descripcion                AS localidad, -- Nombre de la localidad 
  prov.descripcion               AS provincia,

  -- Datos de persona física
  pf.apellido,
  pf.nombre,
  pf.tipo_documento,
  pf.numero_documento,
  pf.cuil,

  -- Datos de persona jurídica
  pj.denominacion                AS razon_social,
  pj.cuit

FROM persona.cliente c
JOIN persona.persona per ON per.id = c.id_persona
LEFT JOIN persona.localidad loc ON loc.id = per.id_localidad
LEFT JOIN persona.provincia prov ON prov.id = loc.id_provincia
LEFT JOIN persona.persona_fisica pf ON pf.id_persona = per.id
LEFT JOIN persona.persona_juridica pj ON pj.id_persona = per.id

-- Ordenar:
-- 	Si es persona física: por apellido y nombre (primero Garcia Emily y despues Garcia Steven)
-- 	Si es persona jurídica: por razón social
ORDER BY
  CASE WHEN per.tipo = 'FISICA'   THEN pf.apellido     END,
  CASE WHEN per.tipo = 'FISICA'   THEN pf.nombre       END,
  CASE WHEN per.tipo = 'JURIDICA' THEN pj.denominacion END;