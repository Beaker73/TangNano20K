param(
    [switch]$quick
)

Push-Location
Set-Location S:\Tools\oss-cad-suite
.\environment.ps1
Pop-Location

$topVerilogFile = "top.sv";
$portConstraintsFile = "ports.cst"

$binFolder = "bin"  
$binFolder = Resolve-Path $binFolder
$topJsonFile = "$binFolder/top.json"
$topPnrJsonFile = "$binFolder/top_pnr.json"
$topFsFile = "$binFolder/top.fs"

"-------------------------------------------"
"-- YOSYS                                 --"
"-------------------------------------------"
yosys -p "read_verilog -sv $topVerilogFile; synth_gowin -top top -json $topJsonFile"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

"-------------------------------------------"
"-- TEST BENCHES                          --"
"-------------------------------------------"

if (-not $quick) {
    # find all test benches and run them all until one fails
    Get-ChildItem -Path . -Filter "*_tb.sv" -Recurse | ForEach-Object {
        $tbFile = $_.FullName
        "-- TEST $_"
        "-------------------------------------------"
        Push-Location
        Set-Location $_.DirectoryName
        iverilog -o "$binFolder/testbench.out" -g2012 $tbFile
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        vvp "$binFolder/testbench.out"
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Pop-Location
    }
}

"-------------------------------------------"
"-- NEXTPNR                               --"
"-------------------------------------------"
nextpnr-himbaechel --json $topJsonFile --write $topPnrJsonFile --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=$portConstraintsFile --freq 27
# abort script when command failed
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

"-------------------------------------------"
"-- GOWIN_PACK                            --"
"-------------------------------------------"
gowin_pack -d GW2A-18C -o $topFsFile $topPnrJsonFile
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

"-------------------------------------------"
"-- OPENFPGALOADER                        --"
"-------------------------------------------"
openFPGALoader -b tangnano20k $topFsFile
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
