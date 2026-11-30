DROP DATABASE IF EXISTS navegonerogue;
CREATE DATABASE navegonerogue CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE navegonerogue;

CREATE TABLE perfil (
  id_perfil INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(12) NOT NULL UNIQUE,
  CONSTRAINT ck_perfil_nombre CHECK (CHAR_LENGTH(TRIM(nombre)) > 0)
);

CREATE TABLE tipo_enemigo (
  id_tipo_enemigo INT PRIMARY KEY,
  nombre VARCHAR(20) NOT NULL UNIQUE,
  puntos INT NOT NULL,
  CONSTRAINT ck_tipo_puntos CHECK (puntos > 0)
);

CREATE TABLE partida (
  id_partida INT AUTO_INCREMENT PRIMARY KEY,
  id_perfil INT NOT NULL,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  puntaje INT NOT NULL,
  fase_alcanzada INT NOT NULL,
  ronda_alcanzada INT NOT NULL,
  CONSTRAINT fk_partida_perfil FOREIGN KEY (id_perfil) REFERENCES perfil (id_perfil) ON DELETE CASCADE,
  CONSTRAINT ck_partida_puntaje CHECK (puntaje >= 0),
  CONSTRAINT ck_partida_fase CHECK (fase_alcanzada >= 1),
  CONSTRAINT ck_partida_ronda CHECK (ronda_alcanzada BETWEEN 1 AND 3)
);

CREATE TABLE enemigo_eliminado (
  id_partida INT NOT NULL,
  id_tipo_enemigo INT NOT NULL,
  cantidad INT NOT NULL,
  PRIMARY KEY (id_partida, id_tipo_enemigo),
  CONSTRAINT fk_ee_partida FOREIGN KEY (id_partida) REFERENCES partida (id_partida) ON DELETE CASCADE,
  CONSTRAINT fk_ee_tipo FOREIGN KEY (id_tipo_enemigo) REFERENCES tipo_enemigo (id_tipo_enemigo),
  CONSTRAINT ck_ee_cantidad CHECK (cantidad > 0)
);

CREATE INDEX idx_partida_puntaje ON partida (puntaje);

INSERT INTO tipo_enemigo VALUES
  (0, 'Basico', 10),
  (1, 'Zigzag', 20),
  (2, 'Tanque', 30);

INSERT INTO perfil (id_perfil, nombre) VALUES
  (1, 'Sofia'),
  (2, 'Nazir'),
  (3, 'Profe'),
  (4, 'Lucia');

INSERT INTO partida (id_partida, id_perfil, fecha, puntaje, fase_alcanzada, ronda_alcanzada) VALUES
  (1, 1, '2026-11-02 18:10:00', 300, 1, 2),
  (2, 1, '2026-11-08 17:45:00', 1980, 2, 3),
  (3, 2, '2026-11-04 20:05:00', 580, 1, 3),
  (4, 2, '2026-11-09 16:40:00', 1650, 2, 2),
  (5, 3, '2026-11-05 10:15:00', 2980, 3, 1),
  (6, 4, '2026-11-10 15:30:00', 260, 1, 2);

INSERT INTO enemigo_eliminado VALUES
  (1, 0, 14), (1, 1, 3),
  (2, 0, 41), (2, 1, 18), (2, 2, 7),
  (3, 0, 22), (3, 1, 8),
  (4, 0, 35), (4, 1, 14), (4, 2, 4),
  (5, 0, 52), (5, 1, 25), (5, 2, 12),
  (6, 0, 12), (6, 1, 2);

CREATE VIEW vista_perfil AS
SELECT p.id_perfil,
       p.nombre,
       IFNULL((SELECT MAX(pa.puntaje) FROM partida pa WHERE pa.id_perfil = p.id_perfil), 0) AS puntaje_maximo,
       IFNULL((SELECT SUM(ee.cantidad) FROM partida pa JOIN enemigo_eliminado ee ON ee.id_partida = pa.id_partida WHERE pa.id_perfil = p.id_perfil), 0) AS enemigos_eliminados,
       (SELECT COUNT(*) FROM partida pa WHERE pa.id_perfil = p.id_perfil) AS partidas_jugadas
FROM perfil p;

CREATE VIEW vista_ranking AS
SELECT (SELECT COUNT(*) + 1 FROM vista_perfil v2 WHERE v2.puntaje_maximo > v.puntaje_maximo) AS puesto,
       v.nombre,
       v.puntaje_maximo
FROM vista_perfil v
WHERE v.partidas_jugadas > 0;

DELIMITER $$

CREATE PROCEDURE sp_crear_perfil(IN p_nombre VARCHAR(12))
BEGIN
  INSERT INTO perfil (nombre) VALUES (TRIM(p_nombre));
  SELECT * FROM vista_perfil WHERE id_perfil = LAST_INSERT_ID();
END $$

CREATE PROCEDURE sp_registrar_partida(
  IN p_id_perfil INT, IN p_puntaje INT, IN p_fase INT, IN p_ronda INT,
  IN p_basicos INT, IN p_zigzag INT, IN p_tanques INT)
BEGIN
  DECLARE v_id INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO partida (id_perfil, puntaje, fase_alcanzada, ronda_alcanzada)
  VALUES (p_id_perfil, p_puntaje, p_fase, p_ronda);
  SET v_id = LAST_INSERT_ID();
  IF p_basicos > 0 THEN INSERT INTO enemigo_eliminado VALUES (v_id, 0, p_basicos); END IF;
  IF p_zigzag > 0 THEN INSERT INTO enemigo_eliminado VALUES (v_id, 1, p_zigzag); END IF;
  IF p_tanques > 0 THEN INSERT INTO enemigo_eliminado VALUES (v_id, 2, p_tanques); END IF;
  COMMIT;

  SELECT * FROM vista_perfil WHERE id_perfil = p_id_perfil;
END $$

DELIMITER ;

DROP USER IF EXISTS 'navegone_app'@'localhost';
CREATE USER 'navegone_app'@'localhost' IDENTIFIED BY 'NaveGone#2026';
GRANT SELECT ON navegonerogue.vista_perfil TO 'navegone_app'@'localhost';
GRANT SELECT ON navegonerogue.vista_ranking TO 'navegone_app'@'localhost';
GRANT EXECUTE ON PROCEDURE navegonerogue.sp_crear_perfil TO 'navegone_app'@'localhost';
GRANT EXECUTE ON PROCEDURE navegonerogue.sp_registrar_partida TO 'navegone_app'@'localhost';
FLUSH PRIVILEGES;
