-- ----------------------------------------------------------
-- Procedimientos almacenados de consulta de datos
-- ----------------------------------------------------------
-- Obtenemos el siguiente numero de empleado
drop procedure if exists getnextpers;
delimiter //
CREATE PROCEDURE getnextpers()
  -- 'procedimiento para obtener el siguiente numero de personal'
begin
  SELECT IFNULL(MAX(noempleado), 0) + 1 AS total
    FROM tbpersonal;
end;
//
delimiter ;


-- Procedimiento paa obtener los datos de los usuarios
DROP PROCEDURE IF EXISTS getacceso;
-- call getacceso('admin', '1234');
delimiter //
CREATE PROCEDURE getacceso(
    IN nUser VARCHAR(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci,
    IN nPass VARCHAR(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci
)
BEGIN
    DECLARE vidusuario INT DEFAULT NULL;

    -- Validar que se enviaron datos
    IF LENGTH(nUser) = 0 OR LENGTH(nPass) = 0 THEN
    
        SELECT JSON_OBJECT(
            'success', false,
            'message', 'Faltan datos Usuario o contraseña',
            'data', NULL
        ) AS resultado;

    ELSE
        -- Buscar usuario válido
        SELECT usr.idusuario
        INTO vidusuario
        FROM tbusuarios usr
        INNER JOIN tbpersonal pers 
            ON usr.idpersonal = pers.idpersonal
        INNER JOIN tbperfiles nomperfil 
            ON usr.idperfil = nomperfil.idperfil
        WHERE usr.usersys = nUser
          AND usr.passys = nPass   -- usar SHA2 si está encriptado
          AND nomperfil.status = 1
          AND pers.status = 1
          AND (usr.status = 1 OR usr.status = 2)
        LIMIT 1;

        IF vidusuario IS NULL THEN
            SELECT JSON_OBJECT(
                'success', false,
                'message', 'Usuario o contraseña incorrectos',
                'data', NULL
            ) AS resultado;

        ELSE
            SELECT JSON_OBJECT(
                'success', true,
                'message', 'Login correcto',
                'response',
                (
                    SELECT JSON_OBJECT(
                        'id', usr.idusuario,
                        'nombre', CONCAT(persdet.apaterno,' ',persdet.amaterno,' ',persdet.nombre),
                        'foto', persdet.foto,
                        'noempleado', pers.noempleado,
                        'usuario', usr.nick,
                        'perfil', nomperfil.perfil,
                        'permisos',
                        (
                            SELECT JSON_OBJECTAGG(
                                ligas.ligamenu,
                                JSON_OBJECT(
                                    'ver', permisos.ver,
                                    'add', permisos.agregar,
                                    'mod', permisos.modificar,
                                    'del', permisos.eliminar
                                )
                            )
                            FROM tbpermisos permisos
                            INNER JOIN tbligamenu ligas 
                                ON ligas.idligamenu = permisos.idligamenu
                            WHERE permisos.idperfil = nomperfil.idperfil
                        )
                    )
                    FROM tbusuarios usr
                    INNER JOIN tbpersonal pers 
                        ON usr.idpersonal = pers.idpersonal
                    INNER JOIN tbpersonaldet persdet 
                        ON pers.idpersonaldet = persdet.idpersonaldet
                    INNER JOIN tbperfiles nomperfil 
                        ON usr.idperfil = nomperfil.idperfil
                    WHERE usr.idusuario = vidusuario
                )
            ) AS resultado;
        END IF;
    END IF;

END;
//
DELIMITER ;


-- Procedimiento para obtener los usuarios que faltan por agregar informacion o su usuario
DROP PROCEDURE IF EXISTS getuserdatfal;
-- call getuserdatfal(0,0,0)
delimiter //
CREATE PROCEDURE getuserdatfal(id INT(11), minReg INT, maxReg INT)
BEGIN
  DECLARE strsql text;

  SET @strsql = "select p1.idpersonal, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as nombre 
    from tbpersonal p1, tbpersonaldet dp1
  where p1.idpersonaldet = dp1.idpersonaldet
  and p1.idpersonal not in ( select idpersonal from tbusuarios)
  and p1.status = 1";

  -- buscamos el usuario por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " and p1.idpersonal = ", id);
  END IF;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- creacion de procedimientos almacenados para la busqueda de usuarios por id
DROP PROCEDURE IF EXISTS getusuario;
-- call getusuario(0, '', '', '', '', 0, 0, 0);
delimiter //
CREATE PROCEDURE getusuario(id INT(11), nombre VARCHAR(30), app VARCHAR(30), apm VARCHAR(30), muser VARCHAR(15), 
activo INT, minReg INT, maxReg INT)
BEGIN
  DECLARE strsql text;
    
  SET @strsql = "select usr.idusuario as id, usr.idperfil as idP, g1.perfil, 
  usr.idpersonal as personal, usr.nick as alias, usr.usersys as usuario, 
  usr.fcreado as creado, usr.status, p1.noempleado, 
  concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as nombre, dp1.foto 
  FROM tbusuarios usr, tbpersonal p1, tbpersonaldet dp1, tbperfiles g1
  WHERE usr.idpersonal = p1.idpersonal 
  and p1.idpersonaldet = dp1.idpersonaldet 
  and g1.idperfil = usr.idperfil
  and p1.status = 1";
  
  -- buscamos el usuario por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " and usr.idusuario = ", id);
  ELSE
    -- búsqueda por usuario
    IF LENGTH(muser) > 0 THEN
      SET @strsql = CONCAT(@strsql, 
        " AND usr.usersys LIKE '%", muser, "%'");
    END IF;

    -- búsqueda por nombre
    IF LENGTH(nombre) > 0 THEN
      SET @strsql = CONCAT(@strsql, 
        " AND dp1.nombre LIKE '%", nombre, "%'");
    END IF;

    -- búsqueda por apellido paterno
    IF LENGTH(app) > 0 THEN
      SET @strsql = CONCAT(@strsql, 
        " AND dp1.apaterno LIKE '%", app, "%'");
    END IF;

    -- búsqueda por apellido materno
    IF LENGTH(apm) > 0 THEN
        SET @strsql = CONCAT(@strsql, 
            " AND dp1.amaterno LIKE '%", apm, "%'");
    END IF;

    -- filtro por status
    IF activo > 0 THEN
        SET @strsql = CONCAT(@strsql, 
            " AND usr.status = ", activo);
    END IF;

  END IF;

  -- determinamos el inicio y limite de la consulta
  IF maxReg >0 THEN
    SET @strsql = CONCAT(@strsql, " limit ", minReg, ", ", maxReg);
  END IF;

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- procedimientos almacenados para la busqueda de perfiles de usuarios
DROP PROCEDURE IF EXISTS getperfiles;
-- call getperfiles(0, '', 1, 0, 0)
delimiter //
CREATE PROCEDURE getperfiles(id INT(11), nomperfil VARCHAR(30), activo INT,
    minReg INT, maxReg INT)
