# repo-ready

Una [Agent Skill](https://agentskills.io) para **Claude Code, Cursor, GitHub Copilot, OpenAI Codex y Gemini CLI** que deja un proyecto listo para GitHub, de forma segura y bien hecha, ya sea **open source**, una **pieza de portfolio pública** o un **repo privado**.

[Read in English](README.md)

## Qué hace

Pídele a tu asistente de IA algo como *"quiero subir este proyecto a GitHub"*, *"quiero hacerlo open source"* o *"¿es seguro hacer público este repo?"* y la skill sigue siete fases:

1. **¿Qué tipo de repo?** Open source, portfolio o privado, y si el proyecto puede ir ahí: autoría, código de un empleo o cliente, tareas de clase, coautores, recursos de terceros, datos personales y riesgos de mal uso.
2. **Escaneo.** Ejecuta `scan.sh` sobre los archivos y todo el historial de git: claves de API y tokens, llaves privadas, archivos `.env`, bases de datos, emails personales en los commits, rutas personales, archivos grandes y restos.
3. **Limpieza.** Primero revocar las claves filtradas; luego `.gitignore`, dejar de rastrear archivos y reescribir el historial (empezar de cero o conservar los commits) con respaldo y verificación.
4. **Identidad de los commits.** Cambia tus commits al email `noreply` de GitHub y explica cómo trabajar con más de una cuenta.
5. **Los archivos correctos según el tipo.**

   | Open source | Portfolio | Privado |
   |---|---|---|
   | LICENSE, README para usuarios, CONTRIBUTING, SECURITY, plantillas de issues y PRs | README con capturas, demo en vivo, tecnologías y tu rol; sin licencia o "todos los derechos reservados" | README con los pasos de instalación para el equipo |

6. **Publicar.** Crea el repo o cambia su visibilidad con `gh`, solo cuando dices que sí.
7. **Qué sigue.** Good first issues y releases para open source; fijarlo en tu perfil, una demo en vivo y un post de LinkedIn para portfolio; CI y manejo de claves compartidas para un repo privado de equipo.

El asistente nunca hace push, reescribe historial, crea repos ni cambia la visibilidad sin preguntarte antes.

## Instalación

**Claude Code**, como plugin:

```
/plugin marketplace add JRP-07/repo-ready
/plugin install repo-ready@repo-ready
```

**Cualquier herramienta compatible**, con el instalador:

```bash
git clone https://github.com/JRP-07/repo-ready.git
cd repo-ready
./install.sh cursor copilot
```

| Herramienta | Nombre en `./install.sh` | Se instala para tu usuario en | Con `--project CARPETA` |
|---|---|---|---|
| Claude Code | `claude` | `~/.claude/skills/` | `.claude/skills/` |
| Cursor | `cursor` | `~/.cursor/skills/` | `.cursor/skills/` |
| GitHub Copilot (VS Code, CLI) | `copilot` | `~/.copilot/skills/` | `.github/skills/` |
| OpenAI Codex | `codex` | `~/.agents/skills/` | `.agents/skills/` |
| Gemini CLI | `gemini` | `~/.gemini/skills/` | `.gemini/skills/` |

Usa `./install.sh all` para todas, y `--project ruta/al/proyecto` para instalarla solo en un proyecto (sube esa carpeta al repo para compartirla con tu equipo). Para actualizar, haz `git pull` y vuelve a ejecutar el instalador.

La skill es una carpeta `SKILL.md` normal en formato [Agent Skills](https://agentskills.io), así que cualquier otra herramienta que lea ese formato puede usar `skills/repo-ready/` tal cual.

## Uso

**Requisitos:** `git` y `bash` (Linux, macOS, o Git Bash/WSL en Windows). La [CLI de GitHub](https://cli.github.com) (`gh`) es opcional: sin ella, el asistente te dice los pasos para hacerlo en github.com.

1. Abre tu herramienta de IA en la carpeta del proyecto que quieres publicar.
2. Pídelo con tus palabras, en español o en inglés. Por ejemplo:
   - *"Quiero subir este proyecto a GitHub como open source"*
   - *"¿Es seguro hacer público este repo?"*
   - *"Prepara esto para mi portafolio"*
   - *"Respalda esto en un repo privado"*
3. La skill se activa sola cuando la petición encaja. Para llamarla a propósito: `/repo-ready` en Claude Code (`/repo-ready:repo-ready` si la instalaste como plugin), o menciona "repo-ready" en Cursor, Copilot, Codex o Gemini CLI.
4. Responde sus preguntas (qué tipo de repo, quién escribió el código) y aprueba o rechaza cada paso. Al final te dice qué encontró y qué cambió.

**Desinstalar:** `/plugin uninstall repo-ready@repo-ready` en Claude Code, o borra la carpeta `repo-ready` de la carpeta de skills de tu herramienta (ver la tabla de arriba).

## El escáner por separado

`scan.sh` también funciona solo, sin ninguna herramienta de IA. Necesita `bash` y `git`, y usa además [gitleaks](https://github.com/gitleaks/gitleaks) si lo tienes instalado.

```bash
bash skills/repo-ready/scripts/scan.sh ruta/al/proyecto
```

Muestra los hallazgos con las claves ocultas y termina con código `1` cuando hay algo que corregir antes de subir, así que sirve en CI o en un hook de pre-push.

```
== Secrets in current files
config.py:4  hardcoded-credential  password = "supe…"

== Secrets in git history (all commits)
config.py (history, 1 commits, e.g. 2fa693a)  google-api-key  AIza…

== Commit emails
personal emails exposed in history: 1

== Summary
high: 4   warnings: 3
Do not publish until every high finding is fixed.
```

## Límites

El escáner usa patrones: puede no detectar claves con formatos raros y marcar texto inofensivo. Úsalo como primer filtro, no como garantía. Una clave que llegó a subirse hay que revocarla, aunque luego se borre del historial.

## Contribuir

Se agradecen nuevos patrones de detección, plantillas y traducciones. Mira [CONTRIBUTING.md](CONTRIBUTING.md).

## Licencia

[MIT](LICENSE)
