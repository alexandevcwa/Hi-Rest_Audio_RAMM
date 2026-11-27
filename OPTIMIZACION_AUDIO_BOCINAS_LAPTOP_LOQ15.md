# Guía Técnica y Respaldo: Optimización de Altavoces Integrados Lenovo LOQ 15IRH8

**Sistema Anfitrión:** Manjaro Linux / Arch Linux  
**Equipo Portátil:** **Lenovo LOQ 15IRH8 (`Modelo 82XV`)**  
**Códec de Audio:** Realtek ALC257 (ALC3287 OEM Lenovo) — Salida `alsa_output.pci-0000_00_1f.3.analog-stereo`  
**Altavoces Físicos:** Estéreo integrados `2W x 2` orientados hacia abajo (*downward-firing*)  
**Motor DSP:** PipeWire (`1.6+`) + EasyEffects (`8.3+`, plugins LV2: `LSP` y `Calf`)

---

## 1. Diagnóstico Físico y de Software en Linux

Los micro-altavoces de `2W` de la **Lenovo LOQ 15IRH8** dependen en Windows del procesador propietario *Nahimic (SteelSeries)*. En Linux sin procesar presentan cuatro limitaciones críticas que esta configuración resuelve de raíz:

1. **Saturación por sub-graves imposibles (`< 115 Hz`):**
   * Las cápsulas de `2W` no pueden mover suficiente aire debajo de `115 Hz`. Sin un filtro pasa-altos, los bombos y bajos agotan el amplificador interno haciendo vibrar el chasis plástico y restando volumen al resto del espectro.
2. **Resonancia nasal/enlatada del chasis (`900 Hz – 2.2 kHz`):**
   * La cavidad plástica inferior y el rebote contra el escritorio producen un timbre "chillón" o telefónico alrededor de `1.1 kHz` y `2.2 kHz`, además de absorber el brillo agudo superior (`> 8 kHz`).
3. **Bajo volumen en voces y contenido multimedia:**
   * Vídeos de YouTube, cursos, llamadas y películas suelen grabarse con voces entre `-18 dB` y `-24 dB`, quedando por debajo del ruido ambiente o de los ventiladores del equipo.
4. **Imagen estéreo estrecha:**
   * La corta separación física entre ambos altavoces inferiores hace que el sonido parezca salir de un único punto debajo del teclado.

---

## 2. Ecosistema de Conmutación Triple 100% Automática

Con los tres perfiles creados en tu sistema, **EasyEffects conmuta automáticamente sin tocar nada** según qué salida esté activa en PipeWire:

| Situación Física | Dispositivo / Ruta Detectada | Preset Cargado Automáticamente |
| :--- | :--- | :--- |
| **Solo con la laptop (cable desconectado)** | `Built-in Audio` ➔ `Speakers` / `Speaker` | **`Lenovo LOQ 15 Speakers Pro`** |
| **Bocinas conectadas al jack 3.5mm** | `Built-in Audio` ➔ `Headphones` | **`Thonet & Vander Kumpel Hi-Res`** |
| **Audífonos Bluetooth encendidos** | `HAYLOU S40` ➔ `Headphones` / `Headset` | **`HAYLOU S40 LDAC Hi-Res`** |

> **Seguridad acústica:** Gracias a esta separación por puerto (`Speakers` vs `Headphones`), la potente ganancia dinámica de los altavoces internos de la laptop **jamás se aplica por accidente** al conectar tus bocinas Kumpel o unos audífonos por cable.

---

## 3. Arquitectura DSP del Perfil `Lenovo LOQ 15 Speakers Pro` (Balanceado Fuerte)

La cadena procesa el audio en coma flotante de 32 bits a través de **6 etapas en serie**:

`Equalizer ──► Bass Enhancer ──► Upward Compressor ──► Multiband Compressor ──► Stereo Tools ──► True-Peak Limiter`

### 3.1 Etapa 1: Ecualizador Correctivo de Chasis (`equalizer#0`)
* **Ganancia de entrada (`input-gain`):** `-2.0 dB`

