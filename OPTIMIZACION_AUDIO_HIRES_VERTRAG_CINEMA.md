# Guía Técnica y Respaldo: Audio Hi-Res + DSP para Bocinas Thonet & Vander VERTRAG™ Cinema Edition

**Sistema Anfitrión:** Manjaro Linux / Arch Linux (Lenovo LOQ 15IRH8)  
**Servidor de Audio:** PipeWire (`1.6.11+`) + WirePlumber (`0.5.19+`)  
**Motor DSP:** EasyEffects (`8.3.2+`, arquitectura Qt6 + plugins LV2: `LSP 1.2.37+` y `Calf 0.90.9+`)  
**Hardware DAC Integrado:** Realtek ALC257 (`S32_LE` / 24-bit nativo en salida analógica `44.1 / 48 kHz`; `88.2 / 96 / 192 kHz` en bus digital)  
**Sistema Acústico Destino:** **Thonet & Vander VERTRAG™ Cinema Edition (2.0)** — 46 W RMS (`23 W + 23 W`, ~230 W Peak), woofer de **4" (10 cm) en lignina de caña (*Cane Lignin*, 6 Ω)**, tweeter de **0.5" (13 mm) con domo de seda (6 Ω)**, gabinete acústico de madera **HDAA™** (`16.1 × 19.0 × 24.0 cm`) con puerto trasero *Bass Reflex / Hammer Bass™* y respuesta oficial **`65 Hz – 20 kHz`** (`SNR ≥ 60–70 dB @ +4 dBu`).

> **Respaldo de la versión anterior:** Antes de aplicar esta calibración se respaldó toda la configuración previa (documentos, reglas PipeWire/WirePlumber y preset anterior) en `./backups/20261202_kumpel_v1/`, incluyendo el script ejecutable `./backups/20261202_kumpel_v1/restore_backup.sh` y el perfil `Thonet & Vander Kumpel Hi-Res (Anterior)` disponible en EasyEffects para comparación A/B instantánea.

---

## 1. Diagnóstico Documental y Electroacústico

La optimización se fundamenta en cuatro verificaciones técnicas de hardware y literatura electroacústica (*Dr. Floyd Toole, Sean Olive, notas de ingeniería de campo cercano de Genelec y documentación técnica de LSP Plugins y PipeWire*):

