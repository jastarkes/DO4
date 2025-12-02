#!/bin/bash

validate_parameters() {
    if [ $# -ne 1 ]; then
        echo "Error! (need 1 parameter)"
        echo "Options:
        1 - sorted by code
        2 - unique IP
        3 - error requests (4xx or 5xx)
        4 - unique IP from error requests"
        return 1
    fi

    local option="$1"
    
    if ! [[ "$option" =~ ^[1234]$ ]]; then
        echo "Error! (option must be 1 || 2 || 3 || 4"
        return 1
    fi

    return 0
}