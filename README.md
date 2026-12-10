# OpenCode · UX/UI Multi-Agent Pipeline

Kit de configuración para trabajar con un equipo de agentes especializados en producto, UX, UI, frontend y QA mediante [OpenCode](https://opencode.ai/).

El sistema separa responsabilidades y entregables: planificación del producto, diseño de interfaz, revisión UX independiente, implementación frontend y validación QA. El agente `orchestrator` coordina el proceso y comprueba los artefactos que entregan los especialistas.

> **Importante:** este repositorio comparte una configuración de agentes y un script de apoyo. No incluye los modelos de IA ni garantiza que cualquier proveedor/modelo ejecute correctamente todas las delegaciones. El resultado depende de la versión de OpenCode, los modelos disponibles, sus capacidades de herramientas y la configuración local.

## Agentes incluidos

| Agente | Responsabilidad principal | Entregable habitual |
|---|---|---|
| `orchestrator` | Coordina etapas, delega y verifica entregables | Seguimiento del flujo y control de calidad |
| `ux-planner` | Convierte la idea en un brief accionable | `docs/product-brief.md` |
| `ui-designer` | Diseña el prototipo y define el sistema visual | `prototype/` y `docs/ui-design.md` |
| `ux-reviewer` | Revisa la experiencia de forma independiente en dos pases | `docs/ux-review.md` |
| `frontend-developer` | Implementa el diseño y aplica hallazgos UX | `index.html`, `styles.css`, `app.js` y `docs/implementation.md` |
| `qa-tester` | Valida criterios, interacción y errores | `docs/qa-report.md` |

## Skills incluidas

- `delegation-protocol`: contratos de delegación, informes y verificación.
- `ux-planning`: método para elaborar el brief de producto.
- `product-ui-design`: criterios de diseño de producto e implementación visual.
- `ux-usability-review`: método de revisión de usabilidad.

## Requisitos

1. **OpenCode CLI** instalado y disponible como `opencode` en el `PATH`.
2. **Ollama** instalado y en ejecución, con los modelos que hayas configurado disponibles localmente. La configuración incluida apunta a `http://localhost:11434/v1`.
3. Modelos con soporte adecuado para llamadas a herramientas; el agente `ux-reviewer` también necesita entrada de imágenes para interpretar capturas.
4. **Node.js y npm**, para que OpenCode pueda lanzar el servidor MCP de Playwright mediante `npx`.
5. **Python 3** y `curl`, utilizados por `pipeline.sh` para servir el proyecto localmente y comprobar el servidor.
6. **Bash**. El script está pensado principalmente para macOS y Linux; en Windows, utiliza WSL o un entorno Bash compatible.

Las versiones y nombres de modelos cambian. Comprueba los modelos instalados en tu Ollama antes de ejecutar el kit.

## Instalación

### 1. Descarga el repositorio

Clona el repositorio o descarga el ZIP desde GitHub y descomprímelo.

### 2. Prepara el proyecto donde trabajarás

Crea o utiliza una carpeta de proyecto. Por ejemplo:

```bash
mkdir mi-proyecto
```

### 3. Instala los agentes y la configuración en ese proyecto

Desde la carpeta del kit:

```bash
./setup-project.sh "/ruta/a/mi-proyecto"
```

El instalador copia `.opencode/` y `opencode.json` al proyecto. **No sobrescribe** una configuración OpenCode que ya exista: si encuentra `.opencode/`, `opencode.json` u `opencode.jsonc`, se detiene para que puedas integrar los archivos manualmente.

### 4. Revisa los modelos

La configuración de ejemplo utiliza estos identificadores de Ollama:

- `qwen3.8-64k`
- `qwen3-vl:30b`
- `inkling-2-mini:latest`

Están definidos en `opencode.json` y asignados en el encabezado de cada agente (`model:`). Son los identificadores de la configuración de origen; puede que no existan con esos nombres en otra instalación. Si utilizas otros modelos, actualiza tanto la definición del proveedor como el `model:` de los agentes correspondientes. No basta con cambiar solo uno de los dos lugares.

### 5. Ejecuta una comprobación previa

```bash
./pipeline.sh --dry-run "/ruta/a/mi-proyecto" "Una aplicación sencilla para gestionar notas"
```

El modo `--dry-run` muestra las llamadas previstas y comprueba los requisitos básicos, pero **no ejecuta agentes ni valida que los modelos funcionen**.

### 6. Ejecuta el flujo

```bash
./pipeline.sh "/ruta/a/mi-proyecto" "Una aplicación sencilla para gestionar notas"
```

El script inicia un servidor local en `127.0.0.1:4199` (puedes cambiarlo con `PORT=4200`) y ejecuta las etapas del flujo. Los registros se guardan en `.pipeline/` dentro del proyecto.

## Flujo de trabajo

El recorrido habitual es:

1. Brief de producto (`ux-planner`).
2. Prototipo y dirección visual (`ui-designer`).
3. Primera revisión UX del prototipo (`ux-reviewer`, pase 1).
4. Implementación frontend aplicando los hallazgos (`frontend-developer`).
5. Segunda revisión UX sobre la implementación (`ux-reviewer`, pase 2).
6. Corrección si quedan hallazgos abiertos.
7. Validación final (`qa-tester`).

Si QA devuelve `NO APTO`, el flujo contempla una ronda adicional de corrección y revalidación. Las correcciones y revisiones adicionales dependen de los hallazgos; no todas las ejecuciones recorren las mismas etapas condicionales.

## Qué comprueba el script y qué no

`pipeline.sh` comprueba que los archivos esperados existan y no estén vacíos al terminar cada etapa. También registra la salida de OpenCode y detiene el flujo cuando falta un entregable obligatorio.

Esto **no equivale a una verificación semántica automática** de la calidad del contenido ni garantiza que el agente haya cumplido todas las instrucciones. Revisa los informes y la evidencia generada. El script tampoco instala OpenCode, Ollama ni los modelos.

## Estructura

```text
.
├── .opencode/
│   ├── agents/
│   │   ├── orchestrator.md
│   │   ├── ux-planner.md
│   │   ├── ui-designer.md
│   │   ├── ux-reviewer.md
│   │   ├── frontend-developer.md
│   │   └── qa-tester.md
│   └── skills/
│       ├── delegation-protocol/SKILL.md
│       ├── ux-planning/SKILL.md
│       ├── product-ui-design/SKILL.md
│       └── ux-usability-review/SKILL.md
├── opencode.json
├── setup-project.sh
├── pipeline.sh
├── .gitignore
└── README.md
```

## MCP y servicios externos

La configuración activa Playwright MCP mediante `npx -y @playwright/mcp@latest`. La entrada de Figma MCP permanece desactivada (`disabled: true`); no es necesaria para el flujo descrito. Si la habilitas, necesitarás configurar el acceso correspondiente en tu entorno.

## Seguridad y privacidad

- No incluyas contraseñas, tokens, claves API, cookies ni archivos `.env` en el repositorio.
- Revisa los permisos y las herramientas que habilitas para cada agente antes de utilizar el kit en un proyecto importante.
- Los agentes pueden leer y escribir archivos del proyecto según sus permisos. Trabaja sobre una copia o utiliza control de versiones.
- El servidor local del script se enlaza a `127.0.0.1`, no a todas las interfaces de red.

## Estado y alcance

Este repositorio publica la configuración de agentes, skills y el script auxiliar. Los modelos son dependencias externas y la configuración incluida puede requerir adaptación al equipo de cada persona. No se distribuye una instalación autocontenida de OpenCode ni de Ollama.

## Licencia

No se ha incluido una licencia de reutilización. Antes de publicar, el autor debe elegir y añadir una licencia si desea conceder permisos explícitos para copiar, modificar y redistribuir este material. Sin licencia, la publicación pública en GitHub no concede automáticamente esos permisos.
