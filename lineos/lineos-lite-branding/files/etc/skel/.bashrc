# LineOS Lite - Line Inc. (https://lineinc.ro)
[ -n "$PS1" ] || return
PS1='\[\e[38;2;57;198;83m\]\u@\h\[\e[0m\]:\[\e[1m\]\w\[\e[0m\]\$ '
alias ls='ls --color=auto'
alias ll='ls -l'
