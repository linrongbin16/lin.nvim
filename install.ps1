# Debug
# Set-PSDebug -Trace 1

$NVIM_HOME = "$env:USERPROFILE\.nvim"
$DotFilesHome = "$HOME\.dotfiles"
$DotFilesUrl = "https://github.com/linrongbin16/dotfiles"

# utils {

function Info([string]$content)
{
  Write-Host "[lin.nvim] - $content"
}

function Err([string]$content)
{
  Info "error! $content"
}

# Test if symlink
function TestReparsePoint([string]$path)
{
  $file = Get-Item $path -Force -ea SilentlyContinue
  return [bool]($file.Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Backup([string]$src)
{
  if ((TestReparsePoint $src) -or (Test-Path $src))
  {
    $now = Get-Date -Format "yyyy-MM-dd.HH-mm-ss.fffffff"
    $dest = -join ($src, ".", $now)
    Rename-Item $src $dest
    Info "backup '$src' to '$dest'"
  }
}

# utils }

function DotFilesUpstream()
{
  $url = git -C $DotFilesHome remote get-url origin 2>$null
  if (-not $url)
  {
    return ""
  }
  $url = $url.Trim()
  $url = $url -replace '^git@github\.com:', 'https://github.com/'
  $url = $url -replace '^ssh://git@github\.com/', 'https://github.com/'
  $url = $url -replace '\.git$', ''
  return $url.TrimEnd('/')
}

function BackupDotFiles()
{
  $now = Get-Date -Format "yyyyMMdd-HHmmss.fff"
  $dest = "$DotFilesHome.bak-$now"
  Info "backup '$DotFilesHome' to '$dest'"
  Move-Item -Path $DotFilesHome -Destination $dest
}

function SyncDotFiles()
{
  if (Test-Path $DotFilesHome)
  {
    if ((DotFilesUpstream) -eq $DotFilesUrl)
    {
      Info "pull latest dotfiles from '$DotFilesUrl'"
      git -C $DotFilesHome pull --ff-only
      if ($LASTEXITCODE -ne 0)
      {
        Err "failed to pull dotfiles"
        exit 1
      }
    }
    else
    {
      BackupDotFiles
    }
  }
  if (-not (Test-Path $DotFilesHome))
  {
    Info "clone dotfiles from '$DotFilesUrl'"
    git clone $DotFilesUrl $DotFilesHome
    if ($LASTEXITCODE -ne 0)
    {
      Err "failed to clone dotfiles"
      exit 1
    }
  }
}

function InstallDotFiles()
{
  SyncDotFiles
  Info "install dotfiles"
  Push-Location $DotFilesHome
  try
  {
    & ./install.ps1
  }
  finally
  {
    Pop-Location
  }
  Set-Location $NVIM_HOME
}

function NvimConfig()
{
  Info "install $env:LOCALAPPDATA\nvim\init.lua for neovim on windows"
  Backup $env:LOCALAPPDATA\nvim
  cmd /c mklink $env:LOCALAPPDATA\nvim $NVIM_HOME /D

  # conform.nvim
  $ConformHome = "$NVIM_HOME\lua\configs\stevearc\conform-nvim"
  $ConformFormattersByFt = "$ConformHome\formatters_by_ft.lua"
  if (-not(TestReparsePoint $ConformFormattersByFt) -and -not(Test-Path $ConformFormattersByFt))
  {
    Copy-Item -Path "$ConformHome\formatters_by_ft_sample.lua" -Destination "$ConformFormattersByFt"
  }
}

function Main()
{
  InstallDotFiles
  NvimConfig
}

Main
