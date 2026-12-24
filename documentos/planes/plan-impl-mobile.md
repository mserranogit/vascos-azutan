# Plan de Implementación — App Móvil «Piedras de Toledo» (Flutter / Android)

> **Ubicación del plan:** `documentos/planes/plan-impl-mobile.md`  
> **Directorio de código de la app:** `src/mobile`  
> **Fuente de verdad histórica y arqueológica:** Cuaderno NotebookLM `yacimientos-toledo` (`5c72dcb8-d868-40c3-8427-524501602906`, 20 fuentes)  
> **Estado:** Implementación completada (Fases 0–6 + mejoras extra: 3 capas MBTiles offline, botón «Cómo llegar» a Google Maps nativo, icono propio y GitHub Release `v1.0.0`)

---

## 1. Resumen Ejecutivo y Decisiones Confirmadas

Todas las decisiones de producto, alcance, diseño y arquitectura se han definido explícitamente con el usuario antes de redactar este plan:

| Dimensión | Decisión confirmada |
|---|---|
| **Nombre de la app** | **«Piedras de Toledo»** |
| **Plataforma y distribución** | **Solo Android** (APK instalable directamente para uso personal / excursión) |
| **Sitios principales** | **Ciudad de Vascos** (Navalmoralejo) y **Dolmen de Azután** (Azután) |
| **Sección extra («Más patrimonio»)** | **Pueblo de Azután** (parada/visita) + **Ídolo de arte rupestre de Sevilleja de la Jara** (ficha + marcador regional en el mapa con enlace externo «Cómo llegar») |
| **Conectividad** | **100 % offline**: textos, fotos, audios, fuentes tipográficas y mapas/tracks preempaquetados en el APK |
| **Idioma** | **Solo español** |
| **Generación de audios** | Guiones curados desde `yacimientos-toledo` + síntesis neuronal **Edge TTS** (gratuita, sin API key), empaquetados como MP3/M4A |
| **Tono y formato de audio** | Divulgativo riguroso tipo documental/museo; **píldoras cortas de 2–4 min** + **transcripción completa legible en pantalla** |
| **Reproductor in situ** | Avanzado: segundo plano (pantalla bloqueada / notificación Android), velocidad `0.75x–1.5x`, salto `±15 s`, mini-reproductor persistente y reproducción secuencial automática |
| **Motor de mapas** | `flutter_map` + paquete **MBTiles** offline (OpenStreetMap / OpenTopoMap) + trazados **GeoJSON/GPX** |
| **Rutas y navegación** | Tracks offline entre Ciudad de Vascos, Dolmen de Azután y pueblo de Azután (acceso en coche + sendero interior en Vascos) + ubicación GPS en tiempo real + marcador regional de Sevilleja de la Jara + botón para abrir navegación externa (Google Maps / Waze / OsmAnd) |
| **Imágenes** | Combinación de **fotografías reales de dominio público / licencia libre** (con atribución) + **recreaciones históricas generadas con IA** (claramente etiquetadas como recreación) |
| **Estética visual** | **Editorial Arqueológica «Piedra y Tierra»** (modo claro optimizado para lectura al sol: marfil/caliza, terracota, verde oliva oscuro, oro viejo + serif editorial y sans moderna) |
| **Funcionalidad extra elegida** | **Línea temporal interactiva** (Neolítico/Megalitismo → Calcolítico → Época andalusí → Reconquista/Edad Media → Repoblación y actualidad) |
| **Arquitectura Flutter** | **Feature-First + Riverpod + GoRouter** |
| **Entorno de compilación** | Incluir **Fase 0** en Windows para comprobar/instalar Flutter SDK, Android SDK/CLI y compilación del APK |
| **Pruebas y verificación** | Unit tests básicos + widget tests de pantallas principales + checklist manual en dispositivo Android real (audio en segundo plano, GPS y modo avión) |

---

## 2. Evaluación Mobile-First y MFRI

Aplicando la metodología *mobile-first* (tacto, batería, visibilidad exterior, offline-first):

| Dimensión MFRI | Puntuación (1–5) | Justificación |
|---|---|---|
| **Claridad de plataforma** | 5 | Solo Android (APK sideload), Material 3 adaptado, botón atrás del sistema |
| **Preparación de accesibilidad** | 4 | Modo claro de alto contraste para lectura al sol, áreas táctiles `≥ 48 dp`, soporte de escalado de fuente, etiquetas `Semantics` |
| **Complejidad de interacción** | 3 | Reproductor en segundo plano con transcripción, mapa offline con capas/tracks/GPS y línea temporal interactiva |
| **Riesgo de rendimiento** | 3 | MBTiles local, imágenes WebP y decodificación de audio; mitigado con `const`, `ListView.builder` y caché controlada |
| **Dependencia offline** | 1 | Cero dependencia de red en campo (todo vive dentro del APK salvo la navegación externa opcional) |

`MFRI = (5 + 4) - (3 + 3 + 1) = +2` → *Riesgo moderado-alto por combinación de media en segundo plano + mapas MBTiles + empaquetado offline.*  
**Mitigación obligatoria:** validar el tamaño final del APK (`split-per-abi`), probar el reproductor con pantalla bloqueada en Android 13+/14+ (reglas de `foregroundServiceType="mediaPlayback"`) y verificar en **modo avión** antes de la visita.

### Principios de UX en campo
- **Zona del pulgar:** navegación principal inferior (`NavigationBar`) y mini-reproductor persistente siempre accesibles con una mano.
- **Legibilidad solar:** evitar textos gris claro sobre blanco o superficies traslúcidas de bajo contraste; contraste mínimo WCAG AA (`≥ 4.5:1` en cuerpo, `≥ 3:1` en titulares grandes).
- **Objetivos táctiles `≥ 48 × 48 dp`** en todos los controles de audio, pines de mapa, tarjetas y filtros.
- **Recuperación elegante:** si el GPS está desactivado o denegado, el mapa offline y las rutas siguen funcionando al 100 % sin bloquear la pantalla.
- **Sin dead-ends:** botón de fallback «Copiar coordenadas» junto a «Abrir en app de mapas».

---

## 3. Base Documental y Verdad Arqueológica (`yacimientos-toledo`)

Todos los textos, fichas, línea temporal y guiones de audioguía se redactarán **exclusivamente** a partir de las 20 fuentes del cuaderno `yacimientos-toledo`, señalando explícitamente cualquier hipótesis, discrepancia entre fuentes o dato no documentado.

### 3.1 Inventario de sitios y coordenadas verificadas

| ID | Sitio | Rol en la app | Coordenadas (WGS84) | Referencia adicional / estado |
|---|---|---|---|---|
| `vascos` | **Ciudad de Vascos** (Navalmoralejo, Toledo) | Principal | `39.756, -5.087` (`39°45′22″N 5°05′13″W`) | UTM ETRS89 huso 30: `X: 321194, Y: 4402600` (Portal de Cultura CLM). Paraje/finca «Las Cucañas» |
| `dolmen-azutan` | **Dolmen de Azután** (Azután, Toledo) | Principal | `39.764945, -5.136691` (`39°45′53.8″N 5°08′12.1″W`) | Finca La Jariega, junto a la carretera `CM-4100` (fuente: *Dolmen von Azután - Wikipedia*) |
| `pueblo-azutan` | **Pueblo de Azután** (Toledo) | Extra (parada) | `39.784167, -5.126389` (`39°47′03″N 5°07′35″O`) | Turismo CLM cita `39.785416, -5.126920`; altitud 229 m; superficie 21,61 km² |
| `sevilleja-idolo` | **Ídolo de El Barreiro** (Sevilleja de la Jara, Toledo) | Extra (marcador regional) | **Pendiente de verificación exacta en Fase 2** | El texto de *Alcalibe* sitúa el panel en la margen sur del valle del Riofrío, paraje El Barreiro, `1,5 km` al este de la estación rupestre de Riofrío, sin publicar lat/lon numéricas |

