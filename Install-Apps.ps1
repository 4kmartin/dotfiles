
function Check-AdminStatus ($UserName) {
    $admnins = Get-LocalGroupMember -Group "Administrators"
    if ($admins.Name -contains "$env:COMPUTERNAME\$UserName" -or $admins.Name -contains "corpwpc\$UserName") {
        return $true
    } else {
        return $false
    }
}

function Make-Admin {
    net localgroup administrators "$env:USERDOMAIN\$env:USERNAME"
}

function Enable-Sudo {
    sudo config --enable normal
}

function Get-CpuArchitechture {
    return "x86_64"
}

function Update-Path ( $newpath ) {
    $old = [Environment]::GetEnvironmentVariable("Path", "User")
    $new = "$old;$newpath"
    [Environment]::SetEnvironmentVariable("Path", $new, "User")
}

function Install-CppBuildTools {
    winget install --id Microsoft.VisualStudio.2022.Community --source winget --force --override "--add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.VC.Tools.ARM64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621 --addProductLang En-us --quiet --wait" --silent --accept-package-agreements --accept-source-agreements
    winget install --id Microsoft.WindowsSDK --silent --accept-package-agreements --accept-source-agreements
    winget install --id Kitware.Cmake --silent --accept-package-agreements --accept-source-agreements
}

function Install-Rust {
    Invoke-WebRequest -Uri "https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc/rustup-init.exe" -OutFile "rustup-init.exe"
    Install-CppBuildTools
    & ".\rustup-init.exe"
}

function Install-Git {
    winget install --id Git.Git --silent --accept-package-agreements --accept-source-agreements
}

function Install-Alacritty {
    winget install --id Alacritty.Alacritty --silent --accept-package-agreements --accept-source-agreements
}

function Install-Scoop {
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
}

function Install-LLVM {
    winget install --id LLVM.LLVM --silent --accept-package-agreements --accept-source-agreements
    Update-Path "C:\Program Files\LLVM\bin"
}

function Install-7zip {
    winget install --id 7Zip.7Zip --silent --accept-package-agreements --accept-source-agreements
}

function Install-Nushell {
    winget install --id Nushell.Nushell --silent --accept-package-agreements --accept-source-agreements
}

function Install-Logitech {
    winget install --id Logitech.OptionsPlus --silent --accept-package-agreements --accept-source-agreements
}

function Install-Flameshot {
    winget install --id Flameshot.Flameshot --silent --accept-package-agreements --accept-source-agreements
}

function Install-Nmap {
    winget install --silent --accept-package-agreements --accept-source-agreements
}

function Install-Wireshark {
    winget install --id WiresharkFoundation.Wireshark --silent --accept-package-agreements --accept-source-agreements
}

function Install-MarkdownLsp {
    winget install --id FelixZeller.markdown-oxide --silent --accept-package-agreements --accept-source-agreements
}

function Install-Ffmpeg {
    winget install --id Gyan.FFmpeg --silent --accept-package-agreements --accept-source-agreements
}

function Install-Helix {
    winget install --id Helix.Helix --silent --accept-package-agreements --accept-source-agreements
}

function Install-SysinternalsSuite {
    winget install --id Microsoft.Sysinternals.Suite --silent --accept-package-agreements --accept-source-agreements
}

function Install-Yara {
    winget install --id VirusTotal.Yara --silent --accept-package-agreements --accept-source-agreements
}

function Install-Zoxide {
    winget install --id ajeetdsouza.zoxide --silent --accept-package-agreements --accept-source-agreements
}

function Install-Obsidian {
    winget install --id Obsidian.Obsidian --silent --accept-package-agreements --accept-source-agreements
}

function Install-Bat {
    winget install --silent --accept-package-agreements --accept-source-agreements --id sharkdp.bat
}

function Install-Ytdl {
    winget install --silent --accept-package-agreements --accept-source-agreements --id yt-dlp.FFmpeg
    winget install --silent --accept-package-agreements --accept-source-agreements --id yt-dlp.yt-dlp
}

function Install-NerdFonts {
    winget install --silent --accept-package-agreements --accept-source-agreements --id DEVCOM.JetBrainsMonoNerdFont
}

function install-Clink {
    winget install --id chrisant996.Clink -e
}

function Install-PowerToys {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Microsoft.PowerToys
}

function Install-Protobuff {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Goggle.Protobuf
}

function Install-Python {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Python.Python.3.14
}

function Install-NuLsp {
    cargo install nu-lsp
}

function Install-gSudo {
    winget install --silent --accept-package-agreements --accept-source-agreements --id gerardog.gsudo
}

function Install-Powershell7 {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Microsoft.Powershell --source winget
}

function Install-Starship {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Starship.Starship 
}

function Install-Termusic {
    cargo install termusic termusic-server
}

function Install-VirtualBox {
    winget install --silent --accept-package-agreements --accept-source-agreements --id Oracle.VirtualBox
}

function Install-TomlLsp {
    cargo install taplo-cli --locked
}

function Install-YamlLsp {
    cargo install rlsp-yaml
}


function Setup-ProgramingStack {
    Install-Git
    Install-CppBuildTools
    Install-Rust
    Install-Python
}

function Setup-Terminal {
    Installl-Alacritty
    Install-Bat
    Install-NuShell
    Install-NerdFonts
    Install-Zoxide
    Install-Powershell7
    Install-Starship
}

function Setup-Ide {
    Install-Helix
    Install-LLVM
    Install-NuLsp
    Install-Protobuff
    Install-Yara
    Install-MarkdownLsp
    install-TomlLsp
    Install-YamlLsp
}

function Setup-OtherTools {
    Install-7Zip
    Install-Powertoys
    install-SysinternalsSuite
    Install-Obsidian
    Install-ytdl
    Install-Ffmpeg
    Install-gSudo
    install-Termusic
    Install-VirtualBox
    Install-Wireshark
    Install-Nmap
}

function Install-All {
    Setup-OtherTools
    Setup-ProgrammingStack
    Setup-Terminal
    Setup-Ide
}
