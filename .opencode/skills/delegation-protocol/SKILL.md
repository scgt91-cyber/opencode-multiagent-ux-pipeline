---
name: Delegation Protocol
description: Contrato de delegación y de informe entre orchestrator y los especialistas. Define qué lleva un encargo, qué devuelve un especialista, cómo se verifica un artefacto antes de relatarlo y qué está prohibido inventar.
---

# Delegation Protocol

## Cuándo usarla

Siempre que `orchestrator` vaya a llamar a la herramienta `subagent`, y siempre que un especialista prepare su respuesta al coordinador.

## 1. Contrato de delegación (lo que orchestrator envía)

El especialista **no ve la conversación**: solo recibe el `prompt`. Un encargo incompleto produce trabajo inventado. El prompt debe tener estos seis bloques, en este orden y en menos de 250 palabras:

1. **Objetivo** — una frase con verbo y objeto («producir el brief de X», «ajustar la cabecera de Y»).
2. **Contexto** — producto, usuario y etapa del flujo en la que está.
3. **Rutas reales** — archivos que debe leer, con ruta relativa exacta. Si no existen, dilo: «no hay código todavía».
4. **Restricciones** — qué no puede tocar, qué tecnología se conserva, qué decisiones están ya tomadas.
5. **Criterios de aceptación** — qué debe poder comprobarse al terminar, en Dado / Cuando / Entonces o en una lista de comprobaciones.
6. **Formato de entrega** — secciones exactas del informe y ruta del archivo que debe escribir, si le corresponde escribir alguno.

Reglas del encargo:

- **Una etapa por llamada.** No pidas brief y diseño en el mismo encargo.
- **Un solo especialista por llamada.** Si dos etapas son independientes, son dos llamadas.
- **Nombra el archivo de salida** cuando el especialista escriba: `docs/product-brief.md`, `docs/ui-design.md`, `docs/implementation.md`, `prototype/**`.
- **No pidas «lo que consideres»**: pide el entregable. La vaguedad es la causa número uno de informes vacíos.

## 2. Contrato de informe (lo que el especialista devuelve)

Todo informe tiene estas cinco secciones, en este orden, sin relleno:

1. **Entregable** — qué existe ahora, con ruta y número de líneas.
2. **Decisiones** — las 3–5 decisiones que tomó y por qué encajan con el brief.
3. **Evidencia** — ruta:línea de lo que creó o cambió; comprobaciones ejecutadas y su resultado.
4. **Límites** — qué no pudo comprobar (sin navegador, sin permisos, sin datos) y el error literal si una herramienta falló.
5. **Siguiente paso** — solo si el flujo lo necesita; nunca inicies la etapa siguiente por tu cuenta.

Prohibido: describir una acción como hecha sin ruta:línea, inventar líneas o números de sesión, y llamar «verificado» a lo que solo se leyó en el código.

## 3. Verificación antes de relatar (orchestrator)

Antes de presentar un informe al usuario:

1. **Comprueba el artefacto.** Lee la ruta que el especialista dice haber escrito. Si no existe o no contiene lo que afirma, el informe es falso: devuélvelo al mismo especialista con el error literal.
2. **Comprueba el formato.** Si faltan secciones del contrato, pide la corrección al mismo especialista (misma sesión) en vez de completarlo tú.
3. **Separa informe y valoración.** Presenta primero lo que dijo el especialista, después tu lectura crítica.
4. **No verificado es una respuesta válida.** Si no puedes comprobar algo, dilo; no lo rellenes.

## 4. Asincronía

La herramienta `subagent` devuelve un `sessionID` y el especialista sigue trabajando **en segundo plano**. Mientras corre:

- no hagas polling ni repitas la llamada;
- no dupliques su trabajo;
- espera el mensaje `<subagent>` de finalización.

Si necesitas corregirle, vuelve a llamar a `subagent` con el mismo `sessionID` y un encargo nuevo y acotado.

