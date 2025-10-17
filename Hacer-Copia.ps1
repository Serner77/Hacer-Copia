#######################################
###            Argumentos           ###
#######################################

Param(
    [Parameter(Mandatory = $True, Position = 0, HelpMessage = "Carpeta que contiene los archivos a copiar.")]
    [string]$Origen,

    [Parameter(Mandatory = $True, Position = 1, HelpMessage = "Carpeta donde se guardará la copia.")]
    [string]$Destino,

    [Parameter(Mandatory = $False, HelpMessage = "Fichero CSV con la lista de carpetas y archivos a copiar.")]
    [string]$Configuracion,

    [Parameter(Mandatory = $False, HelpMessage = "Evita solicitar confirmación antes de realizar la copia.")]
    [switch] $NotConfirm, 

    [Parameter(Mandatory = $False, HelpMessage = "Simula la copia (no copia realmente, solo muestra qué se copiaría).")]
    [switch] $WhatIf
)

#######################################
###            Funciones            ###
#######################################

$script:tamaño = 0
$script:archivosCopia = @()

# Calcula el tamaño total de la carpeta origen y los va listando sus archivos y subcarpetas
function Procesar-Carpeta([string]$Origen) {

    # Procesa solo las carpetas de la raíz
    Get-ChildItem -Path $Origen -Directory | ForEach-Object {
        $carpeta = $_
        $nombre = $carpeta.Name

        # Determinar extensiones válidas según CSV
        if ($tablaCarpetasExtensiones.ContainsKey($nombre)) {
            $exts = $tablaCarpetasExtensiones[$nombre]
        }
        elseif ($tablaCarpetasExtensiones.ContainsKey("*")) {
            $exts = $tablaCarpetasExtensiones["*"]
        }
        else {
            $exts = @()
        }

        Write-Output "    Procesando carpeta: $($carpeta.FullName)"

        # Buscar los ficheros válidos dentro de esta carpeta (recursivo)
        Get-ChildItem -Path $carpeta.FullName -Recurse -File | ForEach-Object {
            $fichero = $_
            $ext = if ($fichero.Extension) { $fichero.Extension.TrimStart('.') } else { '.' }

            if ($exts -contains "*" -or $exts -contains $ext -or $tablaCarpetasExtensiones.Count -eq 0) {
                Write-Output "        Añadiendo fichero: $($fichero.FullName)"
                $rutaRelativa = $fichero.FullName.Substring($Origen.Length)
                $script:archivosCopia += $rutaRelativa
                $script:tamaño += $fichero.Length
            }
        }
    }

    # Procesar archivos directamente en la raíz (si hay regla ".")
    if ($tablaCarpetasExtensiones.ContainsKey(".") -or $tablaCarpetasExtensiones.Count -eq 0) {
        $extRaiz = $tablaCarpetasExtensiones["."]
        Get-ChildItem -Path $Origen -File | ForEach-Object {
            $fichero = $_
            $ext = if ($fichero.Extension) { $fichero.Extension.TrimStart('.') } else { '.' }
            if ($extRaiz -contains "*" -or $extRaiz -contains $ext -or $tablaCarpetasExtensiones.Count -eq 0) {
                Write-Output "    Añadiendo fichero: $($fichero.FullName)"
                $rutaRelativa = $fichero.FullName.Substring($Origen.Length + 1)
                $script:archivosCopia += $rutaRelativa
                $script:tamaño += $fichero.Length
            }
        }
    }
    # Conversión a KB
    $script:tamaño = [math]::Round($script:tamaño / 1KB, 2)
}

$script:tamañoCopiado = 0
$script:nficheros = 0
$script:ncarpetas = 0

function Copiar-Carpeta([string]$Origen, [string]$Destino, [bool]$WhatIf) {
    foreach($archivo in $script:archivosCopia){
        $rutaDestino = Join-Path $Destino $archivo
        $rutaOrigen = Join-Path $Origen $archivo

        $destDir = Split-Path -Path $rutaDestino -Parent
        # Si la carpeta no existe, la crea
        if (-not (Test-Path -Path $destDir)) {
            if (!$WhatIf) {
                Write-Host " + Creando carpeta: $destDir"
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
                $script:ncarpetas += 1
            }
        }
         
        # Si no existe el archivo con la ruta destino lo copia
        if(-not(Test-Path $rutaDestino)){
            if($WhatIf) {
                Write-Host $rutaOrigen
            } else{
                Write-Host "        Copiando $rutaOrigen en $destDir"
                Copy-Item -Path $rutaOrigen -Destination $rutaDestino -Force
                $script:tamañoCopiado += (Get-Item $rutaOrigen).Length
                $script:nficheros += 1
            }
        } 
        # Si existe el archivo compara si el de origen es más moderno y en ese caso lo actualiza
        else{
            $infoDestino = Get-Item $rutaDestino
            $infoOrigen = Get-Item $rutaOrigen
 
            if($infoOrigen.LastWriteTime -gt $infoDestino.LastWriteTime){
                if($WhatIf) {
                    Write-Host $rutaOrigen
                } else {
                    Write-Host "        Actualizando $rutaOrigen en $destDir"
                    Copy-Item -Path $rutaOrigen -Destination $rutaDestino -Force
                    $script:tamañoCopiado += (Get-Item $rutaOrigen).Length
                    $script:nficheros += 1
                }
            }
        }
    }
    # Conversión a KB
    $script:tamañoCopiado = [math]::Round($script:tamañoCopiado / 1KB, 2)
}

