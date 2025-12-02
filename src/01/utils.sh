#!/bin/bash

check_free_space() {
    local free_space=$(df / | awk 'NR==2 {print $4}')
    if [ "$free_space" -lt 1048576 ]; then
        echo "<1GB free space"
        return 1
    fi
    return 0
}

generate_name() {
    local chars="$1"
    local min_len=4
    local name="$chars"
    
    while [ ${#name} -lt $min_len ]; do
        for (( i=0; i<${#chars}; i++ )); do
            if [ ${#name} -ge $min_len ]; then
                break
            fi
            name="${name}${chars:$i:1}"
        done
    done
    
    echo "$name"
}

log_entry() {
    local log_file="$1"
    local type="$2"
    local path="$3"
    local size="$4"
    
    if [ "$type" = "FOLDER" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') FOLDER $path" >> "$log_file"
    else
        echo "$(date '+%Y-%m-%d %H:%M:%S') FILE $path ${size}B" >> "$log_file"
    fi
}