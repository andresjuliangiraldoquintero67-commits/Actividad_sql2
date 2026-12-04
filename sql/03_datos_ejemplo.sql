-- 03_datos_ejemplo.sql (opcional, para probar el modelo)
USE universidad;

INSERT INTO Departamento (NombreDepartamento) VALUES
 ('Ingeniería de Sistemas'), ('Matemáticas');

INSERT INTO Profesor (NombreProfesor, DepartamentoID) VALUES
 ('Laura Gómez', 1), ('Carlos Pérez', 2);

INSERT INTO Curso (NombreCurso, ProfesorID) VALUES
 ('Bases de Datos', 1), ('Cálculo I', 2), ('Estructuras de Datos', 1);

INSERT INTO Estudiante (NombreEstudiante) VALUES
 ('Ana Rojas'), ('Juan Díaz');

INSERT INTO Inscripcion (EstudianteID, CursoID) VALUES
 (1, 1), (1, 2), (2, 1), (2, 3);
