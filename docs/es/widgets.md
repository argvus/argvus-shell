---
title: widgets
description: Configurar widgets opcionales de telemetría del sistema.
---
`argvus widget-telemetry` proporciona una superficie auxiliar opcional de Quickshell para información del sistema. Sus bloques actuales son **Sistema**, **CPU/GPU**, **Memoria**, **Almacenamiento**, **Procesos**, **Red** y **Accesos directos**. El bloque de Accesos directos se guarda con la clave `keys` en el archivo de estado.

Use **Centro de Control → Apariencia → Telemetría de Widgets** para habilitar la superficie y activar o desactivar bloques individuales. Deshabilitar un bloque oculta ese módulo de telemetría del perfil de Quickshell; no desinstala un paquete ni detiene el resto de la sesión. El interruptor principal controla la superficie de telemetría en su conjunto.

La barra de tareas y la telemetría son superficies independientes del proceso Quickshell que administra `argvus-shell.service`. Usa `argvus-taskbar.service` y `argvus-widget-telemetry.service` para controlar cada superficie.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

El controlador admite:

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

El servicio es `argvus-widget-telemetry.service` y es gestionado por `argvus-session`. No hay un botón de reinicio separado por bloque en la página actual: habilite nuevamente el bloque, o use la gestión de estado soportada por el proveedor, en lugar de editar la salida generada de Quickshell.

## Transparencia y desenfoque

Utilice **Centro de Control → Apariencia → Telemetría de Widget** para configurar el interruptor principal, las sesiones de telemetría, la Transparencia y el Desenfoque. Ambos efectos tienen interruptores de activación independientes y valores `0–100%`. Utilice `+` y `-` en pasos del 5% y seleccione **[ Aplicar ]**; los valores se aplican solo después de la confirmación y se almacenan para el tema activo. Utilice `↑/↓` para moverse entre las filas de activación y de valor. Presione `Tab` para **Acciones**, luego active **[ Aplicar ]**.

El módulo de temperatura de la GPU se muestra cuando DRM/sysfs detecta una GPU NVIDIA, AMD o Intel compatible y `btop` está instalado. Su valor es la temperatura válida más alta que se puede atribuir a una de las GPUs detectadas; cuando no se expone ningún sensor, muestra `N/A`. Hacer clic en él abre los paneles solo de GPU de btop en Kitty a través de `argvus tui-terminal` usando el perfil `taskbar-monitor`. Presione `q` o `Esc` para cerrar; la pestaña inferior localizada dice `Press q to close`. btop 1.4.7 admite hasta seis cajas de GPU. Las métricas de NVIDIA requieren soporte de GPU en btop y NVML; AMD requiere soporte de GPU en btop y ROCm SMI; Intel requiere interfaces sysfs legibles. Las temperaturas de NVIDIA nouveau, AMD e Intel aparecen solo cuando se expone un sensor hwmon vinculado. ARGVUS no altera permisos ni agrega ayudantes privilegiados. El paquete de la barra de tareas depende de btop; los proveedores del fabricante siguen siendo opcionales.


El icono opcional de agentes de IA en grupo/derecha-2 abre el menú argvus-ai. Se verifica cada cinco segundos y se oculta cuando el asistente no está presente o no hay agentes disponibles. Claude se ofrece como instalable cuando mise está presente. Seleccionarlo abre la terminal ARGVUS, lo instala en el perfil de usuario actual si falta, y luego lo lanza con su directorio binario en el PATH del proceso. No se utiliza ningún hook de instalación de paquetes. Recarga la barra para cargar la configuración del sistema actualizada; las copias del usuario no se sobrescriben.

El lanzador de IA usa nf-md-robot (U+F06A9) con Symbols Nerd Font Mono. El proyector de apariencia lo mantiene en grupo/derecha-2 junto al micrófono y los controles de audio.

## Selector de modo de ventana

El ícono de ventana en `group/right-2`, después del expansor de utilidades, abre un popup GTK con **Ventanas en Mosaico (Predeterminado)** y **Ventanas Flotantes**. La preferencia actual está marcada. Selecciona una opción para aplicarla inmediatamente; Escape o hacer clic fuera del popup lo cierra. El ícono refleja el modo efectivo, con un estilo de pendiente/error cuando la aplicación no ha terminado. El popup sigue la posición de la barra de tareas y el tema actual.

