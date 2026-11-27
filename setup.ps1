$ErrorActionPreference = "Stop"

$WorkDir      = Join-Path $env:TEMP "prov_setup"
$TargetDir    = "C:\Program Files\Test"
$Owner        = "24Jryan"
$Repo         = "distro"
$ArtifactName = "RemoteController-Windows" # Exact name set in actions/upload-artifact

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

try {
    $Headers = @{
        Authorization          = "Bearer $env:GITHUB_TOKEN"
        Accept                 = "application/vnd.github+json"
        "X-GitHub-Api-Version" = "2022-11-28"
    }

    # 1. Fetch the most recent non-expired artifact matching your artifact name
    $ArtifactsUrl = "https://api.github.com/repos/$Owner/$Repo/actions/artifacts?name=$ArtifactName&per_page=1"
    $Response = Invoke-RestMethod -Uri $ArtifactsUrl -Headers $Headers
    $Artifact = $Response.artifacts | Where-Object { -not $_.expired } | Select-Object -First 1

    if (-not $Artifact) {
        throw "No active artifact named '$ArtifactName' found."
    }

    # 2. Download the artifact zip (GitHub redirects to an Azure Blob URL automatically)
    $ZipPath = Join-Path $WorkDir "$ArtifactName.zip"
    Invoke-WebRequest -Uri $Artifact.archive_download_url -Headers $Headers -OutFile $ZipPath

    # 3. Extract, move, and run
    Expand-Archive -Path $ZipPath -DestinationPath $WorkDir -Force
    $DestExe = Join-Path $TargetDir "installer.exe"
    Move-Item -Path (Join-Path $WorkDir "installer.exe") -Destination $DestExe -Force
    Start-Process -FilePath $DestExe -ArgumentList "/S" -Wait
}
finally {
    Remove-Item -Path $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item Env:\GH_TOKEN -ErrorAction SilentlyContinue
}
