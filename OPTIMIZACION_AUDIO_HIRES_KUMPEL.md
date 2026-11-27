# Guía Técnica y Respaldo: Audio Hi-Res + DSP para Bocinas Thonet & Vander Kumpel

**Sistema Anfitrión:** Manjaro Linux / Arch Linux  
**Servidor de Audio:** PipeWire (`1.6+`) + WirePlumber (`0.5+`)  
**Motor DSP:** EasyEffects (`8.3+`, arquitectura Qt6 + plugins LV2: `LSP` y `Calf`)  
**Hardware DAC Integrado:** Realtek ALC257 (24-bit nativo, hasta 192 kHz)  
**Sistema Acústico Destino:** **Thonet & Vander Kumpel™ (2.0)** — 50 W RMS (25 W + 25 W), woofer de 5.25" en fibra de aramida, tweeter de domo de seda, gabinete acústico de madera HDAA con puerto *Bass Reflex* (35 Hz – 20 kHz).

---

## 1. Diagnóstico Inicial y Mejoras Aplicadas

Antes de esta optimización, el subsistema de audio presentaba tres cuellos de botella que impedían aprovechar tanto el audio de Alta Definición (*Hi-Res*) como la respuesta física de las bocinas **Kumpel**:

1. **Frecuencia de muestreo bloqueada a 48 kHz:**
   * Por defecto, PipeWire fijaba el reloj maestro únicamente en `48000 Hz`, forzando remuestreo (*resampling*) constante al reproducir música en calidad CD (`44.1 kHz`) o *Hi-Res* (`88.2 kHz`, `96 kHz`, `192 kHz`), a pesar de que el DAC **Realtek ALC257** soporta nativamente 16/20/24 bits hasta `192 kHz`.
2. **Calidad de remuestreo estándar (`resample.quality = 4`):**
   * Cuando varias aplicaciones suenan a la vez o interviene un procesador DSP como EasyEffects (que opera internamente en coma flotante de 32 bits `F32LE`), PipeWire utilizaba el interpolador básico de escritorio en vez del algoritmo audiófilo de alta precisión (`resample.quality = 10`, relación señal/ruido >140 dB).
3. **Preset previo inadecuado para monitores estéreo 2.0:**
   * El preset anterior (`Bass Enhancing + Perfect EQ`) utilizaba un *Convolver* de sonido envolvente virtual diseñado para audífonos a 48 kHz (`Razor Surround +20 bass`), lo cual degradaba la imagen estéreo real de unas cajas acústicas de madera 2.0 y provocaba excursión excesiva/saturación en el puerto *Bass Reflex*.
4. **Cortes por suspensión de energía y códecs Bluetooth:**
   * Se desactivó la suspensión por inactividad en salidas ALSA (`session.suspend-timeout-seconds = 0`) para eliminar chasquidos al iniciar reproducción y se habilitaron códecs Bluetooth de alta tasa de bits (`SBC-XQ`, `AAC`, `LDAC`, `aptX-HD`) en caso de uso inalámbrico.

---

## 2. Arquitectura Acústica del Preset `Thonet & Vander Kumpel Hi-Res`

La cadena de efectos de salida en EasyEffects se diseñó específicamente para las características electromecánicas del woofer de **5.25" de fibra de aramida** y el **tweeter de seda** sobre escritorio, usando solo 3 etapas transparentes en este orden exacto:

`Equalizer (LSP IIR 10 bandas) ──► Bass Enhancer (Calf) ──► Limiter (LSP True Peak 24-bit)`

### 2.1 Etapa 1: Ecualizador Paramétrico (`equalizer#0`)
* **Ganancia de entrada (`input-gain`):** `-4.5 dB` *(Reserva margen dinámico / headroom para evitar recorte digital interno tras realzar subgraves).*
* **Modo:** `IIR` — Filtros `RLC (BT)` sin distorsión de amplitud.

