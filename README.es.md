# TidyMeter Mac Cleaner

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Português](README.pt.md)

[Descargar la app para Mac (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [Última versión](https://github.com/yernsun/mac-cleaner/releases/latest) · [Línea de comandos](#línea-de-comandos-y-json) · [Preguntas frecuentes](#preguntas-frecuentes)

**TidyMeter es una aplicación gratuita y de código abierto para analizar el espacio en disco y limpiar tu Mac.** Ordena las carpetas y los archivos grandes por el espacio que ocupan, revisa las cachés del navegador y las herramientas de desarrollo, y encuentra descargas duplicadas. Haz clic en la lupa junto a un resultado para revisarlo en Finder.

**Código abierto · Sin anuncios · Sin telemetría · Sin servicios en segundo plano**

TidyMeter funciona en modo de solo lectura. No mueve ni elimina archivos, no vacía la papelera y no sube los resultados a internet. Los análisis se realizan en tu Mac sin necesidad de crear una cuenta. Puedes [examinar el código fuente](Sources), [revisar el proceso de compilación](.github/workflows/build.yml) o compilar la aplicación por tu cuenta.

![TidyMeter Mac Cleaner muestra las cachés de Chrome, npm, VS Code, Homebrew y pip ordenadas por el espacio que ocupan en macOS](docs/images/tidymeter-mac-cleaner-es.png)

*Las capturas de pantalla usan datos ficticios. Los tamaños sirven de ejemplo y no indican cuánto espacio podrás recuperar.*

## ¿Qué se ejecuta en tu Mac?

| Característica | Qué puedes comprobar |
| --- | --- |
| Código abierto | El [script de compilación](build.sh) compila los archivos Swift de [Sources](Sources) con el SDK de macOS. No instala paquetes de terceros ni SDK de publicidad. |
| Análisis local de archivos | El [analizador de carpetas](Sources/TreeWalk.swift) lee los metadatos del sistema de archivos. La [revisión de Descargas](Sources/Downloads.swift) lee los archivos candidatos del mismo tamaño para comparar sus valores hash y ejecuta `/usr/bin/hdiutil info -plist` para identificar las imágenes montadas. |
| Sin seguimiento | La app no incluye herramientas de seguimiento, anuncios, cuentas, servicios que reciban órdenes remotas ni actualizaciones automáticas. Puedes revisar el [punto de entrada de la app](Sources/main.swift) y las [acciones de Finder](Sources/App.swift). |
| Sin historial de análisis guardado | Los resultados y el idioma elegido en la barra de herramientas se conservan en memoria durante la sesión. La [interfaz de línea de comandos](Sources/CLI.swift) escribe en la salida estándar. Tú decides si guardas un informe. |
| Sin componentes residentes | La app no instala ítems de inicio de sesión, utilidades con privilegios, agentes de inicio ni servicios en segundo plano. Pulsa ⌘Q para cerrar la app y terminar la sesión. |

## Instalar TidyMeter

| Requisito | Detalles |
| --- | --- |
| macOS | 13 Ventura o posterior |
| Hardware | Una sola app Universal 2 para Mac con chip de Apple o procesador Intel |
| Idiomas | Español, inglés, chino simplificado, chino tradicional, japonés, alemán, francés y portugués |
| Licencia | [Apache 2.0](LICENSE) |

### Descargar la aplicación para Mac

1. Descarga la [última versión estable en formato ZIP](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip). No necesitas iniciar sesión en GitHub.
2. Si quieres verificar el ZIP antes de descomprimirlo, descarga [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) de la [página de la misma versión](https://github.com/yernsun/mac-cleaner/releases/latest). Guarda ambos archivos en la misma carpeta y ejecuta allí `shasum -a 256 -c SHA256SUMS`.
3. Descomprime el archivo y mueve `TidyMeter Mac Cleaner.app` a la carpeta Aplicaciones.

La versión `v1.2.0` y las compilaciones locales con la configuración predeterminada tienen una firma ad hoc y no cuentan con la notarización de Apple. Es posible que macOS bloquee la copia descargada. Una vez configurado el proceso, las próximas versiones se firmarán con Developer ID y se enviarán a Apple para su notarización antes de publicarse. Consulta las [notas de cada versión](https://github.com/yernsun/mac-cleaner/releases) para confirmar si Apple la ha notarizado. También puedes compilar la app en tu Mac a partir del código fuente.

### Compilar desde el código fuente

En un Mac con Xcode y su compilador de Swift instalados, ejecuta los siguientes comandos.

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

El [flujo de trabajo de GitHub Actions](.github/workflows/build.yml) compila la aplicación para ambas arquitecturas al enviar cambios al repositorio, al abrir o actualizar una solicitud de incorporación de cambios dirigida a `main` y en las ejecuciones manuales. Antes de subir el ZIP, lo descomprime, verifica la firma de la app y ejecuta las pruebas.

Para automatizar la publicación, primero debes configurar las credenciales de Apple siguiendo la [guía para responsables del proyecto](docs/NOTARIZATION.md). Al enviar una etiqueta con el formato `vX.Y.Z` cuyo número de versión coincida con el de [Info.plist](Resources/Info.plist), el flujo compila la app, ejecuta las pruebas y publica la versión en GitHub Releases. Si falla la firma o la notarización, el flujo detiene la publicación de esa etiqueta.

## Cómo liberar espacio en disco en un Mac

Empieza con **Análisis rápido** (⌘R). Revisa las ubicaciones habituales de las cachés y los datos de las apps, además del primer nivel de Descargas. Elige **Analizar carpeta de inicio** para obtener una visión más amplia o **Elegir carpeta** (⌘O) para examinar un proyecto concreto.

| Qué quieres encontrar | Dónde buscar | Qué conviene revisar |
| --- | --- | --- |
| Cachés del navegador y las herramientas de desarrollo | **Cachés** | Revisa las cachés de Chrome, npm, pip, uv, Homebrew y Xcode. Da prioridad a las herramientas de limpieza de cada app y conserva los paquetes que necesites sin conexión. |
| Instaladores antiguos | **DMG sin montar** | Comprueba que la instalación haya terminado y que la imagen de disco no contenga archivos que no tengas en otro lugar. |
| Descargas duplicadas | **Duplicados** | Abre el enlace al original sugerido antes de seleccionar las copias adicionales en Finder. |
| Archivos y carpetas grandes | **Carpetas** y **Archivos grandes** | Explora las subcarpetas o consulta todos los archivos que ocupen al menos 100 MB dentro de la carpeta analizada y sus subcarpetas. |
| Discos de Docker, modelos locales de IA y copias de seguridad | **Revisión manual** | Comprueba qué proyectos dependen de estos datos y cómo podrías recuperarlos. Se excluyen del total de la revisión prioritaria. |

Por ejemplo, si un proyecto ocupa más espacio después de compilarlo, elige su carpeta, abre la subcarpeta más grande y pulsa la lupa junto a un elemento para verlo en Finder. Si decides archivar o eliminar archivos, haz clic en **Volver a analizar** para medir el cambio.

## ¿Cómo funciona el buscador de archivos duplicados?

El análisis rápido agrupa los archivos locales del mismo tamaño que ocupen al menos 1 MB en el primer nivel de Descargas y compara sus valores hash SHA-256. Sugiere una copia de cada grupo para conservar y muestra las demás. **Seleccionar en Finder** selecciona únicamente las copias adicionales visibles. Revisa cómo se llaman y para qué se usan antes de decidir cuáles eliminar.

![Buscador de duplicados de TidyMeter en modo oscuro con ejemplos de descargas repetidas, originales sugeridos y tamaños de archivo](docs/images/tidymeter-duplicate-finder-es.png)

La búsqueda de duplicados omite las imágenes de disco con extensión `.dmg`, los archivos con enlaces físicos y los archivos que solo están en la nube. El análisis de carpetas se limita a calcular tamaños. No busca duplicados en todo el disco.

## Línea de comandos y JSON

La interfaz de línea de comandos (CLI) forma parte de la aplicación. Los siguientes ejemplos usan una compilación local y se ejecutan desde la raíz del repositorio.

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# Revisar cachés, imágenes de disco sin montar y descargas duplicadas.
"$tidymeter" --quick --lang es

# Mostrar las carpetas y los archivos más grandes de Documentos.
"$tidymeter" --scan "$HOME/Documents"

# Guardar un informe de la carpeta en formato JSON.
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

Ambos comandos admiten `--json` y `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt`. La interfaz gráfica usa de forma predeterminada el idioma del sistema. En el menú del globo terráqueo puedes cambiar el idioma de la sesión actual sin repetir el análisis. La CLI usa el idioma del sistema salvo que indiques otro con `--lang`.

- El informe de texto de un análisis de carpetas muestra hasta 25 carpetas y 25 archivos. El informe JSON incluye todos los elementos que alcanzan el umbral de 100 MB, con los tamaños en bytes.
- En el JSON del análisis rápido, las claves de `items` son `cache`, `image`, `duplicate` y `review` en todos los idiomas.
- Los informes JSON pueden incluir rutas completas y nombres de archivos. Revísalos antes de compartirlos.

## Preguntas frecuentes

### ¿Es gratuito este limpiador para Mac?

Sí. TidyMeter es una herramienta gratuita para revisar el uso del disco y planificar la limpieza manual de tu Mac. El código fuente está disponible bajo la licencia Apache 2.0. La app no tiene planes de pago ni compras integradas.

### ¿Cómo puedo comprobar si hay una puerta trasera o actividad de red oculta?

Revisa el [código de la aplicación](Sources) y el [flujo de trabajo](.github/workflows/build.yml) en el commit que quieras usar. La app no incluye un cliente de red ni mecanismos para descargar código remoto. También puedes compilar la app directamente desde el código que revisaste.

Para verificar la descarga, guarda `TidyMeter-Mac-Cleaner-universal.zip` y `SHA256SUMS` de [la misma versión](https://github.com/yernsun/mac-cleaner/releases/latest) en una misma carpeta. Ejecuta `shasum -a 256 -c SHA256SUMS` en esa carpeta. El mensaje `TidyMeter-Mac-Cleaner-universal.zip: OK` confirma que la suma de verificación del ZIP coincide con la publicada.

### ¿Cómo desinstalo TidyMeter?

Cierra TidyMeter y mueve `TidyMeter Mac Cleaner.app` a la papelera. No hay servicios auxiliares que desinstalar ni bases de datos de análisis que borrar. Si ya no necesitas el ZIP o los informes que guardaste por separado, puedes eliminarlos. macOS puede conservar los registros habituales de ventanas, permisos o diagnósticos.

### ¿TidyMeter elimina automáticamente los archivos innecesarios?

No. TidyMeter muestra qué ocupa espacio y te permite localizar los elementos en Finder. Tú decides si borras la caché del navegador, eliminas un instalador o vacías la papelera.

### ¿Por qué el tamaño total de una carpeta supera la suma de los archivos visibles?

El total incluye los elementos de menos de 100 MB. Cada carpeta incluye también sus subcarpetas, de modo que sumar los totales de varios niveles cuenta el mismo espacio más de una vez. El análisis mide los bloques de disco asignados, se limita a un volumen, no sigue enlaces simbólicos y cuenta una sola vez cada archivo con enlaces físicos.

### ¿Por qué recuperé menos espacio del que ocupaban los archivos que eliminé?

Los archivos de la papelera, los bloques compartidos de APFS y las instantáneas locales pueden seguir ocupando espacio. La estimación de espacio disponible de macOS ya incluye el espacio libre. Consulta las guías de Apple sobre [capacidad del disco](https://support.apple.com/guide/disk-utility/dskutl1005/mac) e [instantáneas locales de Time Machine](https://support.apple.com/en-us/102154).

### ¿Por qué solo se puede leer parte de algunas carpetas?

Los permisos de macOS, las carpetas sin conexión y los elementos que cambian durante el análisis pueden limitar los resultados. Abre **Detalles del análisis** para consultar las rutas omitidas. Terminal y la interfaz gráfica pueden tener permisos de acceso distintos. **Revisar papelera** solo analiza la papelera de la carpeta de inicio del usuario actual.

## Desarrollo

TidyMeter utiliza Swift y SwiftUI. Las traducciones y los mensajes de solicitud de permisos están en [Resources](Resources). Las pruebas verifican que coincidan las claves de traducción y los marcadores de formato, comprueban la salida de la CLI en cada idioma y validan el cálculo del espacio ocupado. Para volver a generar las capturas en macOS, ejecuta `./Tools/screenshots.sh`. El proceso utiliza [datos de ejemplo](Tools/Preview.swift) y las vistas SwiftUI de la propia aplicación.
