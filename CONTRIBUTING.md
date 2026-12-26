# Guía de contribución

## Ramas

- `dev`: rama por defecto, donde se integra el trabajo.
- `main`: solo contiene versiones publicadas.
- Ramas de trabajo: una por issue, creada desde `dev`, con el formato `tipo/issue-descripcion`. Ej: `feat/12-calibracion-audio`.

`dev` y `main` no se pueden borrar, no admiten push forzado y solo cambian mediante pull request.

## Flujo de trabajo

1. Crea un [issue](https://github.com/AntOnionPro/rhythmbeasts-2/issues/new/choose).
2. Crea su rama desde `dev`:

   ```bash
   git switch dev
   git pull
   git switch -c feat/12-calibracion-audio
   ```

   También puedes usar **Create a branch** en el panel **Development** del issue. Comprueba que la rama de origen sea `dev`.
3. Sube la rama y abre un pull request hacia `dev`. Incluye `Closes #12` en la descripción para cerrar el issue al mergear.
4. Cuando pasen todos los checks, usa **Squash and merge**.
5. Borra la rama de trabajo.

Por ahora no se exige aprobación. Cuando haya más colaboradores, se requerirá al menos una.

## Conventional Commits

Los commits y el título del pull request siguen [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/):

```text
tipo(alcance opcional): descripción
```

| Tipo | Uso |
|---|---|
| `feat` | Nueva funcionalidad |
| `fix` | Corrección de error |
| `refactor` | Cambio interno sin modificar el comportamiento |
| `perf` | Mejora de rendimiento |
| `test` | Pruebas |
| `ci` | GitHub Actions, exportación y releases |
| `docs` | Documentación |
| `chore` | Mantenimiento |
| `build` | Dependencias o sistema de compilación |
| `style` | Formato del código |
| `revert` | Reversión de un commit |

El tipo y el alcance van en minúsculas. Un `!` antes de los dos puntos indica un cambio incompatible, por ejemplo `feat(save)!: cambiar el formato de guardado`.

`git revert` genera un mensaje con otro formato: cámbialo a `revert: descripción`.

## Checks de cada pull request

| Check | Qué valida |
|---|---|
| **Conventional Commits** | Título del pull request y commits |
| **Lint** | Estilo y formato de GDScript |
| **Project** | Que el proyecto se importe y carguen sus scripts, escenas y recursos |
| **Tests** | Pruebas de `test/` con [GUT](https://github.com/bitwes/Gut) |
| **Export** | Que el juego se exporte para Linux y arranque |

Para ejecutarlos en local necesitas Godot 4.7.1 como `godot` en el `PATH`, y `gdtoolkit`:

```bash
python3 -m venv .venv
.venv/bin/pip install gdtoolkit==4.8.0

# Lint (gdformat sin --check corrige el formato)
.venv/bin/gdlint .
.venv/bin/gdformat --check .

# Project
.github/scripts/run-godot.sh --path . --import
.github/scripts/run-godot.sh --path . --script res://tools/validate_project.gd

# Tests
.github/scripts/run-godot.sh --path . --script res://addons/gut/gut_cmdln.gd -gexit

# Export (requiere las plantillas de exportación instaladas desde el editor)
mkdir -p build/linux
.github/scripts/run-godot.sh --path . --export-release Linux build/linux/rhythmbeasts-2.x86_64
```

Los checks fallan si Godot muestra algún error, aunque termine correctamente. Las pruebas van en `test/`, en archivos `test_*.gd` que extienden `GutTest`.

## Releases

1. Abre un pull request de `dev` a `main` con el título `chore(release): v0.1.0`.
2. Usa **Create a merge commit**, nunca squash, para que las ramas no diverjan.
3. Crea el tag `v0.1.0` y la release sobre `main`.

Las versiones siguen [SemVer](https://semver.org/lang/es/).

## Correcciones urgentes

1. Crea la rama `fix/...` desde `main` y abre un pull request hacia `main`.
2. Después, abre otro de `main` a `dev` con el título `chore: sincronizar main en dev` y usa **Create a merge commit**.

## Reglas del repositorio

Las reglas de `dev` y `main` están en `.github/rulesets/`. GitHub no las aplica desde ahí: tras modificarlas, hay que actualizarlas en **Settings → Rules → Rulesets**.
