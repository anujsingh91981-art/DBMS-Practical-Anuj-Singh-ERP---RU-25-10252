# Runs every practical and saves the real output (Windows PowerShell).
Set-Location $PSScriptRoot
if (-not $env:PGUSER) { $env:PGUSER = "postgres" }
$db = "dbms_practical"
createdb $db 2>$null
Get-ChildItem Unit_*\*.sql | ForEach-Object {
    $out = Join-Path $_.DirectoryName "outputs\$($_.BaseName).txt"
    cmd /c "psql -X -a -d $db -f ""$($_.FullName)"" > ""$out"" 2>&1"
    Write-Host "Saved $out"
}
