$ErrorActionPreference = "Stop"

$reportsDirectory = "target\surefire-reports"
$outputFile = "target\sonar-test-execution.xml"

if (-not (Test-Path $reportsDirectory)) {
    throw "Surefire reports directory not found."
}

$reportFiles = Get-ChildItem `
    -Path $reportsDirectory `
    -Filter "TEST-*.xml"

if (-not $reportFiles) {
    throw "No Surefire XML reports found."
}

$settings = New-Object System.Xml.XmlWriterSettings
$settings.Indent = $true
$settings.Encoding = New-Object System.Text.UTF8Encoding($false)

$writer = [System.Xml.XmlWriter]::Create(
    $outputFile,
    $settings
)

try {

    $writer.WriteStartDocument()

    $writer.WriteStartElement("testExecutions")
    $writer.WriteAttributeString("version", "1")

    foreach ($reportFile in $reportFiles) {

        [xml]$report = Get-Content $reportFile.FullName

        $writer.WriteStartElement("file")

		$testClass = @($report.testsuite.testcase)[0].classname

        $writer.WriteAttributeString(
            "path",
            "src/test/java/" +
            $testClass.Replace(".", "/") +
            ".java"
        )

        foreach ($testCase in $report.testsuite.testcase) {

            $writer.WriteStartElement("testCase")

            $writer.WriteAttributeString(
                "name",
                $testCase.name
            )

            $duration = [math]::Round(
                [double]$testCase.time * 1000
            )

            $writer.WriteAttributeString(
                "duration",
                [string]$duration
            )

            if ($testCase.failure) {
                $writer.WriteStartElement("failure")
                $writer.WriteAttributeString(
                    "message",
                    "Test failed"
                )
                $writer.WriteEndElement()
            }

            if ($testCase.error) {
                $writer.WriteStartElement("error")
                $writer.WriteAttributeString(
                    "message",
                    "Test error"
                )
                $writer.WriteEndElement()
            }

            if ($testCase.skipped) {
                $writer.WriteStartElement("skipped")
                $writer.WriteAttributeString(
                    "message",
                    "Test skipped"
                )
                $writer.WriteEndElement()
            }

            $writer.WriteEndElement()
        }

        $writer.WriteEndElement()
    }

    $writer.WriteEndElement()
    $writer.WriteEndDocument()

}
finally {
    $writer.Close()
}

Write-Host "SonarQube test execution report generated."
Write-Host "Report: $outputFile"