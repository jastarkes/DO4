#!/bin/bash

source "$(dirname "$0")/validation.sh"
source "$(dirname "$0")/clean_methods.sh"

main() {
    if ! validate_parameters "$@"; then
        exit 1
    fi
    
    local method="$1"
    
    echo "Starting clean with method $method"
    
    case "$method" in
        1)
            echo "clean by log file"
            clean_by_log
            ;;
        2)
            echo "clean by date"
            clean_by_date
            ;;
        3)
            echo "clean by mask"
            clean_by_mask
            ;;
    esac
    
    echo "Clean completed"
}

main "$@"