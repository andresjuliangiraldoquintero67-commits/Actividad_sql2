-- 02_crear_tablas.sql (MySQL 8+)
USE universidad;

-- Departamento: antes era un texto repetido en cada fila (dependencia transitiva)
CREATE TABLE Departamento (
    DepartamentoID     INT          NOT NULL AUTO_INCREMENT,
    NombreDepartamento VARCHAR(100) NOT NULL,
    CONSTRAINT pk_departamento PRIMARY KEY (DepartamentoID),
    CONSTRAINT uq_departamento_nombre UNIQUE (NombreDepartamento)
);

-- Profesor: ProfesorID -> NombreProfesor, DepartamentoID
CREATE TABLE Profesor (
    ProfesorID      INT          NOT NULL AUTO_INCREMENT,
    NombreProfesor  VARCHAR(100) NOT NULL,
    DepartamentoID  INT          NOT NULL,
    CONSTRAINT pk_profesor PRIMARY KEY (ProfesorID),
    CONSTRAINT fk_profesor_departamento FOREIGN KEY (DepartamentoID)
        REFERENCES Departamento (DepartamentoID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Curso: CursoID -> NombreCurso, ProfesorID
CREATE TABLE Curso (
    CursoID      INT          NOT NULL AUTO_INCREMENT,
    NombreCurso  VARCHAR(100) NOT NULL,
    ProfesorID   INT          NOT NULL,
    CONSTRAINT pk_curso PRIMARY KEY (CursoID),
    CONSTRAINT fk_curso_profesor FOREIGN KEY (ProfesorID)
        REFERENCES Profesor (ProfesorID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Estudiante: EstudianteID -> NombreEstudiante
CREATE TABLE Estudiante (
    EstudianteID      INT          NOT NULL AUTO_INCREMENT,
    NombreEstudiante  VARCHAR(100) NOT NULL,
    CONSTRAINT pk_estudiante PRIMARY KEY (EstudianteID)
);

-- Inscripcion: relación N:M entre Estudiante y Curso (clave compuesta)
CREATE TABLE Inscripcion (
    EstudianteID INT NOT NULL,
    CursoID      INT NOT NULL,
    CONSTRAINT pk_inscripcion PRIMARY KEY (EstudianteID, CursoID),
    CONSTRAINT fk_inscripcion_estudiante FOREIGN KEY (EstudianteID)
        REFERENCES Estudiante (EstudianteID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_inscripcion_curso FOREIGN KEY (CursoID)
        REFERENCES Curso (CursoID)
        ON UPDATE CASCADE ON DELETE CASCADE
);
