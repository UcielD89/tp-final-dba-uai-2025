/*
===========================================================
  Archivo:       tp_final_dba_uai.sql
  Proyecto:      Generacion de TXT practico
  Descripción:   Scrips para generar la base de datos
                 carga inicial y generación de store
                 procedures, triggers, vistas y funciones
                 relevantes para el proyecti

  Autor:         Uciel Daró
  Profesor:      Cristian Fernando Medin
  Materia:       Bases de Datos para la administración
  Fecha:         16/07/2024
  Versión:       1.0.0
  Facultad:      Universidad Abierta Interamicana (UAI) 
  Carrera:       Licienciatura en Gestión de Tecnología
                 Informatica

  Requisitos:    MySQL 8.0+, editor de SQL (MySQL Workbench, phpMyAdmin)
===========================================================
*/

-- ================================================
-- CREACIÓN DE LA BASE DE DATOS
-- ================================================
CREATE DATABASE supermercado_el_rio_db
USE supermercado_el_rio_db

-- ================================================
-- CREACIÓN DE LAS TABLAS
-- ================================================
CREATE TABLE tipos_documentos (
    id_tipo_documento INT PRIMARY KEY,
    descripcion_documento VARCHAR(100)
);

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,
    razon_social VARCHAR(100),
    id_tipo_documento INT,
    nro_documento VARCHAR(100),
    compras_acumuladas DECIMAL(18,2) DEFAULT 0,
    FOREIGN KEY (id_tipo_documento) REFERENCES tipos_documentos(id_tipo_documento)
);

CREATE TABLE tipos_comprobantes (
    id_tipo_comprobante INT PRIMARY KEY,
    descripcion_comprobante VARCHAR(100)
);

