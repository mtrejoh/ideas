-- Tipos de habitaciones que tiene el hotel
DROP TABLE IF EXISTS tbtipohabitacion;
CREATE TABLE IF NOT EXISTS tbtipohabitacion (
	idtipohab INT(11) NOT NULL,
	tipohabitacion VARCHAR(50),
	status TINYINT DEFAULT 1,
	PRIMARY KEY (idtipohab)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Tipo de medios de comunicacion de las personas
DROP TABLE IF EXISTS tbtipomedio;
CREATE TABLE IF NOT EXISTS tbtipomedio (
	idmedio INT(11) NOT NULL,
	medio VARCHAR(30) not null,
	icono int(4) not null default 0,
	status TINYINT DEFAULT 1,
	PRIMARY KEY (idmedio)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Medios de comunicacion de objetos (Clientes, Empresas, Personal, etc.)
DROP TABLE IF EXISTS tbmediocom;
CREATE TABLE IF NOT EXISTS tbmediocom (
	id int(200) NOT NULL,
	idmedio INT(11) NOT NULL,	
	medio VARCHAR(30) not null,
	status TINYINT DEFAULT 1,
	PRIMARY KEY (id),
	CONSTRAINT tipomedio_mediocom_fk1 FOREIGN KEY (idmedio) REFERENCES tbtipomedio(idmedio) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Tipos de servicios que ofrece el hotel
DROP TABLE IF EXISTS tbservicios;
CREATE TABLE IF NOT EXISTS tbservicios (
	idservicio INT(11) NOT NULL,
	nomservicio VARCHAR(100),
	monto decimal(8,2),
	status TINYINT DEFAULT 1,
	PRIMARY KEY (idservicio)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Almacenamiento de los tipos de impuestos
DROP TABLE IF EXISTS tbimpuestos;
CREATE TABLE IF NOT EXISTS tbimpuestos (
	idimpuesto INT(11) NOT NULL,
	impuesto VARCHAR(100),
	porcentaje decimal(5,2) default 0.0,
	fijo TINYINT DEFAULT 1,
	status TINYINT DEFAULT 1,
	PRIMARY KEY (idimpuesto)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Almacenamiento de los tipos de descuentos que se pueden aplicar
DROP TABLE IF EXISTS tbdescuentos;
CREATE TABLE IF NOT EXISTS tbdescuentos (
	iddescuento INT(11) NOT NULL,
	descuento VARCHAR(100),
	porcentaje decimal(5,2) DEFAULT 0.0,
	status TINYINT DEFAULT 1,
	PRIMARY KEY (iddescuento)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion de las empresas
DROP TABLE IF EXISTS tbempresas;
CREATE TABLE IF NOT EXISTS tbempresas (
	idempresa int(200) NOT NULL,
	idlocalidad bigint(255) NOT NULL,
	nombre VARCHAR(150),
	rfc VARCHAR(30),
	direccion text,
	noexterior varchar(10),
	nointerior varchar(10),
	cp varchar(11) not null,
	PRIMARY KEY (idempresa)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Almacenamos la informacion de los cuartos
DROP TABLE IF EXISTS tbcuartos;
CREATE TABLE IF NOT EXISTS tbcuartos (
	idcuarto INT(11) NOT NULL,
	idtipohab INT(11) NOT NULL,
	nocuarto VARCHAR(20) NOT NULL UNIQUE,
	nopersonas tinyint default 1,
	adultos tinyint default 1,
	menores tinyint default 0,
	costonew decimal(8,2) default 0.0,
	costold decimal(8,2) default 0.0,
	status TINYINT DEFAULT 1,
	PRIMARY KEY (idcuarto),
	CONSTRAINT tipohabitacion_cuartos_fk1 FOREIGN KEY (idtipohab) REFERENCES tbtipohabitacion (idtipohab) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;


-- Almacenamos los servicios que ofrecen los cuartos por default
DROP TABLE IF EXISTS tbdservicio;
CREATE TABLE IF NOT EXISTS tbdservicio (
	iddservicio INT(11) auto_increment,
	idcuarto INT(11) NOT NULL,
	idservicio INT(11) NOT NULL,	
	PRIMARY KEY (iddservicio),
	CONSTRAINT servicio_dservicio_fk1 FOREIGN KEY (idservicio) REFERENCES tbservicios (idservicio) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT cuartos_dservicio_fk1 FOREIGN KEY (idcuarto) REFERENCES tbcuartos (idcuarto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion de los clientes
DROP TABLE IF EXISTS tbclientes;
CREATE TABLE IF NOT EXISTS tbclientes (
	idcliente int(200) NOT NULL,
	idlocalidad bigint(255) NOT NULL,
	nombre varchar(30) NOT NULL,
	apaterno varchar(30) NOT NULL,
	amaterno varchar(30) NOT NULL,
	rfc varchar(30),
	direccion text,
	nacionalidad tinyint default 1,
	tipocliente tinyint default 0,
	PRIMARY KEY (idcliente),
	CONSTRAINT localidad_dcliente_fk1 FOREIGN KEY (idlocalidad) REFERENCES tblocalidades (idlocalidad) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Almacenamos los medios de comunicacion con el personal
DROP TABLE IF EXISTS tbpersonaltel;
CREATE TABLE IF NOT EXISTS tbpersonaltel (
	id int(200) NOT NULL,
	idpersonaldet INT(11) NOT NULL,
	idtel int(200) NOT NULL,	
	PRIMARY KEY (id),
	CONSTRAINT dpersonal_personaltel_fk1 FOREIGN KEY (idpersonaldet) REFERENCES tbpersonaldet (idpersonaldet) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT tipomedio_personaltel_fk1 FOREIGN KEY (idtel) REFERENCES tbmediocom(idtel) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- informacion de los medios de comunicacion de los clientes
DROP TABLE IF EXISTS tbclientetel;
CREATE TABLE IF NOT EXISTS tbclientetel (
	id int(200) NOT NULL,
	idcliente int(200) NOT NULL,
	idtel int(200) NOT NULL,	
	PRIMARY KEY (idtel),
	CONSTRAINT cliente_clientetel_fk1 FOREIGN KEY (idcliente) REFERENCES tbclientes (idcliente) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT tipomedio_clientetel_fk1 FOREIGN KEY (idtel) REFERENCES tbmediocom (id) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- informacion de los medios de comunicacion de las empresas
DROP TABLE IF EXISTS tbempresatel;
CREATE TABLE IF NOT EXISTS tbempresatel (
	id int(200) NOT NULL,
	idempresa int(200) NOT NULL,
	idtel int(200) NOT NULL,	
	PRIMARY KEY (idtel),
	CONSTRAINT empresa_empresatel_fk1 FOREIGN KEY (idempresa) REFERENCES tbempresas (idempresa) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT tipomedio_personaltel_fk1 FOREIGN KEY (idtel) REFERENCES tbmediocom(idtel) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion basica de autos
DROP TABLE IF EXISTS tbautos;
CREATE TABLE IF NOT EXISTS tbautos (
	idauto int(200) NOT NULL,
	idcliente int(200) NOT NULL,
	placas varchar(20) NOT NULL unique,
	modelo varchar(50) NOT NULL,	
	color varchar(255) NOT NULL,
	observaciones text,
	PRIMARY KEY (idauto),
	CONSTRAINT cliente_autos_fk1 FOREIGN KEY (idcliente) REFERENCES tbclientes (idcliente) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion basica de reservaciones
DROP TABLE IF EXISTS tbreservaciones;
CREATE TABLE IF NOT EXISTS tbreservaciones (
	idreservacion int(200) NOT NULL,
	idpersonal INT(11) NOT NULL,
	idcuarto INT(11) NOT NULL,
	idcliente int(200) NOT NULL,
	diasocupacion INT NOT NULL,
	freservacion date NOT NULL,
	hreservacion time NOT NULL,
	fllegada date NOT NULL,
	hllegada time NOT NULL,
	fsalida date,
	hsalida time,
	status tinyint default 1 comment '1:Activa, 2:Reservada, 3:Cancelada, 4:Finalizada',
	PRIMARY KEY (idreservacion),
	CONSTRAINT personal_reservacion_fk1 FOREIGN KEY (idpersonal) REFERENCES tbpersonal (idpersonal) ON DELETE NO ACTION ON UPDATE CASCADE,
	CONSTRAINT cliente_reservacion_fk1 FOREIGN KEY (idcliente) REFERENCES tbclientes (idcliente) ON DELETE NO ACTION ON UPDATE CASCADE,
	CONSTRAINT cuarto_reservacion_fk1 FOREIGN KEY (idcuarto) REFERENCES tbcuartos (idcuarto) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion de servicios extra a las reservaciones
DROP TABLE IF EXISTS tbservicioextra;
CREATE TABLE IF NOT EXISTS tbservicioextra (
	idservextra int(200) not null,
	idservicio int(200) NOT NULL,
	idreservacion int(200) NOT NULL,
	idpersonal INT(11) NOT NULL,
	fadquirido datetime,
	monto double(8,2),
	descripcion text,
	CONSTRAINT servicio_servicioextra_fk1 FOREIGN KEY (idservicio) REFERENCES tbservicios (idservicio) ON DELETE NO ACTION ON UPDATE CASCADE,
	CONSTRAINT reservacion_servicioextra_fk1 FOREIGN KEY (idreservacion) REFERENCES tbreservaciones (idreservacion) ON DELETE NO ACTION ON UPDATE CASCADE,
	CONSTRAINT personal_servicioextra_fk1 FOREIGN KEY (idpersonal) REFERENCES tbpersonal (idpersonal) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Depositos a las reservaciones
DROP TABLE IF EXISTS tbdepositos;
CREATE TABLE IF NOT EXISTS tbdepositos (
	iddeposito int(200) NOT NULL,
	idreservacion int(200) NOT NULL,
	idpersonal INT(11) NOT NULL,
	fdeposito date not null,
	hdeposito time not null,
	monto decimal(8,2),
	PRIMARY KEY (iddeposito),
	CONSTRAINT reservacion_deposito_fk1 FOREIGN KEY (idreservacion) REFERENCES tbreservaciones (idreservacion) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT personal_deposito_fk1 FOREIGN KEY (idpersonal) REFERENCES tbpersonal (idpersonal) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Cancelacion de  las reservaciones
DROP TABLE IF EXISTS tbcancelaciones;
CREATE TABLE IF NOT EXISTS tbcancelaciones (
	idcancelacion int(200) NOT NULL,
	idreservacion int(200) NOT NULL unique,
	idpersonal INT(11) NOT NULL,
	fcancela datetime not null,
	comentario text,
	PRIMARY KEY (idcancelacion),
	CONSTRAINT reservacion_cancelacion_fk1 FOREIGN KEY (idreservacion) REFERENCES tbreservaciones (idreservacion) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT personal_cancelacion_fk1 FOREIGN KEY (idpersonal) REFERENCES tbpersonal (idpersonal) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Detalle de descuentos de una reservacion
drop table if exists tbestacionamiento;
create table if not exists tbestacionamiento (
	idestacionamiento int(200) not null,
	idpersonal int(11) not null,
	idreservacion int(200) null,
	idcliente int(200),
	idauto int(200) not null,
	idservicio int(11) not null,
	fingreso date not null,	
	hentrada time not null,
	fsalida date,
	hsalida time,
	monto double(8,2),
	horas varchar(10),
	total decimal(6,2),
	primary key (idestacionamiento),
	constraint reservacion_estacionamiento_fk1 foreign key (idreservacion) references tbreservaciones (idreservacion) on delete no action on update cascade,
	constraint auto_estacionamiento_fk1 foreign key (idauto) references tbautos (idauto) on delete no action on update cascade,
	constraint personal_estacionamiento_fk1 foreign key (idpersonal) references tbpersonal (idpersonal) on delete no action on update cascade
) engine=innodb default character set =utf8 collate = utf8_spanish_ci;

-- Informacion de los pagos realizados por las reservaciones
drop table if exists tbpagos;
create table if not exists tbpagos (
	idpago int(200) not null,
	idpersonal int(11) not null,
	idreservacion int(200) not null unique,
	monto decimal(8,2) not null,
	fpago datetime not null,
	primary key (idpago),
	constraint personal_pago_fk1 foreign key (idpersonal) references tbpersonal (idpersonal) on delete cascade on update cascade,
	constraint reservacion_pago_fk1 foreign key (idreservacion) references tbreservaciones (idreservacion) on delete cascade on update cascade
) engine=innodb default character set =utf8 collate = utf8_spanish_ci;

-- Detalle de impuestos de una reservacion
drop table if exists tbpagoimp;
create table if not exists tbpagoimp (
	idpago int(200) not null,
	idimpuesto int(11) not null,
	constraint pago_pagoimp_fk1 foreign key (idpago) references tbpagos (idpago) on delete cascade on update cascade,
	constraint impuesto_pagoimp_fk1 foreign key (idimpuesto) references tbimpuestos (idimpuesto) on delete no action on update cascade
) engine=innodb default character set =utf8 collate = utf8_spanish_ci;

-- detalle de descuentos de una reservacion
drop table if exists tbpagodesc;
create table if not exists tbpagodesc (
	idpago int(200) not null,
	iddescuento int(11) not null,
	constraint reservacion_pagodesc_fk1 foreign key (idpago) references tbpagos (idpago) on delete cascade on update cascade,
	constraint descuento_pagodesc_fk1 foreign key (iddescuento) references tbdescuentos (iddescuento) on delete no action on update cascade
) engine=innodb default character set =utf8 collate = utf8_spanish_ci;

-- Detalle de descuentos de una reservacion
DROP TABLE IF EXISTS tbfacturacion;
CREATE TABLE IF NOT EXISTS tbfacturacion (
	idfacturacion int(200) NOT NULL,
	idpago int(200) NOT NULL,
	idcliente int(200) NOT NULL,
	idempresa int(200) NOT NULL,
	fecha datetime not null,
	monto decimal(8,2),
	PRIMARY KEY (idfacturacion),
	CONSTRAINT pago_facturacion_fk1 FOREIGN KEY (idpago) REFERENCES tbpagos (idpago) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT cliente_facturacion_fk1 FOREIGN KEY (idcliente) REFERENCES tbclientes (idcliente) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT empresa_facturacion_fk1 FOREIGN KEY (idempresa) REFERENCES tbempresas (idempresa) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;













SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;