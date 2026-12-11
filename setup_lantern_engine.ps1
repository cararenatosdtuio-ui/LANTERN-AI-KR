$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Origin = "https://lantern-anime-studio.onrender.com"
$Root = Join-Path $env:LOCALAPPDATA "LANTERN\ComfyUI"
$Tools = Join-Path $env:LOCALAPPDATA "LANTERN\tools"
New-Item -ItemType Directory -Force -Path $Root,$Tools | Out-Null

Write-Host ""
Write-Host "LANTERN ANIME STUDIO - 로컬 영상 엔진 설치" -ForegroundColor Magenta
Write-Host "공식 ComfyUI + Wan 2.2 5B 모델을 설치합니다." -ForegroundColor Cyan
Write-Host "예상 모델 다운로드: 약 17GB. 여유 디스크 공간 25GB 이상 필요." -ForegroundColor Yellow

$gpuName = "확인 불가"; $vramGB = 0
try {
  Get-Command nvidia-smi -ErrorAction Stop | Out-Null
  $gpuName = (& nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | Select-Object -First 1)
  if ($gpuName -match ",\s*(\d+)\s*MiB") { $vramGB = [math]::Round(([double]$Matches[1] / 1024),1) }
} catch {
  $controllers = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty Name
  if ($controllers) { $gpuName = ($controllers -join ", ") }
}
$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB,1)
$drive = (Get-Item $env:LOCALAPPDATA).PSDrive.Name
$freeGB = [math]::Round((Get-PSDrive -Name $drive).Free / 1GB,1)
Write-Host "GPU: $gpuName"
Write-Host "VRAM: $vramGB GB (NVIDIA SMI 감지)"
Write-Host "RAM: $ramGB GB"
Write-Host "여유 공간: $freeGB GB"
if ($vramGB -gt 0 -and $vramGB -lt 8) {
  Write-Host "Wan 2.2 5B 로컬 생성 권장 VRAM 8GB에 미달합니다." -ForegroundColor Red
  Read-Host "Enter를 눌러 종료"; exit 2
}
if ($freeGB -lt 25) {
  Write-Host "디스크 여유 공간이 25GB보다 적어 설치를 중단합니다." -ForegroundColor Red
  Read-Host "Enter를 눌러 종료"; exit 2
}
if (-not (Get-Command nvidia-smi -ErrorAction SilentlyContinue)) {
  Write-Host "NVIDIA GPU가 확인되지 않았습니다. 이 자동 설치기는 NVIDIA 포터블판만 설정합니다." -ForegroundColor Red
  Write-Host "공식 설치 페이지: https://docs.comfy.org/installation"
  Read-Host "Enter를 눌러 종료"; exit 2
}

$portable = Get-ChildItem -Path $Root -Filter "python.exe" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match "python_embeded" } | Select-Object -First 1
if (-not $portable) {
  Write-Host "ComfyUI 공식 Windows NVIDIA 포터블 파일 확인 중..."
  $headers = @{ "User-Agent" = "LANTERN-Anime-Studio-Installer" }
  $release = Invoke-RestMethod -Headers $headers -Uri "https://api.github.com/repos/Comfy-Org/ComfyUI/releases/latest"
  $asset = $release.assets | Where-Object { $_.name -match "windows_portable_nvidia.*\.7z$" } | Select-Object -First 1
  if (-not $asset) {
    Write-Host "최신 배포판에서 NVIDIA 포터블 압축 파일을 찾지 못했습니다." -ForegroundColor Red
    Write-Host "공식 설치 페이지: https://docs.comfy.org/installation"
    Read-Host "Enter를 눌러 종료"; exit 3
  }
  $archive = Join-Path $Tools $asset.name
  if (-not (Test-Path $archive)) {
    Write-Host "ComfyUI 다운로드 중: $($asset.name)"
    curl.exe -L --fail --retry 3 -o $archive $asset.browser_download_url
    if ($LASTEXITCODE -ne 0) { throw "ComfyUI 다운로드 실패" }
  }
  $seven = Join-Path $Tools "7zr.exe"
  if (-not (Test-Path $seven)) {
    Write-Host "압축 해제 도구 다운로드 중..."
    curl.exe -L --fail -o $seven "https://www.7-zip.org/a/7zr.exe"
    if ($LASTEXITCODE -ne 0) { throw "7-Zip 도구 다운로드 실패" }
  }
  Write-Host "ComfyUI 압축 해제 중..."
  & $seven x $archive "-o$Root" -y | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "ComfyUI 압축 해제 실패" }
  $portable = Get-ChildItem -Path $Root -Filter "python.exe" -Recurse | Where-Object { $_.FullName -match "python_embeded" } | Select-Object -First 1
}
if (-not $portable) { throw "ComfyUI 내장 Python을 찾지 못했습니다." }
$ComfyRoot = Split-Path (Split-Path $portable.FullName -Parent) -Parent
$UIRoot = Join-Path $ComfyRoot "ComfyUI"
if (-not (Test-Path $UIRoot)) { throw "ComfyUI 폴더를 찾지 못했습니다: $UIRoot" }

$models = @(
  @{ Folder="diffusion_models"; File="wan2.2_ti2v_5B_fp16.safetensors"; Url="https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_ti2v_5B_fp16.safetensors" },
  @{ Folder="vae"; File="wan2.2_vae.safetensors"; Url="https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/vae/wan2.2_vae.safetensors" },
  @{ Folder="text_encoders"; File="umt5_xxl_fp8_e4m3fn_scaled.safetensors"; Url="https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" }
)
foreach ($m in $models) {
  $dir = Join-Path $UIRoot ("models\" + $m.Folder)
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $dest = Join-Path $dir $m.File
  if (-not (Test-Path $dest) -or (Get-Item $dest).Length -lt 100MB) {
    Write-Host "모델 다운로드 중: $($m.File) (대용량 파일)"
    curl.exe -L --fail --retry 3 -o $dest $m.Url
    if ($LASTEXITCODE -ne 0) { throw "모델 다운로드 실패: $($m.File)" }
  } else { Write-Host "이미 설치됨: $($m.File)" -ForegroundColor Green }
}

$python = $portable.FullName
$main = Join-Path $UIRoot "main.py"
Write-Host "ComfyUI 서버 시작 중..." -ForegroundColor Green
Start-Process -FilePath $python -ArgumentList @("-s",$main,"--windows-standalone-build","--listen","127.0.0.1","--port","8188","--enable-cors-header",$Origin) -WorkingDirectory $ComfyRoot
$ready = $false
for ($i=0; $i -lt 60; $i++) {
  Start-Sleep -Seconds 2
  try { Invoke-RestMethod -Uri "http://127.0.0.1:8188/system_stats" -TimeoutSec 3 | Out-Null; $ready = $true; break } catch {}
}
if ($ready) {
  Write-Host "ComfyUI 연결 성공: http://127.0.0.1:8188" -ForegroundColor Green
  Start-Process $Origin
  Write-Host "사이트의 [영상 API 설정]에서 [연결 테스트]를 누르세요."
} else {
  Write-Host "서버 시작이 확인되지 않았습니다. ComfyUI 오류를 확인하세요." -ForegroundColor Red
}
Read-Host "Enter를 누르면 설치기가 종료됩니다"
