# scripts/apply_windows_restrictions.ps1
# This script applies administrative restrictions to Task Manager and Windows Settings.
# Aimed for legitimate management use (e.g., Kiosk mode, corporate environment).

# 1. Check for Administrative Privileges
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as an Administrator."
    exit 1
}

try {
    # 2. Restrict Task Manager
    # Path: HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System
    $taskMgrPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System"
    if (-not (Test-Path $taskMgrPath)) {
        New-Item -Path $taskMgrPath -Force | Out-Null
    }
    Set-ItemProperty -Path $taskMgrPath -Name "DisableTaskMgr" -Value 1 -Type DWord
    Write-Host "[OK] Task Manager has been disabled for the current user." -ForegroundColor Green

    # 3. Restrict Settings Page Visibility (Example: Hide Home and Devices)
    # Path: HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer
    # Note: Using HKLM to apply system-wide, or HKCU for current user.
    $explorerPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
    if (-not (Test-Path $explorerPath)) {
        New-Item -Path $explorerPath -Force | Out-Null
    }
    # To hide specific pages, use "hide:page1;page2". To show only specific pages, use "showonly:page1".
    # Example: Hiding the "Home" page to prevent general settings changes.
    Set-ItemProperty -Path $explorerPath -Name "SettingsPageVisibility" -Value "hide:home;about" -Type String
    Write-Host "[OK] Settings page visibility has been restricted (Home and About pages hidden)." -ForegroundColor Green

    Write-Host "`nRestrictions applied successfully." -ForegroundColor Cyan
    Write-Host "Changes might require a logout or restart of Explorer.exe to take full effect."
}
catch {
    Write-Error "An error occurred while applying restrictions: $($_.Exception.Message)"
    exit 1
}
