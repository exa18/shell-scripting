### v. 20261126
#
# If not running interactively, don't do anything
case $- in
		*i*) ;;
			*) return;;
esac

HISTCONTROL=ignoreboth
HISTSIZE=
HISTFILESIZE=

shopt -s checkwinsize
shopt -s autocd
shopt -s histappend

# simple oneline twoline
PROMPT_STYLE=twoline

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
		test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
		alias ls='ls --color=auto'
		alias grep='grep --color=auto'
		alias fgrep='fgrep --color=auto'
		alias egrep='egrep --color=auto'
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		. /etc/bash_completion
	fi
fi
#
if [ -f ~/.bash_aliases ]; then
		. ~/.bash_aliases
fi
#
#   ----------- MODS
#
# enable terminal linewrap
[[ "$TERM" == "linux" ]] && setterm -linewrap on
# in case session broken
if [[ -z "${XDG_RUNTIME_DIR}" ]]; then
	export XDG_RUNTIME_DIR=/tmp/${UID}-runtime-dir
	if [[ ! -d "${XDG_RUNTIME_DIR}" ]]; then
		mkdir "${XDG_RUNTIME_DIR}"
		chmod 0700 "${XDG_RUNTIME_DIR}"
	fi
fi
# colorize man pages
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'
export LESSHISTFILE=-
# remove autocd output
exec {BASH_XTRACEFD}>/dev/null
#
#   ------------ PROMPT
#
nc='\[\e[0m\]'
# color: blue
prompt='\[\e[1;34m\]'
info='\[\e[30;44m\]'
path='\[\e[0;96m\]'
pathcheck='\[\e[1;96m\]'
user="\u"
if [[ $UID -eq 0 ]]; then
	# color: red
	prompt='\[\e[0;31m\]'
	info='\[\e[30;41m\]'
	path='\[\e[0;91m\]'
	pathcheck='\[\e[1;91m\]'
	user="@"
fi
#
#	config user info
#
user=" $user "	# ' USER '
#user=" $user/\h "	# ' USER/HOST '
#user="${HOSTNAME/.*}.$user"	#hostname=s23.local -> 's23.USER'
user="$nc$info$user$nc"

_parse_forhome(){ [[ "${a:0:${#HOME}}" == "${HOME}" ]] && a="${a/${HOME}/\~}"; r="${a##*/}"; }
_parse_prompt(){
	local psgit="" d g a r psprompt
	[[ ! $UID -eq 0 ]] && [[ -n $(command -v git) ]] && psgit="$(git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/\1/')"
	d="$(pwd -P)"
	if [[ -n "$psgit" ]]; then
		g="$(git rev-parse --show-toplevel)"
		a="${g}"; _parse_forhome
		psprompt="$prompt$psgit $nc$path${a%%${r}}$pathcheck$r$nc$path${d#${g}}"
	else
		a="${d}"; _parse_forhome
		psprompt="$path${a%%${r}}$nc$pathcheck$r"
	fi
	printf "%s" "$nc$psprompt$nc"
}
_set_prompt(){
	case "$PROMPT_STYLE" in
	twoline)
		# TWOLINE
		#┌── user╱host ──┤~│
		#└─┤
		PS1="$nc$prompt┌──$user$prompt──┤$(_parse_prompt)$prompt│\n$prompt└─┤$nc"
		;;
	oneline)
		# ONELINE
		# user╱host ─┤~│ 
		PS1="$nc$user$prompt─┤$(_parse_prompt)$prompt│$nc"
		;;
	simple|*)
		# SIMPLE Oneline
		# user╱host ~ >>
		PS1="$nc$user $path$(_parse_prompt) $path>$pathcheck>$nc"
		;;
	esac
}
PROMPT_COMMAND="_set_prompt; $PROMPT_COMMAND"