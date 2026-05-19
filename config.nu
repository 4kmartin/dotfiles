# config.nu
#
# Installed by:
# version = "0.107.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

$env.config.buffer_editor = "hx"
$env.config.show_banner = false
$env.TRANSIENT_PROMPT_COMMAND = "❯"
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
$env.STARSHIP_CONFIG = ($env.APPDATA | path join 'starship/starship.toml')


## Helper functions

def "config alacritty" [] {
  let editor = $env.config.buffer_editor;
  nu -c $"($editor) ($env.APPDATA)\\alacritty\\alacritty.toml"
}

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
  certutil -hashfile $file
}

source ~\AppData\Roaming\zoxide.nu
