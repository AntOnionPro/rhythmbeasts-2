# rhythmbeasts-2

Juego desarrollado con [Godot](https://godotengine.org/) 4.7. El prototipo incluye el menú, la elección de peleador y escenario, los cuatro escenarios y combates contra la CPU con el Lobo.

## Requisitos

- Godot 4.7
- Git

## Abrir el proyecto

```bash
git clone https://github.com/AntOnionPro/rhythmbeasts-2.git
cd rhythmbeasts-2
godot --editor --path .
```

También puedes importar `project.godot` desde el administrador de proyectos de Godot.

## Estructura

- `art/`: originales editables de LibreSprite, no se exportan
- `assets/`: fuentes, música e imágenes
- `data/`: datos editables del juego, como los golpes
- `src/`: código y escenas, agrupados por función (ver [arquitectura](docs/arquitectura.md))
- `test/`: pruebas con GUT
- `tools/`: utilidades de desarrollo, no se exportan
- `addons/`: plugins de terceros

## Versionado de archivos

- Los archivos `.import` y `.uid` que genera Godot **sí** se versionan.
- La carpeta `.godot/` y los ejecutables exportados **no** se versionan. Los ejecutables se distribuirán en GitHub Releases.

## Contribuir

El trabajo se integra en `dev` y las versiones se publican en `main`. Consulta la [guía de contribución](CONTRIBUTING.md) para conocer el flujo de ramas, commits y releases.

## Recursos de terceros

- Fuente [Honk](https://fonts.google.com/specimen/Honk), con licencia [SIL Open Font License 1.1](assets/fonts/honk/OFL.txt).
