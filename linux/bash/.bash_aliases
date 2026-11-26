### v. 20261126
#
#
#	VARIABLES (settings)
#
export SH_MSX="$HOME/Music"
export SH_JPGRE="40"
export SH_MSXPLAYER="mocp"	#tizonia|mocp
export TIME_STYLE="+%Y.%m.%d %H:%M"
SH_IM=
[[ -n $(command -v magick) ]] && SH_IM="magick"	#IM7
[[ -n $(command -v convert) && -z $SH_IM ]] && SH_IM="convert"	#IM6
export SH_IM
#
_fn_bitrate(){
	local in=${1//[^0-9]/}
	in=${in:-0}
	#
	# LAME Bitrate / CBR Encoding
	# b = 8, 16, 24, 32, 40, 48, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320
	# x = 0,  1,  2,  3,  4,  5,  6,  7,  8,   9,  10,  11,  12,  13,  14,  15
	# i = 1,  2,  3,  4,  5,  6,  1,  2,  3,   4,   5,   1,   2,   3,   4,   1
	# m = 8 .................... 16  .................. 32 ................ 64
	# d = 0 .................... 48 .................. 128 ............... 256
	local x=0		# counter
	local i=1		# increment
	local m=8		# multiply at stage
	local d=0		# stage value
	#
	local b=8		# bitrate
	if [[ $in -gt 8 ]];then
		while [[ $b -lt $in && $x -lt 16 ]];do
			if [[ $x -eq 6 || $x -eq 11 || $x -eq 15 ]];then
				m=$(( m *2 ))
				i=1
				d=$b
			fi
			b=$(( d + m * i ))
			i=$(( i +1 ))
			x=$(( x +1 ))
		done
	fi
	echo "${b}k"
}
_fn_usbcheck(){ lsblk /dev/$1 -n -d -o TYPE,SUBSYSTEMS|awk '{if ($1=="disk" && match($2,"usb") ){print "Y"}}'; }
_fn_ismounted(){ grep -q "^/dev/${1}" /proc/mounts && echo "Y"; }
_fn_waitany(){ read -n 1 -p "Any key to continue..?"; }
#
#	ALIASES
#
#   common
#
alias sudo='sudo '
if [[ -n $(command -v exa) ]];then
	alias l='exa -F'
	alias l.='exa -dF .*'
	alias ll='exa -lFh'
	alias la='exa -alFh'
else
	alias l='ls -CF'
	alias l.='ls -dF .*'
	alias ll='ls -lFh'
	alias la='ls -alFh'
fi
if [[ -n $(command -v safe-rm) ]]; then
	alias rm='safe-rm'
else
	alias rm='rm -I'
fi
[[ -n $(command -v netstat) ]] && alias ip='ip -c'
alias dff='df -h | grep -P "^(File|\/dev\/)" --color=never'
alias dus='du -h --max-depth=1 --exclude="lost+found"'
[[ -n $(command -v rsync) ]] && alias cp='rsync -rav --progress'
alias hist='_fn_hist(){ grep -E --color=auto "$1" "$HOME/.bash_history"; }; _fn_hist'
#
#	apt & update
#
alias i='sudo apt -y install'
alias ii='sudo dpkg -i'
alias ix='sudo apt --fix-broken install'
alias I='sudo apt -y reinstall'
alias S='apt show'
alias s='apt list 2>/dev/null | grep -E'
alias r='sudo apt -y remove'
alias U='sudo echo -n "#";sudo apt update >/dev/null 2>&1;echo -ne "\r";apt upgrade -s 2>/dev/null | grep -E "^Inst "|awk '"'"'{print $2" .. "$3" to "$4")"}'"'"';'
alias u='_fn_aptu(){ local s="sudo " u d x tag t; ${s}apt update; u=$(apt upgrade -s 2>/dev/null |grep -iP "remov[ei]"|grep -oP "\d+"|xargs|awk '"'"'{t=$1+$2}END{print t}'"'"'); if [[ $u -gt 0 ]];then if [[ -n $(command -v timeshift) ]];then if (( $(${s}timeshift --list|grep "Status"|grep -c "OK") > 0));then d=$(date '"'"'+%Y-%m-%d'"'"'); x=0; tag=" --tags D"; while read t; do [[ "${t}" == "D" ]] && tag=""; x=$((x+1)); done < <(${s}timeshift --list|awk -v f="${d}" '"'"'$0~f{print $4}'"'"'); [[ $x -le 1 ]] && ${s}timeshift --create --comments "before update ${x}"${tag};fi;fi; ${s}apt upgrade -y; ${s}apt autoremove -y; dpkg -l | grep "^rc" | awk '"'"'{print $2}'"'"' | xargs -r ${s}dpkg --purge; fi;}; _fn_aptu'
#
#	video
#
if [[ -n $(command -v ffmpeg) ]];then
alias ffavi='_fn_ffa(){ [[ -e "./${1}" ]] && ffmpeg -i "./${1}" -map 0 -pix_fmt yuv420p -c:v libx264 -crf 21 -c:a libmp3lame -b:a 128k "./${1%.*}_h264.mkv";};_fn_ffa'
alias ffmp3='_fn_ffmp3(){ [[ -e "./${1}" ]] && ffmpeg -i "./${1}" -c:a libmp3lame -b:a $bt -map a "./${1%.*}.mp3";}; _fn_ffmp3ch(){ local bt="192k" li i; if [[ ! -e "$1" && "$1" =~ ^[0-9]+k?$ ]]; then bt=$(_fn_bitrate "$1"); shift; fi; [[ $# -gt 0 ]] && li=("$@") || li=(*.mp4); for i in "${li[@]}"; do [[ -e "$i" ]] || continue; _fn_ffmp3 "$i"; done;}; _fn_ffmp3ch'
fi
#
#	gfx
#
if [[ -n $SH_IM ]];then
alias psd2jpg='_fn_psd2jpg(){ local i; echo -n " "; for i in *.psd ; do [[ -e "$i" ]] || continue; echo -ne "#"; $SH_IM "$i[0]" -background white -flatten -quality 97 "${i%.*}.jpg" ; done ; echo -ne "\r\n";}; _fn_psd2jpg'
alias jpgre='_fn_re(){ local r arr x lc i; r="${SH_JPGRE}"; [[ -n "$1" ]] && r="${1}"; readarray -d "" -t arr < <(find . -maxdepth 1 -type f -name "*.jpg" ! -name "*_re*" -printf "%f\0" | sort -z); x=1; lc=${#arr[@]}; if [[ $lc -gt 0 ]]; then for i in "${arr[@]}"; do echo -ne "\r${x} / $(( x *100 / lc )) %";x=$((x+1)); $SH_IM "$i" -resize "${r}%" -sharpen 0x1 -quality 95 "${i%.*}_re${r}.jpg"; done; echo -ne "\r\n"; fi; };_fn_re'
alias gfx2jpg='_fn_jpg2(){ local i; if [[ $# -gt 0 ]]; then for i in "$@"; do [[ -e "$i" ]] || continue; echo -ne "#"; $SH_IM "$i" -background white -flatten -quality 100 "${i%.*}.jpg"; done; echo -ne "\r\n"; fi; }; _fn_jpg2'
fi
[[ -n $(command -v pdfseparate) ]] && alias pdf2pdf='_fn_pdfs(){ [[ -e "./${1}" ]] && pdfseparate "${1}" "${1/.pdf/_%04d.pdf}";};_fn_pdfs'
[[ -n $(command -v soffice) ]] && alias doc2pdf='_fn_soffice(){ local v; v=$(soffice --version | grep -oP "\d\.\d\.\d\.\d" | tr -d ".");[[ $v -ge 5262 ]] && [[ -e "${1}" ]] && soffice --headless --convert-to pdf "${1}" --outdir .;};_fn_soffice'
[[ -n $(command -v gs) ]] && alias pdfnopass='_fn_pdfnp(){ [[ -e "${1}" ]] && [[ -n "${2}" ]] && gs -dNOPAUSE -dBATCH -q -sDEVICE=pdfwrite -sPDFPassword="${2}" -sOutputFile="${1%.*}_np.pdf" -f "${1}";};_fn_pdfnp'
#
#	msx
#
case $SH_MSXPLAYER in
tizonia)
	#
	#	TIZONIA
	#
	if [[ -n $(command -v $SH_MSXPLAYER) ]];then
	alias m='_fn_msx(){ if [[ -z "$1" ]] || [[ "$1" = "--" ]];then [[ -d "$SH_MSX/$2" ]] && ls -1 "$SH_MSX/$2"; else [[ -d "$SH_MSX/$1" ]] && tizonia "$SH_MSX/$1"; fi; };_fn_msx'
	alias ms='tizonia --youtube-audio-search'
	alias ml='tizonia --youtube-audio-playlist'
	fi;;
