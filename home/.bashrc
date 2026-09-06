#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

# Prompt de dos líneas: separa claramente la salida del siguiente comando.
# La ruta y el símbolo de entrada usan colores distintos al texto normal.
if (( EUID == 0 )); then
    PS1='\[\e[38;2;184;174;238m\]╭─ [\#] \[\e[38;2;172;214;242m\]\u@\h \[\e[38;2;228;183;243m\]\w\[\e[38;2;184;174;238m\]\n╰─ \[\e[38;2;245;183;181m\]# \[\e[0m\]'
else
    PS1='\[\e[38;2;184;174;238m\]╭─ [\#] \[\e[38;2;172;214;242m\]\u@\h \[\e[38;2;228;183;243m\]\w\[\e[38;2;184;174;238m\]\n╰─ \[\e[38;2;228;183;243m\]❯ \[\e[0m\]'
fi
PS2='\[\e[38;2;184;174;238m\]… \[\e[0m\]'

# Added by LM Studio CLI tool (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
export PATH="$HOME/.local/bin:$PATH"
