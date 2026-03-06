-- ---------------------------------------------------
-- Eliminacion de perfil del usuario
drop procedure if exists del_perfil;
delimiter //
create procedure del_perfil( id int(11))
begin
  DELETE FROM tbperfiles 
    WHERE idperfil = id;
end;
// delimiter ;

-- ---------------------------------------------------
DROP PROCEDURE IF EXISTS del_perfil;
-- CALL del_perfil(5);
DELIMITER //
CREATE PROCEDURE del_perfil(IN pid INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 0 AS success,
            'Error al eliminar el perfil. Puede tener registros relacionados.' AS message,
            NULL AS data;
    END;
    IF pid <= 0 THEN
        SELECT 0 AS success,
            'ID de Perfil inválido' AS message,
            NULL AS data;
    ELSE
        DELETE FROM tbperfiles
        WHERE idperfil = pid;
        IF ROW_COUNT() > 0 THEN
            SELECT 1 AS success,
                'Perfil eliminado correctamente' AS message,
                pid AS data;
        ELSE
            SELECT 0 AS success,
                'Perfil no encontrado' AS message,
                NULL AS data;
        END IF;
    END IF;
END //
DELIMITER ;







DROP PROCEDURE IF EXISTS del_cliente;
-- CALL del_cliente(5);
DELIMITER //
CREATE PROCEDURE del_cliente(IN pid INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 0 AS success,
            'Error al eliminar el cliente. Puede tener registros relacionados.' AS message,
            NULL AS data;
    END;
    IF pid <= 0 THEN
        SELECT 0 AS success,
            'ID de cliente inválido' AS message,
            NULL AS data;
    ELSE
        DELETE FROM tbclientes
        WHERE idcliente = pid;
        IF ROW_COUNT() > 0 THEN
            SELECT 1 AS success,
                'Cliente eliminado correctamente' AS message,
                pid AS data;
        ELSE
            SELECT 0 AS success,
                'Cliente no encontrado' AS message,
                NULL AS data;
        END IF;
    END IF;
END //
DELIMITER ;






-- Procedimiento para eliminar un cuarto
drop procedure if exists del_cuarto;
delimiter //
create procedure del_cuarto(id int(11), out msg VARCHAR(200), out idreg int)
begin
	DECLARE cont INT;
	DECLARE ierr INT DEFAULT 0;
	DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET ierr = 1;
	DECLARE CONTINUE HANDLER FOR SQLWARNING SET ierr = 1;

	SET cont = 0;
	set msg='';
	if id>0 then
		DELETE FROM tbcuartos WHERE idcuarto = id;
		set msg = "La accion se realizo con exito";
		SET idreg = 1;
	ELSE
		SET idreg = 0;
		set msg = "No se ingreso el Identificador del elemento a eliminar";
	end if;

	-- Se veririca el valor que tiene la variable y se trabaja con este resultado.
	-- Se puede cancelar la ejecucion o acumular el valor para proceder de a cuerdo a cada situacion.
	IF ierr=1 THEN
		SELECT sqlcode;
		SET idreg = 0;
		SET msg ="ERROR ! al procesar la peticion del usuario, el valor puede tener valores relacionados, verifique.";
	END IF;
end;
// delimiter ;


-- Procedimiento para eliminar los tipos de habitacion
drop procedure if exists del_tphabitacion;
delimiter //
create procedure del_tphabitacion(id int(11), out msg VARCHAR(200), out idreg int)
begin
	DECLARE cont INT;
	DECLARE ierr INT DEFAULT 0;
	DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET ierr = 1;
	DECLARE CONTINUE HANDLER FOR SQLWARNING SET ierr = 1;

	SET cont = 0;
	set msg='';
	if id>0 then
		DELETE FROM tbtipohabitacion WHERE idtipohab = id;
		set msg = "La accion se realizo con exito";
		SET idreg = 1;
	ELSE
		SET idreg = 0;
		set msg = "No se ingreso el Identificador del elemento a eliminar";
	end if;

	-- Se veririca el valor que tiene la variable y se trabaja con este resultado.
	-- Se puede cancelar la ejecucion o acumular el valor para proceder de a cuerdo a cada situacion.
	IF ierr=1 THEN
		SELECT sqlcode;
		SET idreg = 0;
		SET msg ="ERROR ! al procesar la peticion del usuario, el valor puede tener valores relacionados, verifique.";
	END IF;
end;
// delimiter ;


-- ELiminamos algun tipo de comunicacion
drop procedure if exists del_tpcomunicacion;
delimiter //
create procedure del_tpcomunicacion(id int(11), out msg VARCHAR(200), out idreg int)
begin
	DECLARE cont INT;
	DECLARE ierr INT DEFAULT 0;
	DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET ierr = 1;
	DECLARE CONTINUE HANDLER FOR SQLWARNING SET ierr = 1;

	SET cont = 0;
	set msg='';
	if id>0 then
		DELETE FROM tbtipomedio WHERE idmedio = id;
		set msg = "La accion se realizo con exito";
		SET idreg = 1;
	ELSE
		SET idreg = 0;
		set msg = "No se ingreso el Identificador del elemento a eliminar";
	end if;

	-- Se veririca el valor que tiene la variable y se trabaja con este resultado.
	-- Se puede cancelar la ejecucion o acumular el valor para proceder de a cuerdo a cada situacion.
	IF ierr=1 THEN
		SELECT sqlcode;
		SET idreg = 0;
		SET msg ="Al procesar la peticion del usuario, el valor puede tener valores relacionados, verifique.";
	END IF;
end;
// delimiter ;



-- ELiminamos algun tipo de descuento
drop procedure if exists del_descuento;
delimiter //
create procedure del_descuento(id int(11), out msg VARCHAR(200), out idreg int)
begin
	DECLARE cont INT;
	DECLARE ierr INT DEFAULT 0;
	DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET ierr = 1;
	DECLARE CONTINUE HANDLER FOR SQLWARNING SET ierr = 1;

	SET cont = 0;
	set msg='';
	if id>0 then
		DELETE FROM tbdescuentos WHERE iddescuento = id;
		set msg = "La accion se realizo con exito";
		SET idreg = 1;
	ELSE
		SET idreg = 0;
		set msg = "No se ingreso el Identificador del elemento a eliminar";
	end if;

	-- Se veririca el valor que tiene la variable y se trabaja con este resultado.
	-- Se puede cancelar la ejecucion o acumular el valor para proceder de a cuerdo a cada situacion.
	IF ierr=1 THEN
		SELECT sqlcode;
		SET idreg = 0;
		SET msg ="ERROR ! al procesar la peticion del usuario, el valor puede tener valores relacionados, verifique.";
	END IF;
end;
// delimiter ;


-- Procedimiento para eliminar datos en particular
drop procedure if exists del_datos;
delimiter //
create procedure del_datos(id int(11), campo varchar(30), tabla varchar(30), out msg VARCHAR(200), out idreg int)
begin
	DECLARE strsql text;
	DECLARE cont INT;
	DECLARE ierr INT DEFAULT 0;
	DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET ierr = 1;
	DECLARE CONTINUE HANDLER FOR SQLWARNING SET ierr = 1;

	SET cont = 0;
	set msg='';
	if id>0 then
		-- Preparamos para eliminar
		SET @strsql = CONCAT("DELETE FROM tb", tabla, " WHERE id", campo, "= '", id ,"'");
		
		PREPARE stmt FROM @strsql;
		EXECUTE stmt;
		-- Preparamos para conocer la cantidad de eliminados
		set msg = concat("La accion de eliminación se realizo con exito");
		SET idreg = 1;
	ELSE
		SET idreg = 0;
		set msg = "No se ingreso el Identificador del elemento a eliminar";
	end if;

	-- Se veririca el valor que tiene la variable y se trabaja con este resultado.
	-- Se puede cancelar la ejecucion o acumular el valor para proceder de a cuerdo a cada situacion.
	IF ierr=1 THEN
		SELECT sqlcode;
		SET idreg = 0;
		SET msg ="Al procesar la peticion del usuario, el valor puede tener datos relacionados, verifique.";
	END IF;
end;
// delimiter ;


