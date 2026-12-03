$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = Resolve-Path .
$watcher.Filter = "*.sv"
$watcher.IncludeSubdirectories = $true
$watcher.EnableRaisingEvents = $true

$scriptBuilding = $false

Register-ObjectEvent $watcher Changed -Action {
    Write-Host "Change detected";

    if ( $scriptBuilding ) {
        Write-Host "Build already in progress.";
        return;
    }
    
    $scriptBuilding = $true;

    # Build and deploy
    try {
        .\build.ps1 -quick
    }
    finally {
        $scriptBuilding = $false
    }
}

while ($true) {
    Start-Sleep 1
}