---
title: SDD & DDD — Índice del Dominio
tags:
  - dayora
  - sdd
  - ddd
  - dominio
---

# 📐 Módulo SDD & DDD (Spec-Driven & Domain-Driven Design)

Traduce [Especificacion_Planificador_Movil.md](../Especificacion_Planificador_Movil.md) en un modelo de dominio puro en Dart, sin dependencias de Flutter, Drift ni Supabase.

## Documentos del Módulo
- [bounded_contexts.md](bounded_contexts.md) — Contextos delimitados, fronteras y reglas de integración.
- [lenguaje_ubicuo.md](lenguaje_ubicuo.md) — Glosario estricto entre términos de negocio y símbolos de código.
- [agregados_y_reglas.md](agregados_y_reglas.md) — Agregados, Entidades, Value Objects e invariantes §8.
- [eventos_dominio.md](eventos_dominio.md) — Eventos de dominio publicados tras mutaciones.

## Regla SDD Anti-Scope-Creep
Quedan excluidos explícitamente: redes sociales, pagos, suscripciones, prescripción médica, GPS, generación con IA, API backend propia y sincronización en tiempo real multi-dispositivo.
