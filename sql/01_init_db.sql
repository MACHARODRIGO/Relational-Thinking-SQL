-- ============================================================
-- FARMACOVIGILANCIA DB — Script de Inicialización
-- Compatible con MySQL 8.0+ / MySQL Workbench
-- Base de datos de portafolio para análisis SQL en salud pública
--
-- Tablas: Medicos, Medicamentos, Pacientes,
--         Tratamientos, Eventos_Adversos
-- ============================================================

DROP DATABASE IF EXISTS farmacovigilancia_db;

CREATE DATABASE farmacovigilancia_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE farmacovigilancia_db;

-- ============================================================
-- DDL — Creación de tablas (orden: padres antes que hijos)
-- ============================================================

CREATE TABLE Medicos (
    medico_id    INT          NOT NULL AUTO_INCREMENT,
    nombre       VARCHAR(100) NOT NULL,
    apellido     VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    matricula    VARCHAR(20)  NOT NULL,
    hospital     VARCHAR(150) NOT NULL,
    PRIMARY KEY (medico_id),
    CONSTRAINT uq_matricula UNIQUE (matricula)
);

CREATE TABLE Medicamentos (
    medicamento_id     INT           NOT NULL AUTO_INCREMENT,
    nombre_comercial   VARCHAR(150)  NOT NULL,
    principio_activo   VARCHAR(150)  NOT NULL,
    laboratorio        VARCHAR(100)  NOT NULL,
    forma_farmaceutica VARCHAR(50)   NOT NULL,
    concentracion_mg   DECIMAL(8,2)  NOT NULL,
    categoria_oms      VARCHAR(150)  NOT NULL,
    requiere_receta    TINYINT(1)    NOT NULL DEFAULT 1,
    PRIMARY KEY (medicamento_id),
    CONSTRAINT chk_concentracion CHECK (concentracion_mg > 0)
);

CREATE TABLE Pacientes (
    paciente_id      INT          NOT NULL AUTO_INCREMENT,
    nombre           VARCHAR(100) NOT NULL,
    apellido         VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE         NOT NULL,
    sexo             CHAR(1)      NOT NULL,
    peso_kg          DECIMAL(5,2) NOT NULL,
    altura_cm        INT          NOT NULL,
    grupo_sanguineo  VARCHAR(5)   NOT NULL,
    fecha_registro   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (paciente_id),
    CONSTRAINT chk_sexo       CHECK (sexo IN ('M', 'F')),
    CONSTRAINT chk_peso       CHECK (peso_kg > 0),
    CONSTRAINT chk_altura     CHECK (altura_cm > 0)
);

CREATE TABLE Tratamientos (
    tratamiento_id     INT          NOT NULL AUTO_INCREMENT,
    paciente_id        INT          NOT NULL,
    medico_id          INT          NOT NULL,
    medicamento_id     INT          NOT NULL,
    fecha_inicio       DATE         NOT NULL,
    fecha_fin          DATE,
    dosis_mg           DECIMAL(8,2) NOT NULL,
    frecuencia         VARCHAR(50)  NOT NULL,
    via_administracion VARCHAR(50)  NOT NULL DEFAULT 'Oral',
    indicacion         VARCHAR(200) NOT NULL,
    estado             VARCHAR(20)  NOT NULL DEFAULT 'Activo',
    PRIMARY KEY (tratamiento_id),
    CONSTRAINT chk_dosis   CHECK (dosis_mg > 0),
    CONSTRAINT chk_estado  CHECK (estado IN ('Activo', 'Completado', 'Suspendido')),
    CONSTRAINT fk_trat_paciente    FOREIGN KEY (paciente_id)    REFERENCES Pacientes(paciente_id),
    CONSTRAINT fk_trat_medico      FOREIGN KEY (medico_id)      REFERENCES Medicos(medico_id),
    CONSTRAINT fk_trat_medicamento FOREIGN KEY (medicamento_id) REFERENCES Medicamentos(medicamento_id)
);

