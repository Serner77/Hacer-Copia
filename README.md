# Hacer-Copia.ps1 — Herramienta de Copia Selectiva con PowerShell  

## 💻 Introducción  

**Hacer-Copia.ps1** es una herramienta profesional desarrollada en PowerShell para realizar **copias de seguridad inteligentes y selectivas**.  
El script automatiza el proceso de copia de archivos entre carpetas locales, asegurando que solo se copien aquellos elementos **nuevos o modificados** y manteniendo la **estructura de directorios original**.  

La herramienta permite controlar qué carpetas y extensiones deben copiarse mediante un fichero **CSV de configuración**, ideal para entornos donde se requiere **automatización, control de versiones o auditoría de backups**.  


## ⚙️ Funcionalidades principales  

- ✅ **Copia incremental inteligente:** solo copia archivos que no existen o que son más recientes que los del destino.  
- 📁 **Preserva la jerarquía de directorios:** mantiene la estructura completa de la carpeta origen.  
- 🧾 **Configuración flexible mediante CSV:** define carpetas y extensiones específicas.  
- 🧪 **Modo simulación (`-WhatIf`):** muestra qué se copiaría sin realizar cambios reales.  
- 🔒 **Confirmación interactiva (`-NotConfirm`):** permite ejecutar sin confirmación manual.  
- 🧠 **Control de errores exhaustivo:** validación de rutas, formato CSV y duplicados.  
- 📊 **Informe final detallado:** tamaño total copiado, número de archivos y carpetas.  

## 📦 Instalación

No requiere instalación tradicional.  
Solo debes tener **PowerShell 5.1 o superior** en Windows.

1. Descarga el script `Hacer-Copia.ps1` desde el repositorio.  
2. Guárdalo en una carpeta accesible, por ejemplo:
  C:\Scripts\Hacer-Copia.ps1
3. Si PowerShell restringe la ejecución de scripts, habilítala con:
  Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
4. (Opcional) Añade la ruta del script a la variable de entorno `$PATH` para ejecutarlo desde cualquier ubicación.  

**Requisitos previos:**
- Permisos de lectura en la carpeta origen y escritura en la carpeta destino.  
- Archivo CSV válido si se usa el parámetro `-Configuracion`.  

## 🧰 Sintaxis  

    Hacer-Copia.ps1 -Origen <RutaOrigen> -Destino <RutaDestino> [-Configuracion <Config.csv>] [-NotConfirm] [-WhatIf]

### Parámetros

| Parámetro        | Obligatorio | Descripción                                                |
|------------------|------------:|------------------------------------------------------------|
| `-Origen`        | ✅          | Carpeta que contiene los archivos a copiar.               |
| `-Destino`       | ✅          | Carpeta donde se guardará la copia.                       |
| `-Configuracion` | ❌          | Fichero CSV con carpetas y extensiones a incluir.         |
| `-NotConfirm`    | ❌          | Evita la solicitud de confirmación antes de copiar.       |
| `-WhatIf`        | ❌          | Simula la copia sin crear ni modificar archivos.          |


## 🧾 Fichero CSV de configuración

Debe comenzar con la cabecera exacta:

carpeta,extensiones

### Ejemplo
    carpeta,extensiones
    Proy2,*
    Documentos,pdf/docx/jpg/png
    .,./txt
    *,jpg

### Reglas de formato

- `*` en la columna **carpeta** (solo permitido en la **última línea**) → aplica a todas las carpetas no listadas.  
- `.` en **carpeta** → archivos directamente en la raíz del origen.  
- `*` en **extensiones** → todas las extensiones.  
- `.` en **extensiones** → archivos sin extensión.  
- Si se usa `*` en extensiones, debe ser el único elemento de la lista.

El script valida el CSV y detiene la ejecución si detecta:
- Cabecera incorrecta.  
- Campos vacíos.  
- Carpetas duplicadas.  
- `*` fuera de la última línea.  
- `*` combinado con otras extensiones.


### Ejemplo de ejecución

    .\Hacer-Copia.ps1 -Origen "C:\Temp\Datos" -Destino "C:\Temp\Copia" -Configuracion .\config.csv

