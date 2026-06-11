# scripts/revert_windows_restrictions.ps1
# This script reverts administrative restrictions applied to Task Manager and Windows Settings.
# Restores the default system behavior.

# 1. Check for Administrative Privileges
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as an Administrator."
    exit 1
}

try {
    # 2. Restore Task Manager
    $taskMgrPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System"
    if (Test-Path $taskMgrPath) {
        Remove-ItemProperty -Path $taskMgrPath -Name "DisableTaskMgr" -ErrorAction SilentlyContinue
        Write-Host "[OK] Task Manager restriction removed." -ForegroundColor Green
    }

    # 3. Restore Settings Page Visibility
    $explorerPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
    if (Test-Path $explorerPath) {
        Remove-ItemProperty -Path $explorerPath -Name "SettingsPageVisibility" -ErrorAction SilentlyContinue
        Write-Host "[OK] Settings page visibility restriction removed." -ForegroundColor Green
    }

    Write-Host "`nRestrictions reverted successfully. Default settings restored." -ForegroundColor Cyan
    Write-Host "Changes might require a logout or restart of Explorer.exe to take full effect."
}
catch {
    Write-Error "An error occurred while reverting restrictions: $($_.Exception.Message)"
    exit 1
}
