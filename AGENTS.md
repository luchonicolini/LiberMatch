# Guía para agentes y colaboradores

## Rol y autoridad

- El Project Lead mantiene la dirección del producto, prioriza el trabajo y aprueba decisiones de alcance, diseño y arquitectura.
- Los colaboradores pueden proponer mejoras y desarrollar tareas asignadas.
- Los agentes deben inspeccionar el repositorio y la documentación antes de modificar archivos.

## Reglas obligatorias

1. No inventar requisitos, datos, integraciones, resultados de pruebas ni estados de implementación.
2. No implementar funcionalidades fuera del alcance de la tarea.
3. No reemplazar decisiones documentadas sin explicar el motivo y proponer el cambio.
4. Mantener los cambios acotados, legibles y testeables.
5. No agregar dependencias sin justificar necesidad, mantenimiento y costo.
6. Nunca incluir secretos, claves privadas ni credenciales en el repositorio o en la app cliente.
7. No afirmar que una tarea está terminada sin ejecutar y reportar las verificaciones aplicables.
8. Actualizar documentación cuando una implementación cambie un contrato o una decisión vigente.

## Antes de trabajar

- Leer README.md y los documentos relevantes de docs/.
- Revisar rama, estado del repositorio y convenciones existentes.
- Identificar alcance, criterios de aceptación, dependencias y riesgos.
- Si falta una definición crítica, preguntar o dejar explícita la suposición; no ocultarla.

## Al entregar

Informar:
- resumen de cambios;
- archivos modificados;
- decisiones o supuestos;
- pruebas ejecutadas y resultado real;
- limitaciones o trabajo pendiente;
- riesgos conocidos.

No realizar commits directamente en main salvo autorización explícita del Project Lead.