> [!WARNING]
> **Rigor de georreferenciación:** No se deben inventar coordenadas para el ídolo de El Barreiro. En la Fase 2 se revisarán los mapas del PDF de *Alcalibe* (`d70f8ef6-477c-43cc-a0e3-30ddaef91719`) o se confirmará un punto de referencia público (Sevilleja de la Jara / valle del Riofrío) etiquetando el nivel de precisión del marcador en la UI.

### 3.2 Síntesis histórica por sitio

#### Ciudad de Vascos (*madīna* de la Marca Media)
- **Nombre e hipótesis:** Sin menciones escritas contemporáneas bajo el nombre actual. Ibn Galib (s. VI H. / XII d. C.) cita el distrito de **Basak** (dependiente de Talavera, ~35 km) y la ciudad de **Nafsa / Nafza**, poblada por la tribu bereber *nafza*. Tras el despoblamiento, el topónimo urbano se habría olvidado permaneciendo el del distrito (*Basak* → Vascos).
- **Origen (3 hipótesis):** (1) Control estratégico-defensivo del río Huso/Uso y vados del Tajo; (2) Control político omeya sobre bereberes *nafza* rebeldes (campaña de Abderramán III en **932**); (3) Enclave económico y metalúrgico entre Córdoba y Toledo.
- **Cronología:** Posible origen emiral (**s. IX**); consolidación califal hacia **318–339 H. / 930–950 d. C.**; expansión en época de la **Taifa de Toledo** (dinastía *Dhulnunid*, enfrentada a Badajoz); conquista castellana tras la toma de Toledo (**1085**, monedas de Alfonso VI de León y Toledo) y abandono definitivo tras la derrota en **Sagrajas (1086)**.
- **Dimensiones y demografía:** ~**8 ha** intramuros (hasta **3.000 habitantes** estimados), ~**3 km** de perímetro defensivo según fuentes turísticas; bien delimitado patrimonial de **552.130,66 m² (55 ha)**; ámbito de protección A.1 de **1.124.861 m²**.
- **Urbanismo y elementos destacados:**
  - **Muralla:** Trazado ligeramente ovalado, grandes mampuestos en base y cal, torreones cuadrados irregulares (11 vestigios citados en sectores oeste/sur; torre al norte del portillo 5: `~4 m` de alto, `1,95 × 3 m`).
  - **Puerta Oeste:** Acceso hacia el arrabal, arroyo de la Mora y baños; calle estrecha (`2 m`, desnivel `3,80 m`) con canal central tallado en la roca.
  - **Puerta Sur:** Mejor conservada; vano `2,04 m` de ancho × `~2 m` alto, barbacana/antemural exterior (`1 × 9 m`), cuerpo de guardia, adarve y calle principal de hasta `3,5 m`.
  - **7 portillos** (5 completos; excavados 1, 3 y 5). El portillo 5 (`1 × 1,75 × 1,95 m`) funcionó como aliviadero y basurero antes de ser tapiado.
  - **Alcazaba (*qasaba*):** Cerro granítico noroeste, 5 áreas (A–E), **12 torres cuadrangulares** en el recinto principal, barbacana sur readaptada en **mezquita** (Área B, quizá s. XI), barrio anejo y canteras de granito.
  - **Área de la Vaguada (`~4.200 m²`):** Posible **zoco**, gran complejo comercial/industrial con dos hornos y pequeña **mezquita de barrio** (sala de oración `6,40 × 2,80 m`, *qibla* con *mihrab* enmarcado en granito).
  - **Área Centro y barrios:** Vivienda principal de `540 m²` (reutilizada posteriormente como era circular agrícola); casas con zaguán, patio central, zócalos de mampostería, tapial/adobe, teja curva, atarjeas, letrinas y decoración pintada en **almagra** (Puerta Sur).
  - **Arrabal (*rabad*):** Extramuros junto al arroyo de la Mora; **baños (*hammam*)** citados en las *Relaciones de Felipe II* (vestuario *bayt al-maslaj*, sala fría *bayt al-barid*, templada *bayt al-wastani* con grafitis, caliente *bayt al-sajun* con hipocausto, leñera/horno) y **tenerías** (excavadas en 1988, 4 espacios con pilón y pozos en roca).
  - **Dos necrópolis extramuros (*maqâbir*):** Cementerio Sur (hasta **7 ha**, «campo de los cirios grandes») y Oeste; fosas orientadas oeste-este, decúbito lateral derecho mirando a La Meca, sin ajuar, algunas delimitadas con piedras y **cipos** verticales de granito.
  - **Hidráulica y metalurgia:** Embalse, abrevadero, alcantarillado, atarjeas; indicios de fundición (molde de amuletos), hornos y mazos de cantero/minero.
  - **Cultura material:** 21 tipos cerámicos, armamento, herramientas agrícolas y textiles, fichas de **mancala**, **alquerque** y dados, monedas de Alfonso VI.
- **Excavaciones:** Desde **1975** (UCLM / JCCM), dirigidas por **Ricardo Izquierdo Benito** (con **Miguel Ángel Bru Castro** y **Jorge de Juan Ares** en 2016). Hitos: 1975–78 Puerta Oeste, 1979–80 Área Centro, 1988 tenerías, 1995–2001 alcazaba, 2007–10 Puerta Sur, 2014–16 SIG/fotogrametría y muestreos C14/termoluminiscencia (resultados no recogidos en el cuaderno).
- **Protección y visita:** Declarada Monumento Histórico-Artístico por Decreto de **4 de junio de 1931** (*Discover Islamic Art* cita 1932) → **BIC `RI-55-0000051`**. Finca privada «Las Cucañas». **Abre solo sábados por la mañana del 16 de mayo al 31 de enero**, visita libre y gratuita (sin reserva). Acceso por `CM-4100` / `TO-1197` + pista de tierra (Fuentelapio → Las Cucañas); **no apto para autobuses**. Contacto: Ayto. Navalmoralejo (`925 43 63 17`). Centro de Interpretación en Navalmoralejo indicado como *cerrado temporalmente*, con proyecto museístico anunciado por Diputación de Toledo (350.000 €).

#### Dolmen de Azután (megalito de la cuenca interior del Tajo)
- **Importancia:** Monumento megalítico más antiguo documentado en Castilla-La Mancha y primera evidencia megalítica del interior de la Meseta Sur con dataciones radiocarbónicas (desmontando la tesis de periferia tardía). Vinculado al vado de Azután (futura Cañada Real Leonesa Oriental) y a minerales de cobre (malaquita/azurita).
- **Cronología:**
  - **Hábitat infratumular previo:** VI milenio a. C. (cabañas perecederas, comunidades agrícolas y ganaderas productoras de trigo).
  - **Construcción y uso principal:** V milenio a. C. (otras síntesis de Alcalibe citan fechas C14 del IV milenio, Neolítico Final).
  - **Reutilización funeraria:** Uso continuado más de mil años hasta el **Calcolítico** (fase campaniforme marítima, IV milenio según Portal CLM / III milenio cal BC según Bueno et al. 2005). Horquilla catalográfica: `6000–3000 a. C.`.
  - **Guerra Civil:** Reutilizado como parte de una fortificación, con daños estructurales.
  - *Nota rigurosa de C14:* El cuaderno confirma que existen fechas absolutas de C14, pero **no contiene códigos de muestra ni laboratorios de Azután** (el PDF `University of Granada Radiocarbon Dates V` trata otros yacimientos `UGRA`).
