command nh $argv
set -l code $status

# Only after this machine's boot default may have changed: not for a dry run, help or a remote target.
if test $code -eq 0
    and string match -rq '^(-\S+ )*os (-\S+ )*(switch|boot)( |$)' -- "$argv"
    and not string match -rq '^(-[aknqtuvKLQRS]*[nh]|--dry$|--help$|--target-host(=|$))' -- $argv
    echo
    reboot-check
end

# Scripts and `&&` chains must see nh's result, not the verdict.
return $code
