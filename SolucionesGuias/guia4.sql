/*GUIA 2 - ADM. DE PERSONAL */

/*Tablas nivel 1*/

CREATE TABLE PAIS (
    id_pais INTEGER NOT NULL,
    cod_pais INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT pk_pais PRIMARY KEY (id_pais)
);

CREATE TABLE LOCALIDAD (
    id_localidad INTEGER NOT NULL,
    cod_localidad INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT pk_localidad PRIMARY KEY (id_localidad)
);

CREATE TABLE TIPO_DOMICILIO (
    id_tipodomicilio INTEGER NOT NULL,
    cod_tipodomicilio INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT pk_tipodomicilio PRIMARY KEY (id_tipodomicilio)
);

CREATE TABLE FUNCION (
    id_funcion INTEGER NOT NULL,
    cod_funcion INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT pk_funcion PRIMARY KEY (id_funcion)
);

CREATE TABLE TIPO_PERSONAJURIDICA (
    id_tipopj INTEGER NOT NULL,
    cod_tipopj INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    CONSTRAINT pk_tipopj PRIMARY KEY (id_tipopj)
);