- **Arquitectura:** Dolmen de **cámara circular** (`4–5 m`, mayoritariamente `5 m`) y **corredor largo orientado al este** con pequeño atrio y rampa, **doble anillo de ortostatos** de granito (`> 2 m` / `> 2,5 m`), cubierta adintelada (o posiblemente de madera en cámara), posible cámara secundaria en el lado izquierdo, **túmulo de `~18 m` de diámetro** (`> 12 m` según Wikipedia DE) de cuarcita, pizarra y tierra. *Guía Repsol* cita 30 piedras en circunferencia.
- **Arte megalítico y ajuares:** Grabados esquemáticos (bandas onduladas/zigzag, motivos geométricos y antropomorfos, cazoletas, bajorrelieves), restos de **pintura** en ortostatos y figuras exentas (**menhir**). Restos paleoantropológicos de **6 individuos** (distintas edades) y fauna; abundante cerámica (incluida campaniforme marítima), industria lítica tallada/pulimentada, industria ósea, cuentas de collar y **ocre rojo** ritual.
- **Investigación y red megalítica:** Primeras noticias de **Jiménez (1950b, 1953)**; excavaciones parciales **1980–2001** por **Primitiva Bueno Ramírez**, **Rodrigo de Balbín Behrmann** y **Rosa Barroso Bermejo** (monografía clave de 2005). Paralelos directos: **Dolmen de La Estrella (La Aldehuela)**, dólmenes de **Navalcán** y **La Cumbre**, y dólmenes circulares de Badajoz (Carmonita, Castillo, Cerro de la Barca).
- **Protección, estado y visita:** **BIC Zona Arqueológica** (12/08/2008, DOCM 27/08/2008); propietario principal: JCCM. *Guía Repsol* advierte: **pegado a la `CM-4100`, sin señalización ni zona de aparcamiento**. Alerta patrimonial (Real Academia de Toledo): **riesgo estructural y pérdida de grabados por abandono** (proyectos de restauración nunca ejecutados), frente al tono promocional de Turismo CLM («uno de los mejor conservados»).

#### Pueblo de Azután (sección extra — parada/visita)
- **Toponimia e historia:** Del árabe *Burŷ al-Sulṭān* («torre del Sultán»), documentado en **1135** (*Borge Azután*), cuando **Alfonso VII** lo dona al mozárabe **Miguel Mídez**. Heredado por su hija **doña Rama**, pasa a finales del s. XII al **Monasterio de San Clemente de Toledo**. El **23/01/1260** Alfonso X concede privilegio de repoblación a la abadesa **Leocadia Fernández**, quien otorga la **carta-puebla el 7/05/1274** (*«Otorgamos la heredad de Açotán...»*). Párroco en 1761: **Juan Álvarez de Castro** (futuro obispo de Coria). Madoz (1846): 219 hab.; actualidad: 286 hab. (INE 2025) / 262 hab. (INE 2026).
- **Patrimonio local:** **Iglesia parroquial de Santiago Apóstol** (origen medieval, espadaña de dos vanos), **Pino Royo / Pino Rollo** (referido tanto como monumento cilíndrico fundacional como árbol monumental emblemático según fuentes), **mojón con águila bicéfala / hitos jurisdiccionales**, casco rural encalado, proximidad a la **Vía Verde de la Jara** y al embalse de la desembocadura del río Uso.
- **Fiestas y datos útiles:** Cristo del Amparo (**28 de abril**) y Virgen del Carmen (**16 de julio**); gastronomía (migas, queso, guisos de La Jara) y cerámica. CP `45571`; Ayto.: `925 436 434` (`ayuntaazutan@yahoo.es`) / Guía Repsol: `925 436 643`.

#### Ídolo de arte rupestre esquemático de Sevilleja de la Jara (sección extra)
- **Fuente única del cuaderno:** César Pacheco (*Alcalibe*), *«Un ídolo de arte rupestre esquemático del Calcolítico en Sevilleja de la Jara (Toledo)»*.
- **Emplazamiento:** Margen sur del valle del **Riofrío**, paraje **El Barreiro** (*El Barriero*), afloramientos de pizarras verticales orientadas al oeste junto a un arroyuelo, a `1,5 km` al este de la estación rupestre de Riofrío.
- **Descripción:** Figura antropomórfica esquemática aislada en panel de `45 × 30 cm`; figura de `14 cm` de alto × `13,5 cm` de ancho superior (`4 cm` inferior). Técnica de **rayado** (punzón lítico, surcos `< 1 mm`) más rayado diagonal posterior por frotación. Morfología próxima a **dos triángulos** (cabeza y cuerpo/tórax), líneas horizontales paralelas, gran curva lateral y **cuatro desconchados centrales** (posible connotación ritual).
- **Datación e interpretación:** **Neolítico Final – Calcolítico**; paralelos con ídolos bitriangulares almerienses y placas votivas portuguesas (como *Lapa do Bugio*, Sesimbra). Interpretado como posible grabado estacional/hito territorial o espacio sagrado vinculado a pastos y abrevaderos. Conectado al arte rupestre al aire libre de La Jara (*El Martinete*, *La Zarzuela*, *La Parrilla*, *La Cerca*, *Riofrío*, *La Etrera*) y al entorno megalítico-cuprífero comarcal (*Mina La Borracha*, *Los Castillejos*, *Cabeza del Conde*, *El Castrejón*).

### 3.3 Discrepancias entre fuentes a mostrar con honestidad en la app
- **Fecha de declaración Monumento de Vascos:** `4 de junio de 1931` (*Gaceta de Madrid* / Wikipedia / CLM) vs. `1932` (*Discover Islamic Art*).
- **Distancia Navalmoralejo → Vascos:** `6,8 km` (Ficha Cultura CLM) vs. `5 km` (*Viajes CLM*).
- **Diámetro del túmulo de Azután:** `~18 m` (Academia, Alcalibe, Don Porqué) vs. `> 12 m` (Wikipedia DE).
- **Conservación del Dolmen de Azután:** alerta de abandono y riesgo (Real Academia de Toledo) vs. «uno de los mejor conservados» (Turismo CLM).
- **Pino Royo / Pino Rollo (Azután):** monumento cilíndrico (Guía Repsol / Wikipedia) vs. árbol monumental (Turismo CLM).
- **Teléfono Ayto. Azután:** `925 436 434` (Turismo CLM) vs. `925 436 643` (Guía Repsol).

---

## 4. Sistema de Diseño «Piedra y Tierra» (Premium, Legible al Sol)

Estética editorial de **museo de campo**: calmada, táctil, fotográfica y cálida, inspirada en el granito toledano, la caliza, la almagra andalusí y los manuscritos arqueológicos.

### 4.1 Paleta de colores (tokens semánticos)

| Token | Hex | Uso | Contraste sobre fondo |
|---|---|---|---|
| `surfaceCanvas` | `#F6F2EA` | Fondo principal (papel caliza cálido, evita deslumbramiento al sol) | — |
| `surfaceCard` | `#FFFCF7` | Tarjetas elevadas y sheets | — |
| `surfaceMuted` | `#EAE2D3` | Chips inactivos, separadores suaves, fondo de cita | — |
| `inkPrimary` | `#231E18` | Texto principal (tierra carbón muy oscuro) | ~14.5:1 sobre `#F6F2EA` |
| `inkSecondary` | `#574D42` | Subtítulos, metadatos, pies de foto | ~7.4:1 sobre `#F6F2EA` |
| `brandTerracotta` | `#9A462B` | Acento primario (inspirado en la **almagra** de Puerta Sur y cerámica) | ~5.6:1 con texto blanco `#FFFCF7` |
| `brandOlive` | `#3B4D36` | Acento secundario (dehesa / naturaleza / mapa y rutas) | ~8.7:1 con texto blanco `#FFFCF7` |
| `brandGold` | `#A47E35` | Detalles editoriales, cronología, etiquetas BIC y estados activos | Solo iconos/bordes/titulares grandes |
| `statusAlert` | `#8F2D20` | Avisos de visita/conservación (horario Vascos, aparcamiento Azután) | Fondo suave `#F4E3DF` |
| `badgeRecreation` | `#3D354B` | Etiqueta obligatoria «Recreación histórica (IA)» sobre ilustraciones | Alto contraste con texto `#FFFFFF` |

