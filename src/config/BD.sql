-- =========================
-- STUDENTS
-- =========================
CREATE TABLE students(
	id BIGSERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	email VARCHAR(120) UNIQUE NOT NULL,
	phone VARCHAR(20),
	created_at TIMESTAMP DEFAULT NOW()
);

-- =========================
-- TEACHERS
-- =========================
CREATE TABLE teachers(
	id BIGSERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	created_at TIMESTAMP DEFAULT NOW()
);

-- =========================
-- CATEGORIES
-- =========================
CREATE TABLE categories(
	id BIGSERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	created_at TIMESTAMP DEFAULT NOW()
);

-- =========================
-- COURSES
-- =========================
CREATE TABLE courses(
	id BIGSERIAL PRIMARY KEY,
	name VARCHAR(120) NOT NULL,
	price NUMERIC(10,2),
	id_teacher BIGINT,
	id_category BIGINT,
	created_at TIMESTAMP DEFAULT NOW(),

	CONSTRAINT fk_courses_teacher
		FOREIGN KEY (id_teacher)
		REFERENCES teachers(id),
		ON DELETE CASCADE
	CONSTRAINT fk_courses_category
		FOREIGN KEY (id_category)
		REFERENCES categories(id),
		ON DELETE CASCADE
);

-- =========================
-- SEDES
-- =========================
CREATE TABLE sedes(
	id BIGSERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	created_at TIMESTAMP DEFAULT NOW() 
);

-- =========================
-- INSCRIPTIONS
-- =========================
CREATE TABLE inscriptions(
	id BIGSERIAL PRIMARY KEY,
	id_student BIGINT,
	id_course BIGINT,
	id_sede BIGINT,
	fecha DATE,
	nota INT,
	created_at TIMESTAMP DEFAULT NOW(),

	CONSTRAINT fk_inscriptions_student
		FOREIGN KEY (id_student)
		REFERENCES students(id),
		ON DELETE CASCADE

	CONSTRAINT fk_inscriptions_course
		FOREIGN KEY (id_course)
		REFERENCES courses(id),
		ON DELETE CASCADE
	CONSTRAINT fk_inscriptions_sede
		FOREIGN KEY (id_sede)
		REFERENCES sedes(id)
		ON DELETE CASCADE
);


SELECT * FROM students;
SELECT * FROM teachers;
SELECT * FROM courses;
SELECT * FROM inscriptions;

select * from students where id=50


DELETE FROM students WHERE id=50;


-- Esto es para que cuando elimine los datos  puedan eliminarse en cascada

ALTER TABLE inscriptions
DROP CONSTRAINT fk_inscriptions_student;

ALTER TABLE inscriptions
ADD CONSTRAINT fk_inscriptions_student
FOREIGN KEY (id_student)
REFERENCES students(id)
ON DELETE CASCADE;

---------------------------------

ALTER TABLE inscriptions
DROP CONSTRAINT fk_inscriptions_course;

ALTER TABLE inscriptions
ADD CONSTRAINT fk_inscriptions_course
FOREIGN KEY (id_course)
REFERENCES courses(id)
ON DELETE CASCADE;


--------------

ALTER TABLE courses
DROP CONSTRAINT fk_courses_teacher;

ALTER TABLE courses
ADD CONSTRAINT fk_courses_teacher
FOREIGN KEY (id_teacher)
REFERENCES teachers(id)
ON DELETE SET NULL;

---------------------


ALTER TABLE courses
DROP CONSTRAINT fk_courses_category;

ALTER TABLE courses
ADD CONSTRAINT fk_courses_category
FOREIGN KEY (id_category)
REFERENCES categories(id)
ON DELETE SET NULL;

-------------------


-- PARA CONSULTAR DATOS ESPECIFICOS SON CON COMILLAS SIMPLES
SELECT * FROM students WHERE name = 'Laura';



