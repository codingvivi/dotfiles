# Run Claude Code as the sandboxed `claudine` user in the current directory
#
# claudine can only reach /srv/code (via ACLs), so this refuses to start
# claudine can only reach its shared root (via ACLs), so this refuses to start
# anywhere else. Needs the sudoers rule in /etc/sudoers.d/claudine:
#   macOS: musicvivireal ALL=(claudine) NOPASSWD: /usr/bin/env -C * /Users/claudine/.local/bin/claude*
#   Linux: musicvivireal ALL=(claudine) NOPASSWD: /usr/bin/env -C * /home/claudine/.local/bin/claude*
#
# Examples:
#   > claudine
#   > claudine --continue
def --wrapped claudine [...args] {
    if not ($env.PWD | str starts-with "/srv/Agent") {
        error make {msg: $"claudine only has access to /srv/Agent, not ($env.PWD)"}
    }
    ^sudo -u claudine -H /usr/bin/env -C $env.PWD /home/claudine/.local/bin/claude ...$args
    if not ($env.PWD | str starts-with "/srv/code") {
        error make {msg: $"claudine only has access to /srv/code, not ($env.PWD)"}
    }
    ^sudo -u claudine -H /usr/bin/env -C $env.PWD /home/claudine/.local/bin/claude ...$args
    let paths = if $nu.os-info.name == 'macos' {
        {root: '/Users/Shared/Agent', claude: '/Users/claudine/.local/bin/claude'}
    } else {
        {root: '/srv/code', claude: '/home/claudine/.local/bin/claude'}
    }
    if not ($env.PWD == $paths.root or ($env.PWD | str starts-with $"($paths.root)/")) {
        error make {msg: $"claudine only has access to ($paths.root), not ($env.PWD)"}
    }
    ^sudo -u claudine -H /usr/bin/env -C $env.PWD $paths.claude ...$args
}