### 4.2 Tipografía (100 % empaquetada en `assets/fonts/`)
- **Títulos editoriales y nombres de sitios:** `Playfair Display` (SemiBold / Bold) — carácter patrimonial y clásico.
- **Cuerpo, UI, datos, transcripción y mapas:** `Plus Jakarta Sans` (Regular / Medium / SemiBold / Bold) — excelente legibilidad en pantallas pequeñas bajo luz solar directa.
- **Escala:** Display `28–32 sp`, H1 `24 sp`, H2 `20 sp`, Card Title `17 sp`, Body `15 sp` (interlineado `1.55` en transcripciones), Label/Badge `12 sp` (mínimo absoluto).
- **Datos numéricos tabulares** (`fontFeatures: [FontFeature.tabularFigures()]`) para tiempos de audio (`02:45 / 03:20`), distancias y coordenadas.

### 4.3 Forma, espaciado y micro-interacciones
- **Grid de 8 dp** (`4, 8, 12, 16, 20, 24, 32`), márgenes laterales `16–20 dp`.
- **Radios:** tarjetas `16 dp`, botones principales `14 dp`, chips/píldoras `999 dp`, mini-reproductor flotante `18 dp`.
- **Imágenes:** esquinas redondeadas, `aspectRatio` consistente (`16:9` en hero, `4:3` en galería), gradiente inferior oscuro sutil solo cuando hay título superpuesto, **badge visible siempre** (`Foto real` o `Recreación IA`).
- **Transiciones:** `Hero` sutil de tarjeta a cabecera de yacimiento; animaciones implícitas de `200–280 ms` con curva `Curves.easeOutCubic` (sin animaciones pesadas que drenen batería).
- **Iconografía:** Material Symbols Rounded (peso 400/500), coherente en navegación, mapa y reproductor.

---

## 5. Arquitectura de Navegación y Pantallas

```mermaid
flowchart TD
    Shell["ShellRoute: NavigationBar (4 pestañas) + MiniPlayer flotante"]
    Shell --> Home["Inicio (/home)"]
    Shell --> Map["Mapa y Rutas (/map)"]
    Shell --> Audio["Audioguía (/audio)"]
    Shell --> Timeline["Línea Temporal (/timeline)"]

    Home --> Vascos["Detalle: Ciudad de Vascos (/site/vascos)"]
    Home --> Dolmen["Detalle: Dolmen de Azután (/site/dolmen-azutan)"]
    Home --> More["Más Patrimonio (/heritage)"]
    Home --> Credits["Créditos y Fuentes (/credits)"]

    More --> Town["Pueblo de Azután (/site/pueblo-azutan)"]
    More --> Idolo["Ídolo Sevilleja (/site/sevilleja-idolo)"]

    Vascos --> Gallery["Galería Zoom (/site/:id/gallery)"]
    Dolmen --> Gallery
    Vascos --> Player["Reproductor Completo (/player/:trackId)"]
    Dolmen --> Player
    Audio --> Player
    Map -->|"Ver ficha"| Vascos
    Map -->|"Ver ficha"| Dolmen
    Map -->|"Ver ficha"| Town
    Map -->|"Ver ficha"| Idolo
    Timeline -->|"Ir al sitio"| Vascos
    Timeline -->|"Ir al sitio"| Dolmen
```

### Detalle de pantallas
1. **Inicio (`/home`):** Saludo editorial breve («Piedras de Toledo»), badge `100 % offline`, dos tarjetas hero protagonistas (**Ciudad de Vascos** y **Dolmen de Azután**) con aviso resumido de visita (ej. *«Solo sábados 16 may–31 ene»*, *«Sin aparcamiento señalizado en CM-4100»*), acceso al recorrido sugerido del día, bloque compacto **«Más patrimonio»** (Pueblo de Azután e Ídolo de Sevilleja de la Jara) y enlace al pie hacia **Créditos y fuentes**.
2. **Mapa y Rutas (`/map`):** `flutter_map` a pantalla completa alimentado por **MBTiles offline**:
   - Selector superior rápido de encuadre: `Región`, `Vascos`, `Dolmen + Azután`, `Sevilleja`.
   - Capas activables (chips): `Rutas en coche`, `Sendero interior Vascos`, `Puntos de interés`.
   - Marcadores diferenciados por color/icono (principal terracota, extra oliva/dorado) con etiqueta de precisión para Sevilleja de la Jara.
   - Botón flotante de **centrar en mi GPS** (con aviso limpio si no hay permiso/señal).
   - *Bottom sheet* al pulsar marcador o ruta: distancia, desnivel/tipo de pista, warning práctico (p. ej. no apto para autobuses), botón **«Cómo llegar»** (abre Google Maps / Waze / OsmAnd vía `geo:` / URI universal con fallback «Copiar coordenadas»), botón **«Escuchar pista»** y **«Ver ficha»**.
3. **Detalle de Sitio (`/site/:id`):** `CustomScrollView` con `SliverAppBar` fotográfico colapsable, ficha técnica (cronología, BIC, ubicación, coordenadas copiables, aviso de acceso/conservación), pestañas o secciones claras (`Resumen y Visitabilidad`, `Historia y Arqueología`, `Galería`, `Audios in situ` con duración y botón reproducir), nota de discrepancias historiográficas cuando aplique y bibliografía resumida del cuaderno.
4. **Galería Fotográfica (`/site/:id/gallery`):** `PageView` con `InteractiveViewer` (pellizco para zoom), badge fijo (`Foto real · licencia` / `Recreación histórica · IA`), pie descriptivo arqueológico y botón de atribución.
5. **Hub de Audioguía (`/audio`):** Lista agrupada por sitio (Vascos, Dolmen de Azután, Pueblo de Azután, Ídolo de Sevilleja) con filtro rápido por sitio, duración total y número de píldoras, indicador animado de pista en reproducción y acceso al botón «Reproducir todo el sitio».
6. **Reproductor Completo (`/player/:trackId`):** Portada fotográfica / recreación de la parada, badge `Recreación IA` si aplica, barra de progreso *seekable* con tiempos tabulares, controles grandes (`Anterior`, `-15 s`, `Play/Pause 64 dp`, `+15 s`, `Siguiente`), selector de velocidad (`0.75x`, `1.0x`, `1.25x`, `1.5x`), toggle **Reproducción automática**, pestaña/panel deslizable con **Transcripción completa legible** (ajuste de tamaño de fuente `A-/A+`) y fuente exacta del cuaderno.
7. **Línea Temporal Interactiva (`/timeline`):** Eje vertical/horizontal navegable con filtros por sitio (`Todos`, `Azután`, `Sevilleja`, `Vascos`, `Pueblo de Azután`) y tarjetas desplegables con fecha, periodo, hito arqueológico, dato clave y acceso directo a la ficha/audio relacionado:
   - *Pleistoceno Medio* → Indicios paleolíticos en La Jariega/Valdelacasa y terrazas del Tajo.
   - *VI milenio a. C.* → Hábitat infratumular del Dolmen de Azután (cabañas, agricultura de trigo).
   - *V milenio a. C.* → Construcción del Dolmen de Azután (túmulo, ortostatos grabados).
   - *IV–III milenio a. C.* → Calcolítico, campaniforme marítimo en Azután e ídolo rupestre de El Barreiro (Sevilleja).
   - *Siglo IX* → Posible origen emiral de Vascos como punto defensivo.
   - *930–950 d. C. (318–339 H.)* → Consolidación califal de Vascos (campaña de Abderramán III en 932).
   - *Siglo XI* → Etapa de la Taifa de Toledo en Vascos (mezquita en la alcazaba, aumento de guarnición).
   - *1085–1086* → Toma de Toledo por Alfonso VI, ocupación y abandono tras la batalla de Sagrajas.
   - *1135* → Donación de «Torre de Borge Azután» por Alfonso VII a Miguel Mídez.
   - *1260 / 1274* → Privilegio de Alfonso X y carta-puebla de la abadesa Leocadia Fernández (San Clemente de Toledo).
   - *1761 / 1846* → Párroco Juan Álvarez de Castro; descripción de Pascual Madoz.
   - *1931–1939* → Declaración Monumento de Vascos (1931; 1932 según otra fuente) y uso del Dolmen como fortificación en la Guerra Civil.
   - *1975–2016* → Excavaciones modernas en Vascos (Izquierdo Benito et al.) y Azután (1980–2001, Bueno Ramírez, Balbín y Barroso).
   - *2008* → Declaración BIC (Zona Arqueológica) del Dolmen de Azután.
