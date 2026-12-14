# SQL CheatSheet — Farmacovigilancia DB

> **Tablas de referencia:** `Pacientes` · `Medicos` · `Medicamentos` · `Tratamientos` · `Eventos_Adversos`
>
> **Relaciones:** Tratamientos conecta las 3 tablas maestras. Eventos_Adversos se une a Tratamientos y Pacientes.

---

| Categoría | Comando / Operador | Sintaxis Básica | Ejemplo — `farmacovigilancia_db` |
|---|---|---|---|
| **DDL** | `CREATE TABLE` | `CREATE TABLE t (col tipo [constraint], ...);` | `CREATE TABLE Pacientes (paciente_id INT PRIMARY KEY, nombre VARCHAR(100) NOT NULL, sexo CHAR(1) CHECK(sexo IN('M','F')));` |
| **DDL** | `ALTER TABLE … ADD` | `ALTER TABLE t ADD col tipo;` | `ALTER TABLE Pacientes ADD email VARCHAR(150);` |
| **DDL** | `ALTER TABLE … MODIFY` | `ALTER TABLE t MODIFY col nuevo_tipo;` | `ALTER TABLE Eventos_Adversos MODIFY descripcion TEXT NOT NULL;` |
| **DDL** | `ALTER TABLE … DROP COLUMN` | `ALTER TABLE t DROP COLUMN col;` | `ALTER TABLE Medicamentos DROP COLUMN notas_internas;` |
| **DDL** | `DROP TABLE` | `DROP TABLE [IF EXISTS] t;` | `DROP TABLE IF EXISTS Eventos_Adversos;` |
| **DDL** | `TRUNCATE TABLE` | `TRUNCATE TABLE t;` | `TRUNCATE TABLE Eventos_Adversos;` — borra filas, conserva estructura |
| **DML** | `INSERT INTO` | `INSERT INTO t (col1, col2) VALUES (v1, v2);` | `INSERT INTO Pacientes (nombre, apellido, sexo) VALUES ('Ana', 'García', 'F');` |
| **DML** | `UPDATE … SET` | `UPDATE t SET col=val WHERE cond;` | `UPDATE Tratamientos SET estado='Suspendido' WHERE tratamiento_id=12;` |
| **DML** | `DELETE FROM` | `DELETE FROM t WHERE cond;` | `DELETE FROM Eventos_Adversos WHERE severidad='Leve' AND resolucion='Recuperado';` |
| **DQL** | `SELECT *` | `SELECT * FROM t;` | `SELECT * FROM Medicamentos;` |
| **DQL** | `SELECT columnas` | `SELECT col1, col2 FROM t;` | `SELECT nombre, apellido, sexo FROM Pacientes;` |
| **DQL** | `AS` (alias) | `SELECT col AS alias FROM t;` | `SELECT nombre_comercial AS Medicamento, concentracion_mg AS Dosis FROM Medicamentos;` |
| **DQL** | `WHERE` | `SELECT ... FROM t WHERE cond;` | `SELECT * FROM Pacientes WHERE sexo = 'F';` |
| **DQL** | `ORDER BY` | `SELECT ... ORDER BY col [ASC \| DESC];` | `SELECT * FROM Pacientes ORDER BY apellido ASC;` |
| **DQL** | `LIMIT` | `SELECT ... LIMIT n [OFFSET m];` | `SELECT * FROM Eventos_Adversos ORDER BY fecha_evento DESC LIMIT 5;` |
| **DQL** | `DISTINCT` | `SELECT DISTINCT col FROM t;` | `SELECT DISTINCT tipo_reaccion FROM Eventos_Adversos;` |
| **DCL** | `GRANT` | `GRANT priv ON bd.t TO 'user'@'host';` | `GRANT SELECT ON farmacovigilancia_db.* TO 'analista'@'localhost';` |
| **DCL** | `REVOKE` | `REVOKE priv ON bd.t FROM 'user'@'host';` | `REVOKE INSERT ON farmacovigilancia_db.* FROM 'analista'@'localhost';` |
| **TCL** | `COMMIT` | `START TRANSACTION; ...; COMMIT;` | `START TRANSACTION; INSERT INTO Eventos_Adversos ...; COMMIT;` |
| **TCL** | `ROLLBACK` | `START TRANSACTION; ...; ROLLBACK;` | `START TRANSACTION; DELETE FROM Tratamientos WHERE ...; ROLLBACK;` |
| **TCL** | `SAVEPOINT` | `SAVEPOINT sp; ...; ROLLBACK TO sp;` | `SAVEPOINT antes_insert; INSERT INTO ...; ROLLBACK TO antes_insert;` |
| **Operadores** | Aritméticos `+ - * /` | `col operador valor` | `SELECT dosis_mg * 2 AS doble_dosis FROM Tratamientos WHERE estado='Activo';` |
| **Operadores** | Comparación `= <> > < >= <=` | `WHERE col op valor` | `WHERE dosis_mg >= 500` |
| **Operadores** | `BETWEEN … AND` | `WHERE col BETWEEN v1 AND v2` | `WHERE fecha_evento BETWEEN '2024-01-01' AND '2024-12-31'` |
| **Operadores** | `IN (…)` | `WHERE col IN (v1, v2, ...)` | `WHERE severidad IN ('Grave', 'Fatal')` |
| **Operadores** | `LIKE` | `WHERE col LIKE 'patrón'` | `WHERE descripcion LIKE '%rash%'` — `%` es comodín múltiple, `_` es un carácter |
| **Operadores** | `IS NULL / IS NOT NULL` | `WHERE col IS [NOT] NULL` | `WHERE fecha_fin IS NULL` — tratamientos aún activos |
| **Operadores** | `AND / OR / NOT` | `WHERE cond1 AND\|OR cond2` | `WHERE severidad='Grave' AND requirio_hospitalizacion=1` |
| **Operadores** | `EXISTS` | `WHERE EXISTS (SELECT 1 FROM t WHERE ...)` | `WHERE EXISTS (SELECT 1 FROM Eventos_Adversos ea WHERE ea.paciente_id=p.paciente_id)` |
| **Constraints** | `PRIMARY KEY` | `col tipo PRIMARY KEY` | `paciente_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY` |
| **Constraints** | `FOREIGN KEY` | `FOREIGN KEY (col) REFERENCES t(col)` | `FOREIGN KEY (paciente_id) REFERENCES Pacientes(paciente_id)` |
| **Constraints** | `NOT NULL` | `col tipo NOT NULL` | `nombre VARCHAR(100) NOT NULL` |
| **Constraints** | `UNIQUE` | `col tipo UNIQUE` | `matricula VARCHAR(20) NOT NULL UNIQUE` |
| **Constraints** | `CHECK` | `col tipo CHECK (condición)` | `sexo CHAR(1) CHECK(sexo IN('M','F'))` |
| **Constraints** | `DEFAULT` | `col tipo DEFAULT valor` | `estado VARCHAR(20) DEFAULT 'Activo'` |
| **Joins** | `INNER JOIN` | `FROM t1 INNER JOIN t2 ON t1.col=t2.col` | `FROM Pacientes p INNER JOIN Tratamientos t ON p.paciente_id=t.paciente_id` — solo filas con match |
| **Joins** | `LEFT JOIN` | `FROM t1 LEFT JOIN t2 ON t1.col=t2.col` | `FROM Pacientes p LEFT JOIN Tratamientos t ON p.paciente_id=t.paciente_id` — todos los pacientes, con o sin tratamiento |
| **Joins** | `RIGHT JOIN` | `FROM t1 RIGHT JOIN t2 ON t1.col=t2.col` | `FROM Medicos m RIGHT JOIN Tratamientos t ON m.medico_id=t.medico_id` — todos los tratamientos, aunque el médico no esté |
| **Joins** | `FULL OUTER JOIN` (MySQL via UNION) | `LEFT JOIN ... UNION ... RIGHT JOIN ...` | `SELECT ... FROM P LEFT JOIN T ON ... UNION SELECT ... FROM P RIGHT JOIN T ON ...` |
| **Agregación** | `COUNT` | `SELECT COUNT(*\|col) FROM t` | `SELECT COUNT(*) FROM Eventos_Adversos WHERE severidad='Fatal';` |
| **Agregación** | `AVG` | `SELECT AVG(col) FROM t` | `SELECT AVG(dosis_mg) FROM Tratamientos WHERE estado='Activo';` |
| **Agregación** | `MAX / MIN` | `SELECT MAX(col), MIN(col) FROM t` | `SELECT MAX(peso_kg), MIN(peso_kg) FROM Pacientes;` |
| **Agregación** | `SUM` | `SELECT SUM(col) FROM t` | `SELECT SUM(dosis_mg) FROM Tratamientos WHERE medicamento_id=2;` |
| **Agregación** | `GROUP BY` | `SELECT col, AGG() FROM t GROUP BY col` | `SELECT severidad, COUNT(*) AS total FROM Eventos_Adversos GROUP BY severidad;` |
| **Agregación** | `HAVING` | `GROUP BY col HAVING AGG() cond` | `SELECT severidad, COUNT(*) FROM Eventos_Adversos GROUP BY severidad HAVING COUNT(*) > 2;` |
| **Set Ops** | `UNION` | `SELECT ... UNION SELECT ...` | Pacientes con eventos leves UNION pacientes con eventos moderados — sin duplicados |
| **Set Ops** | `UNION ALL` | `SELECT ... UNION ALL SELECT ...` | Igual a UNION pero conserva duplicados |
| **Set Ops** | `INTERSECT` (MySQL: INNER JOIN) | `SELECT a FROM t1 INNER JOIN t2 USING(col)` | Pacientes que tienen Tratamiento Y Evento Adverso registrado |
| **Set Ops** | `EXCEPT / MINUS` (MySQL: LEFT JOIN + IS NULL) | `FROM a LEFT JOIN b ON ... WHERE b.col IS NULL` | Medicamentos prescriptos que NUNCA tuvieron evento adverso |
| **Subqueries** | Subquery en `WHERE` | `WHERE col = (SELECT col FROM t WHERE ...)` | `WHERE medicamento_id = (SELECT medicamento_id FROM Medicamentos WHERE nombre_comercial='Lipitor 40mg')` |
| **Subqueries** | `IN` con subquery | `WHERE col IN (SELECT col FROM t WHERE ...)` | `WHERE paciente_id IN (SELECT paciente_id FROM Eventos_Adversos WHERE severidad='Fatal')` |
| **Subqueries** | `NOT IN` con subquery | `WHERE col NOT IN (SELECT col FROM t)` | `WHERE medicamento_id NOT IN (SELECT DISTINCT t.medicamento_id FROM Tratamientos t INNER JOIN Eventos_Adversos ea ON ea.tratamiento_id=t.tratamiento_id)` |
| **Subqueries** | Subquery en `FROM` | `FROM (SELECT ... FROM t) AS alias` | `FROM (SELECT paciente_id, COUNT(*) AS total FROM Eventos_Adversos GROUP BY paciente_id) AS resumen` |
| **Fechas** | `DATEDIFF` | `DATEDIFF(fecha_mayor, fecha_menor)` | `DATEDIFF(fecha_evento, fecha_inicio)` — días entre inicio de tratamiento y evento |
| **Fechas** | `YEAR / MONTH / DAY` | `YEAR(col)`, `MONTH(col)`, `DAY(col)` | `WHERE YEAR(fecha_evento) = 2024` |
| **Fechas** | `DATE_FORMAT` | `DATE_FORMAT(col, 'formato')` | `DATE_FORMAT(fecha_nacimiento, '%d/%m/%Y') AS nacimiento` |
| **Texto** | `CONCAT` | `CONCAT(col1, sep, col2)` | `CONCAT(apellido, ', ', nombre) AS nombre_completo` |
| **Texto** | `UPPER / LOWER` | `UPPER(col)`, `LOWER(col)` | `SELECT UPPER(especialidad) FROM Medicos;` |
| **Texto** | `LENGTH` | `LENGTH(col)` | `SELECT nombre, LENGTH(nombre) AS caracteres FROM Pacientes;` |

---

## Diagrama de Relaciones (FK Map)

```
Medicos           Medicamentos       Pacientes
(medico_id PK)    (medicamento_id PK)(paciente_id PK)
      │                  │                  │
      └──────────────────┼──────────────────┘
                         │
                   Tratamientos
                   ├── medico_id      FK → Medicos.medico_id
                   ├── medicamento_id FK → Medicamentos.medicamento_id
                   └── paciente_id    FK → Pacientes.paciente_id
                         │
                  Eventos_Adversos
                  ├── tratamiento_id  FK → Tratamientos.tratamiento_id
                  └── paciente_id     FK → Pacientes.paciente_id
```

## Rutas de JOIN más comunes

| Pregunta clínica | Ruta de tablas |
|---|---|
| ¿Qué fármacos toma cada paciente? | `Pacientes → Tratamientos → Medicamentos` |
| ¿Qué médico atendió a cada paciente? | `Pacientes → Tratamientos → Medicos` |
| ¿Qué eventos adversos tuvo un fármaco? | `Medicamentos → Tratamientos → Eventos_Adversos` |
| Ruta completa de farmacovigilancia | `Pacientes → Eventos_Adversos → Tratamientos → Medicamentos` |
