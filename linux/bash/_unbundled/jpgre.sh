#!/bin/bash
#
SH_IM=
[[ -n $(command -v magick) ]] && SH_IM="magick"	#IM7
[[ -n $(command -v convert) && -z $SH_IM ]] && SH_IM="convert"	#IM6
SH_SPIN="/-\|"
SH_JPGRE="40"

r="${SH_JPGRE}"
[[ -n "$1" ]] && r="${1}"

readarray -d "" -t arr < <(find . -maxdepth 1 -type f -name "*.jpg" ! -name "*_re*" -printf "%f\0" | sort -z)
x=1
lc=${#arr[@]}
if [[ $lc -gt 0 ]]; then
	for i in "${arr[@]}"; do
		echo -ne "\r${SH_SPIN:(x-1)%${#SH_SPIN}:1} ${x} / $(( x *100 / lc )) %"
		x=$((x+1))
		$SH_IM "$i" -resize "${r}%" -sharpen 0x1 -quality 95 "${i%.*}_re${r}.jpg"
	done
fi

echo -ne "\r \n"
