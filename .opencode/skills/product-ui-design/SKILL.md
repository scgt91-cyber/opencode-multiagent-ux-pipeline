---
name: Product UI Design
description: Design or improve interface screens and components with a deliberate style, strong hierarchy, and implementation-ready decisions. Use for UI design and frontend implementation tasks.
---

# Product UI Design

## Workflow

1. Read the user brief and identify the audience, core task, product context, platform, and explicit visual direction.
2. Inspect the actual screen, components, tokens, and project guidance. Existing project decisions take precedence unless the user asks for a change.
3. Choose one visual direction that fits this product and brief. Do not default to cards, gradients, glass effects, shadows, oversized radii, or any single style. Different briefs should lead to visibly different design decisions.
4. Translate that direction into a coherent hierarchy, layout, type, color, spacing, component, and interaction-state plan. Keep each choice tied to product needs.
5. Make the smallest complete changes in the requested real files. Do not move or rebuild unrelated components. Preserve content and behavior outside the requested scope.
6. Inspect the final result in a real preview when available. If not available, say what was checked in code and what remains visually unverified.

## Craft checks

- Can a person identify the primary content and next action quickly?
- Do typography, spacing, alignment, density, and contrast support the intended task?
- Are component states coherent: resting, hover where relevant, focus-visible, pressed, disabled, and empty/loading/error when applicable?
- Does the responsive layout adapt structure where necessary instead of merely shrinking text?
- Are controls semantic, named, keyboard-operable, and sized for their target platform?
- Are there generic decorations or duplicated content that can be removed?

Use the existing design system. Do not claim WCAG compliance without appropriate verification. A reference from another project is inspiration for craft only, never a reason to copy its palette, dimensions, effects, or component pattern.

## Entregables y handoff

- **Prototipo ejecutable:** `prototype/index.html` + `prototype/styles.css` + `prototype/app.js`. Se abre en el navegador sin build ni servidor.
- **Sistema visual:** `design-system/design-tokens.json` (válido, por roles semánticos) y `design-system/README.md`, solo cuando exista una dirección aprobada.
- **Informe:** `docs/ui-design.md` con dirección visual en una frase, tabla de tokens, estados implementados y `ruta:línea`.
- **Nunca** toques el código de producción: `frontend-developer` materializa tu prototipo.

## Anti-patrones que invalidan el diseño

- Reutilizar la misma composición para briefs distintos (todo se convierte en dashboard con tarjetas).
- Adornos sin función: degradados decorativos, sombras múltiples, radios grandes, iconos de librería como única personalidad.
- Texto de relleno (`Lorem ipsum`, «Título de la tarjeta», métricas inventadas).
- Estados ausentes: sin foco visible, sin vacío, sin error, sin deshabilitado cuando aplica.
- Declarar «verificado» o «accesible» sin haber observado el resultado.

## Source reviewed

Adapted from the workflow and anti-generic design guidance in [frontend-design](https://www.skills.sh/nexu-io/open-design/frontend-design). This skill is tailored for this user's OpenCode UI designer; it does not reproduce the source verbatim.
