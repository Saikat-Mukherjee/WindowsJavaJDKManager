param (
    [string]$cmd,
    [string]$version
)

# Path to config file
#$configPath = "C:\JavaManager\versions.txt"
$configPath = "$PSScriptRoot\versions.txt"

function List-JavaVersions {
    Get-Content $configPath | ForEach-Object {
        $name, $path = $_ -split "="
        Write-Output "$name => $path"
    }
}

function Use-JavaVersion($version) {
    $lines = Get-Content $configPath
    foreach ($line in $lines) {
        if ($line.StartsWith($version + "=")) {
            $jdkPath = $line.Split("=")[1]
            if (Test-Path $jdkPath) {
                $env:JAVA_HOME = $jdkPath
                # Prepend the JDK bin to the front of the Path
                $binPath = $jdkPath + "\bin"
                $currentPath = $env:Path
                # Remove any existing instance of this JDK's bin path
                $escapedBinPath = [regex]::Escape($binPath + ";")
                $currentPath = $currentPath -replace $escapedBinPath, ""
                # Add the new bin path to the front
                $env:Path = $binPath + ";" + $currentPath
                Write-Output "Switched to $version ($jdkPath)"
                java -version
                return
            } else {
                Write-Output "Path for $version does not exist: $jdkPath"
                return
            }
        }
    }
    Write-Output "Version $version not found."
}

switch ($cmd) {
    "list" { List-JavaVersions }
    "use" { Use-JavaVersion $version }
    default { Write-Output "Usage: .\JavaManager.ps1 list | use <version>" }
}