| Banda | Frecuencia | Tipo | Pendiente / Q | Ganancia | Función Acústica en la Lenovo LOQ 15IRH8 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Band 0** | `115 Hz` | `Hi-pass` | `x2` (12 dB/oct), Q `0.707` | `0.0 dB` | **Protección mecánica:** elimina sub-graves irrecuperables (<115 Hz), liberando toda la potencia de 2W para sonido limpio. |
| **Band 1** | `185 Hz` | `Bell` | Q `1.20` | **`+3.5 dB`** | **Golpe grave útil:** refuerza el punto exacto donde el altavoz sí entrega pegada física. |
| **Band 2** | `290 Hz` | `Bell` | Q `1.30` | **`+2.5 dB`** | **Cuerpo y calidez:** da peso natural a voces masculinas, guitarras y cajas. |
| **Band 3** | `550 Hz` | `Bell` | Q `1.50` | **`-1.0 dB`** | **Descongestión:** quita opacidad acartonada en medios-bajos. |
| **Band 4** | `1100 Hz` | `Bell` | Q `1.45` | **`-2.5 dB`** | **Anti-lata principal:** suprime la resonancia plástica nasal del chasis LOQ. |
| **Band 5** | `2200 Hz` | `Bell` | Q `1.55` | **`-1.8 dB`** | **Suavidad auditiva:** evita aspereza o gritos estridentes a volumen alto. |
| **Band 6** | `4200 Hz` | `Bell` | Q `1.35` | **`+2.2 dB`** | **Inteligibilidad vocal:** destaca consonantes y diálogos con claridad cristalina. |
| **Band 7** | `6500 Hz` | `Bell` | Q `1.80` | **`+0.5 dB`** | **Definición controlada:** articulación limpia sin sibilancia. |
| **Band 8** | `9000 Hz` | `Bell` | Q `1.35` | **`+3.0 dB`** | **Compensación de rebote:** recupera agudos absorbidos al apuntar hacia la mesa. |
| **Band 9** | `14000 Hz` | `Hi-shelf` | Q `0.707` | **`+3.5 dB`** | **Aire y apertura:** aporta frescura y sensación de nitidez Hi-Fi. |

### 3.2 Etapa 2: Bajo Virtual Psicoacústico (`bass_enhancer#0`)
* **Piso (`floor`):** Activo en **`115.0 Hz`** | **Alcance (`scope`):** **`210.0 Hz`** | **Cantidad (`amount`):** **`+4.0 dB`** | **Armónicos:** **`8.2`**
* Utiliza el fenómeno psicoacústico de la *fundamental ausente*: genera armónicos pares e impares entre 120 y 240 Hz que hacen percibir líneas de bajo profundas sin exigir excursión peligrosa al micro-cono.

### 3.3 Etapa 3: Compresor Ascendente de Sonoridad (`compressor#0`)
* **Modo:** **`Upward` (Ascendente)** | **Umbral:** `-18.0 dB` | **Ratio:** `2.5:1` | **Boost:** `+5.5 dB` | **Makeup:** `+1.5 dB`
* Eleva automáticamente los sonidos suaves, diálogos bajos de películas y detalles sutiles respetando los picos fuertes sin aplastar la música.

### 3.4 Etapa 4: Compresor Multibanda de 4 Bandas (`multiband_compressor#0`)
* Controla independientemente `<250 Hz`, `250–1400 Hz`, `1400–5500 Hz` y `>5500 Hz` (`Ratio 1.6–1.8:1` en modo `Modern`), manteniendo el balance tonal firme y lleno incluso a máximo volumen.

### 3.5 Etapa 5: Ampliación Espacial Segura (`stereo_tools#0`)
* **Base estéreo (`stereo-base`):** **`+0.22`** | **Retardo (`delay`):** `0.0 ms`
* Abre la imagen estéreo más allá de los bordes de la pantalla de 15.6" manteniendo las voces perfectamente centradas.

### 3.6 Etapa 6: Etapa de Ganancia Final y Limitador (`limiter#0`)
* **Ganancia de entrada (`input-gain`):** **`+4.0 dB`** | **Techo (`threshold`):** **`-0.5 dB`** | **Modo:** **`True Peak/24 bit`** con **`ALR: ON`**.
* *(Tip opcional: si en un entorno muy ruidoso deseas aún más potencia estilo "Modo Cine", basta con subir `Input Gain` dentro de **Limiter** de `4.0 dB` a `6.0 dB`).*

---

## 4. Paquetes Requeridos tras Formatear (Manjaro / Arch Linux)

```bash
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
  easyeffects lsp-plugins-lv2 calf mda.lv2 zam-plugins-lv2
```

---

## 5. Archivos Creados y Respaldo Completo para Restauración

### 5.1 Reglas de Auto-carga para Altavoces Internos
**Ruta 1:** `~/.local/share/easyeffects/autoload/output/alsa_output.pci-0000_00_1f.3.analog-stereo:Speakers.json`
```json
{
    "device": "alsa_output.pci-0000_00_1f.3.analog-stereo",
    "device-description": "Built-in Audio Analog Stereo",
    "device-profile": "Speakers",
    "preset-name": "Lenovo LOQ 15 Speakers Pro"
}
```

**Ruta 2:** `~/.local/share/easyeffects/autoload/output/alsa_output.pci-0000_00_1f.3.analog-stereo:Speaker.json`
```json
{
    "device": "alsa_output.pci-0000_00_1f.3.analog-stereo",
    "device-description": "Built-in Audio Analog Stereo",
    "device-profile": "Speaker",
    "preset-name": "Lenovo LOQ 15 Speakers Pro"
}
```

