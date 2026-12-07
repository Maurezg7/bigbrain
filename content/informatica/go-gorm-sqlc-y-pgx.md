+++
title = "Go: bases de datos con database/sql, pgx, sqlc y GORM"
summary = "Acceso a datos en Go: el paquete database/sql, el driver pgx para PostgreSQL, generación de código con sqlc, el ORM GORM, transacciones y migraciones."
branch = "Frameworks de Go"
order = 3
level = "Intermedio"
tags = ["Go", "SQL", "GORM", "sqlc", "pgx"]
+++

## Tres niveles de abstracción

| Enfoque | Herramienta | Se escribe | Verificación |
|---|---|---|---|
| SQL a mano | `database/sql`, `pgx`, `sqlx` | SQL y el mapeo a structs | en ejecución |
| SQL con código generado | `sqlc` | solo SQL | al generar: tipos y columnas |
| ORM | `GORM`, `ent`, `bun` | structs y llamadas a métodos | en ejecución (`ent`: al compilar) |

La comunidad de Go tiende a preferir SQL explícito; los ORM se usan, pero menos que en Java o Python.

## database/sql

Es la interfaz estándar. Cada base aporta un *driver* que se registra al importarlo.

```go
import (
    "database/sql"

    _ "github.com/jackc/pgx/v5/stdlib"     // registra el driver "pgx"
)

db, err := sql.Open("pgx", os.Getenv("DATABASE_URL"))
if err != nil {
    return err
}
defer db.Close()

db.SetMaxOpenConns(25)
db.SetMaxIdleConns(25)
db.SetConnMaxLifetime(5 * time.Minute)

if err := db.PingContext(ctx); err != nil {     // Open no conecta: Ping sí
    return err
}
```

`*sql.DB` no es una conexión: es un **pool** seguro para uso concurrente. Se crea uno solo por proceso.

```go
type Alumno struct {
    ID     int64
    Nombre string
    Email  sql.NullString        // columna que admite NULL
}

// Una fila
var a Alumno
err := db.QueryRowContext(ctx,
    "SELECT id, nombre, email FROM alumnos WHERE id = $1", id,
).Scan(&a.ID, &a.Nombre, &a.Email)
if errors.Is(err, sql.ErrNoRows) {
    return ErrNoEncontrado
}

// Varias filas
rows, err := db.QueryContext(ctx, "SELECT id, nombre FROM alumnos WHERE edad >= $1", 18)
if err != nil {
    return err
}
defer rows.Close()

for rows.Next() {
    var a Alumno
    if err := rows.Scan(&a.ID, &a.Nombre); err != nil {
        return err
    }
    lista = append(lista, a)
}
if err := rows.Err(); err != nil {       // errores durante la iteración
    return err
}

// Sin resultado
res, err := db.ExecContext(ctx, "DELETE FROM alumnos WHERE id = $1", id)
n, _ := res.RowsAffected()
```

> [!WARNING]
> Nunca armes la consulta concatenando texto del usuario: es **inyección SQL**. Se usan siempre parámetros (`$1` en PostgreSQL, `?` en MySQL y SQLite). Y no olvides `rows.Close()`: si falta, la conexión no vuelve al *pool*.

### Transacciones

```go
func transferir(ctx context.Context, db *sql.DB, de, a int64, monto int) error {
    tx, err := db.BeginTx(ctx, nil)
    if err != nil {
        return err
    }
    defer tx.Rollback()          // no hace nada si ya hubo Commit

    if _, err := tx.ExecContext(ctx,
        "UPDATE cuentas SET saldo = saldo - $1 WHERE id = $2", monto, de); err != nil {
        return err
    }
    if _, err := tx.ExecContext(ctx,
        "UPDATE cuentas SET saldo = saldo + $1 WHERE id = $2", monto, a); err != nil {
        return err
    }
    return tx.Commit()
}
```

## pgx

**pgx** es el *driver* de PostgreSQL más usado. Se puede usar a través de `database/sql` o con su interfaz propia, que es más rápida y expone lo específico de PostgreSQL: tipos nativos (arreglos, JSONB, UUID), `COPY`, `LISTEN/NOTIFY` y lotes de consultas.

```go
pool, err := pgxpool.New(ctx, os.Getenv("DATABASE_URL"))
defer pool.Close()

rows, _ := pool.Query(ctx, "SELECT id, nombre, email FROM alumnos WHERE edad >= $1", 18)
alumnos, err := pgx.CollectRows(rows, pgx.RowToStructByName[Alumno])
```

`pgx.CollectRows` reemplaza el bucle manual de `Next` y `Scan`.

## sqlc

**sqlc** lee el esquema y las consultas en SQL y **genera código Go** con tipos exactos. Los errores de columnas o de tipos aparecen al generar, no en producción.

