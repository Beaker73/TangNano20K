param(
    $name
)

Push-Location
Set-Location S:\Tools\oss-cad-suite
.\environment.ps1
Pop-Location

$binFolder = "bin";
$binFolder = Resolve-Path $binFolder;

"-------------------------------------------"
"-- TEST BENCHES                          --"
"-------------------------------------------"

# find all test benches and run them all until one fails
# or when $name is provided, only the test bench matching $name will be run
Get-ChildItem -Path . -Filter "*_tb.sv" -Recurse | ForEach-Object {
    if ($name -and $_.Name -notlike "*$name*") { return }
    $tbFile = $_.FullName
    "-------------------------------------------"
    "-- TEST $_"
    "-------------------------------------------"
    Push-Location
    Set-Location $_.DirectoryName
    iverilog -o "$binFolder/testbench.out" $tbFile
    if ($LASTEXITCODE -ne 0) { Pop-Location; exit $LASTEXITCODE }
    vvp "$binFolder/testbench.out"
    if ($LASTEXITCODE -ne 0) { Pop-Location; exit $LASTEXITCODE }
    Pop-Location
}