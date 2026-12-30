$ErrorActionPreference = "Stop"

$sonarUrl = $env:SONAR_HOST_URL
$token = $env:SONAR_AUTH_TOKEN

if (-not $sonarUrl -or -not $token) {
    throw "SonarQube URL or authentication token is missing."
}

$reportFile = "target\sonar\report-task.txt"

if (-not (Test-Path $reportFile)) {
    throw "SonarQube report-task.txt not found."
}

$report = @{}

Get-Content $reportFile | ForEach-Object {
    if ($_ -match "^([^=]+)=(.*)$") {
        $report[$matches[1]] = $matches[2]
    }
}

$taskId = $report["ceTaskId"]

if (-not $taskId) {
    throw "SonarQube Compute Engine task ID not found."
}

$encodedToken = [Convert]::ToBase64String(
    [Text.Encoding]::ASCII.GetBytes("${token}:")
)

$headers = @{
    Authorization = "Basic $encodedToken"
}

Write-Host "Waiting for SonarQube analysis..."

$analysisId = $null

for ($i = 0; $i -lt 60; $i++) {

    $task = Invoke-RestMethod `
        -Uri "$sonarUrl/api/ce/task?id=$taskId" `
        -Headers $headers

    if ($task.task.status -eq "SUCCESS") {
        $analysisId = $task.task.analysisId
        break
    }

if ($task.task.status -in @("FAILED", "CANCELED")) {

    $taskStatus = $task.task.status
    $taskError = $task.task.errorMessage

    Write-Host "SonarQube Compute Engine Task ID: $taskId"
    Write-Host "SonarQube Task Status: $taskStatus"

    if ($taskError) {
        Write-Host "SonarQube Task Error: $taskError"
    }

    throw "SonarQube analysis processing failed."
}

    Start-Sleep -Seconds 5
}

if (-not $analysisId) {
    throw "Timed out waiting for SonarQube analysis."
}

Write-Host "SonarQube analysis completed."

$qualityGate = Invoke-RestMethod `
    -Uri "$sonarUrl/api/qualitygates/project_status?analysisId=$analysisId" `
    -Headers $headers

$status = $qualityGate.projectStatus.status

Write-Host "Quality Gate Status: $status"

if ($status -ne "OK") {
    throw "Quality Gate failed with status: $status"
}

Write-Host "Quality Gate PASSED."