-- --------------------------------------------------------------
--          Datos basicos del sistema de hoteles
-- --------------------------------------------------------------
insert into tbedocivil values
(1, 'Soltera(o)', 1),
(2, 'Casada(o)', 1),
(3, 'Divorciada(o)', 1),
(4, 'Viuda(o)', 1),
(5, 'Union Libre', 1);

-- Almacenamos el personal de inicio del sistema
insert into tbpersonaldet (idpersonaldet, idedocivil, nombre, apaterno, amaterno, genero, foto) values
(1, 1, 'Moisés', 'Trejo', 'Hernández', 2, null);

-- Almacenamos al menos un personal
insert into tbpersonal (idpersonal, idpersonaldet, noempleado, finicio, ffin, observaciones, status) values
(1, 1, 107, '2015-01-01', null, '', 1);

-- Almacenamos los perfiles de los usuarios
INSERT INTO tbperfiles (idperfil, perfil, status) VALUES 
('1', 'Administrador', '1'),
('2', 'Reservaciones', '1'),
('3', 'Ventas', '1'),
('4', 'Usuarios', '1');

-- Almacenamos los nombres de las Ligas
INSERT INTO tbligamenu (idligamenu, ligamenu, icono, orden, status) VALUES 
('1', 'usuarios', '', '5', '1'),
('2', 'habitaciones', '', '1',  '1'),
('3', 'reservaciones', '', '2',  '1'),
('4', 'clientes', '', '3',  '1'),
('5', 'personal', '', '4',  '1');

-- Almacenamos los permisos de las ligas
INSERT INTO tbpermisos (idpermiso, idperfil, idligamenu, agregar, modificar, eliminar, ver) VALUES 
('1', '1', '1', '1', '1', '1', '1'),
('2', '1', '2', '1', '1', '1', '1'),
('3', '1', '3', '1', '1', '1', '1'),
('4', '1', '4', '1', '1', '1', '1'),
('5', '1', '5', '1', '1', '1', '1'),
('6', '2', '2', '0', '0', '0', '1'),
('7', '2', '3', '1', '1', '1', '1'),
('8', '2', '4', '1', '1', '0', '1');

-- Almacenamos el usuario con privilegios
insert into tbusuarios (idusuario, idperfil, idpersonal, nick, usersys, passys, fcreado, factivo, status) values
(1, 1, 1, 'administrador', 'admin', '1234', now(), null, 2);

INSERT INTO tbtipohabitacion (idtipohab, tipohabitacion, descripcion, status) 
VALUES
('1', 'Habitación individual', 'Diseñada para una sola persona, generalmente con una cama individual, aunque algunas pueden incluir una cama adicional si es necesario.', '1'),
('2', 'Habitación doble', 'Para dos personas, puede tener dos camas individuales o una cama matrimonial (queen o king), ideal para parejas o compañeros de viaje.', '1'),
('3', 'Habitación triple', 'Acomoda a tres personas, con combinaciones de camas dobles e individuales según el hotel.', '1'),
('4', 'Habitación cuádruple', 'Espaciosa para cuatro personas, con dos camas matrimoniales o literas, adecuada para familias o grupos pequeños.', '1'),
('5', 'Habitaciones Queen', 'Cama matrimonial de tamaño medio, cómoda para una o dos personas.', '1'),
('6', 'Habitaciones King', 'Cama matrimonial grande, ideal para parejas que buscan más espacio.', '1'),
('7', 'Habitaciones Doble-doble', 'Dos camas dobles, útil para familias o grupos de amigos.', '1'),
('8', 'Habitaciones Litera', 'Camas apiladas, optimizando el espacio, común en albergues o habitaciones familiares.', '1'),
('9', 'Habitaciones EspecialesSuite', 'Espacios más amplios con áreas separadas de descanso y, a veces, cocina o sala de estar, ofreciendo lujo y comodidad adicional.', '2'),
('10', 'Habitaciones Especiales Junior Suite', 'Menor que una suite completa, pero con espacio adicional y comodidades superiores a una habitación estándar.', '1'),
('11', 'Habitaciones de resort o boutique', 'Diseños temáticos o lujosos, con servicios premium, vistas especiales o decoración única.', '1'),
('12', 'Estudios o habitaciones con sofá cama', 'Ideales para estancias prolongadas o familias, combinando dormitorio y sala de estar.', '1');


INSERT INTO `tbhabitaciones` (`idhabitacion`, `idtipohab`, `nohabitacion`, `nopersonas`, `adultos`, `menores`, `costonew`, `costold`, `status`) 
VALUES (NULL, '1', 'A101', '1', '1', '0', '400.00', '0.00', '1');