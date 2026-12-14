-- ============================================================
-- EJERCICIOS SQL — FARMACOVIGILANCIA DB
-- Archivo: 02_ejercicios_enunciados.sql
-- Contiene solo los enunciados (sin soluciones)
-- Ver respuestas en: 03_ejercicios_soluciones.sql
-- ============================================================

USE farmacovigilancia_db;

-- ============================================================
-- NIVEL BEGINNER
-- Conceptos: SELECT, WHERE, AND / OR, ORDER BY, LIMIT, LIKE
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


-- Ejercicio B2 — WHERE con OR + ORDER BY
-- -------------------------------------------------------
-- El comité de seguridad clínica necesita identificar
-- tratamientos de riesgo potencial para revisión urgente.
-- Considera "de riesgo" a todo tratamiento que esté en
-- estado 'Suspendido' O que tenga una dosis superior a 500 mg.
--  Requerimiento:
--   Mostrar tratamiento_id, paciente_id, medicamento_id,
--   dosis_mg, estado y fecha_inicio.
--   Ordenar por fecha_inicio de más reciente a más antiguo.


-- ============================================================
-- NIVEL INTERMEDIATE
-- Conceptos: GROUP BY, HAVING, COUNT, INNER JOIN (hasta 3 tablas)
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


-- ============================================================
-- NIVEL ADVANCED
-- Conceptos: JOIN múltiple, subqueries, UNION, DATEDIFF, YEAR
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
--   (No importa el orden)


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
