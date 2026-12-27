<p align="center">
  <img src="docs/icono.png" alt="Icono de BW Connection" width="128">
</p>
 
<h1 align="center">BW Connection</h1>
 
![Ventana principal](docs/capturas/auricular.png)
 
Aplicación para macOS que controla auriculares Bowers & Wilkins mediante Bluetooth de bajo consumo (BLE).
 
> Proyecto no oficial, sin relación con Bowers & Wilkins.
 
## Funciones
 
### Conexión
 
- Detecta los auriculares por su nombre Bluetooth y se conecta automáticamente.
- Si no lo consigue, reintenta cada pocos segundos y también al reactivarse el Mac.
 
### Ajustes de los auriculares
 
- Control de ruido: cancelación de ruido, modo ambiente o desactivado.
- Agudos y graves en pasos de 0,5 dB. La app vuelve a leer el valor tras cada cambio para confirmarlo.
- Sensor de uso, su sensibilidad y tiempo de espera automático.
- Botón Quick Action.
- Nombre de los auriculares.
 
### Información
 
- Batería y estado de carga.
- Dispositivos emparejados, con el activo en primer lugar.
- Modelo, firmware, componentes, número de serie y dirección MAC.
 
### Barra de menús
 
- Muestra el nombre y la batería, y permite cambiar el control de ruido sin abrir la ventana.
- Muestra la salida de audio activa del Mac y permite cambiarla.
- Incluye las opciones «Abrir ventana» y «Salir».
- Si cierras la ventana con los auriculares conectados, la app sigue funcionando en segundo plano.
- Al salir, se cierran las conexiones BLE y de audio, pero los auriculares siguen emparejados.
 
![Panel de la barra de menús](docs/capturas/panel.png)
 
### Diagnóstico
 
- Los 36 comandos disponibles.
- Registro en tiempo real de los mensajes BLE.
- Dispositivos emparejados y servicios BLE.
 
![Diagnóstico](docs/capturas/diagnostico.png)
 
### Interfaz
 
- Barra lateral con los auriculares conectados y las secciones de la app.
- Secciones de Ayuda (ficha del modelo, funciones y soporte), Legal (privacidad, marcas y licencias) y Versión (novedades).
- Tema claro y oscuro.
 
<details>
<summary>Modo claro</summary>
 
![Ventana principal en modo claro](docs/capturas/auricular-claro.png)
 
![Panel de la barra de menús en modo claro](docs/capturas/panel-claro.png)
 
![Diagnóstico en modo claro](docs/capturas/diagnostico-claro.png)
 
</details>
 
## Compatibilidad
 
| Modelo | Estado |
| --- | --- |
| Px7 S2 | Probado con firmware `0.0.0(19.0.7.0)` |
| Px7 S3, Px8, Px8 S2 | Sin probar |
 
## Instalación
 
Por ahora no hay instalador, así que hay que compilar la app. Necesitas macOS 15 o superior y Xcode. No hay dependencias externas.
 
1. Abre `BWConnection/BWConnection.xcodeproj` en Xcode.
2. Selecciona el esquema **BWConnection** y ejecuta.
 
## Desarrollo
 
### Estructura del proyecto
 
Las carpetas están dentro de `BWConnection/BWConnection/`.
 
| Carpeta | Contenido |
| --- | --- |
| `App` | Punto de entrada, delegado de la aplicación, enlaces y textos de Ayuda, Legal y Versión |
| `Protocol` | Mensajes, catálogo de comandos, perfiles por modelo y dispositivos emparejados |
| `Services` | Conexión BLE, cliente de comandos y servicio de audio del Mac |
| `State` | Sesión, estado de los auriculares y del diagnóstico |
| `Theme` | Colores, medidas y tipografías |
| `Views` | Ventana, tarjetas, panel de la barra de menús, páginas y componentes reutilizables |
| `Resources` | Textos en JSON y avisos de terceros |
 
### Protocolo
 
La app se comunica con los auriculares a través de un servicio BLE de control con tres características (petición, respuesta y notificaciones), usando mensajes en formato MessagePack. Los valores del Px7 S2 se obtuvieron probando con el dispositivo real y el firmware indicado en Compatibilidad.
 
## Licencia y avisos
 
Código bajo licencia [MIT](LICENSE). Consulta las [licencias de terceros](BWConnection/BWConnection/Resources/ThirdPartyNotices.md).
 
Las imágenes de producto pertenecen a sus respectivos dueños y se usan solo para identificar el modelo conectado.
 