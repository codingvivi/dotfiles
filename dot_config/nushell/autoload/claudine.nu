# Run Claude Code as the sandboxed `claudine` user in the current directory
#
# claudine can only reach /srv/Agent (via ACLs), so this refuses to start
# anywhere else. Needs the sudoers rule in /etc/sudoers.d/claudine:
#   musicvivireal ALL=(claudine) NOPASSWD: /usr/bin/env -C * /home/claudine/.local/bin/claude*
#
# Examples:
#   > claudine
#   > claudine --continue
def --wrapped claudine [...args] {
    if not ($env.PWD | str starts-with "/srv/Agent") {
        error make {msg: $"claudine only has access to /srv/Agent, not ($env.PWD)"}
    }
    ^sudo -u claudine -H /usr/bin/env -C $env.PWD /home/claudine/.local/bin/claude ...$args
}