CREATE TABLE Eventos_Adversos (
    evento_id                INT          NOT NULL AUTO_INCREMENT,
    tratamiento_id           INT          NOT NULL,
    paciente_id              INT          NOT NULL,
    fecha_evento             DATE         NOT NULL,
    descripcion              TEXT         NOT NULL,
    severidad                VARCHAR(20)  NOT NULL,
    tipo_reaccion            VARCHAR(100) NOT NULL,
    requirio_hospitalizacion TINYINT(1)   NOT NULL DEFAULT 0,
    fecha_reporte            DATE         NOT NULL,
    resolucion               VARCHAR(30)  NOT NULL DEFAULT 'En evaluación',
    PRIMARY KEY (evento_id),
    CONSTRAINT chk_severidad   CHECK (severidad  IN ('Leve', 'Moderado', 'Grave', 'Fatal')),
    CONSTRAINT chk_resolucion  CHECK (resolucion IN ('Recuperado', 'En tratamiento', 'Secuelas', 'Fatal', 'En evaluación')),
    CONSTRAINT fk_ea_tratamiento FOREIGN KEY (tratamiento_id) REFERENCES Tratamientos(tratamiento_id),
    CONSTRAINT fk_ea_paciente    FOREIGN KEY (paciente_id)    REFERENCES Pacientes(paciente_id)
);

-- ============================================================
-- DML — INSERT: Medicos (5 registros)
-- ============================================================

INSERT INTO Medicos (nombre, apellido, especialidad, matricula, hospital) VALUES
('Carlos',  'Méndez',  'Cardiología',   'MN-48521', 'Hospital General San Martín'),
('Laura',   'Vega',    'Oncología',     'MN-36947', 'Instituto Nacional del Cáncer'),
('Pablo',   'Romero',  'Neurología',    'MN-52103', 'Hospital Italiano'),
('Sofía',   'Castro',  'Infectología',  'MN-41876', 'Hospital Muñiz'),
('Andrés',  'Torres',  'Endocrinología','MN-29653', 'Clínica Santa Rosa');

-- ============================================================
-- DML — INSERT: Medicamentos (8 registros)
-- ============================================================

INSERT INTO Medicamentos (nombre_comercial, principio_activo, laboratorio, forma_farmaceutica, concentracion_mg, categoria_oms, requiere_receta) VALUES
('Lipitor 40mg',          'Atorvastatina', 'Pfizer',    'Comprimido', 40.00,  'C10AA01 — Estatinas',                          1),
('Glucofage 850mg',       'Metformina',    'Merck',     'Comprimido', 850.00, 'A10BA02 — Biguanidas',                         1),
('Ibupirac 400mg',        'Ibuprofeno',    'Bagó',      'Comprimido', 400.00, 'M01AE01 — AINE propiónico',                    0),
('Amoxidal 500mg',        'Amoxicilina',   'Roemmers',  'Cápsula',    500.00, 'J01CA04 — Penicilina amplio espectro',         1),
('Lotrial 10mg',          'Enalapril',     'Gador',     'Comprimido', 10.00,  'C09AA02 — IECA',                               1),
('Omeprazol Normon 20mg', 'Omeprazol',     'Normon',    'Cápsula',    20.00,  'A02BC01 — Inhibidor bomba de protones',        0),
('Metotrexato 2.5mg',     'Metotrexato',   'DBL',       'Comprimido', 2.50,   'L01BA01 — Antimetabolito',                     1),
('Prozac 20mg',           'Fluoxetina',    'Eli Lilly', 'Cápsula',    20.00,  'N06AB03 — ISRS Antidepresivo',                 1);

-- ============================================================
-- DML — INSERT: Pacientes (12 registros)
-- ============================================================