8. **Más Patrimonio (`/heritage`) y Créditos (`/credits`):** Acceso destacado al pueblo de Azután y a Sevilleja de la Jara; pantalla de créditos con bibliografía completa de `yacimientos-toledo`, licencias CC/Wikimedia de fotos, declaración de recreaciones históricas IA y créditos de mapas OpenStreetMap / voces Edge TTS.

---

## 6. Escaleta Detallada de Audioguías (Píldoras de 2–4 min)

Total planificado: **18 pistas cortas** (~**54 min** en conjunto; cada pista entre **2:00 y 3:45 min**, aprox. `280–520` palabras a ritmo pausado de documental).  
- **Voz sugerida (Edge TTS):** `es-ES-AlvaroNeural` (narración documental) o alternancia opcional `es-ES-ElviraNeural` para la sección «Más patrimonio».  
- **Nota:** Los guiones completos y la generación de MP3/M4A se ejecutarán en la **Fase 2** a partir de esta escaleta.

### 6.1 Ciudad de Vascos (9 pistas · ~27 min)

| # | ID | Título | Dur. est. | Puntos clave arqueológicos | Fuentes del cuaderno |
|---|---|---|---|---|---|
| 1 | `v01` | *El enigma de Vascos: ¿Basak o Nafza?* | `3:00` | Ausencia de menciones escritas; texto de Ibn Galib (s. XII); distrito *Basak* y ciudad bereber *Nafza*; las tres hipótesis de fundación | *ATM (Izquierdo Benito)*, *Discover Islamic Art*, *Viajes CLM*, *Wikipedia* |
| 2 | `v02` | *La Marca Media y Abderramán III* | `2:45` | Contexto emiral/califal (930–950 d. C.); campaña del 932; eje Córdoba–Toledo; papel fronterizo en la Taifa de Toledo (*Dhulnunid*) | *FUNCI*, *Wikipedia*, *ATM*, *Viajes CLM* |
| 3 | `v03` | *Murallas, puertas y portillos* | `3:15` | 8 ha intramuros, ~3 km defensivos, 11 torreones; Puerta Oeste (desnivel y canal), Puerta Sur (barbacana, dovelas, cuerpo de guardia) y los 7 portillos (detalle portillo 5) | *Ficha CLM (PDF)*, *Discover Islamic Art*, *FUNCI* |
| 4 | `v04` | *La Alcazaba: poder militar y mezquita* | `3:15` | Función política/fiscal de la *qasaba*; cerro noroeste sobre el río Huso; 5 áreas (A–E), 12 torres, canteras de granito y barbacana transformada en mezquita (Área B) | *Ficha CLM (PDF)*, *FUNCI*, *Discover Islamic Art* |
| 5 | `v05` | *La Vaguada: zoco, mezquita y oficio* | `3:00` | Mayor área excavada (`4.200 m²`); cruce de ejes viales y zoco; recinto comercial con dos hornos; oratorio de barrio (`6,40 × 2,80 m`, *qibla* y *mihrab*) | *Ficha CLM (PDF)*, *FUNCI* |
| 6 | `v06` | *Dentro de las casas andalusíes* | `3:00` | Intimidad doméstica (zaguán y patio), vivienda de `540 m²` del Área Centro (y era posterior); muros con almagra en Puerta Sur; 21 tipos cerámicos, juegos (mancala, alquerque, dados) | *Ficha CLM (PDF)*, *Mi Viaje*, *Turismo Toledo* |
| 7 | `v07` | *El arrabal: baños del arroyo de la Mora y tenerías* | `3:15` | Por qué la industria iba extramuros; recorrido completo del *hammam* (vestuario, fría, templada con grafitis, caliente con hipocausto, leñera); tenerías de 1988 | *Ficha CLM (PDF)*, *FUNCI*, *Discover Islamic Art* |
| 8 | `v08` | *Agua, metalurgia y el mundo funerario* | `3:00` | Embalse, abrevadero y alcantarillado; moldes de fundición de metales y hornos; las dos necrópolis extramuros (Cementerio Sur de 7 ha, fosas hacia La Meca, cipos verticales sin inscripción) | *Ficha CLM (PDF)*, *Turismo Toledo*, *Mi Viaje* |
| 9 | `v09` | *1085, el abandono y las excavaciones modernas* | `2:45` | Toma de Toledo, monedas de Alfonso VI, Sagrajas (1086) y despoblación definitiva; campañas 1975–2016 (Izquierdo Benito, Bru Castro, de Juan Ares); declaración 1931/1932 | *Ficha CLM (PDF)*, *Discover Islamic Art*, *Viajes CLM*, *Diputación Toledo* |

### 6.2 Dolmen de Azután (5 pistas · ~15 min)

| # | ID | Título | Dur. est. | Puntos clave arqueológicos | Fuentes del cuaderno |
|---|---|---|---|---|---|
| 10 | `a01` | *Un gigante de piedra junto al Tajo* | `2:45` | El monumento más antiguo de Castilla-La Mancha; por qué obligó a repensar la Meseta Sur; paisaje de dehesa, agua y paso trashumante (vado de Azután) | *Real Academia Toledo*, *Cultura CLM*, *Don Porqué*, *Alcalibe* |
| 11 | `a02` | *Arquitectura megalítica piedra a piedra* | `3:15` | Túmulo de ~18 m (`>12 m` en otra fuente) de cuarcita/pizarra/tierra; cámara circular de 4–5 m; doble anillo de ortostatos (>2–2,5 m); corredor orientado al este (salida del sol); posible cámara lateral | *Real Academia Toledo*, *Alcalibe*, *Wikipedia DE*, *Don Porqué*, *Guía Repsol* |
| 12 | `a03` | *Aldea bajo el túmulo y ritos funerarios* | `3:00` | Hábitat infratumular del VI milenio (cabañas, cultivo de trigo); tumba colectiva (6 individuos y fauna); ajuares (cerámica, sílex, hueso, cuentas, **ocre rojo**) | *Cultura CLM*, *Alcalibe*, *Don Porqué* |
| 13 | `a04` | *Arte megalítico: grabados, pintura y menhir* | `3:00` | Grabados finos (zigzag/ondulados), geométricos, antropomorfos, cazoletas y bajorrelieves; restos de pintura; figuras exentas; conexión con Portugal/Almería | *Cultura CLM*, *Real Academia Toledo*, *Alcalibe* |
| 14 | `a05` | *Dataciones, Guerra Civil y la red de La Jara* | `3:15` | Fases V–III milenio cal BC / campaniforme marítimo (y nota transparente sobre ausencia de códigos C14 en el cuaderno); excavaciones 1980–2001 (Bueno, Balbín, Barroso); Guerra Civil, riesgo de deterioro y paralelos (*La Estrella*, *Navalcán*) | *Semantic Scholar*, *Real Academia Toledo*, *Alcalibe*, *Wikipedia DE*, *Turismo CLM* |

### 6.3 Pueblo de Azután (2 pistas · ~6 min)