La configuración se comparte con **Centro de Control → Escritorio y Entrada → Hyprland → Ventanas → Modo**. Flotar afecta a todas las ventanas de la aplicación en todos los monitores y espacios de trabajo. Volver a Mosaico conserva las ventanas que eran originalmente flotantes. La selección persiste entre sesiones.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Botones de ventana y barra de aplicaciones

El modo flotante agrega una barra de título ARGVUS con **Minimizar**, **Maximizar / Restaurar** y **Cerrar** a las ventanas de aplicaciones normales. Al hacer doble clic en la barra de título se alterna la maximización. La decoración adicional se oculta en Mosaico y pantalla completa. Las aplicaciones que dibujan sus propios controles pueden mostrar ambas barras; los controles uniformes de ARGVUS son intencionales.

En el modo flotante, el ARGVUS Dock agrupa aplicaciones y muestra los elementos fijados en el Shell compartido. Ajusta la posición y la visibilidad desde el Centro de control. Arrastre un icono para reordenarlo: los demás iconos se desplazan para dejarle espacio mientras arrastra. Se guarda el orden de los elementos fijados. Las aplicaciones abiertas que no están fijadas también pueden reordenarse entre sí, pero ese orden dura solo la sesión. **Cerrar** en el menú del Dock impide reordenar.

El icono del modo de ventanas está oculto de forma predeterminada; actívelo en Control Center → Appearance → Taskbar → Icons → Optional modules.

La minimización utiliza el espacio de trabajo reservado `special:argvus-minimized`. No use ese espacio de trabajo manualmente. El proceso `argvus windows service` registra la identidad, el espacio de trabajo/monitor original, la geometría, el estado de pantalla completa/maximización y el estado de fijación en un registro de tiempo de ejecución específico de la instancia del compositor bajo `$XDG_RUNTIME_DIR/argvus`. Los registros sobreviven a un reinicio del servicio o recarga de configuración, pero no cruzan sesiones del compositor. Cerrar una ventana elimina su registro. Si un monitor desaparece, la restauración utiliza una salida disponible. Una barra de recuperación faltante o con fallo evita nuevas minimizaciones; la restauración fallida conserva el registro y la barra de recuperación.

La sesión posee `argvus-windows.service` y `argvus-window-bar.service`. Esta última aloja el Dock, que en Tile solo se muestra cuando **Mostrar en Tile Windows** está activado. El plugin hyprbars se incluye con `argvus-hyprland`, construido para la ABI de Hyprland 0.57.0 en x86_64; no se compila en el directorio personal del usuario. Reconstruya el plugin con una actualización de ABI del compositor.
Comandos: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` y `minimize|restore|activate|maximize|close ADDRESS`. Las direcciones de las ventanas provienen de la lista. `position top --persist` almacena/proyecta la preferencia sin reiniciar la barra principal. Los detalles de errores de configuración y de ejecución se escriben en el diario; las fallas visibles de acción también muestran una notificación traducida.

En **Espaciado + Flotante**, las ventanas respetan los huecos exteriores y las áreas reservadas por ambas barras. Los límites incluyen el borde y el título, que se encuentra dentro del mismo borde de la ventana. Maximizar a través de los controles ARGVUS llena esta área con márgenes; restaurar recupera la geometría anterior, incluso después de reiniciar un servicio. Pantalla completa aún usa toda la salida. Las ventanas flotantes pueden superponerse; los huecos internos en mosaico no las separan.

La sección de procesos se actualiza cada segundo y muestra los cinco procesos con la mayor suma de los porcentajes de CPU reciente y memoria residente.

`Super + Backspace` oculta y muestra la barra de tareas con un fundido y, cuando el ARGVUS Dock está disponible en el modo actual, el Dock. El Dock siempre está disponible en Floating Windows; en Tile Windows solo lo está si **Mostrar en Tile Windows** está activado.

**ARGVUS Dock** · **Super+Alt+D** · Mostrar y enfocar el Dock

Cuando el ARGVUS Dock está disponible, **Super+Alt+D** lo muestra y transfiere el foco del teclado. Pasar a Floating Windows vuelve a mostrar un Dock que se ocultó con **Super+Backspace** en Tile. Las políticas de visibilidad se aplican en ambos modos; Siempre visible reserva espacio en ambos. Minimizar y restaurar siguen siendo funciones de Floating Windows.

Pasa el cursor sobre el icono de una aplicación para ver su nombre. Al hacer clic para abrir o mostrar una aplicación, el icono da un salto.

### ARGVUS Dock Settings

Haga clic derecho en el fondo del Dock para abrir sus ajustes. Elija borde, alineación y tema. Siempre visible reserva el tamaño normal de los iconos con relleno y margen exterior. La ampliación usa una zona adicional. La ocultación automática y las políticas de solapamiento reservan cero. Restablecer las preferencias conserva las aplicaciones fijadas y su orden.

El primer elemento del grupo de visibilidad en la pestaña de comportamiento es **Mostrar en Tile Windows** (`/dock/tile_mode`, desactivado de forma predeterminada). La misma preferencia se define con `argvus config set /dock/tile_mode true`, se aplica en tiempo de ejecución y se desactiva con Restablecer valores predeterminados y con `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

