# Spec Delta

## MODIFIED Requirements

### Requirement: Pantallas de administración protegidas
El sistema SHALL llevar al mapa a un conductor que intente abrir la lista o el editor de geocercas, el formulario de un vehículo, o la lista o el formulario de usuarios.

#### Scenario: Ruta directa
- **WHEN** un conductor abre `/vehicles/new`, `/vehicles/1/edit`, `/geofences`, `/geofences/new`, `/geofences/1/edit`, `/users`, `/users/new` o `/users/1/edit`
- **THEN** ve el mapa
