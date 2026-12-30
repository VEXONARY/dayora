---
title: Función — Onboarding e Inicio
tags:
  - dayora
  - functions
  - onboarding
rf_ids:
  - RF-16
  - RF-17
  - RF-20
---

# 👋 Módulo `onboarding` (Inicio y Bienvenida)

- **Carpeta de código:** `lib/features/onboarding/`
- **Pantallas:** `WelcomeScreen` (`/onboarding`)
- **Flujo:**
  1. Explica en 2–3 pasos el enfoque de Dayora (planificar desde la noche anterior, hábitos y widgets).
  2. Ofrece acción principal **"Continuar como invitado"** (sin crear cuenta).
  3. Ofrece acción secundaria **"Iniciar sesión"** (opcional, Supabase Auth).
  4. **Regla estricta de permisos:** No solicita permiso de notificaciones en onboarding; se pide contextualmente al crear el primer recordatorio.
- **Persistencia:** Bandera `hasCompletedOnboarding` en `SharedPreferences`.
