# Piedras de Toledo — Vascos & Azután

Aplicación móvil **Flutter (Android, 100 % offline)** creada como guía arqueológica de campo para **Ciudad de Vascos** (Navalmoralejo), el **Dolmen de Azután**, el **pueblo de Azután** y el contexto rupestre de **Sevilleja de la Jara** (comarca de La Jara, Toledo).

Toda la información histórica, cronológica y documental procede del cuaderno de NotebookLM **`yacimientos-toledo`** (20 fuentes académicas, fichas patrimoniales oficiales y guías culturales).

---

## Características principales

- **100 % offline en campo:** textos, imágenes, fuentes tipográficas, **18 audioguías MP3**, **3 capas de mapas MBTiles** y rutas GeoJSON empaquetados dentro del APK.
- **Identidad visual «Piedra y Tierra»:** modo claro de alto contraste optimizado para lectura a pleno sol (`Playfair Display` + `Plus Jakarta Sans` locales).
- **Audioguía in situ (35:16 min):** 18 píldoras cortas (`1:38–2:24 min`) sintetizadas con **Edge TTS** (`es-ES-AlvaroNeural` y `es-ES-ElviraNeural`, normalizadas a `-16 LUFS` mono `64 kbps`), reproducción en segundo plano (`just_audio` + `audio_service`), controles en pantalla bloqueada, velocidad `0.75x–1.5x`, salto `±15 s`, auto-avance, mini-reproductor flotante y transcripción completa con ajuste `A-/A+`.
- **Mapas offline con 3 capas (`z10–z16`):**
  - **Calles** (`CARTO Voyager / OpenStreetMap`, `1,39 MB`)
  - **Topográfico** (`OpenTopoMap`, `3,13 MB`)
  - **Satélite** (`Esri World Imagery`, `3,36 MB`)
  - Incluye ruta real por carretera (`11,5 km`, OSRM), sendero orientativo interior de Ciudad de Vascos (`1,6 km`), ubicación GPS en tiempo real y atribución dinámica.
- **Botón «Cómo llegar» gratuito a Google Maps nativo:** abre `google.navigation:q=lat,lng&mode=d` sin API key ni facturación (con fallback a URL de Google Maps, `geo:` y copia de coordenadas).
- **Fotografías reales + recreaciones IA etiquetadas:** 7 fotos de Wikimedia Commons (CC BY-SA 4.0 / CC BY 2.0) y 4 recreaciones históricas generadas con IA, siempre distinguidas mediante `MediaKindBadge` y atribuidas en Créditos.
- **Línea temporal interactiva:** 15 hitos del Pleistoceno Medio a 2008 filtrables por sitio, con acceso directo a cada ficha y audioguía.

---

## Estructura del repositorio

```text
.
├── documentos/
│   ├── planes/plan-impl-mobile.md   # Plan de implementación detallado
│   └── prompts/uno.txt              # Especificación inicial
├── src/mobile/                      # Proyecto Flutter (Android)
│   ├── assets/
│   │   ├── audio/                   # 18 MP3 normalizados
│   │   ├── data/                    # sites, tracks, timeline, credits + routes/*.geojson
│   │   ├── fonts/                   # Playfair Display & Plus Jakarta Sans (TTF)
│   │   ├── images/                  # WebP reales y recreaciones IA
│   │   └── maps/                    # 3 paquetes MBTiles offline (z10–z16)
│   ├── lib/
│   │   ├── core/                    # theme, router, utils (external_navigation), widgets
│   │   └── features/                # sites, map, audio, timeline, credits
│   └── test/                        # Unit tests y widget tests
└── tools/
    ├── audio_pipeline/              # Guiones .txt, tracks_meta.json, generate_audio.py
    ├── media_staging/               # Scripts de descarga Wikimedia, WebP y MBTiles
    ├── apk_share/                   # Utilidad local HTTP para instalación por Wi-Fi
    └── validate_assets.py           # Validador de integridad referencial y tamaños
```

---

## Requisitos y compilación

- **Flutter** `3.50.x` (`stable`) / **Dart** `3.14.x`
- **Android SDK** (`API 36/37`) y **JDK**

```powershell
cd src/mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

Los APKs resultantes se generan en `src/mobile/build/app/outputs/flutter-apk/` (`arm64-v8a` recomendado para móviles Android actuales).

### Regenerar recursos offline (opcional)

```powershell
python tools/audio_pipeline/generate_audio.py
python tools/media_staging/build_maps.py
python tools/media_staging/build_extra_maps.py
python tools/validate_assets.py
```

---

## Notas importantes de visita y rigor documental

- **Ciudad de Vascos:** finca privada «Las Cucañas». Abre únicamente los **sábados por la mañana del 16 de mayo al 31 de enero**; acceso por pista no apta para autobuses.
- **Dolmen de Azután:** pegado a la `CM-4100`, **sin señalización ni zona de aparcamiento acondicionada**.
- **Ídolo de El Barreiro (Sevilleja de la Jara):** el texto de *Alcalibe* no publica lat/lon numéricas del panel; el marcador apunta al núcleo de Sevilleja de la Jara con aviso explícito de ubicación aproximada.
- Las discrepancias detectadas entre fuentes (fechas `1931/1932`, diámetro del túmulo, estado de conservación, etc.) se muestran de forma transparente dentro de cada ficha.
