# config.nu
#
# Installed by:
# version = "0.111.0"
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

# $env.config.edit_mode = 'helix' # helix mode for shell Reedline editor

$env.config.history.file_format = "sqlite"
$env.config.history.isolation = true

alias fg = job unfreeze

# Integrations setup
mkdir ($nu.data-dir | path join "vendor/autoload")

zoxide init nushell | save -f ($nu.data-dir | path join "vendor/autoload/zoxide.nu")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

const NU_PLUGIN_DIRS = [
    ($nu.current-exe | path expand | path dirname)
    ...$NU_PLUGIN_DIRS
]
