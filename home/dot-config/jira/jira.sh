#!/bin/zsh

export PATH="$PATH:$HOME/.local/go/bin"

if [ "$1" = "--search" ]; then
    echo "Search Jira Issues:" 
    read -r query
    jira issues ls "$query"
elif [ "$1" = "--all" ]; then
    # New issues which are assigned to no-one
    jira issues ls -ax -s"New" -s"Ready for Implementation"
else
    jira sprint ls --current --assignee "$(jira me)"
fi

