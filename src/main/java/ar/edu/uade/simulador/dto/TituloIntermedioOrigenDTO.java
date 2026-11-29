package ar.edu.uade.simulador.dto;

import java.util.List;

/** Avance del título intermedio del plan de origen de la simulación. */
public record TituloIntermedioOrigenDTO(
        String nombre,
        int total,
        int aprobadas,
        int restantes,
        List<MateriaRefDTO> pendientes) {
}
