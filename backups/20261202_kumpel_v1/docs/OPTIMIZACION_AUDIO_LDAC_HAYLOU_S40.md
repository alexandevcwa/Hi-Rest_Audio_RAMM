# Guía Técnica y Respaldo: Audio Inalámbrico LDAC Hi-Res para HAYLOU S40

**Sistema Anfitrión:** Manjaro Linux / Arch Linux  
**Servidor de Audio y Bluetooth:** PipeWire (`1.6+`) + WirePlumber (`0.5+`) + BlueZ (`5.87+`) + `libldac` (`2.0.2+`)  
**Motor DSP:** EasyEffects (`8.3+`, arquitectura Qt6 + plugins LV2: `LSP` y `Calf`)  
**Hardware Inalámbrico Host:** Realtek RTL8852BE Wi-Fi 6 + Bluetooth Radio (`0bda:4853`)  
**Audífonos Destino:** **HAYLOU S40** (`MAC: 24:B2:31:62:DB:82`) — Certificación *Hi-Res Audio Wireless*, códec **LDAC (hasta 24-bit / 96 kHz a 990 kbps)**, arquitectura **Coaxial Dual-Driver** (woofer dinámico de 40 mm + tweeter dedicado de 20 mm recubiertos en titanio) y cancelación activa de ruido híbrida (ANC -50 dB).

---

## 1. Diagnóstico Inicial y Cuellos de Botella Resueltos

Al auditar los registros de sesiones Bluetooth previas en Linux, se detectaron cuatro factores que impedían aprovechar la máxima definición de los **HAYLOU S40**:

1. **Perfil antiguo guardado en `a2dp-sink` / `SBC-XQ`:**
   * WirePlumber conservaba en `~/.local/state/wireplumber/default-profile` una preferencia estática hacia `a2dp-sink` estándar, forzando el uso de códecs básicos aunque `libldac` estuviera instalado. Se limpió dicho estado y se crearon reglas explícitas de prioridad hacia **`a2dp-sink-ldac`**.
2. **Tasa de bits LDAC sin fijar en modo `hq` (990 kbps):**
   * Por defecto, el codificador LDAC de PipeWire opera en modo `auto` (ABR adaptativo), reduciendo con frecuencia el ancho de banda a 660 o 330 kbps. Se configuró **`bluez5.a2dp.ldac.quality = "hq"`** para exigir **990 kbps a 96 kHz (o 909 kbps a 88.2 kHz)** con profundidad de 24 bits.
3. **Caídas accidentales al perfil telefónico Mono (16 kHz HFP/HSP):**
   * Cuando un navegador web, Discord u OBS consultaba dispositivos de entrada, WirePlumber conmutaba automáticamente los audífonos al perfil manos libres mono (`headset-head-unit`), destruyendo la calidad musical. Se desactivó `bluetooth.autoswitch-to-headset-profile` para blindar el enlace musical LDAC.
4. **Preset anterior limitado a 48 kHz:**
   * El perfil anterior usaba un *Convolver* muestreado a 48 kHz con `+20 dB` de graves, recortando las frecuencias superiores del tweeter de 20 mm y saturando la entrada del codificador Bluetooth.

---

## 2. Requisito Único en el Firmware del Audífono (App `Haylou Sound`)

> **¡MUY IMPORTANTE!** En los **HAYLOU S40**, el códec LDAC viene **apagado de fábrica** en el propio audífono. Este ajuste se realiza **una sola vez** desde tu teléfono Android y queda guardado permanentemente en la memoria interna de los S40 (incluso tras formatear tu PC):

1. Conecta los **HAYLOU S40** a tu teléfono y abre la app oficial **Haylou Sound**.
2. Entra a los ajustes del audífono y activa **LDAC ➔ ON** (el audífono se reiniciará brevemente).
3. Asegúrate de dejar **Spatial Audio (Audio Espacial) ➔ OFF** *(es mutuamente excluyente con LDAC en el chip de los S40)*.
4. En el apartado de ecualización de la app, déjalo en **Default (Predeterminado)** para evitar doble procesamiento DSP y permitir que **EasyEffects** en Linux trabaje en coma flotante de 32 bits con máxima pureza.
5. **Recomendación Wi-Fi para 990 kbps:** Como tu tarjeta Realtek RTL8852BE comparte espectro radioeléctrico en 2.4 GHz entre Wi-Fi y Bluetooth, conéctate preferiblemente a redes **Wi-Fi 5 GHz** cuando uses LDAC a 990 kbps para tener cero micro-cortes.

