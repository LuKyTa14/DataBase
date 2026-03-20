create table provincia (
    codigoProvincia smallint not null,
    nomProv varchar(50) not null,
    constraint pk_provincia primary key (codigoProvincia)
);

create table localidad (
    codigoProvincia smallint not null, 
    codigoLocalidad integer not null,
    nomLoc varchar(50) not null,
    codPostal smallint null,
    constraint pk_localidad primary key (codProvincia, codLocalidad),
    constraint fk_localidad_provincia foreign key (codigoProvincia) references provincia(codigoProvincia)
);


CREATE TABLE TipoParentesco(
    codigoTipoParentesco INTEGER not NULL,
    nombreTipoParentesco VARCHAR(50) NOT NULL,
    CONSTRAINT pk_tipoParentesco PRIMARY KEY(codigoTipoParentesco)
);

CREATE TABLE Persona(
    tipoDocumento smallint not NULL,
    numeroDocumento INTEGER not NULL,
    codigoProvincia integer not NULL,
    codigoLocalidad integer not NULL, 
    apellido varchar(120) not null, 
    nombre varchar(120) not null, 
    genero smallint null,
    domicilio varchar(120) null
    CONSTRAINT pk_Persona PRIMARY KEY (tipoDocumento,numeroDocumento),
    CONSTRAINT fk1_persona_provincia FOREIGN KEY (codigoProvincia) REFERENCES Provincia(codigoProvincia),
    CONSTRAINT fk2_persona_localidad FOREIGN KEY (codigoLocalidad) REFERENCES Localidad(codigoLocalidad)
    constraint chk_tipoDoc_persona check (tipoDocumento in ('1','2','3','4','5'))
    constraint chk_genero_persona check (genero in (1,2,3))
);

create index idx_persona on Persona(codigoLocalidad, codigoProvincia)

CREATE TABLE Parentesco(
    tipoDocumento1 smallint not NULL,
    numeroDocumento1 INTEGER not NULL,
    tipoDocumento2 smallint not NULL,
    numeroDocumento2 INTEGER not NULL,
    codigoTipoParentesco INTEGER not NULL,
    CONSTRAINT pk_parentesco PRIMARY KEY (tipoDocumento1,numeroDocumento1,tipoDocumento2,numeroDocumento2),
    constraint fk1_parentesco_tipoParentesco foreign key (codigoTipoParentesco) REFERENCES TipoParentesco(codigoTipoParentesco),
    constraint fk2_parentesco_persona1 foreign key (tipoDocumento1, numeroDocumento1) references Persona (tipoDocumento, numeroDocumento),
    constraint fk3_parentesco_persona2 foreign key (tipoDocumento2, numeroDocumento2) references Persona (tipoDocumento, numeroDocumento)
);

/* ALTERACIONES P SUBROGADA    */

alter table Parentesco
    drop constraint fk1_parentesco_tipoParentesco,
    drop constraint fk2_parentesco_persona1,
    drop constraint fk3_parentesco_persona2;

alter table Persona
    drop constraint fk1_persona_provincia,
    drop constraint fk2_persona_localidad;

alter table localidad 
    drop constraint fk_localidad_provincia;

-- dropeo pk, creo id, y lo asigno como pk, paso el previo pk a uk

alter table provincia drop constraint pk_provincia;
alter table provincia
    add column id_provincia integer not null,
    add constraint pk_provincia primary key (id_provincia),
    add constraint uk_provincia unique (codigoProvincia);
   
alter table localidad drop constraint pk_localidad;
alter table localidad
    ADD COLUMN id_localidad integer not null,
    add column id_provincia integer not null,
    add constraint pk_localidad primary key(id_localidad),
    add constraint fk_localidad_provincia foreign key (id_provincia) reference provincia(id_provincia),
    add constraint uk_localidad unique (id_provincia, codigoLocalidad),
    drop column codigoProvincia;


alter table persona drop constraint pk_persona;
alter table persona 
    add column id_persona integer not null,
    add column id_localidad integer not null,
    add column id_provincia integer not null, 
    add constraint pk_persona primary key(id_persona),
    add constraint fk_persona_localidad foreign key(id_provincia, id_localidad) references localidad(id_provincia, id_localidad),
    add constraint uk_persona unique(tipoDocumento,numeroDocumento),
    drop column codigoProvincia,
    drop column codigoLocalidad;


alter table TipoParentesco drop constraint pk_tipoParentesco;
alter table  TipoParentesco
    add column id_tipoP integer not null,
    add constraint pk_tipoParentesco primary key (id_tipoP),
    add constraint uk_tipoParentesco unique(codigoTipoParentesco);

alter table Parentesco drop constraint pk_parentesco;

alter table Parentesco
    add column id_parentesco integer not null,
    add column id_persona1 integer not null,
    add column id_persona2 integer not null,
    add column id_tipoP integer not null,
    add constraint pk_parentesco primary(id_parentesco),
    add constraint fk1_parentesco_persona1 foreign key(id_persona1) references persona(id_persona),
    add constraint fk2_parentesco_persona2 foreign key(id_persona2) references persona(id_persona),
    add constraint fk3_parentesco_tipoP foreign key (id_tipoP) references TipoParentesco(id_parentesco),
    add constraint uk_Parentesco unique (id_persona1, id_persona2),
    drop column tipoDocumento1, drop column tipoDocumento2,
    drop column numeroDocumento1, drop column numeroDocumento2;

-- elimino las columnas no utilizadas de parentesco
alter table parentesco
    drop column tipoDocP1, drop column nroDocP1,
    drop column tipoDocP2, drop column nroDocP2,
    drop column codTipoP;
