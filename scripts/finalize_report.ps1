param(
    [string]$PythonExe = 'C:\Program Files\WindowsApps\OpenAI.CodexPrimaryRuntime.v26-1123-915-0_26.1123.915.0_x64__3k8sg7r9htsxt\dependencies\python\python.exe'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath $PythonExe)) {
    throw 'Pass -PythonExe with a Python runtime containing Pillow, pypdf and reportlab.'
}
Push-Location -LiteralPath $projectRoot
try {
    & "$PSScriptRoot\eval_render_word.ps1" -InputPath 'report/Assignment03_Report.docx' -OutputPath 'tmp/report-qa/body.pdf'
    & $PythonExe 'scripts/append_screenshots.py' --body 'tmp/report-qa/body.pdf' --screenshots 'report/appendix' --out 'report/Assignment03_Report.pdf'
    if ($LASTEXITCODE -ne 0) { throw 'PDF assembly failed; inspect the report page count and screenshot folder.' }
    Write-Output 'Updated report/Assignment03_Report.pdf from the edited DOCX and actual screenshot files.'
} finally {
    Pop-Location
}
