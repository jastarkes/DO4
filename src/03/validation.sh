#!/bin/bash

validate_parameters() {
    if [ $# -ne 1 ]; then
        echo "Error! (need 1 parameter)"
        echo "1 - clean by log file, 2 - by date, 3 - by mask"
        return 1
    fi

    local method="$1"
    
    if ! [[ "$method" =~ ^[123]$ ]]; then
        echo "Error! (method must be 1 || 2 || 3)"
        echo "1 - by log file, 2 - by date, 3 - by mask"
        return 1
    fi

    return 0
}