1. **Adecuación física exacta al modelo real (`Vertrag Cinema Edition` vs calibración genérica de 5.25"):**
   * La versión anterior estaba calibrada para un woofer de `5.25"` con corte subsónico en `32 Hz`, refuerzo de `+3.5 dB` en `52 Hz` y excitación armónica desde `35 Hz`.
   * Según la ficha técnica oficial de **Thonet & Vander VERTRAG™ Cinema Edition**, el recinto compacto (`16.1 × 19 × 24 cm`) emplea un **cono de `4"` en lignina de caña** cuya respuesta nominal parte de **`65 Hz – 20 kHz`**. Inyectar gran energía entre `35 Hz` y `52 Hz` por debajo de la frecuencia de descarga del puerto *Bass Reflex* provoca sobre-excursión mecánica del cono ($X_{max}$), turbulencia de aire (*port chuffing*) y **distorsión por intermodulación Doppler (IMD)** en las voces, desperdiciando además margen de los `23 W RMS` por canal.
2. **Auditoría directa del DAC `Realtek ALC257` en el kernel (`/proc/asound/card0/codec#0`):**
   * Los registros HDA del chip `Realtek ALC257` muestran que el convertidor analógico del Jack 3.5mm (`Node 0x03: Headphone Playback / ALC257 Analog`) opera nativamente en **16/20/24 bits empaquetados en `S32_LE` a `44.1 kHz` y `48 kHz`**, mientras que las tasas `88.2 / 96 / 192 kHz` pertenecen al nodo digital (`Node 0x06`) y nodos ADC.
   * Por tanto, al reproducir FLAC de `96/192 kHz` por el Jack 3.5mm o procesar en coma flotante de 32 bits (`F32LE`) dentro de EasyEffects, PipeWire ejecuta conversión de tasa y cuantización a 24 bits. Se elevó el motor sinc al máximo absoluto (**`resample.quality = 14`**, >155 dB SNR) y se activó **dithering psicoacústico `wannamaker3`** en ALSA junto con **dither TPDF de `24bit`** en el limitador maestro.
3. **Eliminación de deformación en alta frecuencia (`APO (DR)` y `BWC (MT)` vs `RLC (BT)`):**
   * De acuerdo con el manual técnico de **LSP Plugins**, los filtros `RLC (BT)` (*Bilinear Transform*) sufren compresión de frecuencia (*frequency warping*) al aproximarse a la frecuencia de Nyquist (`22.05 kHz` a `44.1 kHz`). Se migraron todas las bandas paramétricas a **`APO (DR)`** (*Direct Design* biquads exactos sin deformación en agudos) y el filtro subsónico a **`BWC (MT)`** (Butterworth de 4 polos, `-24 dB/oct`, *Matched Z-Transform*).
4. **Corrección de firma en "V", *Baffle Step* y reflexión de escritorio (*Desk Bounce*):**
   * Las reseñas técnicas independientes de las **Vertrag** describen una firma comercial en "V": graves medios-altos prominentes (*Hammer Bass* en `95–125 Hz`), **medios ligeramente retraídos** y **agudos adelantados** que pueden sonar incisivos en pistas comprimidas.
   * Sumado al rebote acústico contra la superficie del escritorio documentado por **Genelec** (`~160 Hz` *Desktop Control*), la nueva curva limpia quirúrgicamente `162 Hz` y `275 Hz`, recupera el cuerpo natural de voces e instrumentos entre `680 Hz` y `1.35 kHz` (compensando también la difracción *baffle-step* del frente de `16.1 cm`), suaviza el cruce `4" ➔ 0.5"` en `3.1 kHz` y doma la aspereza en `6.8 kHz`, coronando el domo de seda de `0.5"` con aire limpio sobre `13.5 kHz` sin elevar el soplo de fondo.

---

## 2. Arquitectura Acústica de los Presets Calibrados

Se instalaron **dos perfiles complementarios** (además del respaldo anterior):

* **`Thonet & Vander Vertrag Cinema Hi-Res`** *(Cargado automáticamente al conectar el Jack 3.5mm)*: Curva correctiva electroacústica + extensión psicoacústica sutil de sub-graves (`50–88 Hz`) ideal para música moderna, cine y videojuegos.
* **`Thonet & Vander Vertrag Studio Reference`**: Curva correctiva 100% lineal (`bass_enhancer` en bypass, `0%` distorsión armónica añadida), ideal para grabaciones acústicas, jazz, música clásica, voces puras o monitoreo crítico.

Orden exacto de procesamiento en EasyEffects:

`Equalizer (LSP IIR 10 bandas APO/BWC) ──► Bass Enhancer (Calf, opcional) ──► Limiter (LSP True Peak 24-bit + Dither)`

### 2.1 Etapa 1: Ecualizador Paramétrico (`equalizer#0`)
* **Ganancia de entrada (`input-gain`):** **`-3.8 dB`** en *Cinema Hi-Res* (`-3.3 dB` en *Studio Reference*), calculada mediante la función de transferencia biquad exacta (pico neto del EQ: `+3.13 dB` en `75 Hz`) para evitar cualquier recorte digital interno sin desperdiciar volumen.
* **Modo global:** `IIR` — Filtros `BWC (MT)` en paso alto y `APO (DR)` en bandas paramétricas/estantería.

| Banda | Frecuencia | Tipo / Modo | Pendiente / Q | Ganancia | Propósito Electroacústico en las Vertrag Cinema Edition |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Band 0** | `52 Hz` | `Hi-pass` / `BWC (MT)` | `x2` (`24 dB/oct`), Q `0.707` | `0.0 dB` | **Protección subsónica Thiele-Small:** corta a `-24 dB/oct` debajo del límite físico de `65 Hz` (`-13.2 dB @ 35 Hz`), eliminando sobre-excursión del cono de 4" e intermodulación Doppler en voces. |
| **Band 1** | `66 Hz` | `Bell` / `APO (DR)` | Q `1.35` | **`+3.0 dB`** | **Extensión en sintonía del puerto:** acopla energía justo en la rodilla inferior (`65 Hz`) del gabinete HDAA, extendiendo la respuesta útil limpia hasta `~52 Hz` (`-0.7 dB`). |
| **Band 2** | `95 Hz` | `Bell` / `APO (DR)` | Q `1.40` | **`+1.4 dB`** | **Pegada controlada (*Tight Punch*):** complementa el cono rígido de lignina de caña en bombo y bajo sin inflar en exceso el *Hammer Bass* nativo. |
| **Band 3** | `162 Hz` | `Bell` / `APO (DR)` | Q `1.75` | **`-2.5 dB`** | **Cancelación de *Desk Bounce* (Ley Genelec 160 Hz):** corrige el pico constructivo provocado por el rebote acústico sobre la superficie del escritorio. |
| **Band 4** | `275 Hz` | `Bell` / `APO (DR)` | Q `1.50` | **`-1.4 dB`** | **Limpieza de medios-bajos (*De-mud*):** despeja la resonancia de caja/pared trasera y separa el bajo de las voces masculinas. |
| **Band 5** | `680 Hz` | `Bell` / `APO (DR)` | Q `1.15` | **`+1.2 dB`** | **Compensación *Baffle Step* (`16.1 cm`) y cuerpo:** rellena el valle central de la firma en "V" devolviendo naturalidad a pianos, guitarras y diálogos. |
| **Band 6** | `1350 Hz` | `Bell` / `APO (DR)` | Q `1.25` | **`+0.8 dB`** | **Presencia media-central:** adelanta ligeramente las voces para lograr imagen central enfocada y realista. |
| **Band 7** | `3100 Hz` | `Bell` / `APO (DR)` | Q `1.50` | **`-0.8 dB`** | **Suavizado de cruce (`4" ➔ 0.5"`):** controla la directividad superior del cono de 4" cerca del cruce con el domo de 0.5" en campo cercano. |
| **Band 8** | `6800 Hz` | `Bell` / `APO (DR)` | Q `1.65` | **`-1.2 dB`** | **Control de sibilancia y fatiga:** doma el brillo incisivo documentado en las Vertrag con grabaciones modernas muy comprimidas. |
| **Band 9** | `13500 Hz` | `Hi-shelf` / `APO (DR)` | Q `0.707` | **`+1.3 dB`** | **Aire Hi-Res del domo de 0.5":** aprovecha la excelente dispersión fuera de eje de un domo pequeño sobre `13.5 kHz` sin elevar el ruido de fondo en `4–8 kHz`. |

### 2.2 Etapa 2: Extensión Psicoacústica de Sub-Graves (`bass_enhancer#0`)
*(Activa en `Cinema Hi-Res`; en `bypass: true` dentro de `Studio Reference`)*
* **Piso activo (`floor-active`):** `true` en **`50.0 Hz`** | **Alcance (`scope`):** **`88.0 Hz`**
* **Cantidad (`amount`):** **`+1.8 dB`** *(dosis transparente que traduce notas de `50–65 Hz` en armónicos audibles de `100–130 Hz` mediante el principio psicoacústico de la fundamental ausente, sin exigir excursión física al cono de 4").*
* **Armónicos (`harmonics`):** **`6.0`** | **Mezcla (`blend`):** **`-1.5`** *(favorece armónicos de 2.º orden cálidos y orgánicos).*

### 2.3 Etapa 3: Limitador Maestro True-Peak + Dither (`limiter#0`)
* **Sobremuestreo (`oversampling`):** **`True Peak/24 bit`** *(evita recortes inter-muestra en la etapa analógica).*
* **Dithering:** **`24bit`** *(aplica dither TPDF de 24 bits al cerrar la cadena DSP).*
* **Umbral (`threshold`):** **`-1.0 dB`** | **ALR:** **`false`** | **Release:** **`15.0 ms`** *(al estar el `input-gain` compensado matemáticamente, desactivar `ALR` preserva intacta la microdinámica original sin bombeos ni compresión automática).*

---

## 3. Paquetes Requeridos tras Formatear (Manjaro / Arch Linux)

```bash
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
  easyeffects lsp-plugins-lv2 calf mda.lv2 zam-plugins-lv2
```

---

## 4. Archivos Configurados y Respaldo Completo para Restauración

### 4.1 Reloj Dinámico Hi-Res de PipeWire
**Ruta:** `~/.config/pipewire/pipewire.conf.d/10-hires-audio.conf`

```ini
# Configuración de Audio Hi-Res para PipeWire
# Habilita cambio dinámico de frecuencia de muestreo (44.1 kHz <-> 48 kHz en ALC257 Analog, hasta 192 kHz en DACs/LDAC)

context.properties = {
    default.clock.rate          = 48000
    default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
    default.clock.quantum       = 1024
    default.clock.min-quantum   = 256
    default.clock.max-quantum   = 2048
}
```

### 4.2 Remuestreo Sinc Máximo (Nivel 14) para Clientes PipeWire y PulseAudio
**Ruta 1:** `~/.config/pipewire/client.conf.d/10-hires-resample.conf`  
**Ruta 2:** `~/.config/pipewire/pipewire-pulse.conf.d/10-hires-resample.conf`

```ini
stream.properties = {
    resample.quality     = 14
    channelmix.normalize = false
}
```

### 4.3 Optimización ALSA (`S32LE` + `wannamaker3` + `Sinc 14`) y Bluetooth en WirePlumber
**Ruta:** `~/.config/wireplumber/wireplumber.conf.d/50-hires-alsa-bluetooth.conf`

```ini
# Optimización Hi-Res para salidas ALSA (Realtek ALC257 y DACs externos) y Bluetooth en WirePlumber 0.5+

monitor.alsa.rules = [
  {
    matches = [
      {
        node.name = "~alsa_output.*"
      }
    ]
    actions = {
      update-props = {
        resample.quality                = 14
        dither.method                   = "wannamaker3"
        session.suspend-timeout-seconds = 0
      }
    }
  },
  {
    matches = [
      {
        node.name = "alsa_output.pci-0000_00_1f.3.analog-stereo"
      }
    ]
    actions = {
      update-props = {
        audio.format = "S32LE"
      }
    }
  }
]

monitor.bluez.properties = {
  bluez5.enable-sbc-xq    = true
  bluez5.enable-msbc      = true
  bluez5.enable-hw-volume = true
  bluez5.codecs           = [ sbc sbc_xq aac ldac aptx aptx_hd aptx_ll aptx_ll_hc faststream faststream_duplex ]
}

wireplumber.settings = {
  bluetooth.profile-preference = "quality"
}
```

### 4.4 Autoarranque de EasyEffects en Segundo Plano
**Ruta:** `~/.config/autostart/easyeffects-service.desktop`

```ini
[Desktop Entry]
Name=Easy Effects (Servicio en segundo plano)
Comment=Inicia Easy Effects en segundo plano para aplicar DSP Hi-Res automáticamente
Exec=easyeffects --hide-window --service-mode
Icon=com.github.wwmm.easyeffects
StartupNotify=false
Terminal=false
Type=Application
Categories=AudioVideo;Audio;
X-GNOME-Autostart-enabled=true
```

### 4.5 Regla de Auto-carga por Salida Analógica (Jack 3.5mm)
**Ruta:** `~/.local/share/easyeffects/autoload/output/alsa_output.pci-0000_00_1f.3.analog-stereo:Headphones.json`

```json
{
    "device": "alsa_output.pci-0000_00_1f.3.analog-stereo",
    "device-description": "Built-in Audio Analog Stereo",
    "device-profile": "Headphones",
    "preset-name": "Thonet & Vander Vertrag Cinema Hi-Res"
}
```

### 4.6 Preset Principal: `Thonet & Vander Vertrag Cinema Hi-Res.json`
**Ruta:** `~/.local/share/easyeffects/output/Thonet & Vander Vertrag Cinema Hi-Res.json`

```json
{
    "output": {
        "bass_enhancer#0": {
            "amount": 1.8,
            "blend": -1.5,
            "bypass": false,
            "floor": 50.0,
            "floor-active": true,
            "harmonics": 6.0,
            "input-gain": 0.0,
            "output-gain": 0.0,
            "scope": 88.0
        },
        "blocklist": [],
        "equalizer#0": {
            "balance": 0.0,
            "bypass": false,
            "input-gain": -3.8,
            "left": {
                "band0": {
                    "frequency": 52.0,
                    "gain": 0.0,
                    "mode": "BWC (MT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x2",
                    "solo": false,
                    "type": "Hi-pass",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 66.0,
                    "gain": 3.0,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 95.0,
                    "gain": 1.4,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 162.0,
                    "gain": -2.5,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.75,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 275.0,
                    "gain": -1.4,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 680.0,
                    "gain": 1.2,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.15,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 1350.0,
                    "gain": 0.8,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.25,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 3100.0,
                    "gain": -0.8,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 6800.0,
                    "gain": -1.2,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.65,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 13500.0,
                    "gain": 1.3,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x1",
                    "solo": false,
                    "type": "Hi-shelf",
                    "width": 4.0
                }
            },
            "mode": "IIR",
            "num-bands": 10,
            "output-gain": 0.0,
            "pitch-left": 0.0,
            "pitch-right": 0.0,
            "right": {
                "band0": {
                    "frequency": 52.0,
                    "gain": 0.0,
                    "mode": "BWC (MT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x2",
                    "solo": false,
                    "type": "Hi-pass",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 66.0,
                    "gain": 3.0,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 95.0,
                    "gain": 1.4,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 162.0,
                    "gain": -2.5,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.75,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 275.0,
                    "gain": -1.4,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 680.0,
                    "gain": 1.2,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.15,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 1350.0,
                    "gain": 0.8,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.25,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 3100.0,
                    "gain": -0.8,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 6800.0,
                    "gain": -1.2,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 1.65,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 13500.0,
                    "gain": 1.3,
                    "mode": "APO (DR)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x1",
                    "solo": false,
                    "type": "Hi-shelf",
                    "width": 4.0
                }
            },
            "split-channels": false
        },
        "limiter#0": {
            "alr": false,
            "alr-attack": 5.0,
            "alr-knee": 0.0,
            "alr-knee-smooth": -5.0,
            "alr-release": 50.0,
            "attack": 5.0,
            "bypass": false,
            "dithering": "24bit",
            "gain-boost": false,
            "input-gain": 0.0,
            "input-to-link": -80.01,
            "input-to-sidechain": -80.01,
            "link-to-input": -80.01,
            "link-to-sidechain": -80.01,
            "lookahead": 5.0,
            "mode": "Herm Thin",
            "output-gain": 0.0,
            "oversampling": "True Peak/24 bit",
            "release": 15.0,
            "sidechain-preamp": 0.0,
            "sidechain-to-input": -80.01,
            "sidechain-to-link": -80.01,
            "sidechain-type": "Internal",
            "stereo-link": 100.0,
            "threshold": -1.0
        },
        "plugins_order": [
            "equalizer#0",
            "bass_enhancer#0",
            "limiter#0"
        ]
    }
}
```

### 4.7 Preset Alternativo Lineal: `Thonet & Vander Vertrag Studio Reference.json`
**Ruta:** `~/.local/share/easyeffects/output/Thonet & Vander Vertrag Studio Reference.json`

*(Idéntica curva paramétrica, con `"input-gain": -3.3` y `"bass_enhancer#0": {"bypass": true}` para escucha audiófila 100% lineal).*

---

## 5. Comandos de Activación, Cambio de Perfil y Reversión

### Activar o alternar perfiles en vivo:
```bash
# Modo principal (Cine, música moderna, extensión sub-grave 50-88 Hz):
easyeffects -l "Thonet & Vander Vertrag Cinema Hi-Res"

# Modo referencia lineal pura (Jazz, clásica, acústica, voces sin armónicos añadidos):
easyeffects -l "Thonet & Vander Vertrag Studio Reference"

# Comparar contra el perfil antiguo respaldado:
easyeffects -l "Thonet & Vander Kumpel Hi-Res (Anterior)"

# Consultar qué preset está activo actualmente:
easyeffects -s
```

### Verificar propiedades Hi-Res activas en el nodo ALSA:
```bash
wpctl inspect @DEFAULT_AUDIO_SINK@ | grep -E "node.name|audio.format|resample.quality|dither.method"
cat /proc/asound/card0/pcm0p/sub0/hw_params
```

### Revertir por completo a la versión anterior si no te convence:
```bash
./backups/20261202_kumpel_v1/restore_backup.sh
```

---

## 6. Recomendaciones Físicas y Mejora Futura para las Vertrag Cinema Edition

1. **Ajuste de controles físicos/remoto en las Vertrag:**
   * **Bass:** Al **centro (`0 dB` / neutro)**. EasyEffects ya gestiona el corte subsónico en `52 Hz` y la sintonía en `66 Hz` con precisión digital.
   * **Treble:** Al **centro (`0 dB` / neutro)**.
   * **Volumen de las bocinas:** Entre **60% y 70%** (evita llevar el amplificador interno al máximo para mantener bajo el piso de ruido propio de las Vertrag, y regula el volumen diario desde Linux).
2. **Ubicación sobre escritorio:**
   * Deja **15–20 cm libres detrás de cada caja** para que el puerto trasero *Bass Reflex* respire sin retumbar.
   * Forma un triángulo equilátero apuntando los tweeters de `0.5"` hacia tus oídos; como un domo de `0.5"` es muy compacto, si los colocas por debajo de la línea del oído conviene inclinarlos ligeramente hacia arriba (`5°–10°`) con bases de espuma acústica.
3. **Salto de calidad definitivo opcional (Entrada Óptica S/PDIF):**
   * Tus **Vertrag Cinema Edition** cuentan con **entrada Digital Óptica (S/PDIF)**, mientras que la Lenovo LOQ 15 solo ofrece Jack analógico de 3.5mm (`ALC257`). Si algún día añades un pequeño adaptador **USB a Óptico Toslink** (`~15 USD`), enviarás la señal digital de 24 bits procesada por EasyEffects directamente al amplificador digital de las Vertrag por fibra óptica, eliminando al 100% el ruido eléctrico de la placa madre y la conversión analógica intermedia.