| # | ID | Título | Dur. est. | Puntos clave arqueológicos | Fuentes del cuaderno |
|---|---|---|---|---|---|
| 15 | `p01` | *De «Torre del Sultán» a la carta-puebla de 1274* | `3:00` | Topónimo *Burŷ al-Sulṭān*; donación de Alfonso VII a Miguel Mídez (1135); doña Rama y Monasterio de San Clemente; Alfonso X (1260) y carta-puebla de Leocadia Fernández (7/05/1274) | *Wikipedia ES*, *Guía Repsol* |
| 16 | `p02` | *Paseo por Azután: iglesia, hitos y La Jara* | `2:30` | Iglesia de Santiago Apóstol (espadaña); Pino Royo/Rollo (dos descripciones); mojón del águila bicéfala; Vía Verde de la Jara, fiestas y gastronomía | *Turismo CLM*, *Guía Repsol*, *Wikipedia ES* |

### 6.4 Ídolo de Sevilleja de la Jara (2 pistas · ~5:30 min)

| # | ID | Título | Dur. est. | Puntos clave arqueológicos | Fuentes del cuaderno |
|---|---|---|---|---|---|
| 17 | `s01` | *El grabado de El Barreiro al detalle* | `2:45` | Valle del Riofrío; soporte pizarroso (`45×30 cm`), figura de `14×13,5 cm`; rayado con punzón lítico y frotación; forma bitriangular y 4 desconchados centrales | *Alcalibe (César Pacheco)* |
| 18 | `s02` | *Un ídolo viajero entre Almería y Portugal* | `2:45` | Paralelos con placas votivas portuguesas (*Lapa do Bugio*) e ídolos almerienses; estación de Riofrío (1,5 km); función territorial/estacional; red rupestre y cuprífera de La Jara | *Alcalibe (César Pacheco)* |

---

## 7. Arquitectura Técnica Flutter (`src/mobile`)

### 7.1 Stack de dependencias (`pubspec.yaml`)

| Propósito | Paquete | Notas |
|---|---|---|
| Gestión de estado e inyección | `flutter_riverpod` | Providers tipados, sin codegen obligatorio (o `riverpod_annotation` opcional) |
| Navegación declarativa | `go_router` | `StatefulShellRoute.indexedStack` para mantener estado de mapa/scroll |
| Mapas offline | `flutter_map` + `flutter_map_mbtiles` + `mbtiles` | Render ráster offline desde `assets/maps/toledo_jara.mbtiles` (copiado a `getApplicationSupportDirectory()` en primer arranque para lectura SQLite) |
| Coordenadas y geometría | `latlong2` | Tipos `LatLng` y cálculo de distancias |
| GPS en tiempo real | `geolocator` | Posición del usuario en el mapa (opcional, con degradación elegante) |
| Reproductor de audio | `just_audio` + `audio_service` + `audio_session` | Audio local en `assets/audio/`, segundo plano, pantalla bloqueada, velocidad `0.75x–1.5x` y manejo de llamadas/interrupciones |
| Apps externas de navegación | `url_launcher` | Intents Android `geo:` / Google Maps / Waze / OsmAnd + copia al portapapeles |
| Persistencia ligera | `shared_preferences` | Última pista, velocidad preferida, tamaño de fuente en transcripción |
| Tipografía local | `assets/fonts/` (`Playfair Display`, `Plus Jakarta Sans`) | Empaquetadas offline (no usar `google_fonts` en modo red) |

### 7.2 Estructura de carpetas en `src/mobile`

```text
src/mobile/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml          # Permisos ubicación, mediaPlayback, queries geo:
│       └── kotlin/.../MainActivity.kt   # AudioServiceActivity (requerido por audio_service)
├── assets/
│   ├── audio/                           # 18 MP3/M4A (mono 64-80 kbps, -16 LUFS)
│   ├── data/
│   │   ├── sites.json                   # Fichas, coords, horarios, alertas, bibliografía
│   │   ├── tracks.json                  # Metadatos de las 18 pistas + transcripciones
│   │   ├── timeline.json                # Eventos de la línea temporal
│   │   ├── credits.json                 # Atribuciones CC, IA y fuentes del cuaderno
│   │   └── routes/
│   │       ├── azutan_dolmen_vascos.geojson
│   │       └── vascos_interior.geojson
│   ├── fonts/
│   │   ├── PlayfairDisplay-*.ttf
│   │   └── PlusJakartaSans-*.ttf
│   ├── images/
│   │   ├── vascos/                      # WebP + manifiesto de atribución/tipo
│   │   ├── dolmen/
│   │   ├── pueblo_azutan/
│   │   └── sevilleja/
│   └── maps/
│       └── toledo_jara.mbtiles          # Paquete offline copiado a storage local al iniciar
├── lib/
│   ├── main.dart
│   ├── app.dart                         # MaterialApp.router + tema Piedra y Tierra
│   ├── core/
│   │   ├── theme/                       # AppColors, AppTypography, AppTheme (M3)
│   │   ├── router/                      # GoRouter + ShellScaffold (NavBar + MiniPlayer)
│   │   ├── constants/                   # Asset paths, bounding boxes
│   │   └── widgets/                     # Badges (Foto real/Recreación IA), SectionHeader, AlertBanner
│   └── features/
│       ├── sites/                       # data / domain / presentation (Home, SiteDetail, Gallery, MoreHeritage)
│       ├── map/                         # data / domain / presentation (OfflineMapScreen, MapControls, RouteSheet, GeoJsonParser)
│       ├── audio/                       # data / domain / presentation (AudioHandler, AudioController, AudioHub, FullPlayer, MiniPlayer)
│       ├── timeline/                    # data / domain / presentation (TimelineScreen, EraFilter, EventCard)
│       └── credits/                     # presentation (CreditsScreen)
├── test/
│   ├── unit/                            # Parsers JSON/GeoJSON, timeline filter, track queue
│   └── widget/                          # Home, SiteDetail, Timeline, MiniPlayer
└── pubspec.yaml
```

### 7.3 Modelos de datos clave (Dart 3)
- `Site`: `id`, `name`, `subtitle`, `category` (`primary` | `extra`), `municipality`, `coordinates` (`lat`, `lng`, `isApproximate`), `utmLabel`, `chronologyLabel`, `bicStatus`, `visitInfo` (horarios, precio, acceso, advertencias, teléfono), `conservationNote`, `discrepancies`, `sections`, `images`, `trackIds`, `sources`.
- `SiteImage`: `id`, `assetPath`, `caption`, `kind` (`realPhoto` | `aiRecreation` | `diagram`), `author`, `license`, `sourceUrl`.
- `AudioTrack`: `id`, `siteId`, `order`, `title`, `durationSeconds`, `assetPath`, `coverImagePath`, `coverIsRecreation`, `summary`, `transcript`, `sourceRefs`, `stopPoiId`.
- `RouteTrack`: `id`, `name`, `mode` (`car` | `walk`), `distanceKm`, `durationHint`, `surfaceWarning`, `geoJsonAsset`, `points`.
- `TimelineEvent`: `id`, `yearSort` (entero negativo para a. C.), `dateLabel`, `periodLabel`, `title`, `description`, `siteId`, `relatedTrackId`, `sourceRef`.

### 7.4 Configuración Android crítica (`AndroidManifest.xml` y `MainActivity`)
- **`MainActivity`:** heredar de `AudioServiceActivity` (no `FlutterActivity` simple) para que `audio_service` funcione con controles de pantalla bloqueada.
- **Permisos:**
  - `ACCESS_COARSE_LOCATION` y `ACCESS_FINE_LOCATION` (solicitados solo al pulsar «Mi ubicación» en el mapa).
  - `FOREGROUND_SERVICE` y `FOREGROUND_SERVICE_MEDIA_PLAYBACK` (obligatorio en Android 14+ / API 34+).
  - `WAKE_LOCK` y `POST_NOTIFICATIONS` (notificación de reproducción en Android 13+).
  - *Sin permiso `INTERNET` necesario en runtime* (o mantener solo en debug si lo exige Flutter tooling; en release funciona 100 % offline).
