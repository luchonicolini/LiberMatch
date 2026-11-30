# Flujo de trabajo del equipo

## Roles

- **Project Lead:** dirección del producto, priorización, definición de alcance, aprobación de decisiones, revisión e integración.
- **Colaborador de desarrollo:** implementación de tareas asignadas, pruebas, documentación y propuesta de mejoras.
- **Agentes de IA:** asistencia bajo instrucciones del repositorio; no sustituyen la revisión humana ni aprueban decisiones de producto.

Los roles podrán ampliarse si se incorporan más colaboradores.

## Ramas

- `main`: rama estable; debe permanecer en estado integrable.
- `feature/<nombre>`: funcionalidades.
- `fix/<nombre>`: correcciones.
- `docs/<nombre>`: documentación.
- `refactor/<nombre>`: refactorizaciones sin cambio funcional intencional.

No trabajar directamente sobre `main`, salvo cambios iniciales de repositorio autorizados por el Project Lead.

## Ciclo de una tarea

1. Acordar objetivo, alcance y criterios de aceptación.
2. Crear issue o tarea con responsable y dependencias.
3. Crear rama desde `main` actualizado.
4. Implementar cambios acotados.
5. Ejecutar pruebas y verificaciones relevantes.
6. Abrir Pull Request con contexto, evidencia y riesgos.
7. Revisar diseño, arquitectura, seguridad y pruebas según el alcance.
8. Corregir observaciones y aprobar.
9. Integrar mediante merge autorizado.
10. Eliminar rama cuando ya no sea necesaria.

## Pull Requests

Todo PR debe explicar:
- problema y objetivo;
- solución implementada;
- alcance y archivos relevantes;
- capturas o video cuando afecte UI;
- pruebas ejecutadas y resultados;
- migraciones, configuración o variables necesarias;
- riesgos, limitaciones y tareas pendientes.

No declarar una prueba como aprobada si no se ejecutó. No incluir secretos ni datos personales reales.

## Commits

Usar mensajes claros y consistentes, preferentemente Conventional Commits:
- feat: nueva funcionalidad
- fix: corrección
- docs: documentación
- refactor: refactorización
- test: pruebas
- chore: mantenimiento

Mantener cada commit enfocado en un propósito.
