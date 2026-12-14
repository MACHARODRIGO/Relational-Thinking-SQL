-- ============================================================
-- EJERCICIOS SQL — FARMACOVIGILANCIA DB
-- Archivo: 03_ejercicios_soluciones.sql
-- Contiene enunciados + soluciones comentadas
-- ============================================================

USE farmacovigilancia_db;

-- ============================================================
-- NIVEL BEGINNER
-- ============================================================

-- Ejercicio B1 — SELECT + WHERE + ORDER BY
-- -------------------------------------------------------
-- El departamento de gestión de pacientes necesita un
-- listado de todos los pacientes de sexo femenino para
-- una campaña de salud preventiva.
--
-- Requerimiento:
--   Listar nombre, apellido, fecha_nacimiento y
--   grupo_sanguineo de los pacientes femeninos,
--   ordenados alfabéticamente por apellido (ASC).
-- -------------------------------------------------------
-- Resultado esperado: 6 filas (Ana, Claudia, Luciana,
--   María, Patricia, Valeria)

SELECT
    nombre,
    apellido,
    fecha_nacimiento,
    grupo_sanguineo
FROM Pacientes
WHERE sexo = 'F'
ORDER BY apellido ASC;

-- ============================================================

-- Ejercicio B2 — WHERE con OR + ORDER BY
-- -------------------------------------------------------
-- El comité de seguridad clínica necesita identificar
-- tratamientos de riesgo potencial para revisión urgente.
-- Considera "de riesgo" a todo tratamiento que esté en
-- estado 'Suspendido' O que tenga una dosis superior a 500 mg.
--
-- Requerimiento:
--   Mostrar tratamiento_id, paciente_id, medicamento_id,
--   dosis_mg, estado y fecha_inicio.
--   Ordenar por fecha_inicio de más reciente a más antiguo.
-- -------------------------------------------------------
-- Resultado esperado: tratamientos con Metformina 850mg (IDs 2 y 7)
--   + tratamiento Suspendido (ID 12)

SELECT
    tratamiento_id,
    paciente_id,
    medicamento_id,
    dosis_mg,
    estado,
    fecha_inicio
FROM Tratamientos
WHERE estado = 'Suspendido' OR dosis_mg > 500
ORDER BY fecha_inicio DESC;

-- ============================================================
-- NIVEL INTERMEDIATE
-- ============================================================

-- Ejercicio I1 — GROUP BY + HAVING + COUNT
-- -------------------------------------------------------
-- El equipo de farmacovigilancia necesita conocer la
-- distribución de eventos adversos por nivel de severidad
-- para priorizar recursos de seguimiento.
-- Solo interesan las categorías que hayan acumulado
-- MÁS DE 2 eventos reportados.
--
-- Requerimiento:
--   Mostrar severidad y total_eventos.
--   Ordenar por total_eventos de mayor a menor.
-- -------------------------------------------------------
-- Resultado esperado: Leve (4), Moderado (4), Grave (4)
--   La categoría 'Fatal' tiene 0 eventos → queda excluida por HAVING

SELECT
    severidad,
    COUNT(*) AS total_eventos
FROM Eventos_Adversos
GROUP BY severidad
HAVING COUNT(*) > 2
ORDER BY total_eventos DESC;

-- ============================================================

-- Ejercicio I2 — INNER JOIN (3 tablas) + GROUP BY + COUNT
-- -------------------------------------------------------
-- El jefe médico quiere un resumen de la carga de trabajo
-- activa: cuántos tratamientos ACTIVOS tiene cada médico
-- desglosado por medicamento.
--
-- Requerimiento:
--   Mostrar el nombre del médico (formato: "Apellido, Nombre"),
--   el nombre_comercial del medicamento y
--   total_tratamientos_activos.
--   Solo incluir combinaciones con al menos 1 tratamiento activo.
--   Ordenar por total_tratamientos_activos DESC.
-- -------------------------------------------------------
-- Resultado esperado: Méndez/Enalapril (3), Méndez/Atorvastatina (2),
--   Torres/Metformina (2), Romero/Fluoxetina (1), Vega/Metotrexato (1),
--   Vega/Omeprazol (1)

SELECT
    CONCAT(m.apellido, ', ', m.nombre) AS medico,
    med.nombre_comercial               AS medicamento,
    COUNT(t.tratamiento_id)            AS total_tratamientos_activos
FROM Tratamientos t
    INNER JOIN Medicos      m   ON t.medico_id      = m.medico_id
    INNER JOIN Medicamentos med ON t.medicamento_id = med.medicamento_id
WHERE t.estado = 'Activo'
GROUP BY m.medico_id, med.medicamento_id
ORDER BY total_tratamientos_activos DESC;

-- ============================================================
-- NIVEL ADVANCED
-- ============================================================

-- Ejercicio A1 — JOIN múltiple (4 tablas)
-- -------------------------------------------------------
-- El área de seguridad clínica necesita un listado de
-- todos los casos de eventos adversos GRAVES o FATALES
-- para auditoría regulatoria.
-- Requiere cruzar pacientes, sus tratamientos, el fármaco
-- involucrado y los eventos adversos.
--
-- Requerimiento:
--   Mostrar: nombre completo del paciente (nombre + apellido),
--            nombre_comercial del medicamento,
--            fecha_evento,
--            severidad.
--   Ordenar por fecha_evento ASC.
-- -------------------------------------------------------
-- Resultado esperado: 4 filas
--   Claudia Fernández / Metotrexato   / 2024-01-20 / Grave
--   Jorge López       / Enalapril     / 2024-04-10 / Grave
--   Luciana Pérez     / Ibuprofeno    / 2024-06-02 / Grave
--   + el angioedema de Jorge

