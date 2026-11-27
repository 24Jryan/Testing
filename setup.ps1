$ErrorActionPreference = "Stop"

$WorkDir   = Join-Path $env:TEMP "prov_setup"
$TargetDir = "C:\Program Files\Test"
$AssetUrl  = "https://api.github.com/repos/24Jryan/distro/actions/artifacts/12522325455/zip"

# 1. Create clean temp and target directories
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

try {
    # 2. Download the private release asset using $env:GH_TOKEN
    $Headers = @{
        Authorization = "Bearer $env:GITHUB_TOKEN"
        Accept        = "application/octet-stream"
    }
    $ZipPath = Join-Path $WorkDir "package.zip"
    Invoke-WebRequest -Uri $AssetUrl -Headers $Headers -OutFile $ZipPath

    # 3. Extract the zip inside the temp folder
    Expand-Archive -Path $ZipPath -DestinationPath $WorkDir -Force

    # 4. Move the exe to the final directory
    $SourceExe = Join-Path $WorkDir "installer.exe"
    $DestExe   = Join-Path $TargetDir "installer.exe"
    Move-Item -Path $SourceExe -Destination $DestExe -Force

    # 5. Run the exe silently and wait for completion
    Start-Process -FilePath $DestExe -ArgumentList "/S" -Wait
}
finally {
    # 6. Always clean up the temp folder and wipe the token from memory
    Remove-Item -Path $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item Env:\GH_TOKEN -ErrorAction SilentlyContinue
}
