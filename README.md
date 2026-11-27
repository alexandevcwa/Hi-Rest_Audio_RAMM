# Hi-Rest Audio RAMM

Repositorio de documentación técnica y respaldo de configuraciones de audio Hi-Res y procesamiento DSP en Linux (Manjaro / Arch Linux) para una laptop **Lenovo LOQ 15IRH8**.

El objetivo de este proyecto es centralizar la arquitectura acústica, los perfiles de ecualización y los archivos de configuración necesarios para reproducir audio en alta resolución y restaurar todo el entorno de sonido de forma reproducible tras una reinstalación del sistema.

## Entorno y Pila de Audio

- **Sistema operativo:** Manjaro Linux / Arch Linux
- **Equipo base:** Lenovo LOQ 15IRH8 (DAC integrado Realtek ALC257, radio Bluetooth Realtek RTL8852BE)
- **Servidor de audio y gestor de sesiones:** PipeWire (1.6+) y WirePlumber (0.5+)
- **Motor DSP:** EasyEffects (8.3+) con plugins LV2 (`lsp-plugins-lv2`, `calf`, `mda.lv2`, `zam-plugins-lv2`)
- **Bluetooth:** BlueZ y `libldac`

## Guías Incluidas

Cada documento contiene el diagnóstico técnico, el detalle de la cadena DSP, las dependencias del sistema y el respaldo completo de los archivos de configuración y presets JSON:

| Guía | Dispositivo | Preset de EasyEffects |
| :--- | :--- | :--- |
| [OPTIMIZACION_AUDIO_BOCINAS_LAPTOP_LOQ15.md](./OPTIMIZACION_AUDIO_BOCINAS_LAPTOP_LOQ15.md) | Altavoces integrados Lenovo LOQ 15IRH8 (2W x 2) | `Lenovo LOQ 15 Speakers Pro` |
| [OPTIMIZACION_AUDIO_HIRES_KUMPEL.md](./OPTIMIZACION_AUDIO_HIRES_KUMPEL.md) | Bocinas Thonet & Vander Kumpel 2.0 (Jack 3.5mm) | `Thonet & Vander Kumpel Hi-Res` |
| [OPTIMIZACION_AUDIO_LDAC_HAYLOU_S40.md](./OPTIMIZACION_AUDIO_LDAC_HAYLOU_S40.md) | Audífonos Bluetooth HAYLOU S40 (LDAC 24-bit / 96 kHz) | `HAYLOU S40 LDAC Hi-Res` |

## Características Principales

- **Cambio dinámico de frecuencia de muestreo:** Configuración de PipeWire para soportar frecuencias nativas de `44.1 kHz` hasta `192 kHz` sin remuestreo innecesario, con calidad de remuestreo en nivel `10` cuando se requiere mezcla o procesamiento DSP.
- **Conmutación automática de perfiles:** Reglas de auto-carga en EasyEffects que activan automáticamente el preset correspondiente según la salida activa en PipeWire (altavoces internos, jack de 3.5mm o audífonos Bluetooth).
- **Audio inalámbrico LDAC en máxima calidad:** Reglas de WirePlumber para priorizar el códec LDAC en modo `hq` (990 kbps) y evitar cambios accidentales al perfil manos libres (HFP/HSP).
- **Protección acústica y prevención de distorsión:** Limitadores True-Peak de 24 bits y filtrado específico por hardware para evitar saturación en las cápsulas internas, el puerto Bass Reflex o el codificador Bluetooth.

## Dependencias Base

Para preparar el sistema en Manjaro o Arch Linux antes de restaurar los archivos documentados en cada guía:

```bash
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber \
  bluez bluez-utils libldac easyeffects lsp-plugins-lv2 calf mda.lv2 zam-plugins-lv2
```

## Uso y Restauración

1. Instala los paquetes base indicados arriba.
2. Consulta la guía correspondiente al dispositivo que deseas configurar.
3. Crea los archivos de configuración de PipeWire, WirePlumber y los presets de EasyEffects en las rutas de tu directorio personal (`~/.config/` y `~/.local/share/easyeffects/`) siguiendo el respaldo incluido en cada documento.
4. Reinicia los servicios de audio de usuario (`pipewire`, `pipewire-pulse`, `wireplumber`) y abre EasyEffects para verificar la carga automática de los perfiles.
