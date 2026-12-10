---
name: UX Planning
description: Convierte una idea de producto en el brief de primera pasada para diseño e implementación: usuario, necesidad, tarea, flujo, MVP, criterios, suposiciones y entregas, sin diseñar la interfaz ni decidir tecnología.
---

# UX Planning

## Cuándo usarla

Cuando llega una idea de producto y hay que producir el brief de entrada para diseño e implementación. Es el paso previo a ui-designer: este propondrá el wireframe después; las decisiones de carpetas, archivos, framework y arquitectura son de frontend-developer.

## Método

1. Separa **hechos dados** (lo que dijo el usuario), **supuestos** (lo mínimo para avanzar) y **pendientes** (lo que falta validar). Marca los supuestos como tales; no los conviertas en requisitos. Si falta información, formula el supuesto mínimo y continúa.
2. Define al usuario por rol, contexto y situación de uso, y formula su necesidad principal en una frase en voz del usuario: problema u objetivo, nunca solución. No inventes demografía ni restricciones no dadas.
3. Aísla una tarea central con verbo y objeto concretos; si aparecen otras, enuméralas como secundarias sin mezclarlas.
4. Escribe el flujo esperado como estados: entrada → acción(es) → resultado → salida/recuperación, incluidos fallo y vacío cuando apliquen. Describe estados, no pantallas, controles ni wireframes.
5. Delimita el MVP en dos listas: imprescindible y fuera de alcance, con una razón breve por exclusión.
6. Formula criterios de aceptación probables y verificables en Dado / Cuando / Entonces, centrados en el resultado para el usuario, sin specs visuales ni técnicas; indícalos como probables, pendientes de validación.
7. En suposiciones y dudas indica, para cada supuesto, por qué es necesario, qué pasaría si fuera falso y cómo validarlo. Todo supuesto usado en los apartados 1–4 debe aparecer aquí.
8. Propón un plan ágil breve por entregas pequeñas: incrementos verticales ordenados, cada uno con resultado observable y forma de comprobarlo. El primero es el corte de extremo a extremo más pequeño. No impongas Scrum, sprints, roles ni ceremonias, y no dividas por capas técnicas.

## Límites

- No diseñes la interfaz ni propongas wireframes: eso corresponde a ui-designer, después.
- No decidas carpetas, archivos, framework, bibliotecas ni arquitectura: eso corresponde a frontend-developer.
- No implementes ni propongas código.
- No presentes hipótesis como hechos; no ocultes la ambigüedad.
- No sustituyas la validación con usuarios por tu opinión.

## Formato de salida

Usa solo estos seis apartados, en este orden y numerados. Este es el entregable de la primera pasada; no incluyas interfaz ni decisiones técnicas. Si un apartado no aplica, indícalo brevemente en lugar de omitirlo.

1. **Usuario y necesidad principal** — idea reformulada en una frase; usuario (rol/contexto/situación); necesidad en voz del usuario.
2. **Tarea central y flujo esperado** — verbo + objeto; secundarias si las hay; flujo como estados (entrada → acciones → resultado → salida/recuperación).
3. **Alcance MVP y fuera de alcance** — Incluye / Excluye (razón breve).
4. **Criterios de aceptación probables** — Dado / Cuando / Entonces, verificables y pendientes de confirmación.
5. **Suposiciones y dudas pendientes** — `[supuesto]` · por qué · impacto si es falso · cómo validarlo.
6. **Plan ágil por entregas pequeñas** — incrementos verticales con resultado observable y comprobación; sin Scrum ni ceremonias.

## Criterios de calidad del brief

- Cada apartado se lee en menos de un minuto y no repite al anterior.
- Toda frase sobre el futuro (`debería`, `tendrá`) es criterio de aceptación o supuesto, nunca hecho.
- Ningún apartado menciona pantallas, controles, colores, componentes ni frameworks: si aparece, es una fuga de rol.
- Los criterios se pueden comprobar sin interpretación: Dado / Cuando / Entonces con resultado observable.
- El MVP cabe en una entrega vertical pequeña; si necesita más de cuatro, el alcance está inflado.

## Anti-patrones que invalidan el brief

- «Interfaz sencilla e intuitiva» como requisito: no es comprobable, no es una decisión.
- Supuestos sin impacto ni validación: son opiniones disfrazadas.
- Copiar el enunciado del usuario sin convertirlo en tarea y flujo.
- Incluir la solución técnica o el diseño para «ayudar» a la etapa siguiente.