### 5.2 Preset Completo (`Lenovo LOQ 15 Speakers Pro.json`)
**Ruta:** `~/.local/share/easyeffects/output/Lenovo LOQ 15 Speakers Pro.json`

```json
{
    "output": {
        "bass_enhancer#0": {
            "amount": 4.0,
            "blend": 0.0,
            "bypass": false,
            "floor": 115.0,
            "floor-active": true,
            "harmonics": 8.2,
            "input-gain": 0.0,
            "output-gain": 0.0,
            "scope": 210.0
        },
        "blocklist": [],
        "compressor#0": {
            "attack": 80.0,
            "boost-amount": 5.5,
            "boost-threshold": -60.0,
            "bypass": false,
            "dry": -80.01,
            "hpf-frequency": 110.0,
            "hpf-mode": "Off",
            "input-gain": 0.0,
            "input-to-link": -80.01,
            "input-to-sidechain": -80.01,
            "knee": -18.0,
            "link-to-input": -80.01,
            "link-to-sidechain": -80.01,
            "lpf-frequency": 20000.0,
            "lpf-mode": "Off",
            "makeup": 1.5,
            "mode": "Upward",
            "output-gain": 0.0,
            "ratio": 2.5,
            "release": 450.0,
            "release-threshold": -80.01,
            "sidechain": {
                "lookahead": 0.0,
                "mode": "RMS",
                "preamp": 0.0,
                "reactivity": 10.0,
                "source": "Middle",
                "stereo-split-source": "Left/Right",
                "type": "Feed-forward"
            },
            "sidechain-to-input": -80.01,
            "sidechain-to-link": -80.01,
            "stereo-split": false,
            "threshold": -18.0,
            "wet": 0.0
        },
        "equalizer#0": {
            "balance": 0.0,
            "bypass": false,
            "input-gain": -2.0,
            "left": {
                "band0": {
                    "frequency": 115.0,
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
                    "frequency": 185.0,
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
                    "frequency": 290.0,
                    "gain": 2.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.3,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 550.0,
                    "gain": -1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 1100.0,
                    "gain": -2.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.45,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 2200.0,
                    "gain": -1.8,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.55,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 4200.0,
                    "gain": 2.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 6500.0,
                    "gain": 0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.8,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 9000.0,
                    "gain": 3.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 14000.0,
                    "gain": 3.5,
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
                    "frequency": 115.0,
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
                    "frequency": 185.0,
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
                    "frequency": 290.0,
                    "gain": 2.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.3,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band3": {
                    "frequency": 550.0,
                    "gain": -1.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.5,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band4": {
                    "frequency": 1100.0,
                    "gain": -2.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.45,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band5": {
                    "frequency": 2200.0,
                    "gain": -1.8,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.55,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band6": {
                    "frequency": 4200.0,
                    "gain": 2.2,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band7": {
                    "frequency": 6500.0,
                    "gain": 0.5,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.8,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band8": {
                    "frequency": 9000.0,
                    "gain": 3.0,
                    "mode": "RLC (BT)",
                    "mute": false,
                    "q": 1.35,
                    "slope": "x1",
                    "solo": false,
                    "type": "Bell",
                    "width": 4.0
                },
                "band9": {
                    "frequency": 14000.0,
                    "gain": 3.5,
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
            "alr-release": 45.0,
            "attack": 4.0,
            "bypass": false,
            "dithering": "None",
            "gain-boost": false,
            "input-gain": 4.0,
            "input-to-link": -80.01,
            "input-to-sidechain": -80.01,
            "link-to-input": -80.01,
            "link-to-sidechain": -80.01,
            "lookahead": 5.0,
            "mode": "Herm Thin",
            "output-gain": 0.0,
            "oversampling": "True Peak/24 bit",
            "release": 20.0,
            "sidechain-preamp": 0.0,
            "sidechain-to-input": -80.01,
            "sidechain-to-link": -80.01,
            "sidechain-type": "Internal",
            "stereo-link": 100.0,
            "threshold": -0.5
        },
        "multiband_compressor#0": {
            "band0": {
                "attack-threshold": -24.0,
                "attack-time": 40.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "knee": -18.0,
                "makeup": 0.5,
                "mute": false,
                "ratio": 1.8,
                "release-threshold": -80.01,
                "release-time": 350.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 250.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 110.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "stereo-split-source": "Left/Right"
            },
            "band1": {
                "attack-threshold": -22.0,
                "attack-time": 25.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": true,
                "knee": -18.0,
                "makeup": 0.5,
                "mute": false,
                "ratio": 1.6,
                "release-threshold": -80.01,
                "release-time": 280.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 1400.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 250.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 250.0,
                "stereo-split-source": "Left/Right"
            },
            "band2": {
                "attack-threshold": -22.0,
                "attack-time": 12.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": true,
                "knee": -18.0,
                "makeup": 0.5,
                "mute": false,
                "ratio": 1.6,
                "release-threshold": -80.01,
                "release-time": 200.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 5500.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 1400.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 1400.0,
                "stereo-split-source": "Left/Right"
            },
            "band3": {
                "attack-threshold": -24.0,
                "attack-time": 6.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": true,
                "knee": -18.0,
                "makeup": 0.5,
                "mute": false,
                "ratio": 1.6,
                "release-threshold": -80.01,
                "release-time": 120.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 20000.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 5500.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 5500.0,
                "stereo-split-source": "Left/Right"
            },
            "band4": {
                "attack-threshold": -12.0,
                "attack-time": 20.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": false,
                "knee": -6.0,
                "makeup": 0.0,
                "mute": false,
                "ratio": 1.0,
                "release-threshold": -80.01,
                "release-time": 100.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 8000.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 4000.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 4000.0,
                "stereo-split-source": "Left/Right"
            },
            "band5": {
                "attack-threshold": -12.0,
                "attack-time": 20.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": false,
                "knee": -6.0,
                "makeup": 0.0,
                "mute": false,
                "ratio": 1.0,
                "release-threshold": -80.01,
                "release-time": 100.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 12000.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 8000.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 8000.0,
                "stereo-split-source": "Left/Right"
            },
            "band6": {
                "attack-threshold": -12.0,
                "attack-time": 20.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": false,
                "knee": -6.0,
                "makeup": 0.0,
                "mute": false,
                "ratio": 1.0,
                "release-threshold": -80.01,
                "release-time": 100.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 16000.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 12000.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 12000.0,
                "stereo-split-source": "Left/Right"
            },
            "band7": {
                "attack-threshold": -12.0,
                "attack-time": 20.0,
                "boost-amount": 6.0,
                "boost-threshold": -72.0,
                "compression-mode": "Downward",
                "compressor-enable": true,
                "enable-band": false,
                "knee": -6.0,
                "makeup": 0.0,
                "mute": false,
                "ratio": 1.0,
                "release-threshold": -80.01,
                "release-time": 100.0,
                "sidechain-custom-highcut-filter": false,
                "sidechain-custom-lowcut-filter": false,
                "sidechain-highcut-frequency": 20000.0,
                "sidechain-lookahead": 0.0,
                "sidechain-lowcut-frequency": 16000.0,
                "sidechain-mode": "RMS",
                "sidechain-preamp": 0.0,
                "sidechain-reactivity": 10.0,
                "sidechain-source": "Middle",
                "sidechain-type": "Internal",
                "solo": false,
                "split-frequency": 16000.0,
                "stereo-split-source": "Left/Right"
            },
            "bypass": false,
            "compressor-mode": "Modern",
            "dry": -80.01,
            "envelope-boost": "None",
            "input-gain": 0.0,
            "input-to-link": -80.01,
            "input-to-sidechain": -80.01,
            "link-to-input": -80.01,
            "link-to-sidechain": -80.01,
            "output-gain": 0.0,
            "sidechain-to-input": -80.01,
            "sidechain-to-link": -80.01,
            "stereo-split": false,
            "wet": 0.0
        },
        "plugins_order": [
            "equalizer#0",
            "bass_enhancer#0",
            "compressor#0",
            "multiband_compressor#0",
            "stereo_tools#0",
            "limiter#0"
        ],
        "stereo_tools#0": {
            "balance-in": 0.0,
            "balance-out": 0.0,
            "bypass": false,
            "delay": 0.0,
            "dry": -100.0,
            "input-gain": 0.0,
            "middle-level": 0.0,
            "middle-panorama": 0.0,
            "mode": "LR > LR (Stereo Default)",
            "mutel": false,
            "muter": false,
            "output-gain": 0.0,
            "phasel": false,
            "phaser": false,
            "sc-level": 1.0,
            "side-balance": 0.0,
            "side-level": 0.0,
            "softclip": false,
            "stereo-base": 0.22,
            "stereo-phase": 0.0,
            "wet": 0.0
        }
    }
}
```

---

## 6. Comandos de Activación y Verificación

Tras restaurar los archivos en una instalación limpia:

```bash
# 1. Asegurar que los canales maestros de hardware ALSA estén sin silencio
amixer -c 0 sset Master unmute
amixer -c 0 sset PCM 100%

# 2. Verificar que EasyEffects liste el nuevo preset
easyeffects -p

# 3. Al desconectar cualquier cable del jack 3.5mm, comprobar que cargue solo:
easyeffects -s
```
*(Deberás ver `output: Lenovo LOQ 15 Speakers Pro`).*
