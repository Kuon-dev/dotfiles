# config.nu
#
# Installed by:
# version = "0.105.1"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# This file is loaded after env.nu and before login.nu
#
# You can open this file in your default editor using:
# config nu
#
# See `help config nu` for more options
#
# You can remove these comments if you want or leave
# them for future reference.

# Catppuccin Mocha theme for Nushell
let catppuccin_mocha = {
    # color for nushell primitives
    separator: "#cdd6f4"  # text
    leading_trailing_space_bg: { attr: n } # no fg, no bg, attr none effectively turns this off
    header: "#a6e3a1"  # green
    empty: "#89b4fa"  # blue
    bool: "#89b4fa"  # blue
    int: "#fab387"  # peach
    filesize: "#89dceb"  # sky
    duration: "#f38ba8"  # pink
    date: "#cba6f7"  # mauve
    range: "#f9e2af"  # yellow
    float: "#fab387"  # peach
    string: "#a6e3a1"  # green
    nothing: "#f5e0dc"  # rosewater
    binary: "#f5e0dc"  # rosewater
    cell-path: "#f5e0dc"  # rosewater
    row_index: "#a6e3a1"  # green
    record: "#cdd6f4"  # text
    list: "#cdd6f4"  # text
    block: "#cdd6f4"  # text
    hints: "#6c7086"  # overlay1
    search_result: { bg: "#f38ba8" fg: "#1e1e2e" }  # pink bg, base fg
    shape_and: "#cba6f7"  # mauve
    shape_binary: "#cba6f7"  # mauve
    shape_block: "#89b4fa"  # blue
    shape_bool: "#89b4fa"  # blue
    shape_closure: "#a6e3a1"  # green
    shape_custom: "#a6e3a1"  # green
    shape_datetime: "#89dceb"  # sky
    shape_directory: "#89b4fa"  # blue
    shape_external: "#89b4fa"  # blue
    shape_externalarg: "#a6e3a1"  # green
    shape_external_resolved: "#f9e2af"  # yellow
    shape_filepath: "#89dceb"  # sky
    shape_flag: "#89b4fa"  # blue
    shape_float: "#fab387"  # peach
    shape_garbage: { fg: "#cdd6f4" bg: "#f38ba8" attr: b}  # text fg, pink bg
    shape_globpattern: "#89dceb"  # sky
    shape_int: "#fab387"  # peach
    shape_internalcall: "#89dceb"  # sky
    shape_keyword: "#cba6f7"  # mauve
    shape_list: "#89dceb"  # sky
    shape_literal: "#89b4fa"  # blue
    shape_match_pattern: "#a6e3a1"  # green
    shape_matching_brackets: { attr: u }
    shape_nothing: "#f38ba8"  # pink
    shape_operator: "#f9e2af"  # yellow
    shape_or: "#cba6f7"  # mauve
    shape_pipe: "#cba6f7"  # mauve
    shape_range: "#f9e2af"  # yellow
    shape_record: "#89dceb"  # sky
    shape_redirection: "#cba6f7"  # mauve
    shape_signature: "#a6e3a1"  # green
    shape_string: "#a6e3a1"  # green
    shape_string_interpolation: "#89dceb"  # sky
    shape_table: "#89b4fa"  # blue
    shape_variable: "#cba6f7"  # mauve
    shape_vardecl: "#cba6f7"  # mauve
}

# Apply Catppuccin Mocha theme
$env.config = {
    color_config: $catppuccin_mocha
}

# Default aliases
alias ll = ls -l
alias vi = nvim --cmd "let g:claudecode_autostart = 1"
alias g = git

# Git commands 
def gs [] { git status }
def gaa [] { git add . }
def lg [] { lazygit }

# Tool integrations, from the same folder as this file
const nu_dir = ($nu.config-path | path dirname)
source ($nu_dir | path join zoxide.nu)
source ($nu_dir | path join atuin.nu)
source ($nu_dir | path join zellij-resurrect.nu) # `zj`: resume last zellij session
use ~/.cache/starship/init.nu

# FZF file lookup and open in nvim
def create_lf_command [] {
    let preview_cmd = "bat --theme='Catppuccin Mocha' --color=always --style=header,grid --line-range :400 {}"
    
    let files = (run-external "rg" 
                    "--files" 
                    "--hidden" 
                    "--follow"
                    "--no-ignore"
                    "--glob" "!.git"
                    "--glob" "!node_modules"
                    "--glob" "!dist"
                    "--glob" "!build")
    
    let fzf_args = [
        "--preview", $preview_cmd,
        "--bind", "ctrl-/:toggle-preview",
        "--preview-window", "right:60%:wrap"
    ]
    
    let selected_file = (echo $files | run-external "fzf" ...$fzf_args | str trim)
    if ($selected_file | is-empty) {
        return
    }
    run-external "nvim" $selected_file
}

alias lf = create_lf_command

# Detect package json and then run npm / pnpm 
def detect_package_manager [] {
    if (ls | where name == "pnpm-lock.yaml" | is-empty) == false {
        "pnpm"
    } else if (ls | where name == "package-lock.json" | is-empty) == false {
        "npm"
    } else if (ls | where name == "package.json" | is-empty) == false {
        "npm"  # Default to npm if only package.json is found
    } else {
        null
    }
}

def run_command [cmd: string, args: string] {
    let package_manager = (detect_package_manager)
    
    if $package_manager == null {
        error make {msg: "No package.json found. Are you in the correct directory?"}
    }
    
    let full_command = $"($package_manager) ($cmd) ($args)"
    print $"Running: ($full_command)"
    nu -c $full_command
}

def nrd [] { run_command "run" "dev" }
def nrs [] { run_command "run" "start" }
def ni [args = ""] { run_command "install" $args }

# Servers, VPNs and tokens live outside this repo. Skipped if the file isn't there.
const private = ("~/.dotfiles-private/nushell.nu" | path expand)
const private_or_null = if ($private | path exists) { $private } else { null }
source $private_or_null
