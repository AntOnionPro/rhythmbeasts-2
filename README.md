# rhythmbeasts-2

Juego desarrollado con [Godot](https://godotengine.org/) 4.7. El proyecto está en su etapa inicial: por ahora contiene la configuración base, sin escenas ni scripts.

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

## Versionado de archivos

- Los archivos `.import` y `.uid` que genera Godot **sí** se versionan.
- La carpeta `.godot/` y los ejecutables exportados **no** se versionan. Los ejecutables se distribuirán en GitHub Releases.

## Contribuir

El trabajo se integra en `dev` y las versiones se publican en `main`. Consulta la [guía de contribución](CONTRIBUTING.md) para conocer el flujo de ramas, commits y releases.
