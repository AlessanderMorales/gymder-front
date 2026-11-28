# Its Gymtastic — Traspaso del front en Flutter (v1)

Documento para quien continúe el trabajo. Última actualización: 28/11/2026.

## Contexto

- **Qué es:** app móvil tipo "Tinder de coaches". Los estudiantes deslizan tarjetas de coaches, ven perfiles y planes, y contactan. Los coaches arman su perfil, publican planes y aceptan interesados. Se financia con publicidad.
- **Especificación completa:** `design/PROMPT.md`.
- **Referencia visual:** `design/prototipo/index.html` (prototipo web navegable, ábrelo en el navegador) y `design/claude-design/` (pantallas del lienzo de diseño).
- **Fuera de alcance en v1:** rutinas, alimentación, seguimiento, calendario, evaluaciones y pagos dentro de la app. No agregar pantallas ni botones de eso.

## Estado actual

> **Importante:** este código se escribió **sin poder compilarlo** (no había Flutter SDK en el entorno). Lo primero es correr `flutter analyze` y corregir lo que salga.

Hecho en `lib/` (todo con datos mock y en español):

| Área | Pantallas |
|---|---|
| Acceso | Bienvenida, Iniciar sesión (validación, error, carga), Recuperar contraseña, Registro en 3 pasos (rol, cuenta con fuerza de contraseña, código de 6 dígitos con reenvío a 30 s) |
| Onboarding | Estudiante (4 pasos, el último se puede saltar) y Coach (5 pasos, mínimo 3 fotos para publicar) |
| Estudiante | Descubrir (swipe + anuncio cada 7 coaches), Filtros, Perfil del coach, Detalle del plan, Favoritos (Me interesa / Match / Pasados), Mensajes, Chat, ¡Es un match!, Perfil y ajustes |
| Coach | Panel (métricas 7/30/90 días, gráfica, visibilidad), Interesados (aceptar / ahora no, hoja de perfil), Mensajes con respuestas rápidas editables, Mi perfil (editor, galería reordenable, planes CRUD con máximo 5 activos, verificación) y Formulario de plan |

Demo de login: un correo que empiece con `coach` entra como coach; la contraseña `error` muestra el error de credenciales.

## Cómo correrlo

```bash
flutter pub get
flutter analyze       # corregir errores primero
flutter run
```

El repo original no traía carpeta `lib/`. Si faltan plataformas (web, etc.), ejecutar `flutter create .` en la raíz: no pisa `lib/`.

## Estructura

```
lib/
  main.dart                 App, tema y RootGate (elige app según rol)
  navigation.dart           push() y enterApp()
  theme/app_theme.dart      Paleta (navy, lima, cian…) y ThemeData
  data/
    models.dart             CoachProfile, Plan, Review, Ad, AdImpression, Message, StudentPrefs, Filtros…
    mock_data.dart          20 coaches, planes, 8 interesados, 3 anuncios (uno es house ad)
    repository.dart         Interfaz GymRepository + MockGymRepository + cálculo de compatibilidad
  state/app_state.dart      Estado global (ChangeNotifier) expuesto con AppScope (InheritedNotifier)
  widgets/                  Componentes reutilizables: botones, chips, Segmented, Tag, PhotoPlaceholder, BottomTabs…
  screens/auth | onboarding | student | coach
```

## Reglas de negocio implementadas (dónde están)

- **Publicidad** (`AppState.swipe`, `cerrarAnuncio`): 1 anuncio cada 7 tarjetas de coach vistas; nunca el primero ni dos seguidos. Se descarta deslizando a cualquier lado, "Omitir" aparece a los 3 s y los botones se reemplazan por "Continuar". Se registran impresión, clic, omitido y segundos vistos en `AdImpression`. El flag `adFree` existe para el futuro plan sin anuncios.
- **Compatibilidad** (`calcularCompatibilidad` en `repository.dart`): objetivos 40%, distancia/modalidad 25%, presupuesto 20%, calificación 10%, actividad 5%. El feed se ordena por este puntaje.
- **Límites gratis:** 1 Super interés por día y 1 Deshacer por sesión.
- **Match:** simulado. En el mock, los coaches `c2` y `c7` aceptan al instante para mostrar la pantalla de match.
- **Chat:** solo se habilita con match o si el coach tiene mensajes abiertos.

## Pendientes (en orden sugerido)

1. **Compilar y corregir** (`flutter analyze`, `flutter run`) y probar los flujos en un teléfono.
2. **Fuente Inter:** el tema usa `fontFamily: 'Inter'`, pero no está incluida. Agregar los `.ttf` en `assets/fonts/` y declararlos en `pubspec.yaml`, o usar el paquete `google_fonts`.
3. **Backend:** crear otra implementación de `GymRepository` (API real) y cambiarla en `main.dart`. Las vistas no tocan los datos directamente.
4. **Persistencia de sesión:** hoy se pierde al cerrar la app (usar `shared_preferences` o similar).
5. **Imágenes reales:** reemplazar `PhotoPlaceholder` por fotos con precarga de las 3 siguientes tarjetas.
6. **Red publicitaria:** conectar el slot de anuncios a AdMob (formato nativo) o al servidor propio de campañas.
7. **Estados que faltan:** sin conexión en Descubrir (falta detectar la conectividad), notificaciones push y Google/Apple Sign-In reales.
8. **Pruebas:** no hay carpeta `test/`. Sugerido: pruebas de `AppState` (anuncio cada 7, límites, deshacer) y de `calcularCompatibilidad`.
9. **Lienzo de diseño:** en Claude Design faltan las pantallas del coach. El prototipo HTML sí las tiene.

## Paleta

| Uso | Hex |
|---|---|
| Navy (texto, oscuros) | `#0B1F3A` |
| Lima (CTA, activo) — siempre con texto navy | `#B6F23A` |
| Cian (foco, super interés) | `#22D3EE` |
| Gris claro (bordes, chips) | `#E5E9F0` |
| Gris azulado (texto secundario) | `#5B6B82` |
| Error | `#D64545` |
