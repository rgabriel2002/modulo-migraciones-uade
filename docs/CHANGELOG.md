# Changelog

Registro de cambios por sprint. La documentación completa vive en el
`README.md` (raíz) y en `frontend/README.md`.

## Sprint — Título intermedio del origen y plan de Ingeniería Electrónica (2026-11-29)

### Funcionalidades

- **Título intermedio del plan de origen** en la simulación: la respuesta
  agrega `tituloIntermedioOrigen` (nullable) con `nombre`, `total`,
  `aprobadas`, `restantes` y la lista `pendientes` (materias que faltan,
  ordenadas por ubicación). Se calcula en el motor a partir del plan origen
  y el historial real del alumno.
- **Front**: aviso “Te faltan N materias para obtener el título intermedio de
  tu plan actual” con detalle desplegable que lista las materias pendientes,
  y **títulos diferenciados** entre origen y destino (“Título intermedio de
  tu plan de origen” vs “Avance del título intermedio en tu plan de
  destino”).
- **Plan de Ingeniería Electrónica (`9524`, resolución 2024)**: carrera,
  51 materias nuevas + 3 reutilizadas de Ingeniería (reconocimiento por
  MISMA_MATERIA), 50 correlatividades, título intermedio “Técnico/a
  Universitario/a en Electrónica” (materias hasta año 3, cuatrimestre 2).
- **Alumno `1100003`** inscripto en Electrónica, con 11 de las 31 materias
  del título intermedio aprobadas (demo: “Te faltan 20 materias”).

### Migración V5

- Carga horaria relajada a `>= 0` en `materia` y `plan_materia` para
  permitir requisitos de 0 horas (Examen de Inglés).
- Nueva columna `carrera.director` (nullable), cargada cuando la fuente la
  trae.

### Correcciones (revisión con skills)

- **break-ui**: nombres largos sin espacios desbordaban la lista de
  pendientes en mobile (390 px) → `overflow-wrap: anywhere` en las listas de
  pendientes y de optativas.
- **mobile-native**: verificado tap del `<details>`, `user-select: none` en
  el summary y sin overflow en 390 px. Pendiente de hardware real: destello
  de tap y safe areas.
- **emil-design-eng**: jerarquía de títulos resuelta (origen vs destino);
  contraste y espaciado consistentes con el resto de las cards.
- **find-animation-opportunities**: detectada la expansión instantánea del
  detalle como oportunidad opcional de animación (pendiente de decisión).

### Tests

- 40 tests en verde (29 API, 6 motor, 4 control de tasa, 1 contexto).
- Verificación Playwright: flujo `1100003`, ambas cards diferenciadas,
  detalle desplegable con 20 materias, mapa del plan Electrónica (54 cajas /
  50 flechas) en desktop y mobile.

## Sprint — Reporte PDF autoritativo y validación pareja (2026-11-27)

- `POST /api/v1/reportes/simulacion` recalcula la simulación en el servidor
  (adiós PDF forjable); legajo validado en el header.
- `@Pattern` en filtros de `/equivalencias` y en `GET /planes/{codigo}`.
- `SimulacionResponse` con `@NotNull` en todos sus componentes.

## Sprint — Reporte PDF del acta (2026-11-26)

- Endpoint `POST /api/v1/reportes/simulacion` con OpenPDF: acta A4 con
  código/plan/materia de origen y destino, condición coloreada por estado y
  totales. Botón “Descargar PDF” en el front.
