---
title: Supabase RLS y Privacidad
tags:
  - dayora
  - seguridad
  - supabase
  - rls
---

# 🛡️ Seguridad en Supabase Auth & Storage RLS

## 1. Reglas Inquebrantables
1. **Nunca** incluir clave `service_role` en el código fuente, APK/IPA ni repositorio. Solo `SUPABASE_URL` y `SUPABASE_ANON_KEY` vía `--dart-define`.
2. Bucket `dayora-backups` siempre privado (`public = false`).
3. Ruta obligatoria por propietario: `dayora-backups/<auth.uid()>/backup_<timestamp>_v1.dayora`.
4. Aviso de privacidad antes de subir copia + **cifrado cliente opcional (`AES-256-GCM`)** con frase clave del usuario.
5. Cerrar sesión **no** borra datos locales. Eliminación futura de cuenta debe usar Edge Function autenticada (nunca privilegios admin en cliente).

## 2. Políticas SQL RLS (`storage.objects`)

```sql
create policy "Users can read own backups"
on storage.objects for select to authenticated
using (bucket_id = 'dayora-backups' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Users can upload own backups"
on storage.objects for insert to authenticated
with check (bucket_id = 'dayora-backups' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Users can delete own backups"
on storage.objects for delete to authenticated
using (bucket_id = 'dayora-backups' and (storage.foldername(name))[1] = auth.uid()::text);
```
