-- ------------------------------------------------------
-- Agregar los datos de Detalle de Personal
DROP PROCEDURE IF EXISTS add_aspirante;
delimiter //
CREATE PROCEDURE add_aspirante(edocivil INT, nom VARCHAR(30), app VARCHAR(30), apm VARCHAR(30), 
  sex int, mfoto varchar(80))
BEGIN
  INSERT INTO tbpersonaldet (idedocivil, nombre, apaterno, amaterno, genero, foto)
    VALUES (edocivil, nom, app, apm, sex, mfoto) ;
END;
//
delimiter ;


-- Actualizar los datos de Detalle de Personal
DROP PROCEDURE IF EXISTS upd_aspirante;
delimiter //
CREATE PROCEDURE upd_aspirante(id INT(11), edocivil INT, nom VARCHAR(30), app VARCHAR(30), apm VARCHAR(30), 
  sex int, mfoto varchar(80))
BEGIN
  UPDATE tbpersonaldet 
    SET idedocivil= edocivil, 
    nombre= nom, apaterno= app, amaterno= apm, sexo = sex, foto= mfoto
    WHERE idpersonaldet = id;
END;
//
delimiter ;



-- ------------------------------------------------------
-- Agregar un personal al sistema
DROP PROCEDURE IF EXISTS add_personal;
delimiter //
CREATE PROCEDURE add_personal(id2 INT(200), noemp int(11), obs text, activo int)
BEGIN
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbpersonal (idpersonaldet, noempleado, finicio, ffin, observaciones, status)
    VALUES (id2, noemp, now(), null, obs, 1);
END;
//
delimiter ;


-- Actualizar un personal al sistema
DROP PROCEDURE IF EXISTS upd_personal;
delimiter //
CREATE PROCEDURE upd_personal(id INT(200), id2 INT(200), noemp int(11), obs text, activo int)
BEGIN
  UPDATE tbpersonal 
    SET noempleado= noemp, 
        observaciones= obs, 
        status= activo
    WHERE idpersonal = id;
END;
//
delimiter ;



-- ------------------------------------------------------
-- Almacenar el tipo de perfil del usuario
drop procedure if exists add_perfil;
delimiter //
create procedure add_perfil( nperfil varchar(30), activa boolean)
begin
  INSERT INTO tbperfiles (perfil, status) 
    values (nperfil, activa);
end;
// delimiter ;


-- Almacenar el tipo de perfil del usuario
drop procedure if exists upd_perfil;
delimiter //
create procedure upd_perfil( id int(11), nperfil varchar(30), activa boolean)
begin
  UPDATE tbperfiles 
    SET perfil = nperfil,
        status = activa
    WHERE idperfil = id;
end;
// delimiter ;


-- ------------------------------------------------------
-- procedimiento para almacenar ligas u opciones del menu
drop procedure if exists add_links;
delimiter //
create procedure add_links(title varchar(100), lnkactiva boolean)
begin
  INSERT INTO tbligamenu (ligamenu, status) 
    values (title, lnkactiva);
end;
// delimiter ;


drop procedure if exists upd_links;
delimiter //
create procedure upd_links(id int(11), title varchar(100), lnkactiva boolean)
begin
  UPDATE tbligamenu 
    SET ligamenu = title, 
      status= lnkactiva 
    WHERE idligamenu = id;
end;
// delimiter ;



-- ------------------------------------------------------
-- almacenamos los permidos de los perfiles y de los usuarios
drop procedure if exists add_permisos;
delimiter //
create procedure add_permisos(perfil int(11), liga int(11), 
  addreg tinyint, modreg tinyint, 
  delreg tinyint, verreg tinyint)
begin 
   INSERT INTO tbpermisos (idperfil, idligamenu, 
     agregar, modificar, eliminar, ver)
     VALUES (perfil, liga, addreg, modreg, delreg, verreg);
end;
// delimiter ;


-- almacenamos los permidos de los perfiles y de los usuarios
drop procedure if exists upd_permisos;
delimiter //
create procedure upd_permisos(mpermiso int(11), perfil int(11), 
  liga int(11), addreg tinyint, modreg tinyint, delreg tinyint, 
  verreg tinyint)
begin
  UPDATE tbpermisos
    SET idperfil = perfil,
        idligamenu = liga, agregar = addreg, 
        modificar = modreg, eliminar = delreg, ver = verreg
  WHERE idpermiso = mpermiso;
end;
// delimiter ;



