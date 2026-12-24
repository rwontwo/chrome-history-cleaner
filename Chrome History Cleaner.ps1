```powershell
# ============================================
# Google Chrome History and Cache Cleaner
# Windows PowerShell
# ============================================

Write-Host "======================================" -ForegroundColor Cyan
Write-Host " Google Chrome History and Cache Cleaner" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan

# Chrome user data directory
$chromePath = Join-Path $env:LOCALAPPDATA "Google\Chrome\User Data"

# Check whether Chrome user data exists
if (-not (Test-Path $chromePath)) {
    Write-Host "Google Chrome user data was not found." -ForegroundColor Yellow
    exit
}

# Ask for confirmation before closing Chrome
$confirmation = Read-Host "This will close Chrome and clear browsing history and cache. Continue? (Y/N)"

if ($confirmation -notin @("Y", "y")) {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    exit
}

# Close Google Chrome
Write-Host "`nClosing Google Chrome..." -ForegroundColor Yellow

$chromeProcesses = Get-Process -Name chrome -ErrorAction SilentlyContinue

if ($chromeProcesses) {
    $chromeProcesses | Stop-Process -Force
    Start-Sleep -Seconds 2
}

# Find Chrome profiles, including Default and Profile 1, Profile 2, etc.
$profiles = Get-ChildItem -Path $chromePath -Directory |
    Where-Object {
        $_.Name -eq "Default" -or
        $_.Name -match "^Profile \d+$"
    }

if (-not $profiles) {
    Write-Host "No Chrome profiles were found." -ForegroundColor Yellow
    exit
}

foreach ($profile in $profiles) {

    Write-Host "`nCleaning profile: $($profile.Name)" -ForegroundColor Cyan

    # Chrome browsing history databases
    $historyFiles = @(
        "History",
        "History-journal"
    )

    foreach ($file in $historyFiles) {
        $filePath = Join-Path $profile.FullName $file

        if (Test-Path $filePath) {
            try {
                Remove-Item -Path $filePath -Force -ErrorAction Stop
                Write-Host "Removed: $file" -ForegroundColor Green
            }
            catch {
                Write-Host "Could not remove: $file" -ForegroundColor Red
            }
        }
    }

    # Cached images and files
    $cacheFolders = @(
        "Cache",
        "Code Cache",
        "GPUCache"
    )

    foreach ($folder in $cacheFolders) {
        $folderPath = Join-Path $profile.FullName $folder

        if (Test-Path $folderPath) {
            try {
                Get-ChildItem -Path $folderPath -Force |
                    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

                Write-Host "Cleared cache: $folder" -ForegroundColor Green
            }
            catch {
                Write-Host "Could not clear cache: $folder" -ForegroundColor Red
            }
        }
    }
}

Write-Host "`n======================================" -ForegroundColor Cyan
Write-Host "Cleanup operation completed." -ForegroundColor Green
Write-Host "Open Chrome to create fresh history and cache files." -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
```
