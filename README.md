# Normalización de la Base de Datos Universidad

Ejercicio de normalización (1FN, 2FN, 3FN y BCNF/4FN) a partir de la tabla monolítica `Universidad`.

## Estructura del repositorio

```
├── README.md
├── diagrama/
│   └── diagrama_er.mmd        # Diagrama E-R (Mermaid; GitHub lo renderiza abajo)
└── sql/
    ├── 01_crear_base_datos.sql  # CREATE DATABASE
    ├── 02_crear_tablas.sql      # DDL de las tablas
    └── 03_datos_ejemplo.sql     # Datos de prueba (opcional)
```

## Punto de partida

```sql
CREATE TABLE Universidad (
  EstudianteID int, NombreEstudiante varchar(100),
  CursoID int,      NombreCurso varchar(100),
  ProfesorID int,   NombreProfesor varchar(100),
  Departamento varchar(100)
);
```

**Clave candidata:** `(EstudianteID, CursoID)`

**Dependencias funcionales:**
- `EstudianteID → NombreEstudiante`
- `CursoID → NombreCurso, ProfesorID`
- `ProfesorID → NombreProfesor, Departamento`

**Problemas:** redundancia (cada inscripción repite curso, profesor y departamento), anomalías de inserción (no se puede registrar un curso sin estudiante), actualización (cambiar el nombre de un profesor exige modificar muchas filas) y eliminación (borrar la última inscripción de un curso borra el curso).

## Primera Forma Normal (1FN)

**Regla:** valores atómicos, sin grupos repetitivos y con clave primaria definida.

**Acciones:**
- Se verificó que todas las columnas contienen un único valor por celda.
- Se definió explícitamente la clave primaria compuesta `(EstudianteID, CursoID)`.
- Se declararon como `NOT NULL` los atributos de la clave.

`Universidad(EstudianteID, NombreEstudiante, CursoID, NombreCurso, ProfesorID, NombreProfesor, Departamento)`

## Segunda Forma Normal (2FN)

**Regla:** estar en 1FN y que ningún atributo no clave dependa solo de una parte de la clave compuesta.

**Dependencias parciales detectadas:**
- `EstudianteID → NombreEstudiante`
- `CursoID → NombreCurso, ProfesorID, NombreProfesor, Departamento`

**Acciones:** se separó en tres tablas.
- `Estudiante(EstudianteID PK, NombreEstudiante)`
- `Curso(CursoID PK, NombreCurso, ProfesorID, NombreProfesor, Departamento)`
- `Inscripcion(EstudianteID PK/FK, CursoID PK/FK)`

## Tercera Forma Normal (3FN)

**Regla:** estar en 2FN y que no existan dependencias transitivas (atributo no clave que depende de otro no clave).

**Dependencia transitiva detectada en `Curso`:** `CursoID → ProfesorID → NombreProfesor, Departamento`.

**Acciones:** se extrajo la entidad `Profesor`.
- `Profesor(ProfesorID PK, NombreProfesor, Departamento)`
- `Curso(CursoID PK, NombreCurso, ProfesorID FK)`

## Forma Normal de Boyce-Codd (BCNF)

**Regla:** todo determinante debe ser una clave candidata.

**Análisis:** en `Profesor`, el nombre del departamento era un texto libre que se repetía por cada profesor, y sus posibles variantes ("Sistemas", "Ing. Sistemas") generaban inconsistencias.

**Acciones:**
- Se creó la tabla `Departamento(DepartamentoID PK, NombreDepartamento UNIQUE)`.
- `Profesor` ahora referencia a `Departamento` mediante `DepartamentoID FK`.
- Se añadieron restricciones `UNIQUE` y `FOREIGN KEY` para que cada determinante sea clave candidata.

## Cuarta Forma Normal (4FN)

**Regla:** estar en BCNF y no tener dependencias multivaluadas no triviales (dos hechos independientes multivaluados sobre una misma entidad en la misma tabla).

**Análisis:**
- `Inscripcion` solo relaciona estudiante y curso: no mezcla hechos independientes.
- `Curso` tiene un único profesor (`ProfesorID`), por lo que no existe un hecho multivaluado.
- No hay atributos como teléfonos o correos múltiples mezclados en `Estudiante` o `Profesor`.

**Acciones:** no hubo que dividir más tablas; se verificó que el modelo cumple 4FN. Si en el futuro se agregan atributos multivaluados (por ejemplo, varios teléfonos y varios correos por estudiante), deben ir en tablas separadas (`TelefonoEstudiante`, `CorreoEstudiante`) y no en una sola tabla combinada.

## Modelo final

```mermaid
erDiagram
    DEPARTAMENTO ||--o{ PROFESOR : "tiene"
    PROFESOR ||--o{ CURSO : "dicta"
    ESTUDIANTE ||--o{ INSCRIPCION : "realiza"
    CURSO ||--o{ INSCRIPCION : "recibe"

    DEPARTAMENTO {
        int DepartamentoID PK
        varchar NombreDepartamento UK
    }
    PROFESOR {
        int ProfesorID PK
        varchar NombreProfesor
        int DepartamentoID FK
    }
    CURSO {
        int CursoID PK
        varchar NombreCurso
        int ProfesorID FK
    }
    ESTUDIANTE {
        int EstudianteID PK
        varchar NombreEstudiante
    }
    INSCRIPCION {
        int EstudianteID PK, FK
        int CursoID PK, FK
    }
```

## Beneficios

- Cada dato se almacena una sola vez (se elimina la redundancia).
- Se evitan anomalías de inserción, actualización y eliminación.
- La integridad queda garantizada por claves primarias, foráneas y restricciones `UNIQUE`.

## Ejecución

```bash
mysql -u root -p < sql/01_crear_base_datos.sql
mysql -u root -p < sql/02_crear_tablas.sql
mysql -u root -p < sql/03_datos_ejemplo.sql
```