-- ------------------------------------------------------
-- Almacenamiento de usuarios
drop procedure if exists add_usuario;
delimiter //
create procedure add_usuario(perfil int (11), personal int(11), 
  mnick varchar(15), nusr varchar(15), npass varchar(30), 
  isactivo int)
begin
  INSERT INTO tbusuarios (idperfil, idpersonal, nick, usersys, 
    passys, fcreado, factivo, status)
    values (perfil, personal, mnick, nusr, npass, now(), null, 
    isactivo);
end;
// delimiter ;


-- Actualizacion de usuarios
drop procedure if exists upd_usuario;
delimiter //
create procedure upd_usuario(id int(11), perfil int(11), 
  idper int(11), mnick varchar(15), nusr varchar(15), 
  npass varchar(30), isactivo int)
begin
  UPDATE tbusuarios 
  SET idperfil= perfil, idpersonal= idper, 
    passys= npass, factivo= now(), 
    status= isactivo
  WHERE idusuario = id;
end;
// delimiter ;















DROP PROCEDURE IF EXISTS add_cliente;
delimiter //
CREATE PROCEDURE add_cliente(id INT(11), locald int(11), ctenom varchar(30), app varchar(30), apm varchar(30), cterfc varchar(20), direc text, nacional int, tpcliente int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idcliente)+1 from tbclientes);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbclientes values (id, locald, ctenom, app, apm, cterfc, direc, nacional, tpcliente) on duplicate 
  key update idlocalidad = locald, nombre = ctenom, apaterno = app, amaterno = apm, rfc = cterfc, direccion = direc, nacionalidad = nacional, tipocliente = tpcliente;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = LAST_INSERT_ID();
END;
//
delimiter ;


-- Almacenamos la informacion de cuartos
DROP PROCEDURE IF EXISTS add_cuarto;
delimiter //
CREATE PROCEDURE add_cuarto(id INT(11), tipohab INT(11), cuarto VARCHAR(20), personas int, mayores int, otros int, costo decimal(8,2), isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idcuarto)+1 from tbcuartos);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbcuartos values (id, tipohab, cuarto, personas, mayores, otros, costo, costo, isactivo) on duplicate key update idtipohab = tipohab, nocuarto = cuarto, nopersonas = personas, adultos = mayores, menores = otros, costold = costonew, costonew = costo, status = isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Procedimiento para almacenar los tipos de habitaciones
DROP PROCEDURE IF EXISTS add_tphabitacion;
delimiter //
CREATE PROCEDURE add_tphabitacion(id INT(11), tipohab VARCHAR(50), isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idtipohab)+1 from tbtipohabitacion);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbtipohabitacion values (id, tipohab, isactivo) on duplicate 
  key update tipohabitacion = tipohab, status = isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Procedimiento para almacenar los tipos de habitaciones
DROP PROCEDURE IF EXISTS add_tpcomunicacion;
delimiter //
CREATE PROCEDURE add_tpcomunicacion(id INT(11), numico int(4), tipocom VARCHAR(50), isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idmedio)+1 from tbtipomedio);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbtipomedio values (id, tipocom, numico, isactivo) on duplicate 
  key update medio = tipocom, icono= numico, status = isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;



-- Procedimiento para almacenar los tipos de habitaciones
DROP PROCEDURE IF EXISTS add_descuento;
delimiter //
CREATE PROCEDURE add_descuento(id INT(11), descu VARCHAR(100), porc double(5,2), isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(iddescuento)+1 from tbdescuentos);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbdescuentos values (id, descu, porc, isactivo) on duplicate 
  key update descuento=descu, porcentaje=porc, status=isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Procedimiento para almacenar los tipos de habitaciones
DROP PROCEDURE IF EXISTS add_impuesto;
delimiter //
CREATE PROCEDURE add_impuesto(id INT(11), descu VARCHAR(100), porc double(5,2), activado int, isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idimpuesto)+1 from tbimpuestos);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbimpuestos values (id, descu, porc, activado, isactivo) on duplicate 
  key update impuesto=descu, porcentaje=porc, fijo=activado, status=isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Procedimiento para almacenar los servicios de un hotel
DROP PROCEDURE IF EXISTS add_servicio;
delimiter //
CREATE PROCEDURE add_servicio(id INT(11), servicio VARCHAR(100), precio double(8,2), isactivo int, out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idservicio)+1 from tbservicios);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbservicios values (id, servicio, precio, isactivo) on duplicate 
  key update nomservicio=servicio, monto=precio, status=isactivo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Procedimiento para almacenar los servicios de un hotel