#######################################
###        Control de erores        ###
#######################################

# No existe ruta Origen
if(-not (Test-Path -Path $origen)){
    Write-Host "No existe la ruta $Origen"
    exit 1
}

# No existe ruta Destino
if(-not (Test-Path -Path $destino)){
    Write-Host "No existe la ruta $Destino"
    exit 1
}

Write-Host "Carpetas de origen y destino existen"

#######################################
###        Procesamiento CSV        ###
#######################################

# Esta tabla hash almacena el contenido del archivo CSV de forma que la clave = carpeta y valor = extensiones
$tablaCarpetasExtensiones = @{}

# Comprueba que el CSV sea válido y lo procesa
if($Configuracion){
    Write-Host "`nEjecución con fichero CSV: $Configuracion. Analizando el fichero..."
    
    # Comprueba que exista el fichero CSV
    if(-not (Test-Path $Configuracion)){
        Write-Host "El fichero CSV $Configuracion no existe"
        exit 1
    }

    # Intenta importar el CSV 
    try{
        $conf = Import-Csv -Path $configuracion -Delimiter ','
    } catch {
        Write-Host "Error al importar el archivo $configuracion"
        exit 1
    }

    $cabecera = (Get-Content -Path $Configuracion -TotalCount 1).Trim()

    # Comprueba que la cabecera del CSV sea exactamente 'carpeta,extensiones'
    if($cabecera -ne "carpeta,extensiones"){
        Write-Host "La cabecera del CSV debe ser 'carpeta,extensiones'"
        exit 1
    }

    $carpetasVistas = @()
    $linea = 2

    # Comprueba que el contenido del CSV sea válido
    foreach($fila in $conf){
        $carpeta = $fila.carpeta
        $extensiones = $fila.extensiones

        # Falta el valor de cualquiera de ambos atributos
        if($carpeta -eq "" -or $extensiones -eq ""){
            Write-Host "Error CSV (Línea $linea): No puede haber un atributo sin valor"
            exit 1
        }

        # El mismo valor del atributo carpeta aparece repetido en varias líneas del fichero
        if($carpetasVistas.Contains($carpeta)){
           Write-Host "Error CSV (Línea $linea): No puede haber un mismo valor del atributo carpeta repetido"
           exit 1
        }
        $carpetasVistas += $carpeta

        # En una línea del fichero que no es la última aparece el valor “*” en el atributo carpeta
        if($carpeta -eq '*' -and $linea -ne ($conf.count + 1)){
            Write-Host "Error CSV (Línea $linea): '*' solo puede estar en la última fila "
            exit 1
        }

        # En la lista del atributo extensiones de una línea aparece el carácter “*” pero no es el único elemento de la lista.
        $listaExtensiones = $extensiones.Split('/')
        if($listaExtensiones -contains '*' -and  $listaExtensiones.Count -ne 1){
            Write-Host "Error CSV (Línea $linea): '*' debe ser la única extensión si aparece"
            exit 1
        }

        $linea++
    }

    Write-Host "Fichero CSV correcto. Las carpetas y extensiones a incluir son:"

    # Procesa el CSV
    foreach($fila in $conf){
        $carpeta = $fila.carpeta
        $extensiones = ($fila.extensiones).Split('/')
        Write-Host ("    {0} : {1}" -f $carpeta, ($extensiones -join ', '))
        $tablaCarpetasExtensiones[$carpeta] = $extensiones
    }
}

#######################################
###             WhatIf              ###
#######################################

# Si se usa el parámetro -WhatIf se muestran solo los archivos que se copiarian
if($WhatIf){
    # Redirige el output a Null para que no muestre el procesamiento y solo muestre los archivos que se copiarian
    Procesar-Carpeta $Origen | Out-Null

    Write-Host "`nFicheros que se copiarian:`n"
    Copiar-Carpeta $Origen $Destino $WhatIf
    exit 0
}

#######################################
###       Procesa la carpeta        ###
#######################################

Write-Host "`nProcesando carpeta de origen. Identificando ficheros a copiar:"
Procesar-Carpeta $Origen

Write-Host "`nTamaño total de la copia: $tamaño KB"

#######################################
###    Petición de confirmación     ###
#######################################

# Si se usa el parámetro -NotConfirm se salta esta parte y inicia la copia directamente
if(-not $NotConfirm){
    do{
        $confirm = Read-Host "¿Estas seguro que deseas continuar con la copia? (S/N)"
        if($confirm -eq 'S' -or $confirm -eq 's'){
            $seguir = $true
        } elseif($confirm -eq 'N' -or $confirm -eq 'n'){
            Write-Host "Operación cancelada"
            exit
        } else{
            Write-Host "Operación inválida"
            $seguir = $false
        }
    } until($seguir)
}

#######################################
###         Inicia la copia         ###
#######################################

Write-Host "`nIniciando copia entre las carpetas $origen y $destino"

Copiar-Carpeta $Origen $Destino $WhatIf

Write-Host "`nCopia finalizada:"
Write-Host "    Número de carpetas copiadas: $ncarpetas"
Write-Host "    Número de ficheros copiados: $nficheros"
Write-Host "    Tamaño de la copia: $tamañoCopiado KB"
