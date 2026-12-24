# zj: reattach/resurrect the last zellij session, continuing nvim + claude panes.
#   zj          -> attach the most recent running session, else resurrect the most recent exited one
#   zj <name>   -> attach/resurrect <name>, creating it if it doesn't exist
# Resurrected panes run immediately (no "press ENTER"); `vi` panes restore their nvim
# session (nvim/lua/core/session.lua) and claude panes get --continue.

def zj-session-dir [] {
  let version = (^zellij --version | split row ' ' | last)
  $env.HOME | path join "Library/Caches/org.Zellij-Contributors.Zellij" $version "session_info"
}

def zj-sessions [] {
  let dir = (zj-session-dir)
  let res = (do -i { ^zellij list-sessions --no-formatting } | complete)
  if $res.exit_code != 0 { return [] }
  $res.stdout | lines | parse -r '^(?<name>.+?) \[Created' | each {|s|
    let layout = ($dir | path join $s.name "session-layout.kdl")
    let line = ($res.stdout | lines | where ($it | str starts-with $"($s.name) [") | first)
    {
      name: $s.name
      exited: ($line =~ 'EXITED')
      layout: $layout
      modified: (if ($layout | path exists) { ls $layout | get modified.0 } else { 0 | into datetime })
    }
  }
}

def zj-claude-has-history [dir: string] {
  let proj = ($env.HOME | path join ".claude/projects" ($dir | str replace -ar '[^A-Za-z0-9]' '-'))
  (glob $"($proj)/*.jsonl" | length) > 0
}

# rewrite one pane's `args` line; nvim cmdlines come back split on spaces
# ("let" "g:claudecode_autostart" "=" "1"), so rebuild them whole
def zj-fix-args [mode: string, dir: string, line: string] {
  let indent = ($line | parse -r '^(?<i>\s*)' | get i.0)
  if $mode == "nvim" {
    if $line =~ 'claudecode_autostart' {
      $"($indent)args \"--cmd\" \"let g:claudecode_autostart = 1\" \"--cmd\" \"let g:zellij_resurrect = 1\""
    } else { $line }
  } else {
    let tokens = ($line | parse -r '"(?<t>[^"]*)"' | get t)
    let resuming = ($tokens | any {|t| $t in ["--continue" "-c" "--resume" "-r"] })
    if $resuming or not (zj-claude-has-history $dir) { $line } else { $"($line) \"--continue\"" }
  }
}

def zj-fix-layout [file: string] {
  let lines = (open --raw $file | lines)
  let top_cwd = ($lines | where $it =~ '^\s*cwd "' | first | parse -r 'cwd "(?<c>[^"]*)"' | get c.0)
  mut out = []
  mut mode = ""
  mut dir = ""
  mut seen = false
  for line in $lines {
    let pane = ($line | parse -r 'pane command="(?<cmd>[^"]*)"')
    if ($pane | is-not-empty) {
      let base = ($pane.cmd.0 | path basename)
      $mode = (if $base in ["nvim" "claude"] { $base } else { "" })
      $seen = false
      let c = ($line | parse -r ' cwd="(?<c>[^"]*)"')
      $dir = (if ($c | is-empty) { $top_cwd } else if ($c.c.0 | str starts-with '/') { $c.c.0 } else { $top_cwd | path join $c.c.0 })
      $out = ($out | append $line)
      continue
    }
    if $mode != "" and $line =~ '^\s*args ' {
      $seen = true
      $out = ($out | append (zj-fix-args $mode $dir $line))
      continue
    }
    if $mode != "" and $line =~ '^\s*\}' {
      if $mode == "claude" and not $seen and (zj-claude-has-history $dir) {
        let indent = ($line | parse -r '^(?<i>\s*)' | get i.0)
        $out = ($out | append $"($indent)    args \"--continue\"")
      }
      $mode = ""
    }
    $out = ($out | append $line)
  }
  cp $file $"($file).bak"
  $out | str join "\n" | $"($in)\n" | save -f $file
}

def zj [name?: string] {
  if ($env.ZELLIJ? | is-not-empty) { print "already inside zellij"; return }
  # a zellij server launched from inside Claude Code would hand its session markers to
  # every pane, and child claudes then refuse to save transcripts; scoped to this def
  hide-env --ignore-errors ...($env | columns | where ($it starts-with "CLAUDE"))
  let sessions = (zj-sessions)
  let target = if $name != null {
    $sessions | where name == $name
  } else {
    let running = ($sessions | where not exited)
    (if ($running | is-not-empty) { $running } else { $sessions }) | sort-by modified | last 1
  }
  if ($target | is-empty) {
    if $name == null { ^zellij } else { ^zellij attach --create $name }
    return
  }
  let t = ($target | first)
  if $t.exited {
    if ($t.layout | path exists) { zj-fix-layout $t.layout }
    ^zellij attach --force-run-commands $t.name
  } else {
    ^zellij attach $t.name
  }
}
