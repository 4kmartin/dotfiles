$env.config.buffer_editor = "hx"
$env.config.show_banner = false
$env.TRANSIENT_PROMPT_COMMAND = "❯"

mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

use std/util "path add"
path add ($env.CARGO_HOME | path join "bin")

# Windows Specific configuration and functions
if ($nu.os-info.name == "windows") {
  $env.STARSHIP_CONFIG = ($env.APPDATA | path join 'starship/starship.toml')

  def "from systemtime" []: int -> datetime {
    let start = '1970-01-01T00:00:00Z' | into datetime; 
    let seconds = ($in / 10_000_000 ) - 11_644_473_600 | into duration --unit sec;

    return ($start + $seconds ) 
  }

  def get-aduser [
    --identity: string
    --filter: string
    --properties: string
  ]: nothing -> record {
    mut command = "get-aduser -credential (get-credential) -server mas-addc-001.corp.walsworth.com";
    if ($identity != null ) and ($filter != null) {
      error make {
        msg: "cannot use --identity and --filter together."
      }
    }
    if ($identity == null) and ($filter == null) {
      error make {
        msg: "must specify either --identity or --filter"
      }
    } 
    if $identity != null {
      $command += $" -identity ($identity)"
    }
    if $filter != null {
      $command += $" -filter ($filter)"
    }
    if $properties != null {
      $command += $" -properties ($properties)"
    }

    $command += " | convertto-json"

    mut out = powershell -c $command | from json 

    if ($out | has pwdLastSet) {
      let pwdLastSet = $out | get pwdLastSet | from systemtime 
      $out = $out |update pwdLastSet {$pwdLastSet}
    }

    if ($out | has accountExpires ) {
      let accountExpires = $out | get accountExpires | from systemtime
      $out = $out | update accountExpires { $accountExpires }
    }

    if ($out | has lastLogon ) {
      let lastLogon = $out | get lastLogon | from systemtime
      $out = $out | update lastLogon { $lastLogon }
    }

    if ($out | has lastLogonTimestamp) {
      let LastLogonTimestamp = $out | get lastLogonTimestamp | from systemtime
      $out = $out | update lastLogonTimestamp {$LastLogonTimestamp}
    }
    if ($out | has badPasswordTime) {
      let badPasswordTime = $out | get badPasswordTime | from systemtime 
      $out = $out | update badPasswordTime {$badPasswordTime}
    }

    return $out
  }

  def powershell [-c: string ] {
    if $c {
      pwsh -c $c
    } else {
      pwsh
    }

   }
} else if ( $nu.os-info.name == "linux") {
  def cls [] {
    clear
  }

  # run system updates
  def update [] {
    sudo apt update; sudo apt upgrade -y; sudo apt autoremove -y
    sudo snap refresh
    sudo flatpak update -y
    rustup update
  }

  def llama [] {
    docker exec -it ollama ollama run llama3
  }

  # Configure Wezterm
  def "config wezterm" [] {
    let config_path = "~/.config/wezterm/wezterm.lua"
    nu -c $"($env.config.buffer_editor) ($config_path)"
  }

  # Config helix editor
  def "config hx" [] {
    let config_path = "~/.config/helix/config.toml"
    nu -c $"($env.config.buffer_editor) ($config_path)"
  }

}

## Helper functions

def "config alacritty" [] {
  let editor = $env.config.buffer_editor;
  mut config_path = ""
  if ($nu.os-info.name == "windows") {
    $config_path = $"($env.APPDATA)\\alacritty\\alacritty.toml"
  } else if ($nu.os-info.name == "linux") {
    $config_path = "~/.config/alacritty/alacritty.toml"
  }
  nu -c $"($editor) ($config_path)"
}

def has [ field: string ]: record -> bool {
  $in | columns  | any { |c| $c == $field }
}

def begining [ substring : string]: string -> bool {
  let len = ( $substring | str length ) - 1;
  let beg =  $in | split chars | slice 0..($len);
  return ($substring == $beg)
}

# return a sha256 of a given file
def "hash file" [file_path?: string]: string -> string {
  mut file = ""
  if $file_path != null {
    $file = $file_path
  } else if $in != null {
    $file = $in
  } else {
    echo "please specify the file path"
    exit 1
  }
  if ( $nu.os-info.name == "windows") {
  certutil -hashfile $file
  } else if ($nu.os-info.name == "linux") {
    sha256sum $file
  } else {
    echo "this command is not yet implemented for this OS"
  }
}


source ~\AppData\Roaming\zoxide.nu
