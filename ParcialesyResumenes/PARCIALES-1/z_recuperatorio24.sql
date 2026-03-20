-- RESOLUCION RECUPERATORIO 2024 | MFD Ids

-- Tablas de Nivel 1
create table PRODUCTO (
    ID int not null,
    codigo_producto int not null,
    precio_unitario int not null,
    folleto varbinary(max) not null,
    descripcion varchar(50),

    constraint pk_producto primary key (ID),
    constraint uk_codigoproducto unique(codigo_producto)
);

create table CLIENTE (
    ID integer not null,
    codigo_cliente int not null,
    fecha_alta date not null,
    fecha_baja date null,

    constraint pk_cliente primary key(ID),
    constraint uk_cliente unique(codigo_cliente)
);


-- Tablas de Nivel 2
create table FACTURA (
    ID int not null,
    ID_cliente int not null,
    numero_factura int not null,
    fecha_registro date not null,
    descuento int not null,

    constraint pk_factura primary key (ID),
    constraint fk1_factura foreign key (ID_cliente) references CLIENTE(ID),
    constraint uk_cliente unique (numero_factura)
);

create index idx_factura on FACTURA(ID_cliente);  -- creacion de index

create table PRODUCTO_COMPUESTO(
    ID int not null,
    ID_p1 int not null,
    ID_p2 int not null,
    item_compuesto int not null,
    cantidad_compuesto int not null,

    constraint pk_productocompuesto primary key (ID),
    constraint fk1_pc foreign key (ID_p1) references PRODUCTO(ID),
    constraint fk2_pc foreign key (ID_p2) references PRODUCTO(ID),
    constraint uk_pc unique (ID_p1, item_compuesto)
);


-- Tablas de Nivel 3
create table FACTURA_ESTADO(
    ID int not null,
    item_estado int not null,
    ID_factura int not null,
    tipo_estado varchar(10) not null,
    fecha_cambio date null,

    constraint pk_facturaestado primary key (ID),
    constraint fk1_fe foreign key (ID_factura) references FACTURA(ID),
    constraint uk_factura_estado unique (ID_factura, item_estado)
);

create table DETALLE_FACTURA(
    ID int not null,
    item_factura int not null,
    ID_factura int not null,
    ID_producto int not null,
    cantidad int not null,
    precio_unitario int not null,
    cantindad int not null,

    constraint pk_detalle primary key (ID),
    constraint fk1_detalle foreign key (ID_factura) references FACTURA(ID),
    constraint fk2_detalle foreign key (ID_producto) references PRODUCTO(ID),
    constraint uk_detalle unique (item_factura, ID_factura)
);


-- PARTE 3 
CREATE TABLE PRODUCTO_FOLLETO (
    ID_producto INT NOT NULL,
    folleto VARBINARY(MAX) NOT NULL, 
    CONSTRAINT pk_producto_folleto PRIMARY KEY (ID_producto),
    CONSTRAINT fk_producto_folleto FOREIGN KEY (ID_producto) REFERENCES PRODUCTO(ID)
);

INSERT INTO PRODUCTO_FOLLETO (ID_producto, folleto)
    SELECT ID, folleto FROM PRODUCTO WHERE folleto IS NOT NULL;

ALTER TABLE PRODUCTO
    DROP COLUMN folleto;