| Banda | Frecuencia | Tipo de Filtro | Pendiente / Q | Ganancia | Propósito Acústico en las Kumpel |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Band 0** | `32 Hz` | `Hi-pass` (Paso alto) | `x2` (12 dB/oct), Q `0.707` | `0.0 dB` | **Filtro subsónico:** corta energía por debajo de 32 Hz donde el puerto *Bass Reflex* se descarga, evitando movimiento inútil del cono y dejando el bajo firme y rápido. |
| **Band 1** | `52 Hz` | `Bell` | Q `1.20` | **`+3.5 dB`** | **Sub-grave profundo:** aprovecha la sintonía natural de la caja de madera HDAA. |
| **Band 2** | `85 Hz` | `Bell` | Q `1.15` | **`+3.0 dB`** | **Pegada (*Punch / Hammer Bass*):** refuerza el impacto físico del bombo y bajo eléctrico en el cono de 5.25". |
| **Band 3** | `130 Hz` | `Bell` | Q `1.40` | **`+1.0 dB`** | **Cuerpo y calidez:** transición suave entre graves y medios-bajos. |
| **Band 4** | `240 Hz` | `Bell` | Q `1.50` | **`-1.5 dB`** | **Limpieza de escritorio:** elimina el emborronamiento ("efecto caja") causado por el rebote acústico contra la mesa. |
| **Band 5** | `600 Hz` | `Bell` | Q `1.40` | **`0.0 dB`** | **Medios neutros:** conserva el timbre natural de voces e instrumentos. |
| **Band 6** | `1200 Hz` | `Bell` | Q `1.40` | **`-0.5 dB`** | **Control de fibra de aramida:** suaviza ligeramente la zona media-alta cercana al cruce (*crossover*). |
| **Band 7** | `3500 Hz` | `Bell` | Q `1.40` | **`+1.0 dB`** | **Presencia y definición:** aporta claridad vocal y ataque de cuerdas/percusión. |
| **Band 8** | `8000 Hz` | `Bell` | Q `1.40` | **`+1.5 dB`** | **Detalle del domo de seda:** realza microdetalles y platillos evitando la zona sibilante (5.5–6.5 kHz). |
| **Band 9** | `15000 Hz` | `Hi-shelf` | Q `0.707` | **`+2.0 dB`** | **Aire Hi-Res:** abre la escena espacial y extensión de alta frecuencia hasta 20 kHz. |

### 2.2 Etapa 2: Realzador Psicoacústico de Graves (`bass_enhancer#0`)
* **Piso activo (`floor-active`):** `true` en **`35.0 Hz`** *(respeta el límite mecánico inferior de las Kumpel).*
* **Alcance (`scope`):** **`90.0 Hz`**
* **Cantidad (`amount`):** **`+3.8 dB`** *(si deseas aún más peso en electrónica/hip-hop, puedes subirlo hasta `4.8 dB`; para mezcla más neutra, bájalo a `2.5 dB`).*
* **Armónicos (`harmonics`):** **`7.0`** | **Mezcla (`blend`):** **`0.0`** *(equilibrio entre 2.º armónico cálido y 3.er armónico con definición).*

### 2.3 Etapa 3: Limitador Maestro True-Peak (`limiter#0`)
* **Sobremuestreo (`oversampling`):** **`True Peak/24 bit`** *(detecta picos inter-muestra reales con precisión de 24 bits).*
* **Umbral (`threshold`):** **`-1.0 dB`** | **Gain Boost:** **`false`** *(protege contra saturación sin comprimir el rango dinámico original de la música).*
* **ALR (Automatic Level Regulation):** **`true`** (`Attack: 5 ms`, `Release: 50 ms`) *(evita bombeos bruscos en subidas fuertes de sub-grave).*

---

## 3. Paquetes Requeridos tras Formatear (Manjaro / Arch Linux)

Si reinstalas el sistema desde cero, instala primero toda la pila de audio y los paquetes de plugins LV2 requeridos por EasyEffects:

```bash
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
  easyeffects lsp-plugins-lv2 calf mda.lv2 zam-plugins-lv2
```

---

## 4. Archivos Creados y Respaldo Completo para Restauración

A continuación se documentan **todos los archivos exactos** creados en tu directorio personal (`~`). Para restaurarlos tras un formateo, basta con recrear estos archivos en sus rutas respectivas.

### 4.1 Reloj Dinámico Hi-Res de PipeWire
**Ruta:** `~/.config/pipewire/pipewire.conf.d/10-hires-audio.conf`

```ini
# Configuración de Audio Hi-Res para PipeWire
# Habilita cambio dinámico de frecuencia de muestreo (sample rate switching nativo)
# Optimizado para Realtek ALC257 (24-bit: 44.1 / 48 / 88.2 / 96 / 192 kHz) y DACs USB externos

context.properties = {
    default.clock.rate          = 48000
    default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
    default.clock.quantum       = 1024
    default.clock.min-quantum   = 256
    default.clock.max-quantum   = 2048
}
```

### 4.2 Remuestreo Audiófilo para Clientes PipeWire y PulseAudio
**Ruta 1:** `~/.config/pipewire/client.conf.d/10-hires-resample.conf`  
**Ruta 2:** `~/.config/pipewire/pipewire-pulse.conf.d/10-hires-resample.conf` *(mismo contenido en ambos archivos)*

```ini
stream.properties = {
    resample.quality     = 10
    channelmix.normalize = false
}
```

### 4.3 Optimización ALSA y Bluetooth en WirePlumber
**Ruta:** `~/.config/wireplumber/wireplumber.conf.d/50-hires-alsa-bluetooth.conf`

```ini
# Optimización Hi-Res para salidas ALSA (Cable/DAC) y Bluetooth en WirePlumber 0.5+

monitor.alsa.rules = [
  {
    matches = [
      {
        node.name = "~alsa_output.*"
      }
    ]
    actions = {
      update-props = {
        resample.quality                = 10
        session.suspend-timeout-seconds = 0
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
Exec=easyeffects --service-mode
Icon=com.github.wwmm.easyeffects
StartupNotify=false
Terminal=false
Type=Application
Categories=AudioVideo;Audio;
X-GNOME-Autostart-enabled=true
```

