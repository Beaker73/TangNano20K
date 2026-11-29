Push-Location
Set-Location S:\Tools\oss-cad-suite
.\environment.ps1
Pop-Location

$binFolder = "bin"

"-------------------------------------------"
"-- TEST BENCHES                          --"
"-------------------------------------------"

# find all test benches and run them all until one fails
Get-ChildItem -Path . -Filter "*_tb.sv" | ForEach-Object {
    $tbFile = $_.FullName
    "-------------------------------------------"
    "-- TEST $_"
    "-------------------------------------------"
    iverilog -o "$binFolder/testbench.out" $tbFile
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    vvp "$binFolder/testbench.out"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
