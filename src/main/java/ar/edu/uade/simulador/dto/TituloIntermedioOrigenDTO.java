package ar.edu.uade.simulador.dto;

/** Avance del título intermedio del plan de origen de la simulación. */
public record TituloIntermedioOrigenDTO(
        String nombre,
        int total,
        int aprobadas,
        int restantes) {
}
