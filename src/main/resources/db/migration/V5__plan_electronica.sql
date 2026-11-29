-- Plan real de Ingeniería Electrónica (9524, resolución 2024) y un alumno
-- de esa carrera. Además:
--   * se relaja la carga horaria a >= 0 para permitir requisitos de 0 h
--     (Examen de Inglés), que existen en la realidad;
--   * carrera gana la columna director (se carga solo si viene el dato).

-- 1) Carga horaria: permitir 0 (requisitos no curriculares como el inglés).
ALTER TABLE materia
    DROP CONSTRAINT materia_carga_horaria_total_check;
ALTER TABLE materia
    ADD CONSTRAINT materia_carga_horaria_total_check
        CHECK (carga_horaria_total >= 0);

ALTER TABLE plan_materia
    DROP CONSTRAINT ck_pm_carga;
ALTER TABLE plan_materia
    ADD CONSTRAINT ck_pm_carga
        CHECK (carga_horaria >= 0);

-- 2) Director de carrera (opcional, se carga solo si la fuente lo trae).
ALTER TABLE carrera
    ADD COLUMN director VARCHAR(150);

-- 3) Carrera y plan.
INSERT INTO carrera (id_facultad, nombre, titulo_otorgado, duracion_anios, director)
SELECT id_facultad, 'Ingeniería Electrónica', 'Ingeniero/a en Electrónica', 5,
       'Leonardo Javier Amet'
FROM facultad
WHERE nombre = 'Facultad de Ingeniería y Ciencias Exactas';

INSERT INTO plan_estudio (id_carrera, codigo_plan, anio_resolucion, estado, titulo_intermedio_nombre)
SELECT id_carrera, '9524', 2024, 'ACTIVO', 'Técnico/a Universitario/a en Electrónica'
FROM carrera
WHERE nombre = 'Ingeniería Electrónica';

