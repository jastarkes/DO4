#!/bin/bash

source "$(dirname "$0")/validation.sh"
source "$(dirname "$0")/log_analyzer.sh"

main() {
    if ! validate_parameters "$@"; then
        exit 1
    fi
    
    local option="$1"
    
    if ! find_log_files >/dev/null 2>&1; then
        echo "Error! Log files not found"
        exit 1
    fi
    
    case "$option" in
        1)
            analyze_option_1
            ;;
        2)
            analyze_option_2
            ;;
        3)
            analyze_option_3
            ;;
        4)
            analyze_option_4
            ;;
    esac
}

main "$@"