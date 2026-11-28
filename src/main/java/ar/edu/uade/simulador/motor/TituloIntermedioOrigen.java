package ar.edu.uade.simulador.motor;

/**
 * Avance del título intermedio del PLAN ORIGEN: cuántas materias del título
 * le faltan al alumno con su historial real. Null si el plan origen no
 * define título intermedio.
 */
public record TituloIntermedioOrigen(
        String nombre,
        int total,
        int aprobadas,
        int restantes) {
}
