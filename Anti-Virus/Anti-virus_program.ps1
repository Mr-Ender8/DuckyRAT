<#
.SYNOPSIS
    Detects and deletes AutoIt compiled EXEs that contain a specific "tell" marker.
    Focused on Startup folder and common persistence locations.
#>

# ====================== CONFIG ======================
$TellMarker = "X9K_P7Q_M2R_V4W_Z8Y_TELL_2026_FAILSAFE"

# Priority locations (where your EXE is most likely installed)
$SearchPaths = @(
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"          # Main Startup folder
    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"      # All Users Startup
    "$env:USERPROFILE\Desktop"
    "$env:USERPROFILE\Downloads"
    "$env:LOCALAPPDATA"
    "$env:APPDATA"
    "$env:TEMP"
    "C:\Users\Public"
)

# Set to $true only if you want to scan the entire C: drive
$ScanEntireDrive = $false
# ====================================================

Write-Host "=== AutoIt Tell Remover ===" -ForegroundColor Cyan
Write-Host "Looking for EXEs containing tell: $TellMarker`n"

$deleted = 0
$failed  = 0

function Remove-TellEXE {
    param([string]$Path)

    if (-not (Test-Path $Path)) { return }

    Get-ChildItem -Path $Path -Filter *.exe -Recurse -ErrorAction SilentlyContinue -Force | ForEach-Object {
        try {
            $containsTell = Select-String -Path $_.FullName -Pattern $TellMarker -SimpleMatch -Quiet -ErrorAction SilentlyContinue

            if ($containsTell) {
                Write-Host "[FOUND]   $($_.FullName)" -ForegroundColor Yellow
                Remove-Item -Path $_.FullName -Force -ErrorAction Stop
                Write-Host "[DELETED] $($_.FullName)" -ForegroundColor Green
                $script:deleted++
            }
        }
        catch {
            Write-Host "[FAILED]  $($_.FullName) - $($_.Exception.Message)" -ForegroundColor Red
            $script:failed++
        }
    }
}

# Run the scan
if ($ScanEntireDrive) {
    Write-Host "Scanning entire C: drive (this may take a while)..." -ForegroundColor DarkYellow
    Remove-TellEXE -Path "C:\"
}
else {
    foreach ($path in $SearchPaths) {
        Write-Host "Scanning: $path" -ForegroundColor Gray
        Remove-TellEXE -Path $path
    }
}

# Summary
Write-Host "`n=== Finished ===" -ForegroundColor Cyan
Write-Host "Deleted : $deleted" -ForegroundColor Green
Write-Host "Failed  : $failed" -ForegroundColor Red

if ($deleted -eq 0 -and $failed -eq 0) {
    Write-Host "No matching EXEs found." -ForegroundColor DarkGray
}