BEGIN
  DECLARE strsql text;
  DECLARE cont INT;

  SET @strsql = "select idperfil as id, perfil, status FROM tbperfiles";
  SET cont = 0;

  -- buscamos el registro por id
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " where idperfil = ", id);
  ELSE
    -- si tiene caracteres buscamos por el nombre de urlseo
    IF LENGTH(nomperfil)>0 THEN
      SET @strsql = CONCAT(@strsql, " where perfil like '%", REPLACE(nomperfil,"'","''"), "%'");
      SET cont = cont + 1;
    END IF;
    IF activo>0 THEN
        IF cont = 0 THEN
            SET @strsql = CONCAT(@strsql, " WHERE ");
        ELSE
            SET @strsql = CONCAT(@strsql, " AND ");
        END IF;
        SET @strsql = CONCAT(@strsql, "status = ", activo);
    END IF;

    SET @strsql = CONCAT(@strsql, " order by perfil");
  END IF;

  IF maxReg>0 THEN
    SET @strsql = CONCAT(@strsql, " limit ", minReg, ", ",maxReg);
  END IF;

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- procedimientos almacenados para la busqueda de grupos de seguridad del menu
DROP PROCEDURE IF EXISTS getligas;
-- call getligas(0, '', 0, 0)
delimiter //
CREATE PROCEDURE getligas( id INT(11), titliga VARCHAR(180), minReg INT, maxReg INT)
BEGIN
  DECLARE strsql text;

  SET @strsql = "select idligamenu as id, ligamenu as liga, icono, orden, status as activo FROM tbligamenu";

  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " where idligamenu = '", id ,"'");
  ELSE
    IF LENGTH(titliga)>0 THEN
      -- si tiene caracteres buscamos por el nombre de usuario y password
      SET @strsql = CONCAT(@strsql, " WHERE ligamenu like '%", titliga ,"%'");
    END IF;
  END IF;

  SET @strsql = CONCAT(@strsql, " order by orden asc");

  IF maxReg>0 THEN
    -- determinamos el inicio y limite de la consulta
    SET @strsql = CONCAT(@strsql, " limit ", minReg, ", ", maxReg);
  END IF;

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- creacion de procedimientos almacenados para la busqueda de usuarios por id
DROP PROCEDURE IF EXISTS getpermiso;
-- call getpermiso(0, 0, '', 0, 0);
delimiter //
CREATE PROCEDURE getpermiso(id INT(11), idperf INT(11), titliga VARCHAR(80), minReg INT, maxReg INT)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "select perm.idpermiso, lig.ligamenu, perm.agregar as agregar, 
    perm.modificar as modificar, perm.eliminar as eliminar, perm.ver 
    FROM tbpermisos perm, tbligamenu lig
    where perm.idligamenu = lig.idligamenu";

  -- buscamos el permiso por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND perm.idpermiso = ", id);
  ELSE
    -- Buscamos los datos por perfil del usuario
    SET @strsql = CONCAT(@strsql, " AND perm.idperfil = '", idperf ,"'");
    IF LENGTH(titliga)>0 THEN
      -- si tiene caracteres buscamos por el nombre de usuario y password
      SET @strsql = CONCAT(@strsql, " AND lig.ligamenu like '%", titliga ,"%'");
    END IF;
  END IF;

  SET @strsql = CONCAT(@strsql, " order by idpermiso ASC ");

  IF maxReg>0 THEN
    -- determinamos el inicio y limite de la consulta
    SET @strsql = CONCAT(@strsql, " limit ", minReg, ", ", maxReg);
  END IF;
  
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Procedimiento para obtener la informacion de personal activo en la empresa
drop procedure if exists getpersonal;
-- call getpersonal(0), 0, '', 0, 0);
delimiter //
create procedure getpersonal(id int(200), id2 int(200), nomper varchar(50), minreg int, maxreg int)
  comment 'procedimiento para obtener los tipos de comunicacion'