DROP PROCEDURE IF EXISTS add_dservicio;
delimiter //
CREATE PROCEDURE add_dservicio(servicio int(11), cuarto int(11), out idnew int)
BEGIN
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbdservicio values (null, servicio, cuarto);
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = (select LAST_INSERT_ID());
END;
//
delimiter ;


-- Almacenamos las imagenes de cuartos
DROP PROCEDURE IF EXISTS add_imgcuarto;
delimiter //
CREATE PROCEDURE add_imgcuarto(id INT(11), cuarto int(11), ruta varchar(30), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idcuartoimg)+1 from tbcuartoimg);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbcuartoimg values (id, cuarto, ruta);
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Almacenamos la informacion de los paises
DROP PROCEDURE IF EXISTS add_pais;
delimiter //
CREATE PROCEDURE add_pais(id INT(11), npais varchar(50), nabrev varchar(20), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idpais)+1 from tbpais);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbpais values (id, npais, nabrev) on duplicate key 
  update pais= npais, abrev= nabrev;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Almacenamos la informacion de los estados
DROP PROCEDURE IF EXISTS add_estado;
delimiter //
CREATE PROCEDURE add_estado(id INT(200), pais INT(11), nestado varchar(45), nabrev varchar(16), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idestado)+1 from tbestados);
    if id is null then
      set id = 1;
    end if;
  end if;
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbestados values (id, pais, nestado, nabrev) on duplicate key update idpais= pais, estado = nestado, abrev= nabrev;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- Almacenamos la informacion de los municipios
DROP PROCEDURE IF EXISTS add_municipio;
delimiter //
CREATE PROCEDURE add_municipio(id INT(200), idest int(200), mcpo varchar(200), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idmunicipio)+1 from tbmunicipios);
    if id is null then
      set id = 1;
    end if;
  end if;
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbmunicipios values (id, idest, mcpo) on duplicate key update idestado = idest, municipio= mcpo;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


DROP PROCEDURE IF EXISTS add_localidad;
delimiter //
CREATE PROCEDURE add_localidad(id INT(200), mcpo int(200), localid varchar(200), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idlocalidad)+1 from tblocalidades);
    if id is null then
      set id = 1;
    end if;
  end if;
  -- Procedemos al almacenamiento de datos
  INSERT INTO tblocalidades values (id, mcpo, localid) on duplicate key update localidad= localid;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;




-- Procedimientos para almacenar las reservaciones
drop procedure if exists add_reservacion;
delimiter //
create procedure add_reservacion(id int(11), personal INT(11), cliente INT(200), cuarto INT(11), dias INT, llegada date, salida date, activo int, out idnew int)
begin
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idreservacion)+1 from tbreservaciones);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  INSERT INTO tbreservaciones values (id, personal, cuarto, cliente, dias, now(), now(), llegada, now(), salida, '12:00:00', activo) on duplicate 
  key update idpersonal= personal, idcuarto= cuarto, idcliente= cliente, diasocupacion= dias, status= activo;
  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;


-- Procedimiento para almacenar las cancelaciones
drop procedure if exists add_cancelacion;
delimiter //
create procedure add_cancelacion(reserva bigint(255), personal INT(11), coment text, out idnew int)
begin
  declare id bigint(255) default 1; 
  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  set id = (select max(idcancelacion)+1 from tbcancelaciones);
  if id is null then
    set id = 1;
  end if;
  -- Verificamos que se revibe un valor de reservaciones
  if reserva>0 then
    INSERT INTO tbcancelaciones values (id, reserva, personal, now(), coment);
    -- Actualizamos la reservacion a status cancelada
    update tbreservaciones set status=3 where idreservacion = reserva;
  else
    set id = 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;


-- Procedimiento para agregar los depositos a las reservaciones
drop procedure if exists add_deposito;
delimiter //
create procedure add_deposito(reserva bigint(255), personal int(11), monto double(8,2), out idnew int)
begin
  declare id bigint(255) default 1; 
  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  set id = (select max(iddeposito)+1 from tbdepositos);
  if id is null then
    set id = 1;
  end if;
  -- Verificamos que se revibe un valor de reservaciones
  if reserva>0 then
    INSERT INTO tbdepositos values (id, reserva, personal, now(), now(), monto);
  else
    set id = 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;