CREATE TABLE comprobantes (
    nro_comprobante INT PRIMARY KEY,
    fecha DATE,
    id_tipo_comprobante INT,
    id_cliente INT,
    importe DECIMAL(18, 2),
    FOREIGN KEY (id_tipo_comprobante) REFERENCES tipos_comprobantes(id_tipo_comprobante),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- ================================================
-- CARGA DE DATOS
-- ================================================

INSERT INTO tipos_documentos (id_tipo_documento, descripcion_documento) VALUES
(0, 'Ningun Documento'), 
(1, 'D.N.I.'), 
(2, 'C.U.I.L.'), 
(3, 'C.U.I.T.'),
(4, 'Cedula de Identificacion'), 
(5, 'Pasaporte'), 
(6, 'Libreta Civica'), 
(7, 'Libreta de Enrolamiento');

INSERT INTO clientes (id_cliente, razon_social, id_tipo_documento, nro_documento) VALUES
(1, 'Cliente Uno S.A.', 1, '20304050607'),
(2, 'Cliente Dos S.R.L.', 2, '27304050607'),
(3, 'Cliente Tres', 3, '30704050607'),
(4, 'Cliente Cuatro S.A.', 4, '40304050607'),
(5, 'Cliente Cinco S.R.L.', 5, '50304050607'),
(6, 'Cliente Seis', 1, '20305060708'),
(7, 'Cliente Siete S.A.', 2, '27305060708'),
(8, 'Cliente Ocho S.R.L.', 3, '30705060708'),
(9, 'Cliente Nueve', 4, '40305060708'),
(10, 'Cliente Diez S.A.', 5, '50305060708');

INSERT INTO tipos_comprobantes (id_tipo_comprobante, descripcion_comprobante) VALUES
(1, 'Factura A'), 
(2, 'Nota Debito A'), 
(3, 'Nota Credito A'), 
(4, 'Recibos A'), 
(5, 'Nota Venta Contado A'),
(6, 'Factura B'), 
(7, 'Nota Debito B'), 
(8, 'Nota Credito B'), 
(9, 'Recibo B'), 
(10, 'Nota Venta Contado B'),
(11, 'Factura C'), 
(12, 'Nota Debito C'), 
(13, 'Nota Credito C'), 
(15, 'Recibo C'), 
(16, 'Nota Venta Contado C'),
(81, 'Tique Factura A'), 
(82, 'Tique Factura B'), 
(83, 'Tique'),
(111, 'Tique Factura C'), 
(112, 'Tique Nota Credito A'),
(113, 'Tique Nota Credito B'), 
(114, 'Tique Nota Credito C');

INSERT INTO comprobantes (nro_comprobante, fecha, id_tipo_comprobante, id_cliente, importe) VALUES
(1001, '2025-07-15', 1, 1, 1500.00),
(1002, '2025-07-16', 2, 2, 2500.50),
(1003, '2025-07-17', 3, 3, 3500.75);

-- ================================================
-- Procedimiento: Informe en formato txt para ARCA
-- ================================================
CREATE PROCEDURE spu_informe_arca()
BEGIN
    SELECT
        TRIM(CONCAT(
            DATE_FORMAT(CP.fecha, '%Y%m%d'),
            LPAD(CP.id_tipo_comprobante, 3, '0'),
            LPAD(CP.nro_comprobante, 20, '0'),
            LPAD(CP.nro_comprobante, 20, '0'),
            RIGHT(LPAD(CP.nro_comprobante, 2, '0'), 2),
            LPAD(C.nro_documento, 20, '0'),
            RPAD(SUBSTRING(UPPER(TRIM(C.razon_social)), 1, 30), 30, ' '),
            LPAD(FLOOR(CP.importe * 100), 15, '0')
        ))
    INTO OUTFILE '/var/lib/mysql-files/informe_arca.txt'
    LINES TERMINATED BY '\n'
    FROM clientes C
    INNER JOIN comprobantes CP ON CP.id_cliente = C.id_cliente;
END;

-- TEST spu
CALL spu_informe_arca();

-- ================================================
-- Vista: COMPROBANTES
-- ================================================
CREATE VIEW vw_comprobantes AS
SELECT 
    CP.nro_comprobante, 
    DATE_FORMAT(CP.fecha, '%c/%e/%Y'),
    TC.descripcion_comprobante,
    C.razon_social, 
    CP.importe
FROM comprobantes CP
INNER JOIN clientes C ON C.id_cliente = CP.id_cliente
INNER JOIN tipos_comprobantes TC ON TC.id_tipo_comprobante = CP.id_tipo_comprobante;

-- TEST: vw_comprobantes
SELECT * FROM vw_comprobantes;

-- =====================================================
-- Procedimiento: TOTAL FACTURADO EN UN RANGO DE FECHAS
-- =====================================================
CREATE PROCEDURE spu_facturacion_por_fecha(IN fecha_desde DATE, IN fecha_hasta DATE)
BEGIN
    SELECT SUM(importe) AS total_facturado
    FROM comprobantes
    WHERE fecha BETWEEN fecha_desde AND fecha_hasta;
END;

-- TEST: spu_facturacion_por_fecha
CALL spu_facturacion_por_fecha('2025-07-15', '2025-07-16');

-- =====================================================
-- Fuinción: FUNCION QUE MUESTRE EL COMPROBANTE CON 
--           SUS DATOS ORIGINALES MAS LA BASE IMPONIBLE 
--           DEL MISMO (IVA 21%)
-- =====================================================
CREATE FUNCTION fn_importe_iva(nro_comprobante INT)
RETURNS DECIMAL(18,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE base DECIMAL(18,2);
    SELECT (importe / 1.21) INTO base
    FROM comprobantes
    WHERE comprobantes.nro_comprobante = nro_comprobante
    LIMIT 1;
    RETURN base;
END;

CREATE VIEW vw_comprobantes_iva_incluida AS
SELECT C.nro_comprobante, 
	DATE_FORMAT(C.fecha, '%c/%e/%Y'), 
	C.id_tipo_comprobante, 
	C.id_cliente,
	fn_importe_iva(C.nro_comprobante) AS importe_base_imponible
FROM comprobantes AS C;

-- TEST: vw_comprobantes_iva_incluida
SELECT * FROM vw_comprobantes_iva_incluida WHERE nro_comprobante = 1001;

-- =====================================================
-- Trigger: Agregar el atributo acumulado de compras a 
--          la entidad clientes y realizar un triggers 
--          que actualice este de forma automatica en 
--          cada carga de comprobante
-- =====================================================

CREATE TRIGGER trg_compras_acumuladas
AFTER INSERT ON comprobantes
FOR EACH ROW
BEGIN
    UPDATE clientes
    SET compras_acumuladas = compras_acumuladas + NEW.importe
    WHERE id_cliente = NEW.id_cliente;
END

-- TEST: tigger insertando un valor y mostrando mediante el select el resultado

INSERT INTO comprobantes (nro_comprobante, fecha, id_tipo_comprobante, id_cliente, importe)
VALUES (1004, '2025-07-18', 3, 1, 2100.00);

SELECT * FROM clientes c 