- **Visibilidad de paquetes (`<queries>`):** intents `geo:`, `https:` y paquetes opcionales (`com.google.android.apps.maps`, `com.waze`, `net.osmand`) para que `url_launcher` abra navegación externa correctamente en Android 11+.
- **MBTiles en primer arranque:** dado que SQLite no lee directamente archivos comprimidos dentro del APK, un `MapAssetInstaller` copiará `assets/maps/toledo_jara.mbtiles` al directorio interno de la app **solo una vez** (comparando versión/hash) mostrando un breve indicador de preparación si el archivo supera unos MB.

### 7.5 Presupuesto orientativo de tamaño del APK (`arm64-v8a`)

| Recurso | Estrategia de optimización | Tamaño estimado |
|---|---|---|
| Binario Flutter + plugins (`arm64-v8a`) | `--release --split-per-abi` | ~22–28 MB |
| Audios (18 pistas × ~3 min ≈ 54 min) | MP3/M4A mono, `64–80 kbps`, `24 kHz`, normalizado `-16 LUFS` | ~25–33 MB |
| Imágenes (25–35 fotos/recreaciones) | WebP (`max 1600 px`, calidad `80`) | ~8–14 MB |
| Mapa MBTiles (`toledo_jara.mbtiles`) | Área acotada (Puente del Arzobispo–Azután–Vascos–Sevilleja), `z10–z14` regional + `z15–z16` solo en Vascos y Azután | ~20–45 MB |
| Fuentes TTF + JSON + GeoJSON | Subset latino | ~2–3 MB |
| **Total estimado APK (`arm64-v8a`)** | **Objetivo realista: `< 120 MB`** | **~77–123 MB** |

---

## 8. Pipeline de Preparación de Recursos Offline (en Fase 2)

1. **Datos JSON (`sites.json`, `timeline.json`, `credits.json`):** extraer y revisar cada afirmación frente a las fuentes de `yacimientos-toledo`; marcar explícitamente hipótesis, discrepancias y el pendiente de coordenadas de El Barreiro.
2. **Audios Edge TTS (`tools/audio_pipeline/`):**
   - Redactar los 18 guiones en Markdown/TXT limpios (sin abreviaturas difíciles de leer para TTS: escribir «siglo once», «antes de Cristo», «carbono catorce», pronunciación cuidada de *madīna*, *qasaba*, *hammam*, *mihrab*).
   - Generar cada pista con `edge-tts` (`es-ES-AlvaroNeural` / `es-ES-ElviraNeural`).
   - Normalizar sonoridad con `ffmpeg` (`loudnorm=I=-16:TP=-1.5:LRA=11`, mono, `64–80 kbps`).
   - Registrar duración exacta real en `tracks.json` y guardar el texto como transcripción.
3. **Imágenes (`assets/images/`):**
   - Recopilar fotos reales con licencia libre (Wikimedia Commons / repositorios abiertos) de Ciudad de Vascos, Dolmen de Azután, pueblo de Azután y contexto de La Jara; documentar autor, licencia y URL en `credits.json`.
   - Generar recreaciones históricas puntuales con IA (ej. vista aérea de la *madīna* de Vascos en el s. X, construcción del túmulo del Dolmen de Azután, funcionamiento del *hammam*), **etiquetándolas siempre** en UI como `Recreación histórica (IA)`.
   - Convertir a WebP optimizado y validar nitidez y peso.
4. **Cartografía MBTiles + GeoJSON:**
   - Generar `toledo_jara.mbtiles` desde OpenStreetMap / OpenTopoMap (respetando políticas de uso/atribución ODbL) cubriendo el entorno aproximado `39.55°N–39.85°N, -5.25°W–-4.85°W` (ajustado cuando se fije el marcador de El Barreiro), con zoom fino (`z15–z16`) únicamente en los polígonos de Ciudad de Vascos y Azután.
   - Crear/verificar `azutan_dolmen_vascos.geojson` (tramo por `CM-4100`, `TO-1197` y pista a Fuentelapio / Las Cucañas) y `vascos_interior.geojson` (eje orientativo Puerta Sur → Vaguada → Alcazaba → Puerta Oeste → Baños/Tenerías).
   - **Importante:** indicar en pantalla si el track interior de Vascos es un itinerario orientativo y recordar al visitante respetar los caminos marcados dentro de la finca.

---

## 9. Hoja de Ruta por Fases

### Fase 0 — Entorno de compilación Flutter y Android en Windows
*En el estado actual `flutter`, `dart` y `adb` no están en el `PATH`.*
- Verificar/instalar **Flutter SDK** (canal estable 3.x+), **JDK 17**, **Android SDK** (`cmdline-tools`, `platform-tools`, `build-tools`, Android API 34/35).
- Aceptar licencias (`flutter doctor --android-licenses`) y confirmar `flutter doctor -v` sin bloqueantes para Android.
- Preparar un **dispositivo Android físico** con depuración USB activada (preferible para probar GPS real y audio en segundo plano) o un emulador AVD.
- **Criterio de cierre:** `flutter doctor` listo y `flutter --version` operativo en PowerShell.

### Fase 1 — Scaffolding del proyecto y sistema visual
- Crear el proyecto Flutter dentro de `src/mobile` (solo plataforma Android: `flutter create --platforms=android --org com.piedrasdetoledo --project-name piedras_de_toledo src/mobile`).
- Añadir dependencias de `pubspec.yaml`, registrar carpetas de `assets/` y fuentes TTF locales.
- Implementar `core/theme/` («Piedra y Tierra»), `core/router/` (`GoRouter` + `StatefulShellRoute` con `NavigationBar` de 4 pestañas) y componentes base reutilizables (`MediaKindBadge`, `VisitAlertBanner`, `SectionHeader`).
- **Criterio de cierre:** App vacía navegando entre las 4 pestañas principales con estética real y `flutter analyze` limpio.

### Fase 2 — Contenido y pipeline de recursos offline
- Redactar `sites.json`, `timeline.json` y `credits.json` basados en `yacimientos-toledo`.
- Resolver la ubicación precisa de referencia para **El Barreiro (Sevilleja de la Jara)**.
- Redactar los 18 guiones, generar los 18 audios con Edge TTS + normalización `ffmpeg` y volcar duraciones exactas en `tracks.json`.
- Recopilar fotos reales CC/PD + generar recreaciones históricas IA + convertir a WebP.
- Generar `toledo_jara.mbtiles` y los dos archivos `.geojson` de rutas.
- **Criterio de cierre:** Todos los assets validados, licencias registradas y peso total compatible con `< 120 MB`.

### Fase 3 — Pantallas editoriales y galería
- Implementar `HomeScreen`, `SiteDetailScreen` (principal y extra), `MoreHeritageScreen`, `GalleryScreen` (con zoom `InteractiveViewer`) y `CreditsScreen`.
- Mostrar avisos prácticos críticos (sábados 16 may–31 ene en Vascos, sin autobuses; sin aparcamiento señalizado en Azután) y bloque desplegable de discrepancias entre fuentes.
- **Criterio de cierre:** Navegación completa y fluida por los 4 lugares, imágenes con badges visibles y botón de copiar coordenadas.

### Fase 4 — Reproductor avanzado de audioguías in situ
- Configurar `AudioServiceActivity` y permisos de `mediaPlayback` en `AndroidManifest.xml`.
- Implementar `PiedrasAudioHandler` (`just_audio` + `audio_service`), `AudioController` (Riverpod), cola por sitio, velocidad `0.75x–1.5x`, salto `±15 s`, auto-avance y persistencia de última pista/velocidad en `SharedPreferences`.
- Construir `MiniPlayer` flotante persistente sobre `NavigationBar`, `AudioHubScreen` y `FullPlayerScreen` con transcripción completa legible (`A-/A+`).
- **Criterio de cierre:** Audio reproduciéndose sin cortes con pantalla bloqueada, controles funcionando en notificación Android y cambio suave entre pistas.