-- Procedimiento para almacenar los servicios extra de una reservacion
drop procedure if exists add_ser_extra;
delimiter //
create procedure add_ser_extra(servicio int(11), reserva bigint(255), personal int(11), monto double(8,2), descr text, out idnew int)
begin
  declare id bigint(255) default 1; 
  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  set id = (select max(idservextra)+1 from tbservicioextra);
  if id is null then
    set id = 1;
  end if;
  -- Verificamos que se revibe un valor de reservaciones
  if reserva>0 and servicio>0 then
    INSERT INTO tbservicioextra values (id, servicio, reserva, personal, now(), monto, descr);
  else
    set id = 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;


-- Procedimiento para almacenar los autos de los clientes
drop procedure if exists add_auto;
delimiter //
create procedure add_auto(id bigint(255), cliente bigint(255), mplaca varchar(20), mmodel varchar(50), mcolor varchar(255), obs text, out idnew int)
begin
  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  if id =0 then
    set id = (select max(idauto)+1 from tbautos);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Verificamos que se revibe un valor de reservaciones
  if cliente>0 then
    INSERT INTO tbautos values (id, cliente, mplaca, mmodel, mcolor, obs) on duplicate 
    key update placas= mplaca, modelo= mmodel, color= mcolor, observaciones = obs;
  else
    set id = 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;


-- Procedimiento para almacenar los autos en el estacionamiento
drop procedure if exists add_parking;
delimiter //
create procedure add_parking(id bigint(255), personal int(11), reservacion bigint(255), cliente bigint(255), auto bigint(255), servicio int(11), costo double(8,2), totalpago double(8,2), tiempo varchar(10), out idnew int)
begin
  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  if id =0 then
    set id = (select max(idestacionamiento)+1 from tbestacionamiento);
    if id is null then
      set id = 1;
    end if;
  end if;
  
  -- Verificamos que se revibe un valor de reservaciones
  if cliente>0 then
    INSERT INTO tbestacionamiento values (id, personal, reservacion, cliente, auto, servicio, now(), now(), null, null, costo, null, null) on duplicate key update fsalida= now(), hsalida= now(), horas= tiempo, total= totalpago;
  else
    set id = 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
end;
// delimiter ;


DROP PROCEDURE IF EXISTS add_empresa;
delimiter //
CREATE PROCEDURE add_empresa(id bigint(255), localid INT(11), nameemp VARCHAR(150), dir text, regfc VARCHAR(30), numint varchar(10), numext varchar(10), codpost varchar(11), out idnew int)
BEGIN
  if id=0 then
    -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
    set id = (select max(idempresa)+1 from tbempresas);
    if id is null then
      set id = 1;
    end if;
  end if;
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbempresas values (id, localid, nameemp, regfc, dir, numext, numint, codpost) on duplicate key update idlocalidad= localid, nombre= nameemp, direccion= dir, noexterior= numext, nointerior= numint, rfc= regfc, cp= codpost;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;




DROP PROCEDURE IF EXISTS add_personalbaja;
delimiter //
CREATE PROCEDURE add_personalbaja(id INT(200), obs text, out idnew int)
BEGIN
  if id>0 then  
    -- Procedemos al almacenamiento de datos
    update tbpersonal set observaciones= obs, ffin= now(), status= 4 where idpersonal = id;
  else
    set id= 0;
  end if;
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


-- --------------------------------------------------
--     Procedimiento para agregar pagos
-- --------------------------------------------------
DROP PROCEDURE IF EXISTS add_pagos;
delimiter //
CREATE PROCEDURE add_pagos(idres bigint(255), idper int(11), total double(8,2), out idnew int)
BEGIN
  declare id bigint(255) default 1;

  -- obtenemos el valor siguiente a almacenar, solo cuando el valor del id es cero o nulo
  set id = (select max(idpago)+1 from tbpagos);
  if id is null then
    set id = 1;
  end if;

  -- Procedemos al almacenamiento de datos
  INSERT INTO tbpagos values (id, idper, idres, total, now());
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = id;
END;
//
delimiter ;


DROP PROCEDURE IF EXISTS add_pagodesc;
delimiter //
CREATE PROCEDURE add_pagodesc(idp bigint(255), iddesc bigint(255), out idnew int)
BEGIN
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbpagodesc values (idp, iddesc);  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = idp;
END;
//
delimiter ;


DROP PROCEDURE IF EXISTS add_pagoimp;
delimiter //
CREATE PROCEDURE add_pagoimp(idp bigint(255), idimp bigint(255), out idnew int)
BEGIN
  -- Procedemos al almacenamiento de datos
  INSERT INTO tbpagoimp values (idp, idimp);  
  -- almacenamos en la variable que devolveremos al sistema
  set idnew = idp;
END;
//
delimiter ;