mocp)
	#
	#	MOCP
	#
	if [[ -n $(command -v $SH_MSXPLAYER) ]];then
	_fn_msxserver(){
		mocp -S > /dev/null 2>&1
	}
	_fn_msxserver
	alias m='_fn_msx(){ _fn_msxserver; [[ $# -eq 0 ]] && mocp --info | grep -E --color=never "^(State|File|Title|TotalTime|TimeLeft)" && echo "*";if [[ -z "$1" ]] || [[ "$1" = "--" ]];then [[ -d "$SH_MSX/$2" ]] && ls -1 "$SH_MSX/$2"; else [[ -d "$SH_MSX/$1" ]] && mocp -c && mocp --append "$SH_MSX/$1" && mocp --play; fi; };_fn_msx'
	alias ms='mocp --toggle-pause'
	alias mS='mocp --info | grep -q "^State.*STOP" && mocp --play || mocp --stop'
	alias mx='_fn_msxserver;[[ -e $HOME/.moc/playlist.m3u ]] && mocp --info | grep -q "^State.*STOP" && mocp --play;mocp'
	alias mn='mocp --next'
	alias mp='mocp --previous'
	alias mX='mocp -x'
	fi;;
esac
#
#	tools
#
[[ -n $(command -v nmap) ]] && alias nmap='sudo nmap'
[[ -n $(command -v shellcheck) ]] && alias sc='shellcheck -S warning'
alias e='_fn_ex(){ local v s; if [[ -z "$1" ]];then for v in *; do [[ -f "$v" && -x "$v" ]] || continue; head -c 8 "$v" | grep -E "^#!" >/dev/null && echo $v; done; else if [[ "$1" = "sudo" ]];then s="$1 ";shift;fi; ${s}./"$@"; fi;};_fn_ex'
alias tm='_fn_tmdd(){ local arr=("${1::4}" "${1:4:2}" "${1:6:2}" "${1:8:2}" "${1:10:2}"); echo "${arr[@]}";}; _fn_tme(){ local li p f pf d x v a; p=($(_fn_tmdd "${1}")); shift; [[ $# -gt 0 ]] && li=("$@") || li=(*); for f in "${li[@]}"; do [[ -f "$f" ]] || continue; pf=($(_fn_tmdd "$(date '"'"'+%Y%m%d%H%M'"'"' -r "${f}")")); d=; x=0; for v in "${pf[@]}"; do [[ ${#p[$x]} -gt 0 ]] && a=${p[$x]} || a=${v}; d=${d}${a}; x=$((x+1)); done; touch -a -m -t "$d" "$f"; done;};_fn_tme'
[[ -e $HOME/kc.sh ]] && alias kc='$HOME/kc.sh'
alias psk='sudo grep psk= /etc/NetworkManager/system-connections/* | awk -F/ '"'"'{print $NF}'"'"' '
alias findusb='_fn_findusb(){ local sysdevpath syspath devname; for sysdevpath in $(find /sys/bus/usb/devices/usb*/ -name dev); do ( syspath="${sysdevpath%/dev}"; devname="$(udevadm info -q name -p $syspath)"; [[ "$devname" == "bus/"* ]] && exit || eval "$(udevadm info -q property --export -p $syspath)"; [[ -z "$ID_SERIAL" ]] && exit || echo "/dev/$devname - $ID_SERIAL"; ); done;}; _fn_findusb'
alias version='_fn_version(){ head -n 1 ~/$1 | awk '"'"'{print $NF}'"'"';}; echo -e "$($SHELL --version | grep version | head -n 1)\n alias: $(_fn_version .bash_aliases)\n rc: $(_fn_version .bashrc)";'
[[ -n $(command -v timeshift) ]] && alias ts='_fn_ts(){ local x i; if [[ "${1::2}" = "--" ]]; then x=${1#--*}; [[ -z "$x" ]] && x=0; for ((i=0 ; i<=$x; i++)); do _fn_timeshift 0; done; else if [[ -n "$1" ]]; then _fn_timeshift $1; sleep 1; fi; sudo timeshift --list; fi;}; _fn_timeshift(){ local tls; tls=$(sudo timeshift --list | awk -v s=$1 '"'"'$1==s {print $3}'"'"'); [[ -n "$tls" ]] && sudo timeshift --delete --snapshot $tls;};_fn_ts'
alias rr='if [[ -f /var/run/reboot-required ]]; then echo "REBOOT required"; else echo "No reboot needed"; fi'
#
#	tools for USB device write
#
alias ddw='_fn_ddww(){ [[ -e "$2" ]] && [[ -n "${1}" ]] && [[ -e /dev/$1 ]] && [[ -n "$(_fn_usbcheck ${1})" ]] && [[ -z "$(_fn_ismounted ${1})" ]] && _fn_waitany && sudo dd bs=4M if="$2" of=/dev/$1 oflag=sync status=progress; };_fn_ddww'
alias ddc='_fn_ddcc(){ [[ -n "${1}" ]] && [[ -e /dev/$1 ]] && [[ -n "$(_fn_usbcheck ${1})" ]] && [[ -z "$(_fn_ismounted ${1})" ]] && _fn_waitany && sudo dd bs=4M if=/dev/zero of=/dev/$1 oflag=sync status=progress; };_fn_ddcc'
#
#	editor
#
if [[ -n $(command -v nvim) ]];then
alias vi='nvim'
alias svi='sudo nvim'
fi
if [[ -n $(command -v micro) ]];then
alias mi='micro'
alias smi='sudo micro'
fi
if [[ -n $(command -v nano) ]];then
alias na='nano'
alias sna='sudo nano'
fi
