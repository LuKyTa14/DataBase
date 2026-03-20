-- Ejercicio SQL
-- Dadas las siguientes tablas con registros cargados:
--
-- CREATE TABLE persona (
--     tipo CHAR(1) CONSTRAINT chk_tipo CHECK (tipo IN ('A', 'B', 'C')),
--     numero INTEGER,
--      ....
--     CONSTRAINT pk_persona PRIMARY KEY (tipo, numero)
-- );
--
-- CREATE TABLE profesor (
--     nro_legajo INTEGER,
--     tipo_legajo CHAR(1) NOT NULL,
--     numero_legajo INTEGER NOT NULL,
--      ....
--     CONSTRAINT pk_profesor PRIMARY KEY (nro_legajo),
--     CONSTRAINT unq_profesor_persona UNIQUE (tipo_legajo, numero_legajo),
--     CONSTRAINT fk1_profesor_persona FOREIGN KEY (tipo_legajo, numero_legajo) REFERENCES persona (tipo, numero)
-- );
--
-- Escribir la secuencia de comandos en el orden correspondiente
-- para modificar la validación del tipo de documento, permitiendo
-- los valores 'A', 'B' y 'C', y actualizar los registros existentes
-- en la tabla persona: los de tipo 'A' deben pasar a '1', 
-- 'B' deben pasar a '2'y luego a 'C' a '3'.

-- SOLUCION

-- 1️⃣ Quitar la foreign key de profesor que referencia a persona
ALTER TABLE profesor DROP CONSTRAINT fk1_profesor_persona;

-- 2️⃣ Quitar el check constraint de persona
ALTER TABLE persona DROP CONSTRAINT chk_tipo;

-- 3️⃣ Crear un nuevo check constraint para los valores '1', '2', '3'
ALTER TABLE persona
    ADD CONSTRAINT chk_tipo CHECK (tipo IN ('1', '2', '3'));

-- 4️⃣ Actualizar los valores existentes en persona
UPDATE persona
    SET tipo = CASE tipo
              WHEN 'A' THEN '1'
              WHEN 'B' THEN '2'
              WHEN 'C' THEN '3'
              ELSE tipo
           END;

-- 5️⃣ Volver a crear la foreign key en profesor
ALTER TABLE profesor
    ADD CONSTRAINT fk1_profesor_persona FOREIGN KEY (tipo_legajo, numero_legajo) REFERENCES persona (tipo, numero);
