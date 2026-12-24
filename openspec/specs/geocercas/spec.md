# geocercas Specification

## Purpose

Definir zonas dibujadas en el mapa para que el servidor avise cuando un vehículo entra o sale de ellas.

## Requirements

### Requirement: Lista de geocercas
El sistema SHALL listar todas las geocercas con su nombre y con qué avisa cada una: al entrar, al salir, ambas o ninguna.

#### Scenario: Avisos de una geocerca
- **WHEN** una geocerca activa avisa al entrar pero no al salir
- **THEN** la lista muestra "Avisa al entrar"

#### Scenario: Geocerca desactivada
- **WHEN** una geocerca está desactivada
- **THEN** la lista muestra "Desactivada" en lugar de sus avisos

### Requirement: Dibujar el borde
El sistema SHALL permitir dibujar la geocerca tocando sus esquinas en orden sobre el mapa, quitar una esquina tocándola, quitar la última y borrar todo el dibujo. SHALL exigir al menos 3 esquinas para continuar.

#### Scenario: Pocas esquinas
- **WHEN** el dibujo tiene 2 esquinas
- **THEN** "Continuar" está deshabilitado

#### Scenario: Quitar una esquina
- **WHEN** el dibujo tiene 4 esquinas y se toca la segunda
- **THEN** quedan las otras 3, en el mismo orden

### Requirement: Crear una geocerca
El sistema SHALL pedir un nombre de 1 a 100 caracteres y permitir elegir si avisa al entrar y al salir. Los dos avisos SHALL venir activados.

#### Scenario: Geocerca nueva
- **WHEN** se dibujan 3 esquinas, se escribe "Bodega" y se toca "Guardar"
- **THEN** "Bodega" aparece en la lista con "Avisa al entrar y al salir" y se dibuja en el mapa

#### Scenario: Borde que se cruza
- **WHEN** el servidor rechaza el dibujo porque sus lados se cruzan
- **THEN** se muestra "Corrige el dibujo:" seguido del motivo, el dibujo se conserva al cerrar el formulario para corregirlo, y el nombre escrito se pierde

### Requirement: Forma enviada al servidor
El sistema SHALL enviar el borde como un polígono GeoJSON, con cada punto como [longitud, latitud] y el último punto igual al primero.

#### Scenario: Triángulo
- **WHEN** se guarda una geocerca con 3 esquinas
- **THEN** el servidor recibe un anillo de 4 puntos cuyo primero y último son iguales

### Requirement: Editar una geocerca
El sistema SHALL permitir cambiar el borde, el nombre y los avisos de una geocerca. SHALL conservar sus zonas interiores excluidas, aunque la app no permita dibujarlas, y si está activa o no.

#### Scenario: Geocerca con un hueco
- **WHEN** se cambia el nombre de una geocerca que tiene una zona interior excluida
- **THEN** el servidor recibe el nombre nuevo y la misma zona interior

### Requirement: Desactivar y reactivar
El sistema SHALL permitir desactivar una geocerca, tras confirmar, y reactivarla sin confirmar. Las geocercas no se pueden borrar.

#### Scenario: Reactivar
- **WHEN** se toca "Reactivar" en una geocerca desactivada
- **THEN** vuelve a mostrar sus avisos en la lista y a dibujarse en el mapa
