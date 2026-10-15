$env:YAFFA_INCL_FILE = Join-Path $env:YAFFA_HOME_FOLDER 'gen/ps1-stuff/func/incl.ps1'
Write-Host "==== SAH YAFFA init (Using the example fragment instead of copy fragment content into this file) ===="
Write-Host "SAH adding YAFFA with: $env:YAFFA_INCL_FILE"
. "$env:YAFFA_INCL_FILE"
# ==== YAFFA config end ====