begin
  declare strsql text;

  set @strsql = "select * from 
    (select p1.*, e1.edocivil, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as persona, if(dp1.genero=1, 'Femenino', 'Masculino') as nsexo, dp1.foto 
    from tbpersonal p1, tbpersonaldet dp1, tbedocivil e1 
        where p1.idpersonaldet = dp1.idpersonaldet and e1.idedocivil = dp1.idedocivil 
        order by dp1.nombre, dp1.apaterno, dp1.amaterno) as personal";
  
  -- buscamos el registro por id o activado
  if id>0 then
    set @strsql = concat(@strsql, " where idpersonal = ", id);
  else
    if id2>0 then
      set @strsql = concat(@strsql, " where idpersonaldet = ", id2 );
    else    
      if length(nomper)>0 then
        set @strsql = concat(@strsql, " where persona like '%", nomper, "%'");
      end if;
    end if;
  end if;

  -- Limitamos los datos obtenidos
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;
  
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;


-- Procedimiento para obtener los datos de estados civiles
drop procedure if exists getedocivil;
-- CALL getedocivil(0, '');
delimiter //
create procedure getedocivil(id int(11), edo VARCHAR(40))
  comment 'procedimiento para obtener la informacion de estados civiles del personal'
begin
  declare strsql text;

  set @strsql = "select * from tbedocivil";
  -- buscamos el registro por id o activado
  if id>0 then
    set @strsql = concat(@strsql, " and idedocivil = ", id);
  ELSE
    IF LENGTH(edo > 0) THEN
        set @strsql = concat(@strsql, " where edocivil like '%", edo, "%'");
    END IF;
  end if;
  set @strsql = concat(@strsql, " order by edocivil");
  
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;