## 4.b Cadena de etapas y artefactos

El flujo no es una lista de agentes: es una cadena de archivos. Cada etapa consume el artefacto de la anterior y produce el suyo.

| # | Etapa | Entrada | Salida |
|---|---|---|---|
| 1 | `ux-planner` | prompt del usuario | `docs/product-brief.md` |
| 2 | `ui-designer` | brief | `prototype/index.html` + `styles.css` + `app.js`, `docs/ui-design.md` |
| 3 | `ux-reviewer` (pase 1) | prototipo en ejecución | `docs/ux-review.md` (pase 1) |
| 4 | `frontend-developer` | prototipo + `docs/ui-design.md` + `docs/ux-review.md` | `index.html`, `styles.css`, `app.js`, `docs/implementation.md` |
| 5 | `ux-reviewer` (pase 2) | implementación en ejecución | `docs/ux-review.md` (pase 2, clasifica el pase 1) |
| 6 | `frontend-developer` (corrección) | hallazgos Altos/Medios del pase 2 | código corregido + `docs/implementation.md` actualizado |
| 7 | `qa-tester` | todo lo anterior | `docs/qa-report.md` con `APTO` / `NO APTO` |
| 8 | `frontend-developer` (si `NO APTO`) | bloqueos del informe QA | código corregido + informe actualizado |

**Independencia de la revisión:** el encargo a `ux-reviewer` contiene el brief, el artefacto en ejecución y su informe previo; no contiene `docs/ui-design.md`, tokens ni la justificación visual del diseñador. El revisor evalúa la tarea, no la fidelidad a la especificación.

**Tope:** máximo 2 delegaciones por etapa a cada especialista y **dos rondas de corrección en total** (una de UX y, si hace falta, una de QA). Si el artefacto no aparece al segundo intento, para y reporta el bloqueo; re-delegar en bucle no arregla nada y quema minutos.

Reglas del bucle:

- **Máximo dos rondas de corrección en total**: paso 6 con su verificación y, si `qa-tester` da `NO APTO`, la ronda 2. Lo abierto se reporta al usuario con gravedad; no se itera indefinidamente.
- **Una etapa por delegación**, siempre con el artefacto de entrada nombrado en el encargo.
- **No hay `ui-implementer`** ni `ux-reviewer-live`: `frontend-developer` implementa y `ux-reviewer` revisa, también en vivo.
- Una etapa no empieza hasta que exista el artefacto que la alimenta; si falta, el coordinador lo pide al especialista anterior, no lo improvisa.

## 4.c Una sesión por etapa

El estado del proyecto son **los archivos**, no la conversación. Arranca cada etapa en una sesión nueva y pásale solo lo necesario: ruta del artefacto de entrada, criterios y formato.

Motivo observado en pruebas: con sesiones largas (200+ mensajes) el modelo de orquestación empieza a emitir llamadas a herramientas como texto (`<function=read>…`) y el flujo se detiene. Una sesión de 3–5 turnos por etapa evita esa degradación, baja el coste y hace el flujo reproducible desde CLI.

```bash
# etapa 1
opencode run --agent orchestrator "Etapa 1: brief de <producto>. Delega en ux-planner."
# etapa 2 (sesión nueva, mismo proyecto)
opencode run --agent orchestrator "Etapa 2: brief aprobado en docs/product-brief.md. Delega en ui-designer."
```

## 5. Anti-patrones (vistos en pruebas reales)

- Prompt sin rutas → el especialista inventa una estructura de carpetas.
- Permitir `edit *` en modo `ask` → la ejecución desatendida se queda esperando permiso para siempre.
- Especialista que intenta `require('fs')` o herramientas de sesión/worktree para escribir → solo puede usar la herramienta de edición; si se le niega, debe reportar el error.
- Coordinator que relata «éxito» sin leer el archivo → el fallo llega al usuario como si estuviera hecho.