---

## 3. Ingeniería Acústica del Perfil `HAYLOU S40 LDAC Hi-Res`

A diferencia de unas bocinas con puerto *Bass Reflex*, unos audífonos cerrados de doble driver acoplados al oído sellan la cámara acústica (especialmente con **ANC activado**). Por ello la cadena DSP sigue este orden exacto:

`Equalizer (LSP IIR 10 bandas) ──► Bass Enhancer (Calf fino) ──► Crossfeed (Bauer/Meier) ──► Limiter (True Peak 24-bit)`

### 3.1 Etapa 1: Ecualizador de Precisión para Dual-Driver (`equalizer#0`)
* **Ganancia de entrada (`input-gain`):** `-3.5 dB` *(evita saturación digital antes de codificar en LDAC).*
* **Sin filtro pasa-altos subsónico:** Permite al driver sellado de 40 mm reproducir sub-graves reales hasta `20 Hz`.

| Banda | Frecuencia | Tipo | Factor Q | Ganancia | Propósito Acústico en los HAYLOU S40 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Band 0** | `28 Hz` | `Lo-shelf` | `0.707` | **`+2.2 dB`** | **Sub-grave profundo (20–45 Hz):** aprovecha el sello acústico del ANC y el diafragma de 40 mm sin invadir medios. |
| **Band 1** | `62 Hz` | `Bell` | `1.25` | **`+1.2 dB`** | **Pegada controlada:** impacto limpio en bombos y líneas de bajo. |
| **Band 2** | `125 Hz` | `Bell` | `1.50` | **`0.0 dB`** | **Anclaje neutro:** evita engrosar artificialmente las voces masculinas. |
| **Band 3** | `210 Hz` | `Bell` | `1.45` | **`-2.0 dB`** | **Limpieza de copa cerrada:** elimina la resonancia cavernosa interna del casco plástico, separando el bajo de los instrumentos. |
| **Band 4** | `480 Hz` | `Bell` | `1.40` | **`+0.5 dB`** | **Cuerpo orgánico:** aporta naturalidad a guitarras, cuerdas y pianos. |
| **Band 5** | `1500 Hz` | `Bell` | `1.50` | **`-0.6 dB`** | **Amplitud de escena:** relaja sutilmente los medios para dar sensación de mayor distancia espacial. |
| **Band 6** | `3200 Hz` | `Bell` | `1.35` | **`+1.5 dB`** | **Claridad vocal (*Harman Pinna Gain*):** enfoque nítido en voces principales y transitorios. |
| **Band 7** | `6200 Hz` | `Bell` | `2.20` | **`-1.2 dB`** | **Control de titanio:** doma cualquier timbre metálico o sibilancia (`S`/`T`) evitando fatiga en sesiones largas. |
| **Band 8** | `9500 Hz` | `Bell` | `1.40` | **`+2.0 dB`** | **Definición del tweeter de 20 mm:** resalta micro-detalles, armónicos de platillos y velocidad transitoria. |
| **Band 9** | `16000 Hz` | `Hi-shelf` | `0.707` | **`+2.5 dB`** | **Aire ultrasónico LDAC (96 kHz):** abre la extensión superior y sensación de aire de alta resolución. |

### 3.2 Etapa 2: Textura Armónica Sub-grave (`bass_enhancer#0`)
* **Piso (`floor`):** Activo en **`22.0 Hz`** | **Alcance (`scope`):** **`75.0 Hz`**
* **Cantidad (`amount`):** **`+1.6 dB`** | **Armónicos:** **`5.5`** *(toque sutil que aporta riqueza armónica sin restar transparencia Hi-Res).*

### 3.3 Etapa 3: Escenario Tridimensional Audiófilo (`crossfeed#0`)
* **Corte (`fcut`):** **`650 Hz`** | **Mezcla (`feed`):** **`3.0 dB`**
* **Función:** Simula la mezcla acústica natural de escuchar dos monitores de estudio frente a ti en una sala real, sacando el sonido de "dentro de la cabeza" **sin tener que activar el Spatial Audio artificial que apaga LDAC**. *(Si en algún tema deseas estéreo extremo izquierda/derecha, puedes darle clic a `Bypass` solo en Crossfeed).*