INSERT INTO Pacientes (nombre, apellido, fecha_nacimiento, sexo, peso_kg, altura_cm, grupo_sanguineo, fecha_registro) VALUES
('Ana',       'García',    '1965-03-15', 'F', 65.00, 162, 'A+',  '2024-01-08'),
('Roberto',   'Martínez',  '1958-07-22', 'M', 82.00, 175, 'O+',  '2023-06-10'),
('María',     'Rodríguez', '1972-11-08', 'F', 71.00, 160, 'B+',  '2024-02-28'),
('Jorge',     'López',     '1980-04-30', 'M', 90.00, 178, 'A-',  '2024-02-18'),
('Claudia',   'Fernández', '1969-09-14', 'F', 68.00, 165, 'AB+', '2023-10-30'),
('Miguel',    'Torres',    '1975-12-01', 'M', 78.00, 172, 'O-',  '2024-05-08'),
('Patricia',  'Sánchez',   '1955-06-25', 'F', 75.00, 158, 'A+',  '2022-07-28'),
('Eduardo',   'Ramírez',   '1990-02-18', 'M', 85.00, 180, 'B-',  '2024-04-12'),
('Valeria',   'Jiménez',   '1983-08-07', 'F', 62.00, 163, 'O+',  '2024-06-28'),
('Héctor',    'Morales',   '1948-05-11', 'M', 79.00, 170, 'A+',  '2021-03-15'),
('Luciana',   'Pérez',     '1996-01-23', 'F', 58.00, 155, 'AB-', '2024-05-30'),
('Sebastián', 'Castro',    '2000-10-30', 'M', 70.00, 176, 'O+',  '2024-08-01');

-- ============================================================
-- DML — INSERT: Tratamientos (15 registros)
-- paciente_id | medico_id | medicamento_id | ...
-- ============================================================

INSERT INTO Tratamientos (paciente_id, medico_id, medicamento_id, fecha_inicio, fecha_fin, dosis_mg, frecuencia, via_administracion, indicacion, estado) VALUES
(1,  1, 1, '2024-01-10', NULL,         40.00,  'Una vez al día',      'Oral', 'Hipercolesterolemia',         'Activo'),     -- Ana / Méndez / Atorvastatina
(2,  5, 2, '2023-06-15', NULL,         850.00, 'Cada 8 horas',        'Oral', 'Diabetes mellitus tipo 2',    'Activo'),     -- Roberto / Torres / Metformina
(3,  3, 3, '2024-03-01', '2024-03-15', 400.00, 'Cada 8 horas',        'Oral', 'Cefalea tensional',           'Completado'), -- María / Romero / Ibuprofeno
(4,  1, 5, '2024-02-20', NULL,         10.00,  'Una vez al día',      'Oral', 'Hipertensión arterial',       'Activo'),     -- Jorge / Méndez / Enalapril
(5,  2, 7, '2023-11-05', NULL,         7.50,   'Una vez a la semana', 'Oral', 'Artritis reumatoide',         'Activo'),     -- Claudia / Vega / Metotrexato
(6,  4, 4, '2024-05-10', '2024-05-20', 500.00, 'Cada 8 horas',        'Oral', 'Neumonía comunitaria',        'Completado'), -- Miguel / Castro / Amoxicilina
(7,  5, 2, '2022-08-01', NULL,         850.00, 'Cada 12 horas',       'Oral', 'Diabetes mellitus tipo 2',    'Activo'),     -- Patricia / Torres / Metformina
(8,  3, 8, '2024-04-15', NULL,         20.00,  'Una vez al día',      'Oral', 'Trastorno depresivo mayor',   'Activo'),     -- Eduardo / Romero / Fluoxetina
(9,  4, 4, '2024-07-01', '2024-07-10', 500.00, 'Cada 8 horas',        'Oral', 'Infección urinaria',          'Completado'), -- Valeria / Castro / Amoxicilina
(10, 1, 1, '2021-03-20', NULL,         40.00,  'Una vez al día',      'Oral', 'Hipercolesterolemia',         'Activo'),     -- Héctor / Méndez / Atorvastatina
(10, 1, 5, '2023-01-10', NULL,         5.00,   'Una vez al día',      'Oral', 'Insuficiencia cardíaca',      'Activo'),     -- Héctor / Méndez / Enalapril
(11, 3, 3, '2024-06-01', '2024-06-03', 400.00, 'Cada 8 horas',        'Oral', 'Dismenorrea',                 'Suspendido'), -- Luciana / Romero / Ibuprofeno
(1,  2, 6, '2024-01-10', NULL,         20.00,  'Una vez al día',      'Oral', 'Gastroprotección por AINE',   'Activo'),     -- Ana / Vega / Omeprazol
(2,  1, 5, '2023-12-01', NULL,         10.00,  'Una vez al día',      'Oral', 'Hipertensión arterial',       'Activo'),     -- Roberto / Méndez / Enalapril
(12, 4, 4, '2024-08-05', '2024-08-15', 500.00, 'Cada 8 horas',        'Oral', 'Amigdalitis bacteriana',      'Completado'); -- Sebastián / Castro / Amoxicilina