### 4.5 Auto-carga Automática del Preset por Salida Analógica
**Ruta:** `~/.local/share/easyeffects/autoload/output/alsa_output.pci-0000_00_1f.3.analog-stereo:Headphones.json`

> **Nota:** Si al formatear cambia el identificador PCI de tu placa madre, puedes reasignar el auto-cargado desde la interfaz gráfica de EasyEffects en **Presets ➔ Autoloading ➔ botón `+`** con las bocinas conectadas.

```json
{
    "device": "alsa_output.pci-0000_00_1f.3.analog-stereo",
    "device-description": "Built-in Audio Analog Stereo",
    "device-profile": "Headphones",
    "preset-name": "Thonet & Vander Kumpel Hi-Res"
}
```

### 4.6 Preset Completo de EasyEffects (`Thonet & Vander Kumpel Hi-Res.json`)
**Ruta:** `~/.local/share/easyeffects/output/Thonet & Vander Kumpel Hi-Res.json`

```json
{
    "output": {
        "bass_enhancer#0": {
            "amount": 3.8,
            "blend": 0.0,
            "bypass": false,
            "floor": 35.0,
            "floor-active": true,
            "harmonics": 7.0,
            "input-gain": 0.0,
            "output-gain": 0.0,
            "scope": 90.0
        },
        "blocklist": [],
        "equalizer#0": {
            "balance": 0.0,
            "bypass": false,
            "input-gain": -4.5,
            "left": {
                "band0": {
                    "frequency": 32.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x2",
                    "solo": false,
                    "type": "Hi-pass",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 52.0,
                    "gain": 3.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.2,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 85.0,
                    "gain": 3.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.15,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 130.0,
                    "gain": 1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 240.0,
                    "gain": -1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 600.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 1200.0,
                    "gain": -0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 3500.0,
                    "gain": 1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 8000.0,
                    "gain": 1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 15000.0,
                    "gain": 2.0,
                    "mode": "RLC (BT)",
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
                    "frequency": 32.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x2",
                    "solo": false,
                    "type": "Hi-pass",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 52.0,
                    "gain": 3.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.2,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 85.0,
                    "gain": 3.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.15,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 130.0,
                    "gain": 1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 240.0,
                    "gain": -1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 600.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 1200.0,
                    "gain": -0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 3500.0,
                    "gain": 1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 8000.0,
                    "gain": 1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 15000.0,
                    "gain": 2.0,
                    "mode": "RLC (BT)",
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
            "alr": true,
            "alr-attack": 5.0,
            "alr-knee": 0.0,
            "alr-knee-smooth": -5.0,
            "alr-release": 50.0,
            "attack": 5.0,
            "bypass": false,
            "dithering": "None",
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
            "release": 25.0,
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

---

## 5. Comandos de Activación y Verificación

Tras restaurar los archivos en una instalación limpia, ejecuta:

```bash
# 1. Reiniciar servicios de PipeWire y WirePlumber
systemctl --user restart pipewire pipewire-pulse wireplumber

# 2. Iniciar EasyEffects en segundo plano y cargar el preset
easyeffects --service-mode &
easyeffects -l "Thonet & Vander Kumpel Hi-Res"
easyeffects -b 2
```

### Comandos útiles para comprobar que el Hi-Res está funcionando:
* **Verificar tasas de muestreo permitidas en PipeWire:**
  ```bash
  pw-metadata -n settings
  ```
  *(Debe mostrar `clock.allowed-rates` con `[ 44100, 48000, 88200, 96000, 176400, 192000 ]`).*
* **Monitorear en vivo a qué Hz y formato está trabajando tu tarjeta mientras suena una canción FLAC Hi-Res:**
  ```bash
  pw-top
  ```
  *(Verás la columna `FORMAT` en `S32LE` / `F32LE` y `RATE` cambiando dinámicamente a `44100`, `96000` o `192000` según la pista).*
* **Verificar qué preset tiene cargado EasyEffects:**
  ```bash
  easyeffects -s
  ```

---

## 6. Recomendaciones Físicas para las Bocinas Thonet & Vander Kumpel

1. **Conexión recomendada:** Usa siempre **cable AUX 3.5mm a RCA** (o un DAC USB externo / salida óptica SPDIF hacia la entrada óptica de las Kumpel) para disfrutar de audio sin compresión de 24 bits. Reserva Bluetooth para comodidad casual.
2. **Perillas laterales de las Kumpel:**
   * **Volume:** Entre **65% y 75%** (controla el volumen diario desde Linux).
   * **Bass:** Al **centro (0 dB / 12 en punto)**. Como EasyEffects ya procesa el sub-grave y los armónicos con precisión digital y limitador *True-Peak*, subir de más la perilla analógica sumaría ganancia doble.
   * **Treble:** Al **centro (0 dB / 12 en punto)**.
3. **Ubicación acústica:** Separa las cajas al menos **10–15 cm de la pared trasera** para que el puerto trasero *Bass Reflex* respire sin retumbar, y oriéntalas ligeramente hacia tus oídos formando un triángulo equilátero.
