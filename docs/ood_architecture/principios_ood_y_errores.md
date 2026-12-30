---
title: Principios OOD y Manejo de Errores
tags:
  - dayora
  - ood
  - solid
  - result
---

# 🧩 Principios OOD y Manejo Explícito de Errores

## 1. Principios Aplicados
- **DIP (Dependency Inversion):** Repositorios declarados como `abstract interface class` en `features/<mod>/domain/` e implementados en `data/`.
- **ISP (Interface Segregation):** Los módulos de lectura (`stats`, `home_widgets`) dependen de interfaces de consulta específicas, no de repositorios completos de escritura ni de `Supabase`.
- **Inmutabilidad:** Entidades y *Value Objects* con campos `final`, constructores `const` y `copyWith`.

## 2. Patrón `Result<T, AppFailure>` (Dart 3 `sealed class`)

```dart
sealed class Result<T, E extends AppFailure> {
  const Result();
}

final class Success<T, E extends AppFailure> extends Result<T, E> {
  const Success(this.value);
  final T value;
}

final class FailureResult<T, E extends AppFailure> extends Result<T, E> {
  const FailureResult(this.failure);
  final E failure;
}
```

## 3. Jerarquía `AppFailure`
- `ValidationFailure` — Datos inválidos, título vacío, backup corrupto o versión incompatible.
- `NotFoundFailure` — Entidad inexistente (ej. tarea borrada antes de tocar un widget).
- `ConflictFailure` — Aplicación repetida de rutina sin confirmación o acción duplicada.
- `PermissionFailure` — Permiso de notificación o alarma exacta denegado.
- `StorageFailure` — Fallo de lectura/escritura SQLite o archivo local.
- `NetworkFailure` / `AuthFailure` — Exclusivos del respaldo remoto opcional en Supabase.

## 4. Domain Services Puros
- `StreakCalculator` (`habits/domain`)
- `TimeConflictDetector` (`tasks/domain`)
- `DailyProgressCalculator` (`stats/domain`)
- `NotificationIdGenerator` (`reminders/domain`)
