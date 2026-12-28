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
| **Export** | Que el juego se exporte para Linux y Windows, y que la versión de Linux arranque |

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
.github/scripts/export-game.sh
```

Los checks fallan si Godot muestra algún error, aunque termine correctamente. Las pruebas van en `test/`, en archivos `test_*.gd` que extienden `GutTest`.

## Releases

Las versiones siguen [SemVer](https://semver.org/lang/es/). Para publicar, por ejemplo, la `0.1.0`:

1. En una rama de trabajo, cambia `config/version` a `0.1.0` en `project.godot` y mergéala a `dev`. Si ya tiene ese valor, omite este paso.
2. Abre un pull request de `dev` a `main` con el título `chore(release): v0.1.0`.
3. Usa **Create a merge commit**, nunca squash, para que las ramas no diverjan.
4. Crea y sube el tag sobre `main`:

   ```bash
   git switch main
   git pull
   git tag v0.1.0
   git push origin v0.1.0
   ```

Las versiones de prueba usan `X.Y.Z-alpha.N`, por ejemplo `0.1.0-alpha.1`, y se publican como pre-release. También se admiten `beta` y `rc`.

Cada release tiene un nombre código, en `config/codename` de `project.godot`. Cámbialo junto con la versión: aparece en el título de la release, por ejemplo "Alpha 1: Pineapple". Si cambian los números `X.Y.Z`, actualiza también `file_version` y `product_version` en `export_presets.cfg`.

El workflow **Release** comprueba que el tag esté en `main` y coincida con `config/version`, repite los checks, exporta el juego y publica la release con un `.zip` para Windows, otro para Linux y sus sumas SHA-256. Si algo falla, no publica nada.

No crees la release a mano: la crea el workflow.

Los tags `v*` no se pueden borrar ni mover. Si el workflow falla por un problema temporal, vuelve a ejecutarlo desde **Actions**. Si hay que corregir código, publica una versión nueva, como `v0.1.1`.

El ejecutable de Windows no está firmado, así que SmartScreen puede mostrar un aviso al abrirlo.

## Correcciones urgentes

1. Crea la rama `fix/...` desde `main` y abre un pull request hacia `main`.
2. Para publicarla, aumenta `config/version` en esa misma rama y crea el tag tras el merge, como en cualquier release.
3. Después, abre otro de `main` a `dev` con el título `chore: sincronizar main en dev` y usa **Create a merge commit**.

## Reglas del repositorio

Las reglas de `dev`, `main` y los tags de versión están en `.github/rulesets/`. GitHub no las aplica desde ahí: tras modificarlas, hay que actualizarlas en **Settings → Rules → Rulesets**.
