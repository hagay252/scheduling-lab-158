# Called by the scheduled task only when data-quality-check.py exits non-zero.
# Appends an ALERT line to the alert log, then shows a desktop notification.
param([Parameter(Mandatory = $true)][string]$AlertLog)

$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$line = "ALERT $stamp data-quality-check.py failed - see qc.log"

# Write the log first, so a notification problem can never lose the alert.
[IO.File]::AppendAllText($AlertLog, $line + "`r`n")

try {
    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
    $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
    $xml.LoadXml("<toast><visual><binding template='ToastGeneric'><text>Data-quality check FAILED</text><text>$stamp - see qc.log for details</text></binding></visual></toast>")
    $toast = New-Object Windows.UI.Notifications.ToastNotification $xml
    $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
}
catch {
    # stdout is redirected to qc.log by the scheduled task
    Write-Output "Desktop notification failed: $($_.Exception.Message)"
}

# Keep the task's own result as a failure.
exit 1