-- Informacion de los Cuartos
DROP PROCEDURE IF EXISTS gethabitacion;
-- call gethabitacion(0, 0, 0, 0, 0, 0);
delimiter //
CREATE PROCEDURE gethabitacion(id INT(11), nopers INT, idtipoH INT, costo double(5,2), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT tbct.idhabitacion as id, tbct.idtipohab as idtphab, 
    tbct.nohabitacion as numero, tbct.nopersonas as numpersonas, tbct.adultos,
    tbct.menores, tbct.costonew as newcosto, tbct.costold as oldcosto, tbct.status as estatus,
    tphab.tipohabitacion as tipo, tphab.descripcion
  FROM tbhabitaciones tbct, tbtipohabitacion tphab
  WHERE tbct.idtipohab = tphab.idtipohab";

  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND idhabitacion = '", id ,"'");
  ELSE
    IF nopers >0 THEN
      SET @strsql = CONCAT(@strsql, " AND nopersonas = ", nopers);
    END IF;
    IF idtipoH >0 THEN
      SET @strsql = CONCAT(@strsql, " AND idtipohab = ", idtipoH);
    END IF;
    IF costo >0 THEN
      SET @strsql = CONCAT(@strsql, " AND costonew <= ", costo);
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by idhabitacion asc");
  
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;



















-- Procedimiento paa obtener los medios de comunicacion
DROP PROCEDURE IF EXISTS getmedioscom;
delimiter //
CREATE PROCEDURE getmedioscom(id INT(11), medio varchar(30))
BEGIN
  DECLARE strsql text;
  DECLARE cont int;

  SET @strsql = "select * FROM tbmediocom";
  SET cont = 0;

  -- buscamos el usuario por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idmedio = ", id);
  ELSE
    IF length(medio)>0 THEN
      SET @strsql = CONCAT(@strsql, " WHERE medio = ", medio);
      SET cont = cont+1;
    END IF;
  END IF;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;



-- Procedimiento para obtener el tipo de habitacion
DROP PROCEDURE IF EXISTS gettipohab;
delimiter //
CREATE PROCEDURE gettipohab(id INT(11), tphabitacion varchar(30), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT * FROM tbtipohabitacion";

  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idtipohab = '", id ,"'");
  ELSE
    SET @strsql = CONCAT(@strsql, " WHERE tipohabitacion LIKE '%", tphabitacion ,"%'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by tipohabitacion asc");
  
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Obtenemos los datos de los clientes
DROP PROCEDURE IF EXISTS getcliente;
delimiter //
CREATE PROCEDURE getcliente(id INT(11), nameCte varchar(30), auto int(200), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT ct.idcliente, ct.tipocliente, ";
  
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, "ct.apaterno, ct.amaterno, ct.nombre, ");  
  ELSE
    SET @strsql = CONCAT(@strsql, "CONCAT(ct.nombre,' ',ct.apaterno,' ',ct.amaterno) as nombre, ");  
  END IF;
  
  SET @strsql = CONCAT(@strsql, " ct.rfc, ct.direccion, ct.nacionalidad, ps.idpais, est.idestado, mcp.idmunicipio, ct.idlocalidad, lc.localidad, mcp.municipio, est.estado, ps.pais ");
  if auto>0 then
    SET @strsql = CONCAT(@strsql, " , au1.placas, au1.observaciones, au1.color, au1.modelo ");
  end if;
  -- separamos la cadena porque verificaremos si se anexa la tabla de automoviles
  SET @strsql = CONCAT(@strsql, " from tbclientes ct, tblocalidades lc, tbmunicipios mcp, tbestados est, tbpais ps "); 
  if auto>0 then
    SET @strsql = CONCAT(@strsql, ", tbautos au1 ");
    SET @strsql = CONCAT(@strsql, "");
  end if;
  SET @strsql = CONCAT(@strsql, " WHERE ct.idlocalidad = lc.idlocalidad AND mcp.idmunicipio = lc.idmunicipio AND est.idestado = mcp.idestado AND ps.idpais = est.idpais");
  if auto>0 then
    SET @strsql = CONCAT(@strsql, " and au1.idcliente = ct.idcliente ");
  end if;
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND ct.idcliente = '", id ,"'");
  ELSE
    if length(nameCte)>0 then
      SET @strsql = CONCAT(@strsql, " AND (ct.apaterno LIKE '%", nameCte,"%'");
      SET @strsql = CONCAT(@strsql, " OR ct.amaterno LIKE '%", nameCte,"%'");
      SET @strsql = CONCAT(@strsql, " OR ct.nombre LIKE '%", nameCte,"%')");
    end if;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by ct.apaterno, ct.amaterno, ct.nombre");
  
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- ----------------------------------------------
-- Datos de ubicacion de la empresa
-- ----------------------------------------------
-- Procedimiento para obtener la informacion de paises
DROP PROCEDURE IF EXISTS getpais;
delimiter //
CREATE PROCEDURE getpais(id INT(11), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT * FROM tbpais ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idpais = '", id ,"'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by pais, abrev");

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;



-- Procedimiento para obtener la informacion de estados
DROP PROCEDURE IF EXISTS getestado;
delimiter //
CREATE PROCEDURE getestado(id INT(200), pais INT(11), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT edo.idpais, edo.idestado, ps.pais, edo.estado, edo.abrev FROM tbestados edo, tbpais ps WHERE edo.idpais = ps.idpais ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND edo.idestado = '", id ,"'");
  ELSE
    SET @strsql = CONCAT(@strsql, " AND edo.idpais = '", pais ,"'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by pais,  edo.estado");
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Procedimiento para obtener la informacion de municipios
DROP PROCEDURE IF EXISTS getmunicipio;
delimiter //
CREATE PROCEDURE getmunicipio(id INT(11), edo INT(200), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT p1.idpais, mcp.idestado, mcp.idmunicipio, p1.pais, st.estado , mcp.municipio FROM tbpais p1 , tbestados st, tbmunicipios mcp WHERE p1.idpais = st.idpais and mcp.idestado = st.idestado ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND mcp.idmunicipio = '", id ,"'");
  ELSE
    SET @strsql = CONCAT(@strsql, " AND mcp.idestado = '", edo ,"'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by municipio,  st.estado");
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Procedimiento para obtener la informacion de localidades de los municipios
DROP PROCEDURE IF EXISTS getlocalidad;
delimiter //
CREATE PROCEDURE getlocalidad(id INT(11), mcpo INT(11), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT est.idestado, lcl.idmunicipio, lcl.idlocalidad, est.estado, lcl.localidad, mcp.municipio FROM tblocalidades lcl, tbmunicipios mcp, tbestados est WHERE lcl.idmunicipio = mcp.idmunicipio and est.idestado = mcp.idestado";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " AND lcl.idlocalidad = '", id ,"'");
  ELSE
    SET @strsql = CONCAT(@strsql, " AND lcl.idmunicipio = '", mcpo ,"'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by localidad, municipio");
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Procedimiento para obtener los datos del tipo de habitacion
DROP PROCEDURE IF EXISTS gettphabitacion;
delimiter //
CREATE PROCEDURE gettphabitacion(id INT, isactivo INT, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de habitaciones'
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT * FROM  tbtipohabitacion ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idtipohab = '", id ,"'");
  ELSE
    IF isactivo>0 THEN
      if isactivo=1 then
        SET @strsql = CONCAT(@strsql, " WHERE status = '1'");
      else
        SET @strsql = CONCAT(@strsql, " WHERE status = '0'");
      end if;
    else
      SET @strsql = CONCAT(@strsql, " WHERE status = '1'");
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by tipohabitacion");

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END
//
delimiter ;



-- Procedimiento para obtener los datos del tipo de habitacion
DROP PROCEDURE IF EXISTS gettpcomunicacion;
delimiter //
CREATE PROCEDURE gettpcomunicacion(id INT, isactivo INT, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de comunicacion'
BEGIN
  DECLARE strsql text;

  SET @strsql = "SELECT * FROM  tbtipomedio ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idmedio = '", id ,"'");
  ELSE
    IF isactivo>0 THEN
      if isactivo=1 then
        SET @strsql = CONCAT(@strsql, " WHERE status = '1'");
      else
        SET @strsql = CONCAT(@strsql, " WHERE status = '0'");
      end if;
    else 
      SET @strsql = CONCAT(@strsql, " WHERE status = '1'");
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by medio");

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END
//
delimiter ;



-- Procedimiento para obtener los tipo de descuentos
DROP PROCEDURE IF EXISTS getdescuento;
delimiter //
CREATE PROCEDURE getdescuento(id INT, nDesc varchar(30), isactivo INT, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de descuentos'
BEGIN
  DECLARE strsql text;
  declare cont int;

  SET @strsql = "SELECT * FROM  tbdescuentos ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE iddescuento = '", id ,"'");
  ELSE
    SET cont = 0;
    if length(nDesc)>0 then
      SET @strsql = CONCAT(@strsql, " WHERE descuento LIKE '%", nDesc,"%'");
      set cont= cont + 1;
    end if;
    
    if length(nDesc)>0 then
      if cont=0 then
        SET @strsql = CONCAT(@strsql, " WHERE ");
      else
        SET @strsql = CONCAT(@strsql, " AND ");
      end if;
      SET @strsql = CONCAT(@strsql, " porcentaje >= ", nDesc);
      set cont= cont + 1;
    end if;

    if cont=0 then
      SET @strsql = CONCAT(@strsql, " WHERE ");
    else
      SET @strsql = CONCAT(@strsql, " AND ");
    end if;    
    IF isactivo>0 THEN
      if isactivo=1 then
        SET @strsql = CONCAT(@strsql, " status = '1'");
      else
        SET @strsql = CONCAT(@strsql, " status = '0'");
      end if;
    else
      SET @strsql = CONCAT(@strsql, " status = '1'");
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by descuento");

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END
//
delimiter ;



-- Procedimiento para obtener los tipo de impuestos
DROP PROCEDURE IF EXISTS getimpuesto;
delimiter //
CREATE PROCEDURE getimpuesto(id INT, nDesc varchar(30), isactivo INT, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de impuestos'
BEGIN
  DECLARE strsql text;
  declare cont int;

  SET @strsql = "SELECT * FROM  tbimpuestos ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idimpuesto = '", id ,"'");
  ELSE
    SET cont = 0;
    if length(nDesc)>0 then
      SET @strsql = CONCAT(@strsql, " WHERE impuesto LIKE '%", nDesc,"%'");
      set cont= cont + 1;
    end if;
      
    if cont=0 then
      SET @strsql = CONCAT(@strsql, " WHERE ");
    else
      SET @strsql = CONCAT(@strsql, " AND ");
    end if;
    IF isactivo>0 THEN
      if isactivo=1 then
        SET @strsql = CONCAT(@strsql, " status = '1'");
      else
        SET @strsql = CONCAT(@strsql, " status = '0'");
      end if;
    else
      SET @strsql = CONCAT(@strsql, " status = '1'");
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by impuesto");

  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END
//
delimiter ;



-- Procedimiento para obtener los servicios del hotel
DROP PROCEDURE IF EXISTS getservicio;
delimiter //
CREATE PROCEDURE getservicio(id INT, servicio varchar(30), precio double(8,2), cuarto int, isactivo INT, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de servicios que ofrece el hotel'
BEGIN
  DECLARE strsql text;
  declare cont int;

  SET @strsql = "SELECT * FROM  tbservicios ";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idservicio = '", id ,"'");
  ELSE
    SET cont = 0;
    if length(servicio)>0 then
      SET @strsql = CONCAT(@strsql, " WHERE nomservicio LIKE '%", servicio,"%'");
      set cont= cont + 1;
    end if;
    
    if length(precio)>0 then
      if cont=0 then
        SET @strsql = CONCAT(@strsql, " WHERE ");
      else
        SET @strsql = CONCAT(@strsql, " AND ");
      end if;
      SET @strsql = CONCAT(@strsql, " monto >= ", precio);
      set cont= cont + 1;
    end if;
    
    if cuarto>0 then
      if cont=0 then
        SET @strsql = CONCAT(@strsql, " WHERE ");
      else
        SET @strsql = CONCAT(@strsql, " AND ");
      end if;
      SET @strsql = CONCAT(@strsql, " idservicio not in(select idservicio from tbdservicio where idcuarto = ", cuarto,") ");
      set cont= cont + 1;
    end if;
      
    if cont=0 then
      SET @strsql = CONCAT(@strsql, " WHERE ");
    else
      SET @strsql = CONCAT(@strsql, " AND ");
    end if;
    IF isactivo>0 THEN
      if isactivo=1 then
        SET @strsql = CONCAT(@strsql, " status = '1'");
      else
        SET @strsql = CONCAT(@strsql, " status = '0'");
      end if;
    else
      SET @strsql = CONCAT(@strsql, " status = '1'");
    END IF;
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by nomservicio");
  if maxreg>0 then
    SET @strsql = CONCAT(@strsql, " LIMIT ", minreg, ", ", maxreg);
  end if;
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;


-- Procedimiento para obtener las imagenes de los cuartos
DROP PROCEDURE IF EXISTS getimgcuarto;
delimiter //
CREATE PROCEDURE getimgcuarto(id int, cuarto int, minreg INT, maxreg INT)
  LANGUAGE SQL
  NOT DETERMINISTIC
  CONTAINS SQL
  SQL SECURITY DEFINER
  COMMENT 'Procedimiento para obtener los tipos de servicios que ofrece el hotel'
BEGIN
  DECLARE strsql text;
  declare cont int default 0;

  SET @strsql = "SELECT * FROM tbcuartoimg";
  
  -- buscamos el registro por id o activado
  IF id>0 THEN
    SET @strsql = CONCAT(@strsql, " WHERE idcuartoimg = '", id ,"'");
    set cont = cont + 1;
  END IF;
  
  IF cuarto>0 THEN
    if cont=0 then
      SET @strsql = CONCAT(@strsql, " WHERE ");
    else
      SET @strsql = CONCAT(@strsql, " and ");
    end if;
    SET @strsql = CONCAT(@strsql, " idcuarto = '", cuarto ,"'");
  END IF;

  -- Ordenamos los datos
  SET @strsql = CONCAT(@strsql, " order by idcuartoimg");
  -- select @strsql;
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
//
delimiter ;



-- Procedimiento para obtener los servicios de un cuarto
DROP PROCEDURE IF EXISTS getdservicio;
delimiter //
CREATE PROCEDURE getdservicio(id INT(11), cuarto int(11), activo int)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "select ds.iddservicio, ds.idcuarto, srv.idservicio, srv.nomservicio, srv.monto, srv.status from tbdservicio ds, tbservicios srv where ds.idservicio = srv.idservicio";
  if id>0 then
    set @strsql = concat(@strsql, " and ds.iddservicio= ", id);
  else
    if cuarto>0 then
      set @strsql = concat(@strsql, " and ds.idcuarto= ", cuarto);
    end if;
    
    if activo>0 then
      if activo=1 then
        set @strsql = concat(@strsql, " and srv.status= 1");
      else
        set @strsql = concat(@strsql, " and srv.status= ", activo);
      end if;
    else
      set @strsql = concat(@strsql, " and srv.status= 1");
    end if;
  end if;
  set @strsql = concat(@strsql, " order by srv.nomservicio, srv.monto");

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento para obtener el listado de reservaciones
DROP PROCEDURE IF EXISTS getreservacion;
delimiter //
CREATE PROCEDURE getreservacion(id INT(11), cuarto int(11), fecha1 varchar(25), fecha2 varchar(25), activo int, minreg int, maxreg int)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "select r1.*, concat(p2.nombre,' ',p2.apaterno,' ',p2.amaterno) as personal, c1.nocuarto, c1.costonew, c1.nopersonas, c1.adultos, c1.menores, c1.costonew, th1.tipohabitacion, if((r1.idcliente=0 or r1.idcliente=1), 'Cliente Mostrador', (select concat(cte.nombre,' ',cte.apaterno,' ',cte.amaterno) as cliente  from tbclientes as cte where cte.idcliente=r1.idcliente)) as cliente from tbreservaciones r1, tbpersonal p1, tbpersonaldet p2, tbcuartos c1, tbtipohabitacion th1 where r1.idpersonal = p1.idpersonal and p2.idpersonaldet = p1.idpersonaldet and th1.idtipohab = c1.idtipohab and c1.idcuarto = r1.idcuarto";
  if id>0 then
    set @strsql = concat(@strsql, " and r1.idreservacion= ", id);
  else
    if cuarto>0 then
      set @strsql = concat(@strsql, " and c1.nocuarto= '", cuarto, "'");
    end if;
    
    if activo>0 then
      case activo
        -- Cuando el cuarto esta en status = Reservada
        when 2 then set @strsql = concat(@strsql, " and r1.status= 2");
        -- Cuando el cuarto esta en status = Cancelada
        when 3 then set @strsql = concat(@strsql, " and r1.status= 3");
        -- Cuando el cuarto esta en status = Finalizada
        when 4 then set @strsql = concat(@strsql, " and r1.status= 4");
        -- Cuando el cuarto esta en status = Finalizada
        when 5 then set @strsql = concat(@strsql, " and (r1.status= 1 or r1.status= 2)");
        -- Cuando el cuarto esta en status = Activa
        else set @strsql = concat(@strsql, " and r1.status= 1");
      end case;      
    end if;
    
    -- Determinamos si buscamos por fecha
    if length(fecha1)>0 and length(fecha2)>0 then
      set @strsql = concat(@strsql, " and (r1.fllegada>= '", fecha1,"' and r1.fsalida <= '", fecha2,"')");
    else
      if length(fecha1)>0 then
        set @strsql = concat(@strsql, " and (r1.fllegada >= '", fecha1,"' or r1.fsalida >= '", fecha1,"')");
      end if;
      
      if length(fecha2)>0 then
        set @strsql = concat(@strsql, " and r1.fsalida <= '", fecha2,"'");
      end if;
    end if;
  end if;
  -- Conocemos si buscara en base a un cuarto
  if cuarto>0 then
    set @strsql = concat(@strsql, " order by r1.fllegada desc, r1.fsalida desc");
  else
    set @strsql = concat(@strsql, " order by r1.fllegada asc, r1.fsalida asc");
  end if;
  
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento para obtener datos de reservaciones canceladas
DROP PROCEDURE IF EXISTS getcancelacion;
delimiter //
CREATE PROCEDURE getcancelacion(id INT(11), reserva int(200), cuarto int(11), persona int(11))
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "SELECT c1.*, r1.idcuarto, r1.diasocupacion, r1.freservacion, r1.hreservacion, c2.nocuarto, tp.tipohabitacion, p1.noempleado, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as personal from tbcancelaciones c1, tbreservaciones r1, tbcuartos c2, tbtipohabitacion tp, tbpersonal p1, tbpersonaldet dp1 where c1.idreservacion = r1.idreservacion and c2.idcuarto = r1.idcuarto and tp.idtipohab = c2.idtipohab and p1.idpersonal = c1.idpersonal and p1.idpersonaldet = dp1.idpersonaldet";
  if id>0 then
    set @strsql = concat(@strsql, " and c1.idcancelacion= ", id);
  else
    if cuarto>0 then
      set @strsql = concat(@strsql, " and c2.nocuarto= ", cuarto);
    end if;
    if persona>0 then
      set @strsql = concat(@strsql, " and c1.idpersonal= ", cuarto);
    end if;
    
    if reserva>0 then
      set @strsql = concat(@strsql, " and r1.idreservacion= ", reserva);
    end if;
  end if;
  set @strsql = concat(@strsql, " order by c1.fcancela desc");

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Obtenemos los datos de los depositos de una reservacion
DROP PROCEDURE IF EXISTS getdeposito;
delimiter //
CREATE PROCEDURE getdeposito(id int(200), reserva int(200), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "select d1.*, c1.nocuarto, c1.costonew, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as personal, concat(c2.nombre,' ',c2.apaterno,' ',c2.amaterno) as cliente from tbdepositos d1, tbreservaciones r1, tbcuartos c1, tbpersonal p1, tbpersonaldet dp1, tbclientes c2 where d1.idreservacion = r1.idreservacion and c1.idcuarto = r1.idcuarto and d1.idpersonal = p1.idpersonal and dp1.idpersonaldet = p1.idpersonaldet and c2.idcliente = r1.idcliente";
  
  if id>0 then
    set @strsql = concat(@strsql, " and d1.iddeposito= ", id);
  else 
    if reserva>0 then
      set @strsql = concat(@strsql, " and d1.idreservacion= ", reserva);
    end if;
  end if;
  -- Obtenemos los datos en base a los limites de registros
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ",minreg ,",",maxreg);
  end if;
  -- Ejecutamos la operacion SQL
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento de consulta de servicios extra de una reservacion
DROP PROCEDURE IF EXISTS getserv_extra;
delimiter //
CREATE PROCEDURE getserv_extra(id int(200), reserva int(200))
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;

  SET @strsql = "select se1.*, s1.nomservicio, s1.monto as precio from tbservicioextra se1, tbservicios s1 where se1.idservicio = s1.idservicio";  
  if id>0 then
    set @strsql = concat(@strsql, " and idservextra= ", id);
  else 
    if reserva>0 then
      set @strsql = concat(@strsql, " and idreservacion= ", reserva);
    end if;
  end if;

  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento para obtener el auto de un cliente
DROP PROCEDURE IF EXISTS getauto;
delimiter //
CREATE PROCEDURE getauto(id int(200), conauto int, minreg int, maxreg int)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;
  
  SET @strsql = "select a1.*, concat(c1.nombre,' ',c1.apaterno,' ',c1.amaterno) as cliente from tbclientes c1 LEFT JOIN tbautos a1 on a1.idcliente = c1.idcliente";
  if id>0 then
    set @strsql = concat(@strsql, " where c1.idcliente= ", id);
  else
    if conauto>0 then
      set @strsql = concat(@strsql, " where a1.idauto is not null");
    end if;
  end if;
  set @strsql = concat(@strsql, " ORDER BY c1.apaterno, c1.amaterno, c1.nombre ");
  
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ",minreg ,",",maxreg);
  end if;
  
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento para obtener la informacion de los estacionamientos
DROP PROCEDURE IF EXISTS getestacionamiento;
delimiter //
CREATE PROCEDURE getestacionamiento(id int(200), cliente int(200), auto int(200), entrada varchar(15), salida varchar(15), minreg int, maxreg int)
BEGIN
  DECLARE strsql text;
  DECLARE restringir text;
  
  SET @strsql = "select e1.*, a1.placas, a1.modelo, a1.color, a1.observaciones, concat(c1.nombre,' ',c1.apaterno,' ',c1.amaterno) as cliente, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as personal from tbestacionamiento e1, tbautos a1, tbclientes c1, tbpersonal p1, tbpersonaldet dp1 where e1.idauto = a1.idauto and c1.idcliente = a1.idcliente and p1.idpersonal = e1.idpersonal and p1.idpersonaldet = dp1.idpersonaldet";
  if id>0 then
    set @strsql = concat(@strsql, " and e1.idestacionamiento= ", id);
  else
    if cliente>0 then
      set @strsql = concat(@strsql, " and a1.idcliente= ", cliente);
    end if;
    if auto>0 then
      set @strsql = concat(@strsql, " and e1.idauto= ", auto);
    end if;
    
    if (length(entrada)>0) and (length(salida)=0) then
      set @strsql = concat(@strsql, " and e1.fingreso= '", entrada, "'");
    else
      if length(entrada)=0 and length(salida)>0 then
        set @strsql = concat(@strsql, " and e1.fsalida= '", salida, "'");
      else
        set @strsql = concat(@strsql, " and (e1.fingreso>= '", entrada, "'");
        set @strsql = concat(@strsql, " and e1.fsalida<= '", salida, ")");
      end if;
    end if;
  end if;
  
  set @strsql = concat(@strsql, " order by fingreso desc ");
  
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;
  
  PREPARE stmt FROM @strsql;
  EXECUTE stmt;
END;
// delimiter ;


-- Procedimiento para obtener la informacion de las empresas
drop procedure if exists getempresa;
delimiter //
create procedure getempresa(id int(200), nomemp varchar(30), minreg int, maxreg int)
  language sql
  not deterministic
  contains sql
  sql security definer
  comment 'procedimiento para obtener los tipos de comunicacion'
begin
  declare strsql text;

  set @strsql = "select e1.*, p1.idpais, p1.pais, e2.idestado, e2.abrev, e2.estado, m1.idmunicipio, m1.municipio, l1.idlocalidad, l1.localidad from tbempresas e1, tblocalidades l1, tbmunicipios m1, tbestados e2, tbpais p1 where e1.idlocalidad = l1.idlocalidad and m1.idmunicipio = l1.idmunicipio and e2.idestado = m1.idestado and p1.idpais = e2.idpais";
  
  -- buscamos el registro por id o activado
  if id>0 then
    set @strsql = concat(@strsql, " and idempresa = ", id);
  else
    if length(nomemp)>0 then
      set @strsql = concat(@strsql, " and e1.nombre like '%", nomemp,"%'");      
    end if;
  end if;

  -- ordenamos los datos
  set @strsql = concat(@strsql, " order by e1.nombre, l1.localidad, m1.municipio, e2.estado, e2.abrev, p1.pais");

  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;
  
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;


-- --------------------------------------------------
--       Obtenemos los datos de pagos
-- --------------------------------------------------
drop procedure if exists getpagos;
delimiter //
create procedure getpagos(idres bigint(255), minreg int, maxreg int)
begin
  declare strsql text;
  set @strsql = "SELECT * FROM tbpagos";
  if idres>0 then
    set @strsql = concat(@strsql, " where idreservacion=", idres);
  end if;
  set @strsql = concat(@strsql, " order by fpago desc ");
  -- Limitamos los datos obtenidos
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;

-- Procedimiento para obtener los descuentos en los pagos
drop procedure if exists getpagodesc;
delimiter //
create procedure getpagodesc(pago bigint(255))
begin
  declare strsql text;
  set @strsql = "select pd1.*, d1.descuento, d1.porcentaje, d1.status from tbpagodesc pd1, tbdescuentos d1 where pd1.iddescuento = d1.iddescuento";
  if pago>0 then
    set @strsql = concat(@strsql, " and idpago =", pago);
  end if;
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;

-- Procedimiento para obtener los descuentos en los pagos
drop procedure if exists getpagoimp;
delimiter //
create procedure getpagoimp(pago bigint(255))
begin
  declare strsql text;
  set @strsql = "select pd1.*, im1.impuesto, im1.porcentaje, im1.fijo, im1.status from tbpagoimp pd1, tbimpuestos im1 where pd1.idimpuesto = im1.idimpuesto";
  if pago>0 then
    set @strsql = concat(@strsql, " and idpago=", pago);
  end if;
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;

-- Procedimiento para obtener el detalle de pagos
drop procedure if exists getdetpagos;
delimiter //
create procedure getdetpagos(pago bigint(255), minreg int, maxreg int)
begin
  declare strsql text;
  set @strsql = "SELECT p1.*, r1.idcuarto, crt1.nocuarto, tph1.tipohabitacion, crt1.costonew, r1.idcliente, concat(ct1.nombre,' ',ct1.apaterno,' ',ct1.amaterno) as cliente, r1.diasocupacion, r1.fllegada, r1.hllegada, r1.fsalida, r1.hsalida, concat(dp1.nombre,' ',dp1.apaterno,' ',dp1.amaterno) as personal FROM tbpagos p1, tbreservaciones r1, tbpersonal prs1, tbpersonaldet dp1, tbclientes ct1, tbcuartos crt1, tbtipohabitacion tph1 where p1.idreservacion = r1.idreservacion and p1.idpersonal = prs1.idpersonal and prs1.idpersonaldet = dp1.idpersonaldet and ct1.idcliente = r1.idcliente and crt1.idcuarto = r1.idcuarto and tph1.idtipohab = crt1.idtipohab";
  if pago>0 then
    set @strsql = concat(@strsql, " and p1.idpago=", pago);
  end if;
  set @strsql = concat(@strsql, " order by fpago desc ");
  -- Limitamos los datos obtenidos
  if maxreg>0 then
    set @strsql = concat(@strsql, " LIMIT ", minreg,",", maxreg);
  end if;
  prepare stmt from @strsql;
  execute stmt;
end
//
delimiter ;