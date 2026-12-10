---
name: UX Usability Review
description: Review a screen or flow from the user's task perspective, using observed evidence and usability heuristics without inventing findings. Use for UX reviews and second-pass validation.
---

# UX Usability Review

## Review procedure

1. Define the user's task, starting point, expected result, and constraints from the brief. For a second pass, list the prior requirements to verify.
2. Observe or operate the real interface when a browser, preview, or screenshot is available. For a live review, follow the task through action, feedback, result, and recovery. A screenshot proves only what is visible in it.
3. Use usability heuristics as diagnostic questions, not as a checklist to fill: visibility of system status; match with the user's world; user control and escape; consistency; error prevention and recovery; recognition over recall; efficiency; simplicity; helpful error states; and relevant help.
4. Report only evidenced friction that affects the task. State the evidence, user impact, and one concrete recommendation. Distinguish observation from inference and unknowns.
5. Use source code to explain behavior or confirm semantics; code inspection alone does not prove that a user flow succeeds or fails.
6. In follow-up reviews, classify each prior requirement as fixed, partial, unfixed, or unverified and note relevant regressions.

## Guardrails

- Do not invent interactions, content, defects, lines, or standards violations. A missing behavior must be checked in the whole relevant scope or left unverified.
- Separate functional barriers, usability friction, accessibility barriers, and aesthetic preference. Respect the user's visual brief.
- Do not infer inaccessibility from a `div` alone or prescribe isolated ARIA attributes without identifying the actual barrier.
- Do not claim a browser action was performed unless it was actually performed. Tool failure is a review limitation, not a product defect.
- Prioritize by task impact. Do not force a fixed number of findings; report no actionable finding when evidence supports that conclusion.

## Evidencia mínima por hallazgo

- Qué intentaba hacer la persona y en qué paso se rompe o cuesta.
- Observación concreta: viewport y estado (o `ruta:línea` literal si es código), o paso de interacción con su resultado.
- Consecuencia para la tarea y gravedad (Alta = bloqueo demostrado; Media = fricción; Baja = pulido).
- Una recomendación concreta, sin pedir algo que tu propia evidencia demuestra que ya existe.

## Contraste (cómo evitar el «no verificable» eterno)

1. Lee los colores computados de texto y fondo (navegador o `styles.css` + tokens).
2. Convierte cada canal a sRGB lineal y calcula `L = 0.2126R + 0.7152G + 0.0722B`.
3. Relación = `(Lclaro + 0.05) / (Loscuro + 0.05)`. Umbral: 4.5:1 texto normal, 3:1 texto grande (≥ 24 px o ≥ 18.66 px en negrita) y elementos de interfaz.
4. Cita el par, el tamaño y el número. Si no puedes ejecutar el cálculo, escribe «no verificado» y di por qué.

## Priorización

- Un máximo de cinco hallazgos accionables por pase; agrupa los síntomas que comparten causa.
- Si la pantalla funciona bien, dilo y no rellenes secciones.
- En el segundo pase, clasifica cada requisito anterior (corregido / parcial / sin corregir / no verificable) y señala regresiones.

## Source reviewed

Adapted from the evaluation method in [usability-heuristics](https://www.skills.sh/rolemodel/skills/usability-heuristics) and the evidence-first, read-only review approach in [design-review](https://www.skills.sh/site/craftwork.design/design-review). The skill is tailored for task-based UX reviews and does not reproduce either source verbatim.