### 3.4 Etapa 4: Protección Anti-Clipping Inter-Sample (`limiter#0`)
* **Modo:** **`True Peak/24 bit`** | **Umbral (`threshold`):** **`-1.2 dB`** | **Gain Boost:** **`false`** | **ALR:** **`true`**
* **Por qué `-1.2 dB` en LDAC:** Los codificadores psicoacústicos de alta resolución como LDAC pueden generar *intersample peaks* de hasta +0.8/+1.0 dB al reconstruir la onda analógica en el DAC del audífono. Un techo *True-Peak* en `-1.2 dB` garantiza **cero distorsión de codificación**.

---

## 4. Paquetes Requeridos tras Formatear (Manjaro / Arch Linux)

```bash
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
  bluez bluez-utils libldac easyeffects lsp-plugins-lv2 calf mda.lv2 zam-plugins-lv2
```

---

## 5. Archivos Creados y Respaldo Completo para Restauración

### 5.1 Reloj Dinámico Hi-Res de PipeWire (compartido con todo el sistema)
**Ruta:** `~/.config/pipewire/pipewire.conf.d/10-hires-audio.conf`

```ini
context.properties = {
    default.clock.rate          = 48000
    default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
    default.clock.quantum       = 1024
    default.clock.min-quantum   = 256
    default.clock.max-quantum   = 2048
}
```

### 5.2 Regla Base de Códecs Bluetooth en WirePlumber
**Ruta:** `~/.config/wireplumber/wireplumber.conf.d/50-hires-alsa-bluetooth.conf`

```ini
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

### 5.3 Regla Exclusiva LDAC HQ (990 kbps) para los HAYLOU S40
**Ruta:** `~/.config/wireplumber/wireplumber.conf.d/51-haylou-s40-ldac.conf`

> **Nota sobre la MAC:** Si en el futuro cambias de unidad física de S40, verifica su dirección MAC con `bluetoothctl devices` y actualiza `24_B2_31_62_DB_82`. Si algún día estás lejos del router usando Wi-Fi 2.4 GHz y notas cortes, cambia `"hq"` por `"auto"`.

```ini
# Optimización exclusiva LDAC Hi-Res (990 kbps / 24-bit / 96 kHz) para HAYLOU S40
# MAC del dispositivo: 24:B2:31:62:DB:82 (bluez_card.24_B2_31_62_DB_82)

monitor.bluez.properties = {
  bluez5.a2dp.ldac.quality = "hq"
}

monitor.bluez.rules = [
  {
    matches = [
      {
        device.name = "bluez_card.24_B2_31_62_DB_82"
      }
    ]
    actions = {
      update-props = {
        bluez5.a2dp.ldac.quality = "hq"
        bluez5.auto-connect      = [ a2dp_sink ]
        device.profile           = "a2dp-sink-ldac"
      }
    }
  },
  {
    matches = [
      {
        node.name = "~bluez_output.24_B2_31_62_DB_82.*"
      }
    ]
    actions = {
      update-props = {
        bluez5.a2dp.ldac.quality        = "hq"
        resample.quality                = 10
        node.pause-on-idle              = false
        session.suspend-timeout-seconds = 0
      }
    }
  }
]

device.profile.priority.rules = [
  {
    matches = [
      {
        device.name = "bluez_card.24_B2_31_62_DB_82"
      }
    ]
    actions = {
      update-props = {
        priorities = "[ \"a2dp-sink-ldac\", \"a2dp-auto-prefer-quality\", \"a2dp-sink-aac\", \"a2dp-sink-sbc_xq\", \"a2dp-sink\" ]"
      }
    }
  }
]