```sql
-- consultas.sql

-- name: BuscarAlumno :one
SELECT id, nombre, email FROM alumnos WHERE id = $1;

-- name: ListarAlumnos :many
SELECT id, nombre, email FROM alumnos ORDER BY nombre LIMIT $1 OFFSET $2;

-- name: CrearAlumno :one
INSERT INTO alumnos (nombre, email) VALUES ($1, $2) RETURNING *;

-- name: BorrarAlumno :exec
DELETE FROM alumnos WHERE id = $1;
```

Tras ejecutar `sqlc generate` se usa así:

```go
q := db.New(pool)

alumno, err := q.CrearAlumno(ctx, db.CrearAlumnoParams{Nombre: "Ana", Email: "ana@unsa.edu.ar"})
lista, err := q.ListarAlumnos(ctx, db.ListarAlumnosParams{Limit: 20, Offset: 0})
```

| Anotación | Devuelve |
|---|---|
| `:one` | una fila |
| `:many` | un slice |
| `:exec` | solo error |
| `:execrows` | cantidad de filas afectadas |

Su límite son las consultas **dinámicas** (filtros opcionales que cambian la forma del SQL); para eso se combina con un constructor de consultas como `squirrel`.

## GORM

**GORM** es el ORM más popular de Go: mapea structs a tablas y arma el SQL.

```go
type Alumno struct {
    gorm.Model                           // ID, CreatedAt, UpdatedAt, DeletedAt
    Nombre   string `gorm:"size:100;not null"`
    Email    string `gorm:"uniqueIndex"`
    CursoID  uint
    Curso    Curso                       // pertenece a
    Notas    []Nota                      // tiene muchas
}

db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})

db.Create(&Alumno{Nombre: "Ana", Email: "ana@unsa.edu.ar"})

var a Alumno
err = db.First(&a, 1).Error                              // por clave primaria
if errors.Is(err, gorm.ErrRecordNotFound) { /* … */ }

var lista []Alumno
db.Where("nombre LIKE ?", "A%").Order("nombre").Limit(20).Find(&lista)

db.Model(&a).Update("email", "nuevo@unsa.edu.ar")
db.Delete(&a)                                            // borrado lógico si hay DeletedAt

db.Preload("Notas").Preload("Curso").Find(&lista)        // carga relaciones

db.Transaction(func(tx *gorm.DB) error {
    if err := tx.Create(&pedido).Error; err != nil {
        return err                                       // provoca rollback
    }
    return tx.Model(&stock).Update("cantidad", gorm.Expr("cantidad - ?", 1)).Error
})
```

> [!WARNING]
> Errores típicos con GORM:
>
> - No revisar `.Error`: los métodos no devuelven `error` directamente, sino un `*gorm.DB`.
> - El problema **N+1**: recorrer una lista y acceder a una relación sin `Preload` dispara una consulta por elemento.
> - `Updates` con un struct **ignora los campos con valor cero** (`0`, `""`, `false`); para escribirlos se usa un mapa o `Select`.
> - `AutoMigrate` sirve para prototipos; en producción se usan migraciones versionadas.

### Otros ORM

| Proyecto | Rasgo |
|---|---|
| **ent** | esquema definido en Go, código generado, consultas verificadas al compilar, orientado a grafos |
| **bun** | constructor de consultas cercano al SQL, liviano |
| **sqlx** | extensión de `database/sql` que escanea a structs; no es un ORM |
| **sqlboiler** | genera modelos a partir de una base existente |

## Migraciones

El esquema se versiona con archivos SQL numerados que se aplican en orden.

| Herramienta | Rasgo |
|---|---|
| **golang-migrate** | archivos `.up.sql` y `.down.sql`; CLI y biblioteca |
| **goose** | migraciones en SQL o en Go |
| **Atlas** | declarativo: compara el esquema deseado con el actual |

No hay que confundir esta herramienta `goose` de migraciones con el lenguaje de programación Goose.

## Patrón repositorio

Para no atar la lógica a la base, se define una **interfaz** chica en el paquete que la consume:

```go
type RepositorioAlumnos interface {
    Buscar(ctx context.Context, id int64) (Alumno, error)
    Guardar(ctx context.Context, a Alumno) error
}
```

En producción la implementa un struct con el *pool*; en las pruebas, uno en memoria. Para pruebas de integración reales se levanta la base en un contenedor con `testcontainers-go`.

> [!NOTE]
> Un servicio se queda sin conexiones después de unas horas. El código hace:
>
> ```go
> rows, err := db.QueryContext(ctx, "SELECT id FROM alumnos")
> if err != nil { return err }
> for rows.Next() {
>     if err := rows.Scan(&id); err != nil { return err }
> }
> ```
>
> Si `Scan` falla, la función retorna **sin cerrar** `rows` y esa conexión nunca vuelve al *pool*. Con el tiempo se agotan todas. Se corrige agregando `defer rows.Close()` inmediatamente después de verificar el error de la consulta.

> [!TIP]
> Punto de partida razonable para un servicio con PostgreSQL: `pgx` + `sqlc` + `golang-migrate`. Se escribe SQL real, con tipos verificados, sin magia.