-- 4) Catálogo: materias nuevas del plan (3.1.049, 3.1.056 y 3.4.078 ya existen
--    y se reutilizan; las optativas llevan código propio por carrera).
INSERT INTO materia (codigo, nombre, carga_horaria_total, regimen) VALUES
  ('3.1.062','Cálculo I',68,'CUATRIMESTRAL'),
  ('3.2.188','Química General',68,'CUATRIMESTRAL'),
  ('2.1.176','Pensamiento Científico',68,'CUATRIMESTRAL'),
  ('3.1.064','Elementos de Álgebra y Geometría',68,'CUATRIMESTRAL'),
  ('3.4.056','Introducción a la Programación',68,'CUATRIMESTRAL'),
  ('3.1.065','Cálculo II',68,'CUATRIMESTRAL'),
  ('3.1.066','Física General',68,'CUATRIMESTRAL'),
  ('3.1.067','Álgebra',68,'CUATRIMESTRAL'),
  ('3.4.057','Programación Avanzada',68,'CUATRIMESTRAL'),
  ('3.1.020','Cálculo Numérico',68,'CUATRIMESTRAL'),
  ('3.3.065','Electricidad y Magnetismo',68,'CUATRIMESTRAL'),
  ('3.1.068','Cálculo de Variable Compleja',68,'CUATRIMESTRAL'),
  ('3.3.007','Óptica y Calor',68,'CUATRIMESTRAL'),
  ('3.3.180','Sistemas de Representación Gráfica',34,'CUATRIMESTRAL'),
  ('3.3.123','Física Moderna',68,'CUATRIMESTRAL'),
  ('3.3.067','Electrotecnia',68,'CUATRIMESTRAL'),
  ('3.3.069','Campos y Ondas Electromagnéticas',68,'CUATRIMESTRAL'),
  ('3.3.162','Diseño Asistido y Manufactura Aditiva',68,'CUATRIMESTRAL'),
  ('3.3.163','Economía General y Finanzas',68,'CUATRIMESTRAL'),
  ('3.3.068','Fundamentos de Electrónica',68,'CUATRIMESTRAL'),
  ('3.3.112','Teoría de Redes',68,'CUATRIMESTRAL'),
  ('3.3.076','Máquinas Eléctricas',68,'CUATRIMESTRAL'),
  ('3.3.164','Sistemas Mecatrónicos y Robóticos',68,'CUATRIMESTRAL'),
  ('3.3.100','Higiene, Seguridad y Medio Ambiente',68,'CUATRIMESTRAL'),
  ('3.3.070','Electrónica',68,'CUATRIMESTRAL'),
  ('3.3.165','Sistemas de Control',68,'CUATRIMESTRAL'),
  ('3.3.166','Laboratorio de Robótica y Automatización',68,'CUATRIMESTRAL'),
  ('2.3.060','Aspectos Éticos y Legales de la Ingeniería',68,'CUATRIMESTRAL'),
  ('3.3.167','Laboratorio de Mediciones Eléctricas y Electrónicas',68,'CUATRIMESTRAL'),
  ('3.3.060','Sistemas Digitales I',68,'CUATRIMESTRAL'),
  ('3.3.082','Señales y Sistemas',68,'CUATRIMESTRAL'),
  ('3.3.169','Organización Industrial',68,'CUATRIMESTRAL'),
  ('3.3.170','Tecnologías Avanzadas Para Sistemas Automatizados',68,'CUATRIMESTRAL'),
  ('3.3.171','Electrónica Aplicada',68,'CUATRIMESTRAL'),
  ('OPT-ELE-I','Optativa I',68,'CUATRIMESTRAL'),
  ('3.3.061','Sistemas Digitales II',68,'CUATRIMESTRAL'),
  ('3.3.172','Seminario I: Tendencias Tecnológicas y sus Aplicaciones',68,'CUATRIMESTRAL'),
  ('3.3.084','Procesamiento de Señales',68,'CUATRIMESTRAL'),
  ('OPT-ELE-II','Optativa II',68,'CUATRIMESTRAL'),
  ('3.3.129','Diseño de Circuitos y Aplicaciones I',68,'CUATRIMESTRAL'),
  ('3.3.134','Electrónica de Potencia',68,'CUATRIMESTRAL'),
  ('3.4.251','Tecnologías de las Telecomunicaciones',68,'CUATRIMESTRAL'),
  ('3.3.127','Sistemas Embebidos',68,'CUATRIMESTRAL'),
  ('3.3.133','Proyecto Final de Ingeniería Electrónica (Anual)',300,'CUATRIMESTRAL'),
  ('OPT-ELE-III','Optativa III',68,'CUATRIMESTRAL'),
  ('3.3.132','Diseño de Circuitos y Aplicaciones II',68,'CUATRIMESTRAL'),
  ('3.3.131','Procesamiento de Imágenes y Video',68,'CUATRIMESTRAL'),
  ('3.3.173','Seminario II: Tópicos Avanzados',68,'CUATRIMESTRAL'),
  ('3.3.093','Dirección de Proyectos',68,'CUATRIMESTRAL'),
  ('PPS04','Práctica Profesional Supervisada',200,'CUATRIMESTRAL'),
  ('2.4.216','Examen de Inglés',0,'CUATRIMESTRAL');