SELECT
    CONCAT(p.nombre, ' ', p.apellido) AS paciente,
    med.nombre_comercial              AS medicamento,
    ea.fecha_evento,
    ea.severidad
FROM Eventos_Adversos ea
    INNER JOIN Pacientes    p   ON ea.paciente_id    = p.paciente_id
    INNER JOIN Tratamientos t   ON ea.tratamiento_id = t.tratamiento_id
    INNER JOIN Medicamentos med ON t.medicamento_id  = med.medicamento_id
WHERE ea.severidad IN ('Grave', 'Fatal')
ORDER BY ea.fecha_evento ASC;

-- ============================================================

-- Ejercicio A2 — DATEDIFF + AVG + GROUP BY
-- -------------------------------------------------------
-- El equipo de análisis de señales quiere calcular el
-- tiempo de latencia promedio entre el inicio de un
-- tratamiento y la aparición del primer evento adverso,
-- agrupado por tipo de reacción.
-- Esta métrica ayuda a detectar si una reacción es
-- aguda (días) o crónica (semanas/meses).
--
-- Requerimiento:
--   Mostrar: tipo_reaccion,
--            promedio_dias_hasta_evento (redondeado a 1 decimal),
--            total_casos.
--   Ordenar por promedio_dias_hasta_evento ASC.
-- -------------------------------------------------------
-- Nota: DATEDIFF(fecha_mayor, fecha_menor) devuelve días enteros

SELECT
    ea.tipo_reaccion,
    ROUND(AVG(DATEDIFF(ea.fecha_evento, t.fecha_inicio)), 1) AS promedio_dias_hasta_evento,
    COUNT(*) AS total_casos
FROM Eventos_Adversos ea
    INNER JOIN Tratamientos t ON ea.tratamiento_id = t.tratamiento_id
GROUP BY ea.tipo_reaccion
ORDER BY promedio_dias_hasta_evento ASC;

-- ============================================================

-- Ejercicio A3 — Subquery con NOT IN
-- -------------------------------------------------------
-- El departamento de registro de medicamentos quiere
-- identificar qué fármacos fueron administrados en al
-- menos un tratamiento pero NUNCA generaron un evento
-- adverso reportado.
-- Estos candidatos tienen el mejor perfil de seguridad
-- en esta base de datos.
--
-- Requerimiento:
--   Mostrar: nombre_comercial, principio_activo, laboratorio.
-- -------------------------------------------------------
-- Resultado esperado: Omeprazol Normon 20mg (único sin eventos)

SELECT
    med.nombre_comercial,
    med.principio_activo,
    med.laboratorio
FROM Medicamentos med
WHERE med.medicamento_id NOT IN (
    SELECT DISTINCT t.medicamento_id
    FROM Tratamientos t
        INNER JOIN Eventos_Adversos ea ON ea.tratamiento_id = t.tratamiento_id
);

-- Alternativa equivalente con LEFT JOIN + IS NULL:
-- SELECT med.nombre_comercial, med.principio_activo, med.laboratorio
-- FROM Medicamentos med
-- LEFT JOIN (
--     SELECT DISTINCT t.medicamento_id
--     FROM Tratamientos t
--         INNER JOIN Eventos_Adversos ea ON ea.tratamiento_id = t.tratamiento_id
-- ) con_eventos ON med.medicamento_id = con_eventos.medicamento_id
-- WHERE con_eventos.medicamento_id IS NULL;

-- ============================================================

-- Ejercicio A4 — UNION + columna calculada + YEAR()
-- -------------------------------------------------------
-- El director médico necesita un reporte ejecutivo para
-- el cierre del año 2024 que identifique, en una sola
-- tabla, tanto los pacientes que sufrieron eventos
-- adversos GRAVES durante 2024 como los médicos que
-- prescribieron el medicamento causante.
--
-- Requerimiento:
--   Generar una tabla unificada con:
--     rol         → 'Paciente' o 'Médico'
--     nombre_completo → "Apellido, Nombre"
--     detalle     → sexo (si es paciente) / especialidad (si es médico)
--   Sin duplicados entre bloques (UNION, no UNION ALL).
--   Ordenar por rol ASC, nombre_completo ASC.
-- -------------------------------------------------------
-- Resultado esperado: 6 filas
--   Paciente — Fernández, Claudia    — F         (evento 3: hepatotoxicidad)
--   Paciente — López, Jorge          — M         (evento 12: angioedema)
--   Paciente — Pérez, Luciana        — F         (evento 8: hemorragia GI)
--   Médico   — Méndez, Carlos        — Cardiología
--   Médico   — Romero, Pablo         — Neurología
--   Médico   — Vega, Laura           — Oncología

SELECT
    'Paciente'                              AS rol,
    CONCAT(p.apellido, ', ', p.nombre)     AS nombre_completo,
    p.sexo                                 AS detalle
FROM Eventos_Adversos ea
    INNER JOIN Pacientes p ON ea.paciente_id = p.paciente_id
WHERE ea.severidad IN ('Grave', 'Fatal')
  AND YEAR(ea.fecha_evento) = 2024

UNION

SELECT
    'Médico'                               AS rol,
    CONCAT(m.apellido, ', ', m.nombre)     AS nombre_completo,
    m.especialidad                         AS detalle
FROM Eventos_Adversos ea
    INNER JOIN Tratamientos t ON ea.tratamiento_id = t.tratamiento_id
    INNER JOIN Medicos      m ON t.medico_id        = m.medico_id
WHERE ea.severidad IN ('Grave', 'Fatal')
  AND YEAR(ea.fecha_evento) = 2024

ORDER BY rol ASC, nombre_completo ASC;