wireplumber.settings = {
  bluetooth.profile-preference            = "quality"
  bluetooth.autoswitch-to-headset-profile = false
}
```

### 5.4 Perfiles de Auto-carga Automática en EasyEffects
Cuando enciendas tus **HAYLOU S40**, EasyEffects cambiará solo a este perfil; cuando los apagues, volverá solo al perfil de tus bocinas **Kumpel**.

**Ruta 1:** `~/.local/share/easyeffects/autoload/output/bluez_output.24_B2_31_62_DB_82.1:Headphones.json`
```json
{
    "device": "bluez_output.24_B2_31_62_DB_82.1",
    "device-description": "HAYLOU S40",
    "device-profile": "Headphones",
    "preset-name": "HAYLOU S40 LDAC Hi-Res"
}
```

**Ruta 2:** `~/.local/share/easyeffects/autoload/output/bluez_output.24_B2_31_62_DB_82.1:Headset.json`
```json
{
    "device": "bluez_output.24_B2_31_62_DB_82.1",
    "device-description": "HAYLOU S40",
    "device-profile": "Headset",
    "preset-name": "HAYLOU S40 LDAC Hi-Res"
}
```

### 5.5 Preset Completo de EasyEffects (`HAYLOU S40 LDAC Hi-Res.json`)
**Ruta:** `~/.local/share/easyeffects/output/HAYLOU S40 LDAC Hi-Res.json`

```json
{
    "output": {
        "bass_enhancer#0": {
            "amount": 1.6,
            "blend": 0.0,
            "bypass": false,
            "floor": 22.0,
            "floor-active": true,
            "harmonics": 5.5,
            "input-gain": 0.0,
            "output-gain": 0.0,
            "scope": 75.0
        },
        "blocklist": [],
        "crossfeed#0": {
            "bypass": false,
            "fcut": 650,
            "feed": 3.0,
            "input-gain": 0.0,
            "output-gain": 0.0
        },
        "equalizer#0": {
            "balance": 0.0,
            "bypass": false,
            "input-gain": -3.5,
            "left": {
                "band0": {
                    "frequency": 28.0,
                    "gain": 2.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x1",
                    "solo": false,
                    "type": "Lo-shelf",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 62.0,
                    "gain": 1.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.25,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 125.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 210.0,
                    "gain": -2.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.45,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 480.0,
                    "gain": 0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 1500.0,
                    "gain": -0.6,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 3200.0,
                    "gain": 1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 6200.0,
                    "gain": -1.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 2.2,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 9500.0,
                    "gain": 2.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 16000.0,
                    "gain": 2.5,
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
                    "frequency": 28.0,
                    "gain": 2.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 0.707,
                    "slope": "x1",
                    "solo": false,
                    "type": "Lo-shelf",
                    "width": 4.0
                },
                "band1": {
                    "frequency": 62.0,
                    "gain": 1.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.25,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band2": {
                    "frequency": 125.0,
                    "gain": 0.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 210.0,
                    "gain": -2.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.45,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 480.0,
                    "gain": 0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 1500.0,
                    "gain": -0.6,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 3200.0,
                    "gain": 1.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 6200.0,
                    "gain": -1.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 2.2,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 9500.0,
                    "gain": 2.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.4,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 16000.0,
                    "gain": 2.5,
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
            "threshold": -1.2
        },
        "plugins_order": [
            "equalizer#0",
            "bass_enhancer#0",
            "crossfeed#0",
            "limiter#0"
        ]
    }
}


---

## 6. Comandos de Activación y Verificación de LDAC en Vivo

Tras restaurar los archivos en una instalación limpia de Linux:

```bash
# 1. Limpiar perfiles antiguos guardados y recargar WirePlumber
printf "[default-profile]\n" > ~/.local/state/wireplumber/default-profile
systemctl --user restart pipewire pipewire-pulse wireplumber

# 2. Verificar que EasyEffects reconozca el preset
easyeffects -p
```

### Cómo comprobar que tus HAYLOU S40 están trabajando en LDAC Hi-Res real:
1. Enciende tus **HAYLOU S40** y conéctalos por Bluetooth.
2. Verifica que el códec negociado sea **`ldac`** y el muestreo **`96000Hz`**:
   ```bash
   pactl list sinks | grep -E "Name:|Description:|Sample Specification:|api.bluez5.codec"
   ```
   *(Deberás ver `api.bluez5.codec = "ldac"` y `s32le` / `s24le` `2ch 96000Hz`).*
3. Comprueba que EasyEffects haya cambiado automáticamente al perfil de tus audífonos:
   ```bash
   easyeffects -s
   ```
   *(Debe mostrar `output: HAYLOU S40 LDAC Hi-Res`).*
4. Supervisa la tasa y ausencia de errores en tiempo real:
   ```bash
   pw-top
   ```
