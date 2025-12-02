#!/bin/bash

source "$(dirname "$0")/validation.sh"
source "$(dirname "$0")/file_generator.sh"

main() {
    local start_time=$(date '+%Y-%m-%d %H:%M:%S')
    
    if ! validate_parameters "$@"; then
        exit 1
    fi
    
    create_files_system "$1" "$2" "$3" "$start_time"
}

main "$@"