-- 5) Materias por plan (año, cuatrimestre, carga horaria, optativa).
INSERT INTO plan_materia (id_plan, id_materia, anio_plan, cuatrimestre, carga_horaria, es_optativa, es_titulo_intermedio)
SELECT p.id_plan, m.id_materia, v.anio, v.cuat, v.hs, v.opt, FALSE
FROM (VALUES
  ('9524','3.1.062',1,1, 68,false),
  ('9524','3.2.188',1,1, 68,false),
  ('9524','2.1.176',1,1, 68,false),
  ('9524','3.1.064',1,1, 68,false),
  ('9524','3.4.056',1,1, 68,false),
  ('9524','3.1.065',1,2, 68,false),
  ('9524','3.1.066',1,2, 68,false),
  ('9524','3.1.067',1,2, 68,false),
  ('9524','3.1.049',1,2, 68,false),
  ('9524','3.4.057',1,2, 68,false),
  ('9524','3.1.020',2,1, 68,false),
  ('9524','3.3.065',2,1, 68,false),
  ('9524','3.1.068',2,1, 68,false),
  ('9524','3.3.007',2,1, 68,false),
  ('9524','3.1.056',2,1, 68,false),
  ('9524','3.3.180',2,1, 34,false),
  ('9524','3.3.123',2,2, 68,false),
  ('9524','3.3.067',2,2, 68,false),
  ('9524','3.3.069',2,2, 68,false),
  ('9524','3.3.162',2,2, 68,false),
  ('9524','3.3.163',2,2, 68,false),
  ('9524','3.3.068',3,1, 68,false),
  ('9524','3.3.112',3,1, 68,false),
  ('9524','3.3.076',3,1, 68,false),
  ('9524','3.3.164',3,1, 68,false),
  ('9524','3.3.100',3,1, 68,false),
  ('9524','3.3.070',3,2, 68,false),
  ('9524','3.3.165',3,2, 68,false),
  ('9524','3.3.166',3,2, 68,false),
  ('9524','2.3.060',3,2, 68,false),
  ('9524','3.3.167',3,2, 68,false),
  ('9524','3.3.060',4,1, 68,false),
  ('9524','3.3.082',4,1, 68,false),
  ('9524','3.3.169',4,1, 68,false),
  ('9524','3.3.170',4,1, 68,false),
  ('9524','3.3.171',4,1, 68,false),
  ('9524','OPT-ELE-I',4,2, 68,true),
  ('9524','3.3.061',4,2, 68,false),
  ('9524','3.3.172',4,2, 68,false),
  ('9524','3.3.084',4,2, 68,false),
  ('9524','3.4.078',4,2, 68,false),
  ('9524','OPT-ELE-II',5,1, 68,true),
  ('9524','3.3.129',5,1, 68,false),
  ('9524','3.3.134',5,1, 68,false),
  ('9524','3.4.251',5,1, 68,false),
  ('9524','3.3.127',5,1, 68,false),
  ('9524','3.3.133',5,1,300,false),
  ('9524','OPT-ELE-III',5,2, 68,true),
  ('9524','3.3.132',5,2, 68,false),
  ('9524','3.3.131',5,2, 68,false),
  ('9524','3.3.173',5,2, 68,false),
  ('9524','3.3.093',5,2, 68,false),
  ('9524','PPS04',5,2,200,false),
  ('9524','2.4.216',5,2,  0,false)
) AS v(plan, cod, anio, cuat, hs, opt)
JOIN plan_estudio p ON p.codigo_plan = v.plan
JOIN materia m ON m.codigo = v.cod;

-- 6) Título intermedio: materias hasta año 3, cuatrimestre 2 (del JSON).
UPDATE plan_materia SET es_titulo_intermedio = TRUE
WHERE id_plan = (SELECT id_plan FROM plan_estudio WHERE codigo_plan = '9524')
  AND (anio_plan, COALESCE(cuatrimestre, 0)) <= (3, 2);

