#!/bin/bash
#
#
if [ -z "$1" ];then
    for v in *; do
        [[ -f "$v" && -x "$v" ]] || continue
            head -c 8 "$v" | grep -E "^#!" >/dev/null && echo $v
    done
else
    if [ "$1" = "sudo" ];then
        s="$1 "
        shift
    fi
    ${s}./"$@"
fi