**Salida esperada:**

    Carpetas de origen y destino existen
    
    Ejecución con fichero CSV: .\config.csv. Analizando el fichero...
    Fichero CSV correcto. Las carpetas y extensiones a incluir son:
        Proy2 : *
        Documentos : pdf, docx, jpg, png
        . : ., txt
        * : jpg
    
    Procesando carpeta de origen. Identificando ficheros a copiar:
        Procesando carpeta: C:\Temp\Datos\Documentos
            Añadiendo fichero: C:\Temp\Datos\Documentos\Free_Test_Data_500KB_PDF.pdf
        Procesando carpeta: C:\Temp\Datos\Imagenes
            Añadiendo fichero: C:\Temp\Datos\Imagenes\code-1839406_1280.jpg
            Añadiendo fichero: C:\Temp\Datos\Imagenes\negative-space-colorful-programming-code.jpg
        Procesando carpeta: C:\Temp\Datos\Normas
        Procesando carpeta: C:\Temp\Datos\Otros
            Añadiendo fichero: C:\Temp\Datos\Otros\test1\code-1839406_1280.jpg
            Añadiendo fichero: C:\Temp\Datos\Otros\test1\negative-space-colorful-programming-code.jpg
        Procesando carpeta: C:\Temp\Datos\Proy1
        Procesando carpeta: C:\Temp\Datos\Proy2
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_deferrable.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_dual.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_dual_gain.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_dual_gain_propagated.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_dual_gain_self.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_fifo.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_slack.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_slack_gain.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\test_sporadic.log
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\Makefile
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\sched_histogram
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\sched_histogram.c
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\sched_histogram.o
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml.c
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml.c~
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml.o
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml_new.c
            Añadiendo fichero: C:\Temp\Datos\Proy2\toxml\toxml_old.c
        Procesando carpeta: C:\Temp\Datos\Proy3
            Añadiendo fichero: C:\Temp\Datos\Proy3\scintilla\doc\SciBreak.jpg
            Añadiendo fichero: C:\Temp\Datos\Proy3\scintilla\doc\SciRest.jpg
            Añadiendo fichero: C:\Temp\Datos\Proy3\scintilla\doc\SciWord.jpg
        Procesando carpeta: C:\Temp\Datos\Proy4
        Procesando carpeta: C:\Temp\Datos\Proy5
        Añadiendo fichero: C:\Temp\Datos\holamundo
        Añadiendo fichero: C:\Temp\Datos\numbers.txt
    
    Tamaño total de la copia: 16607.92 KB
    ¿Estas seguro que deseas continuar con la copia? (S/N):

**Resultado final (TECLEANDO S/s)**

    Iniciando copia entre las carpetas C:\Temp\Datos y C:\Temp\Copia
     + Creando carpeta: C:\Temp\Copia\Documentos
            Copiando C:\Temp\Datos\Documentos\Free_Test_Data_500KB_PDF.pdf en C:\Temp\Copia\Documentos
     + Creando carpeta: C:\Temp\Copia\Imagenes
            Copiando C:\Temp\Datos\Imagenes\code-1839406_1280.jpg en C:\Temp\Copia\Imagenes
            Copiando C:\Temp\Datos\Imagenes\negative-space-colorful-programming-code.jpg en C:\Temp\Copia\Imagenes
     + Creando carpeta: C:\Temp\Copia\Otros\test1
            Copiando C:\Temp\Datos\Otros\test1\code-1839406_1280.jpg en C:\Temp\Copia\Otros\test1
            Copiando C:\Temp\Datos\Otros\test1\negative-space-colorful-programming-code.jpg en C:\Temp\Copia\Otros\test1
     + Creando carpeta: C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_deferrable.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_dual.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_dual_gain.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_dual_gain_propagated.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_dual_gain_self.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_fifo.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_slack.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_slack_gain.log en C:\Temp\Copia\Proy2
            Copiando C:\Temp\Datos\Proy2\test_sporadic.log en C:\Temp\Copia\Proy2
     + Creando carpeta: C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\Makefile en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\sched_histogram en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\sched_histogram.c en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\sched_histogram.o en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml.c en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml.c~ en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml.o en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml_new.c en C:\Temp\Copia\Proy2\toxml
            Copiando C:\Temp\Datos\Proy2\toxml\toxml_old.c en C:\Temp\Copia\Proy2\toxml
     + Creando carpeta: C:\Temp\Copia\Proy3\scintilla\doc
            Copiando C:\Temp\Datos\Proy3\scintilla\doc\SciBreak.jpg en C:\Temp\Copia\Proy3\scintilla\doc
            Copiando C:\Temp\Datos\Proy3\scintilla\doc\SciRest.jpg en C:\Temp\Copia\Proy3\scintilla\doc
            Copiando C:\Temp\Datos\Proy3\scintilla\doc\SciWord.jpg en C:\Temp\Copia\Proy3\scintilla\doc
            Copiando C:\Temp\Datos\holamundo en C:\Temp\Copia
            Copiando C:\Temp\Datos\numbers.txt en C:\Temp\Copia
    
    Copia finalizada:
        Número de carpetas copiadas: 6
        Número de ficheros copiados: 29
        Tamaño de la copia: 16607.92 KB