-- 7) Correlatividades del plan (todas de tipo CURSADA).
INSERT INTO correlatividad (id_plan, id_materia, id_materia_requerida, tipo)
SELECT p.id_plan, m.id_materia, r.id_materia, 'CURSADA'
FROM (VALUES
  ('9524','3.1.065','3.1.062'),
  ('9524','3.1.066','3.1.062'),
  ('9524','3.1.067','3.1.064'),
  ('9524','3.1.049','3.1.062'),
  ('9524','3.1.049','3.1.064'),
  ('9524','3.4.057','3.4.056'),
  ('9524','3.1.020','3.4.056'),
  ('9524','3.1.020','3.1.065'),
  ('9524','3.3.065','3.1.066'),
  ('9524','3.1.068','3.1.065'),
  ('9524','3.3.007','3.1.065'),
  ('9524','3.3.007','3.1.066'),
  ('9524','3.1.056','3.1.049'),
  ('9524','3.3.123','3.1.056'),
  ('9524','3.3.067','3.3.065'),
  ('9524','3.3.069','3.3.065'),
  ('9524','3.3.162','3.3.180'),
  ('9524','3.3.068','3.3.065'),
  ('9524','3.3.068','3.3.123'),
  ('9524','3.3.112','3.3.067'),
  ('9524','3.3.076','3.3.067'),
  ('9524','3.3.164','3.3.065'),
  ('9524','3.3.164','3.1.068'),
  ('9524','3.3.070','3.3.068'),
  ('9524','3.3.165','3.3.112'),
  ('9524','3.3.166','3.4.057'),
  ('9524','3.3.166','3.3.164'),
  ('9524','3.3.167','3.3.067'),
  ('9524','3.3.167','3.3.068'),
  ('9524','3.3.060','3.3.068'),
  ('9524','3.3.060','3.1.068'),
  ('9524','3.3.082','3.3.112'),
  ('9524','3.3.082','3.3.123'),
  ('9524','3.3.170','3.3.070'),
  ('9524','3.3.170','3.3.166'),
  ('9524','3.3.171','3.3.070'),
  ('9524','3.3.061','3.3.060'),
  ('9524','3.3.172','3.3.164'),
  ('9524','3.3.084','3.3.082'),
  ('9524','3.4.078','3.3.112'),
  ('9524','3.3.129','3.3.061'),
  ('9524','3.3.134','3.3.070'),
  ('9524','3.3.134','3.3.165'),
  ('9524','3.4.251','3.3.112'),
  ('9524','3.4.251','3.4.078'),
  ('9524','3.3.127','3.3.061'),
  ('9524','3.3.127','3.4.057'),
  ('9524','3.3.132','3.3.129'),
  ('9524','3.3.131','3.3.084'),
  ('9524','3.3.173','3.3.164')
) AS v(plan, mat, req)
JOIN plan_estudio p ON p.codigo_plan = v.plan
JOIN materia m ON m.codigo = v.mat
JOIN materia r ON r.codigo = v.req;

-- 8) Alumno de la carrera nueva, con parte del título intermedio aprobado.
INSERT INTO estudiante (legajo, dni, nombre, apellido, email, fecha_ingreso)
VALUES ('1100003', '40777888', 'Alumno', 'De Electrónica',
        'alumno.electronica@uade.edu.ar', DATE '2023-03-01');

INSERT INTO estudiante_plan (id_estudiante, id_plan, estado, fecha_inscripcion)
SELECT e.id_estudiante, p.id_plan, 'ACTIVO', DATE '2023-03-01'
FROM estudiante e, plan_estudio p
WHERE e.legajo = '1100003' AND p.codigo_plan = '9524';

INSERT INTO historial_academico (id_estudiante, id_materia, estado_global, nota_final, fecha_aprobacion)
SELECT e.id_estudiante, m.id_materia, v.estado, v.nota, v.fecha
FROM estudiante e
JOIN (VALUES ('3.1.062','APROBADA', 8.00, DATE '2023-07-10'),
             ('3.2.188','APROBADA', 7.00, DATE '2023-07-15'),
             ('2.1.176','APROBADA', 6.00, DATE '2023-07-10'),
             ('3.1.064','APROBADA', 7.00, DATE '2023-12-01'),
             ('3.4.056','APROBADA', 8.00, DATE '2023-12-15'),
             ('3.1.065','APROBADA', 7.00, DATE '2024-07-10'),
             ('3.1.066','APROBADA', 6.00, DATE '2024-07-15'),
             ('3.1.067','APROBADA', 7.00, DATE '2024-07-10'),
             ('3.1.049','APROBADA', 8.00, DATE '2024-12-01'),
             ('3.4.057','APROBADA', 7.00, DATE '2024-12-10'),
             ('3.1.056','APROBADA', 6.00, DATE '2025-07-10'),
             ('3.1.020','CURSANDO', NULL, NULL))
     AS v(cod, estado, nota, fecha) ON true
JOIN materia m ON m.codigo = v.cod
WHERE e.legajo = '1100003';