-- ============================================================
-- DML — INSERT: Eventos_Adversos (12 registros)
-- tratamiento_id | paciente_id | ...
-- ============================================================

INSERT INTO Eventos_Adversos (tratamiento_id, paciente_id, fecha_evento, descripcion, severidad, tipo_reaccion, requirio_hospitalizacion, fecha_reporte, resolucion) VALUES
(1,  1,  '2024-02-15', 'Dolor muscular en extremidades inferiores con elevación de CK sérica',     'Moderado', 'Mialgia',                    0, '2024-02-20', 'Recuperado'),
(2,  2,  '2023-07-05', 'Náuseas, vómitos y malestar gastrointestinal persistente post-dosis',      'Leve',     'Trastorno gastrointestinal', 0, '2023-07-10', 'Recuperado'),
(5,  5,  '2024-01-20', 'Elevación de transaminasas ALT a 3 veces el límite superior normal',       'Grave',    'Hepatotoxicidad',            1, '2024-01-25', 'En tratamiento'),
(6,  6,  '2024-05-14', 'Erupción cutánea generalizada con prurito intenso en tronco y miembros',   'Moderado', 'Reacción alérgica cutánea',  0, '2024-05-15', 'Recuperado'),
(7,  7,  '2023-09-15', 'Glucemia <50 mg/dL con pérdida transitoria de consciencia en domicilio',  'Grave',    'Hipoglucemia severa',         1, '2023-09-16', 'Recuperado'),
(8,  8,  '2024-05-01', 'Insomnio severo y agitación psicomotriz durante las primeras semanas',     'Leve',     'Trastorno del sueño',        0, '2024-05-10', 'Recuperado'),
(10, 10, '2022-05-10', 'Mialgia difusa con elevación de CK sérica a las 7 semanas de inicio',      'Moderado', 'Mialgia',                    0, '2022-05-15', 'Recuperado'),
(12, 11, '2024-06-02', 'Hemorragia gastrointestinal superior con hematemesis y descenso de Hb',    'Grave',    'Hemorragia gastrointestinal', 1, '2024-06-02', 'Recuperado'),
(14, 2,  '2024-01-15', 'Tos seca persistente sin respuesta a antitusivos convencionales',          'Leve',     'Tos por IECA',               0, '2024-01-20', 'Secuelas'),
(3,  3,  '2024-03-05', 'Urticaria leve post-dosis con resolución espontánea al suspender',         'Leve',     'Reacción alérgica cutánea',  0, '2024-03-06', 'Recuperado'),
(11, 10, '2024-03-22', 'Hipotensión ortostática con mareos al levantarse, especialmente matutinos','Moderado', 'Hipotensión ortostática',    0, '2024-03-25', 'Recuperado'),
(4,  4,  '2024-04-10', 'Angioedema facial con edema labial y dificultad respiratoria leve',        'Grave',    'Angioedema por IECA',        1, '2024-04-10', 'Recuperado');

-- ============================================================
-- Verificación final — debe mostrar 5, 8, 12, 15, 12
-- ============================================================

SELECT 'Medicos'           AS tabla, COUNT(*) AS registros FROM Medicos
UNION ALL SELECT 'Medicamentos',    COUNT(*) FROM Medicamentos
UNION ALL SELECT 'Pacientes',       COUNT(*) FROM Pacientes
UNION ALL SELECT 'Tratamientos',    COUNT(*) FROM Tratamientos
UNION ALL SELECT 'Eventos_Adversos',COUNT(*) FROM Eventos_Adversos;
