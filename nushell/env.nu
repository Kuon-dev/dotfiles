# env.nu
#
# Installed by:
# version = "0.105.1"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.

# Specifies how environment variables are:
# - converted from a string to a value on Nushell startup (from_string)
# - converted from a value back to a string when running external commands (to_string)
# Note: The conversions happen *after* config.nu is loaded
$env.ENV_CONVERSIONS = {
    "PATH": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
    "Path": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
}

# Add Homebrew environment variables
$env.HOMEBREW_PREFIX = '/opt/homebrew'
$env.HOMEBREW_CELLAR = '/opt/homebrew/Cellar'
$env.HOMEBREW_REPOSITORY = '/opt/homebrew'
$env.HOMEBREW_SHELLENV_PREFIX = '/opt/homebrew'

# Google Cloud SDK
$env.CLOUDSDK_PYTHON = '/opt/homebrew/bin/python3'

# Add paths to PATH (only if they exist)
$env.PATH = ($env.PATH | split row (char esep) | prepend '/opt/homebrew/bin')
$env.PATH = ($env.PATH | split row (char esep) | prepend '/opt/homebrew/sbin')
$env.PATH = ($env.PATH | split row (char esep) | prepend '/opt/homebrew/share/google-cloud-sdk/bin')
$env.PATH = ($env.PATH | split row (char esep) | prepend '~/.bun/bin/bun')

# Add user-specific paths if they exist
if ($env.HOME | path join '.bun/bin' | path exists) {
    $env.PATH = ($env.PATH | split row (char esep) | prepend ($env.HOME | path join '.bun/bin'))
}
if ($env.HOME | path join '.local/bin' | path exists) {
    $env.PATH = ($env.PATH | split row (char esep) | prepend ($env.HOME | path join '.local/bin'))
}
if ('/usr/local/bin' | path exists) {
    $env.PATH = ($env.PATH | split row (char esep) | prepend '/usr/local/bin')
}

# Add Homebrew to MANPATH and INFOPATH
$env.MANPATH = ($env.MANPATH? | default "" | split row (char esep) | prepend '/opt/homebrew/share/man' | str join (char esep))
$env.INFOPATH = ($env.INFOPATH? | default "" | split row (char esep) | prepend '/opt/homebrew/share/info' | str join (char esep))

# FNM (Node Version Manager) setup
use std "path add"
if not (which fnm | is-empty) {
  ^fnm env --json | from json | load-env
  let node_path = match $nu.os-info.name {
    "windows" => $"($env.FNM_MULTISHELL_PATH)",
    _ => $"($env.FNM_MULTISHELL_PATH)/bin",
  }
  path add $node_path
}