## 🔍 Modo simulación (-WhatIf)

El modo **WhatIf** permite realizar una simulación completa de la copia.  
No se crean ni modifican archivos, pero se muestra exactamente qué elementos **serían copiados o actualizados** según las reglas definidas.

### Ejemplo de uso combinado con un CSV:

    .\Hacer-Copia.ps1 -Origen "C:\Temp\Datos" -Destino "C:\Temp\Copia" -Configuracion .\config.csv -WhatIf

**Salida esperada:**

    Carpetas de origen y destino existen
    
    Ejecución con fichero CSV: .\config.csv. Analizando el fichero...
    Fichero CSV correcto. Las carpetas y extensiones a incluir son:
        Proy2 : *
        Documentos : pdf, docx, jpg, png
        . : ., txt
        * : jpg
    
    Ficheros que se copiarian:
    
    C:\Temp\Datos\Documentos\Free_Test_Data_500KB_PDF.pdf
    C:\Temp\Datos\Imagenes\code-1839406_1280.jpg
    C:\Temp\Datos\Imagenes\negative-space-colorful-programming-code.jpg
    C:\Temp\Datos\Otros\test1\code-1839406_1280.jpg
    C:\Temp\Datos\Otros\test1\negative-space-colorful-programming-code.jpg
    C:\Temp\Datos\Proy2\test_deferrable.log
    C:\Temp\Datos\Proy2\test_dual.log
    C:\Temp\Datos\Proy2\test_dual_gain.log
    C:\Temp\Datos\Proy2\test_dual_gain_propagated.log
    C:\Temp\Datos\Proy2\test_dual_gain_self.log
    C:\Temp\Datos\Proy2\test_fifo.log
    C:\Temp\Datos\Proy2\test_slack.log
    C:\Temp\Datos\Proy2\test_slack_gain.log
    C:\Temp\Datos\Proy2\test_sporadic.log
    C:\Temp\Datos\Proy2\toxml\Makefile
    C:\Temp\Datos\Proy2\toxml\sched_histogram
    C:\Temp\Datos\Proy2\toxml\sched_histogram.c
    C:\Temp\Datos\Proy2\toxml\sched_histogram.o
    C:\Temp\Datos\Proy2\toxml\toxml
    C:\Temp\Datos\Proy2\toxml\toxml.c
    C:\Temp\Datos\Proy2\toxml\toxml.c~
    C:\Temp\Datos\Proy2\toxml\toxml.o
    C:\Temp\Datos\Proy2\toxml\toxml_new.c
    C:\Temp\Datos\Proy2\toxml\toxml_old.c
    C:\Temp\Datos\Proy3\scintilla\doc\SciBreak.jpg
    C:\Temp\Datos\Proy3\scintilla\doc\SciRest.jpg
    C:\Temp\Datos\Proy3\scintilla\doc\SciWord.jpg
    C:\Temp\Datos\holamundo
    C:\Temp\Datos\numbers.txt

## 🧠 Flujo interno del script

1. Validación de parámetros y rutas.  
2. Análisis y validación del CSV → tabla hash (carpeta → extensiones).  
3. Recorrido del origen → identificación de archivos válidos y cálculo de tamaño.  
4. Confirmación (opcional).  
5. Copia incremental → creación de directorios faltantes y actualización por fecha.  
6. Informe final → total de carpetas, archivos y tamaño transferido.


## 🧩 Requisitos

- Windows PowerShell 5.1 o superior.  
- Permisos de lectura en el origen y escritura en el destino.  
- CSV válido si se usa `-Configuracion`.


## 👨‍💻 Autor y créditos

Desarrollado por: Serner77  

Basado en el proyecto docente “Automatización de copias de seguridad con PowerShell”  por A. Espinosa y A. Terrasa, © 2024, UPV.
