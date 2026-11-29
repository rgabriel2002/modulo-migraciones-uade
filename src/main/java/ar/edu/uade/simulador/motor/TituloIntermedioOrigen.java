package ar.edu.uade.simulador.motor;

import ar.edu.uade.simulador.dominio.Materia;
import java.util.List;

/**
 * Avance del título intermedio del PLAN ORIGEN: cuántas materias del título
 * le faltan al alumno con su historial real, y cuáles son. Null si el plan
 * origen no define título intermedio.
 */
public record TituloIntermedioOrigen(
        String nombre,
        int total,
        int aprobadas,
        int restantes,
        List<Materia> pendientes) {
}
