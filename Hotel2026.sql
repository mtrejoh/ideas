-- Desactivar llaves foraneas
-- SET FOREIGN_KEY_CHECKS=0;

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='TRADITIONAL,ALLOW_INVALID_DATES';

-- Base de datos de hoteles
DROP SCHEMA IF EXISTS dbhotel;
CREATE SCHEMA IF NOT EXISTS dbhotel DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
USE dbhotel;

-- Informacion de los paises del mundo
DROP TABLE IF EXISTS tbpais;
CREATE TABLE tbpais (
  idpais int(11) NOT NULL AUTO_INCREMENT,
  pais varchar(50) NOT NULL,
  abrev varchar(20) NOT NULL,
  PRIMARY KEY (idpais)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion de los estados de la republica
DROP TABLE IF EXISTS tbestados;
CREATE TABLE tbestados (
  idestado bigint(255) NOT NULL AUTO_INCREMENT,
  idpais int(11) NOT NULL,
  estado varchar(45) NOT NULL,
  abrev varchar(16) NOT NULL,
  PRIMARY KEY (idestado),
  CONSTRAINT pais_estados_fk1 FOREIGN KEY (idpais)
  REFERENCES tbpais (idpais) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- informacion de los municipios de la republica
DROP TABLE IF EXISTS tbmunicipios;
CREATE TABLE tbmunicipios (
  idmunicipio bigint(255) NOT NULL AUTO_INCREMENT,
  idestado bigint(255) NOT NULL,
  municipio varchar(200),
  PRIMARY KEY (idmunicipio),
  CONSTRAINT estados_municipio_fk1 FOREIGN KEY (idestado)
  REFERENCES tbestados (idestado) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- nombrede de las localidades de la republica
DROP TABLE IF EXISTS tblocalidades;
CREATE TABLE tblocalidades (
  idlocalidad bigint(255) NOT NULL AUTO_INCREMENT,
  idmunicipio bigint(255) NOT NULL,
  localidad varchar(256) NOT NULL,
  PRIMARY KEY (idlocalidad),
  CONSTRAINT municipio_localidad_fk1 FOREIGN KEY (idmunicipio)
  REFERENCES tbmunicipios (idmunicipio) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Tipos de Estado Civil Dinamico
DROP TABLE IF EXISTS tbedocivil;
CREATE TABLE IF NOT EXISTS tbedocivil (
  idedocivil INT(4) NOT NULL AUTO_INCREMENT,
  edocivil VARCHAR(200) not null unique,
  activo TINYINT DEFAULT 1,
  PRIMARY KEY (idedocivil)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Detalles de informacion del personal de la empresa
DROP TABLE IF EXISTS tbpersonaldet;
CREATE TABLE IF NOT EXISTS tbpersonaldet (
  idpersonaldet INT(11) NOT NULL AUTO_INCREMENT,
  idedocivil INT(4) NOT NULL,
  nombre VARCHAR(30),
  apaterno VARCHAR(30),
  amaterno VARCHAR(30),
  genero tinyint default 1 comment '1:Femenino, 2:Masculino',
  foto varchar(80),
  PRIMARY KEY (idpersonaldet),
  CONSTRAINT edocivil_dpersonal_fk1 FOREIGN KEY (idedocivil) REFERENCES tbedocivil (idedocivil) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Informacion del personal activo dentro de la empresa
DROP TABLE IF EXISTS tbpersonal;
CREATE TABLE IF NOT EXISTS tbpersonal (
  idpersonal INT(11) NOT NULL AUTO_INCREMENT,
  idpersonaldet INT(11) NOT NULL,
  noempleado int(11) NOT NULL UNIQUE,
  finicio date,
  ffin date,
  observaciones text,
  status tinyint default 1,
  PRIMARY KEY (idpersonal),
  CONSTRAINT personaldet_personal_fk1 FOREIGN KEY (idpersonaldet) REFERENCES tbpersonaldet (idpersonaldet) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;


-- Perfiles de Usuarios
DROP TABLE IF EXISTS tbperfiles;
CREATE TABLE tbperfiles (
  idperfil int(11) NOT NULL AUTO_INCREMENT,
  perfil varchar(30) NOT NULL UNIQUE,
  status tinyint default 1,
  PRIMARY KEY (idperfil)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- detalle de nombre de las ligas en el Menu del dashboard
DROP TABLE IF EXISTS tbligamenu;
CREATE TABLE tbligamenu (
  idligamenu int(11) NOT NULL AUTO_INCREMENT,
  ligamenu varchar(100) NOT NULL UNIQUE,
  icono VARCHAR(50),
  orden INT DEFAULT 0,
  status tinyint default 1,
  PRIMARY KEY (idligamenu)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Permisos de las ligas
DROP TABLE IF EXISTS tbpermisos;
CREATE TABLE tbpermisos (
  idpermiso int(11) NOT NULL AUTO_INCREMENT,
  idperfil int(11) NOT NULL,
  idligamenu int(11) NOT NULL,
  agregar tinyint default 0,
  modificar tinyint default 0,
  eliminar tinyint default 0,
  ver tinyint default 1,
  PRIMARY KEY (idpermiso),
  CONSTRAINT perfil_permisos_fk1 FOREIGN KEY (idperfil) REFERENCES tbperfiles (idperfil) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT ligamenu_permisos_fk1 FOREIGN KEY (idligamenu) REFERENCES tbligamenu (idligamenu) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI; 

-- Tabla de usuarios del sistema
DROP TABLE IF EXISTS tbusuarios;
CREATE TABLE IF NOT EXISTS tbusuarios (
  idusuario INT NOT NULL AUTO_INCREMENT,
  idperfil INT NOT NULL,
  idpersonal INT NOT NULL,
  nick VARCHAR(15) not null unique,
  usersys VARCHAR(15) not null unique,
  passys VARCHAR(30) not null,
  fcreado DATETIME not null,
  factivo DATETIME,
  status TINYINT DEFAULT 2 comment '1:Activo, 2:Cambiar pass, 3:Suspendida',
  PRIMARY KEY (idusuario),
  CONSTRAINT perfil_usuarios_fk1 FOREIGN KEY (idperfil) REFERENCES tbperfiles (idperfil) ON DELETE NO ACTION ON UPDATE CASCADE,
  CONSTRAINT personal_usuarios_fk1 FOREIGN KEY (idpersonal) REFERENCES tbpersonal (idpersonal) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;


-- Tipos de habitaciones que tiene el hotel
DROP TABLE IF EXISTS tbtipohabitacion;
CREATE TABLE IF NOT EXISTS tbtipohabitacion (
    idtipohab INT(11) NOT NULL AUTO_INCREMENT,
    tipohabitacion VARCHAR(50),
    descripcion text,
    status TINYINT DEFAULT 1,
    PRIMARY KEY (idtipohab)
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;

-- Almacenamos la informacion de los habitaciones
DROP TABLE IF EXISTS tbhabitaciones;
CREATE TABLE IF NOT EXISTS tbhabitaciones (
    idhabitacion INT(11) NOT NULL AUTO_INCREMENT,
    idtipohab INT(11) NOT NULL,
    nohabitacion VARCHAR(20) NOT NULL UNIQUE,
    nopersonas tinyint default 1,
    adultos tinyint default 1,
    menores tinyint default 0,
    costonew decimal(8,2) default 0.0,
    costold decimal(8,2) default 0.0,
    status TINYINT DEFAULT 1,
    PRIMARY KEY (idhabitacion),
    CONSTRAINT tipohabitacion_habitaciones_fk1 FOREIGN KEY (idtipohab) REFERENCES tbtipohabitacion (idtipohab) ON DELETE NO ACTION ON UPDATE CASCADE
) ENGINE=INNODB DEFAULT CHARACTER SET =UTF8 COLLATE = UTF8_SPANISH_CI;