En una instalación nueva, estas aplicaciones vienen fijadas en el Dock de forma predeterminada:

- ARGVUS Launcher
- ARGVUS Files
- Kitty
- Firefox
- ARGVUS Calculator
- ARGVUS Wallpapers
- ARGVUS Focus
- ARGVUS Weather
- ARGVUS Theme Selector
- ARGVUS Layout Mode
- ARGVUS Disk Usage Analyzer
- ARGVUS System Monitor
- ARGVUS Control Center
- ARGVUS Backup

Una aplicación fijada que no está instalada permanece oculta, conserva su posición y aparece cuando se instala. Estos valores predeterminados se aplican a las instalaciones nuevas y a los perfiles nuevos; una configuración existente del Dock no se modifica.

Los docklets Devices, Clipboard y Papelera están habilitados de forma predeterminada, en ese orden y después de las aplicaciones. El tema predeterminado del Dock es **ARGVUS Dark**, con ampliación y animación de inicio activadas.

`harbor.json`

```json
{
  "version": 1,
  "id": "user-harbor",
  "name": "Harbor",
  "top": "#486579",
  "bottom": "#172933",
  "border": "#829ca8",
  "indicator": "#e3d094",
  "opacity": 0.92,
  "borderWidth": 1
}
```

#### Animación de lanzamiento

- Animación de rebote · `true`
- Altura del rebote · `12` px (4–32)
- Duración del rebote · `450` ms (150–800)

Elige **ARGVUS Dark** o **ARGVUS Light** en Ajustes del Dock → Apariencia. La base continua queda detrás de los iconos y se amplía con la fila al magnificarla, para que los iconos laterales sigan sobre ella. Los iconos permanecen completamente visibles en primer plano; los indicadores quedan sobre la base.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Un docklet y la ventana que abre comparten un icono. Cuando **Clipboard**, **Devices** o Projects está habilitado como docklet, su ventana no añade un segundo icono al Dock: el docklet muestra el indicador de ventana abierta, y al hacer clic en él se activa la ventana o se minimiza si ya es la ventana enfocada. Si la ventana no está abierta, un clic en el docklet la abre.

El docklet **Papelera** está activado de forma predeterminada; puedes desactivarlo en Ajustes del Dock → Accesorios del Dock. Su icono indica si la papelera está vacía o llena, y cuenta también la papelera de otros discos. Siempre es el último elemento del Dock, en el extremo derecho o en la parte inferior de un Dock vertical, sin importar la posición o el orden de los docklets, por lo que no tiene botón para subir. Al hacer clic se abre la papelera en ARGVUS Files o en el gestor de archivos predeterminado si `argvus-files` no está instalado. El clic derecho ofrece **Abrir**, **Vaciar la papelera** (desactivado si está vacía) y **Ajustes del Dock**. Vaciar siempre pide confirmación, con **Cancelar** enfocado, y elimina los elementos de forma permanente. Paquetes opcionales: `gvfs` (estado de la papelera) y `argvus-files` (abrir la papelera).

En Control Panel, haz clic derecho en el resumen de una notificación para copiar el resumen y el cuerpo al portapapeles en líneas separadas. Si no hay cuerpo, solo se copia el resumen. El clic izquierdo sigue expandiendo o contrayendo la notificación.