SELECT 
  s.name AS estudiante,
  s.email,
  t.name AS profesor,
  cat.name AS categoria,
  c.name AS curso,
  c.price AS precio,
  se.name AS sede,
  i.fecha,
  i.nota
FROM inscriptions i
JOIN students s   ON s.id  = i.id_student
JOIN courses c    ON c.id  = i.id_course
JOIN teachers t   ON t.id  = c.id_teacher
JOIN categories cat ON cat.id = c.id_category
JOIN sedes se     ON se.id = i.id_sede
ORDER BY i.id;

--------------

-- Estudiantes con sus inscripciones y cursos
SELECT 
  s.name AS estudiante,
  c.name AS curso,
  c.price AS precio,
  i.fecha,
  i.nota
FROM inscriptions i
JOIN students s ON s.id = i.id_student
JOIN courses c  ON c.id = i.id_course
ORDER BY i.nota DESC;

-- Curso con su profesor y categoría
SELECT 
  c.name AS curso,
  t.name AS profesor,
  cat.name AS categoria,
  c.price AS precio
FROM courses c
JOIN teachers t    ON t.id  = c.id_teacher
JOIN categories cat ON cat.id = c.id_category;

-- Todo junto (el JOIN completo)
SELECT 
  s.name AS estudiante,
  s.email,
  t.name AS profesor,
  cat.name AS categoria,
  c.name AS curso,
  c.price AS precio,
  se.name AS sede,
  i.fecha,
  i.nota
FROM inscriptions i
JOIN students s     ON s.id   = i.id_student
JOIN courses c      ON c.id   = i.id_course
JOIN teachers t     ON t.id   = c.id_teacher
JOIN categories cat ON cat.id = c.id_category
JOIN sedes se       ON se.id  = i.id_sede
ORDER BY i.nota DESC;

------------

-- Promedio de notas por curso
SELECT 
  c.name AS curso,
  ROUND(AVG(i.nota), 2) AS promedio
FROM inscriptions i
JOIN courses c ON c.id = i.id_course
GROUP BY c.name
ORDER BY promedio DESC;

-- Cuántos estudiantes hay por sede
SELECT 
  se.name AS sede,
  COUNT(i.id) AS total_inscritos
FROM inscriptions i
JOIN sedes se ON se.id = i.id_sede
GROUP BY se.name
ORDER BY total_inscritos DESC;

-- Cuántos cursos tiene cada profesor
SELECT 
  t.name AS profesor,
  COUNT(c.id) AS total_cursos
FROM courses c
JOIN teachers t ON t.id = c.id_teacher
GROUP BY t.name;

-- Estudiante con la nota más alta
SELECT 
  s.name AS estudiante,
  MAX(i.nota) AS nota_maxima
FROM inscriptions i
JOIN students s ON s.id = i.id_student
GROUP BY s.name
ORDER BY nota_maxima DESC
LIMIT 1;

-------------
--Consultas por mongodb
------------

// Ver todos los eliminados
db.deletedrecords.find().pretty()

// Filtrar por tabla
db.deletedrecords.find({ tabla: "students" })

// Buscar por email del eliminado
db.deletedrecords.findOne({ "data.email": "andres.lopez26@mail.com" })

// Cuántos registros eliminados hay
db.deletedrecords.countDocuments()

// Ordenar por fecha de eliminación más reciente
db.deletedrecords.find().sort({ deletedAt: -1 })

---------------------------------------

El concepto más importante que te pueden preguntar:

"¿Por qué usas MongoDB para los logs y no PostgreSQL?"

Respuesta: MongoDB es ideal para logs porque su esquema flexible permite guardar cualquier objeto sin definir columnas 
fijas — no importa si el dato es de students o courses, el mismo documento lo almacena. Además es muy rápido para 
escrituras masivas de logs. 
PostgreSQL en cambio es mejor para datos relacionales estructurados como los del negocio. 🙂

TODO QUEDO GAURDADOOOOO
