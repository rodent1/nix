# Exit status: 0 no reboot needed, 1 reboot recommended, 2 reboot required, 3 check failed.
set -l booted /run/booted-system
set -l active /run/current-system
# What the next boot starts. Same as $active after `nh os switch`, but not after `nh os boot` or `nh os test`.
set -l next /nix/var/nix/profiles/system

for system in $booted $active $next
    if not test -e $system
        echo "reboot-check: $system does not exist" >&2
        return 3
    end
end

# Required: the running system is inconsistent until it reboots.
set -l required
# Recommended: the running system works, but part of $next only takes effect at boot.
set -l recommended

set -l kernels
set -l drivers
for system in $booted $next
    set -l modules $system/kernel-modules/lib/modules/*
    set -l kernel (path basename $modules)
    set -l driver
    if set -q kernel[1]
        set driver (modinfo -b $system/kernel-modules -k $kernel[1] -F version nvidia 2>/dev/null)
    end
    set -a kernels "$kernel"
    set -a drivers "$driver"
end

# The NVIDIA libraries refuse to talk to a kernel module of another version. A switch replaces the
# libraries right away, but the loaded module stays until reboot.
set -l libraries /run/opengl-driver/lib/libnvidia-ml.so.*
set -l userspace (string match -rg '\.so\.(\d+\.[\d.]+)$' -- $libraries)
set -l loaded
if test -r /sys/module/nvidia/version
    read loaded </sys/module/nvidia/version
else if set -q userspace[1]
    # Not loaded yet, so modprobe would take it from the booted system.
    set loaded $drivers[1]
end
if test "$userspace" != "$loaded"
    set -l module (test -n "$loaded"; and echo $loaded; or echo none)
    set -l library (test -n "$userspace"; and echo $userspace; or echo none)
    set -a required "NVIDIA mismatch: kernel module $module, userspace $library"
end

# NixOS lists components here that must not change under a running system.
if not cmp -s $booted/switch-inhibitors $active/switch-inhibitors
    set -a required "switch inhibitors changed (forced switch?)"
end

for component in kernel kernel-modules initrd firmware systemd
    # `-e` prints nothing for components that a host lacks, such as the kernel on WSL.
    set -l old (readlink -e $booted/$component)
    set -l new (readlink -e $next/$component)
    test "$old" = "$new"; and continue

    set -l detail
    switch $component
        case kernel
            test "$kernels[1]" != "$kernels[2]"; and set detail "$kernels[1] → $kernels[2]"
        case kernel-modules
            test "$drivers[1]" != "$drivers[2]"; and set detail "NVIDIA $drivers[1] → $drivers[2]"
        case systemd
            set -l versions (string replace -r '^.*-systemd-' '' -- $old $new)
            test "$versions[1]" != "$versions[2]"; and set detail "$versions[1] → $versions[2]"
    end
    test -n "$detail"; or set detail rebuilt
    set -a recommended "$component: $detail"
end

if not cmp -s $booted/kernel-params $next/kernel-params
    set -a recommended "kernel-params: changed"
end

set -l color
set -l normal
if isatty stdout
    set normal (set_color normal)
    if set -q required[1]
        set color (set_color --bold red)
    else if set -q recommended[1]
        set color (set_color --bold yellow)
    else
        set color (set_color --bold green)
    end
end

set -l code 0
if set -q required[1]
    string join '' -- $color "Reboot REQUIRED" $normal
    set code 2
else if set -q recommended[1]
    string join '' -- $color "Reboot recommended" $normal
    set code 1
else
    string join '' -- $color "No reboot needed" $normal
end

for reason in $required $recommended
    echo "  • $reason"
end

if test (readlink -e $active) != (readlink -e $next)
    set -l generation (string match -rg 'system-(\d+)-link' -- (readlink $next))
    echo "  The active system is not the boot default: a reboot starts generation $generation."
end

return $code
