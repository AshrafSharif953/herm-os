# Self-healing

`herm-os-heal` is the whole subsystem: one pass that checks four things it can actually
see and fixes the three it can fix safely. `herm-os-heal.service` runs it, and
`herm-os-heal.timer` runs that every five minutes and three minutes after boot.

What it fixes: a dead HERM AI server while a desktop session is up (restarts it as the
live user), units stuck in the failed state (clears the state), and a root filesystem at
95% or more (drops apt and temporary caches).

What it only reports: a missing application tree, and anything else it does not know how
to repair. It never reinstalls, never touches user files and never runs an unattended
`apt` upgrade.

Every pass appends one line per check to `/var/log/herm-os/heal.log`, and the last result
is `/var/lib/herm-os/heal-status.json`, which the security centre reads.