### Fase 5 — Mapa offline, rutas y GPS
- Implementar `MapAssetInstaller` (copia única del `.mbtiles` desde assets al almacenamiento interno).
- Construir `OfflineMapScreen` con `flutter_map` + `flutter_map_mbtiles`, capas de GeoJSON/GPX, pines diferenciados, encuadres rápidos y botón «Mi ubicación» con gestión limpia de permisos `geolocator`.
- Construir `RouteBottomSheet` con botón **«Cómo llegar»** (`url_launcher` hacia Google Maps/Waze/OsmAnd + fallback de copiar coordenadas) y enlace directo a la ficha/audio del punto.
- **Criterio de cierre:** Mapa y rutas 100 % visibles en **modo avión**, GPS funcionando en exterior y apertura correcta de navegación externa.

### Fase 6 — Línea temporal interactiva, pruebas y APK release
- Implementar `TimelineScreen` con filtros por sitio y tarjetas enlazadas a fichas/audios.
- Escribir unit tests y widget tests esenciales.
- Ejecutar `flutter analyze`, `flutter test` y compilar APK de producción (`flutter build apk --release --split-per-abi`).
- Completar el **checklist manual en dispositivo Android real** antes de la excursión.
- **Criterio de cierre:** APK instalable validado en modo avión y en un teléfono Android real.

---

## 10. Estrategia de Pruebas y Verificación

### Pruebas automatizadas (`src/mobile/test/`)
- **Unit tests:**
  - Carga y validación de `sites.json`, `tracks.json`, `timeline.json` y `credits.json` (integridad de IDs, existencia de rutas de assets).
  - Parser de GeoJSON (`azutan_dolmen_vascos.geojson`, `vascos_interior.geojson`).
  - Ordenación cronológica y filtrado de la línea temporal (fechas a. C. y d. C.).
  - Lógica de cola de reproducción (siguiente/anterior, auto-avance, velocidades permitidas).
- **Widget tests:**
  - `HomeScreen` muestra los dos sitios principales y el acceso a «Más patrimonio».
  - `SiteDetailScreen` renderiza el badge de `Recreación IA` vs `Foto real` y avisos de visita.
  - `TimelineScreen` filtra correctamente por sitio.
  - `MiniPlayer` aparece únicamente cuando hay una pista activa y responde a play/pausa.

### Checklist manual en dispositivo Android real (pre-visita)
- [ ] **Modo avión activado:** abrir la app desde cero, ver Home, fichas, galería, reproducir audios, consultar transcripción, abrir mapa MBTiles y navegar la línea temporal sin ningún error de red.
- [ ] **Audio en segundo plano:** bloquear pantalla durante 5 minutos, usar controles play/pausa/siguiente desde la pantalla de bloqueo, recibir una notificación o llamada breve y comprobar que se pausa/reanuda limpiamente.
- [ ] **Controles y lectura al sol:** verificar legibilidad en exterior, áreas táctiles cómodas con una sola mano y tamaño de fuente `A+` en transcripción.
- [ ] **GPS y permisos:** probar aceptar permiso, denegar permiso (no debe bloquear el mapa) y centrar ubicación.
- [ ] **Navegación externa:** probar «Cómo llegar» hacia Vascos, Dolmen de Azután, pueblo de Azután y Sevilleja de la Jara con app externa instalada y fallback de copiar coordenadas.
- [ ] **Instalación limpia:** comprobar tiempo de primer arranque (copia del `.mbtiles`) y tamaño final en almacenamiento.

---

## 11. Riesgos, Mitigaciones y Alcance Excluido

| Riesgo | Impacto | Mitigación |
|---|---|---|
| **Tamaño excesivo del MBTiles** | APK > 150 MB | Acotar bounding box y limitar `z15–z16` exclusivamente a Ciudad de Vascos y Azután; ajustar compresión WebP/JPG de tiles si hiciera falta |
| **Fallo de servicio `foreground` en Android 14+** | Audio cortado con pantalla bloqueada | Declarar `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, usar `AudioServiceActivity` y probar en dispositivo real desde Fase 4 |
| **Cambios en acceso no oficial a Edge TTS** | Error al generar MP3 en Fase 2 | Mantener script TTS desacoplado por Markdown/JSON para poder cambiar de motor si fuese necesario sin tocar Flutter |
| **Coordenadas exactas de El Barreiro no explícitas en texto** | Marcador impreciso en mapa | Verificar visualmente el mapa del PDF de *Alcalibe* en Fase 2 y etiquetar con honestidad la precisión del pin |
| **Acceso físico real a los yacimientos** | Visita frustrada | Destacar visiblemente en Home y Mapa: Vascos solo abre **sábados por la mañana (16 may–31 ene)** y **no es apto para autobuses**; Dolmen de Azután **no tiene señalización ni aparcamiento** en la `CM-4100` |
| **Degradación de derechos / confusión IA vs. foto real** | Desinformación al usuario | Regla estricta: ninguna recreación IA sin badge visible; toda foto real con autor y licencia en `credits.json` |

### Fuera de alcance en v1 (backlog futuro opcional)
- iOS / Web / Desktop y publicación en Google Play / App Store.
- Glosario arqueológico dedicado, checklist/progreso de visita persistente, cuaderno personal de notas/fotos y alertas de proximidad GPS (geofencing).
- Modo oscuro manual/automático y soporte multi-idioma.
- Integración de podcasts largos de NotebookLM Studio.
- Recalcular rutas offline paso a paso (turn-by-turn) sin apps externas.

---

## 12. Estado Final de Ejecución

| Fase | Estado | Resumen verificable |
|---|---|---|
| **Fase 0 — Entorno Windows** | ✅ Completada | Flutter `3.50.4` (`stable`), Dart `3.14.4`, Android SDK `37.0.0`, licencias aceptadas, `edge-tts` y `ffmpeg 8.1` |
| **Fase 1 — Scaffolding y tema** | ✅ Completada | `src/mobile` solo Android, `Playfair Display` + `Plus Jakarta Sans` locales, tema «Piedra y Tierra», `GoRouter` + 4 pestañas |
| **Fase 2 — Recursos offline** | ✅ Completada | `sites.json`, `tracks.json`, `timeline.json`, `credits.json`, 7 fotos CC/PD + 4 recreaciones IA (WebP), 18 MP3 (`35:16 min`, `-16 LUFS`), **3 MBTiles** (`Calles`, `Topográfico`, `Satélite`, `z10–z16`, `7,88 MB` total) y 2 rutas GeoJSON |
| **Fase 3 — Pantallas editoriales** | ✅ Completada | `HomeScreen`, `SiteDetailScreen` (con discrepancias y copia de coords), `GalleryScreen` (zoom `1x–4x`), `MoreHeritageScreen` y `CreditsScreen` |
| **Fase 4 — Reproductor avanzado** | ✅ Completada | `just_audio` + `audio_service` + `audio_session`, `AudioServiceActivity`, `MiniPlayer`, velocidad `0.75x–1.5x`, `±15 s`, auto-avance y transcripción `A-/A+` |
| **Fase 5 — Mapas offline y GPS** | ✅ Completada | Selector de 3 capas (`Calles`, `Topográfico`, `Satélite`), rutas GeoJSON, GPS `geolocator`, *bottom sheets* y botón **«Cómo llegar»** gratuito a Google Maps nativo (`google.navigation:`) en toda la app |
| **Fase 6 — Timeline, tests y APK** | ✅ Completada | `TimelineScreen` interactiva con filtros, `flutter analyze` (0 incidencias), `8/8` tests superados, icono propio «Piedra y Tierra», `README.md`, repo privado `mserranogit/vascos-azutan` y GitHub Release `v1.0.0` |

**Nota sobre El Barreiro (Sevilleja de la Jara):** se verificó el texto completo del PDF de *Alcalibe* vía NotebookLM MCP y se confirmó que no incluye coordenadas numéricas ni referencias UTM; el marcador se mantiene con `isApproximate: true` apuntando al núcleo de Sevilleja de la Jara (`39.5736, -4.9644`) con aviso explícito.
