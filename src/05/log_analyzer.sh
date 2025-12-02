#!/bin/bash

find_log_files() {
    local log_dir="../04/logs"
    if [ -d "$log_dir" ]; then
        find "$log_dir" -name "*.log" -type f
    else
        echo "Error! (log directory not found)"
        return 1
    fi
}

analyze_option_1() {
    echo "sorted by code:"
    find_log_files | xargs cat | awk '{
        print $9 " " $0
    }' | sort -n | awk '{
        $1=""; print substr($0,2)
    }'
}

analyze_option_2() {
    echo "unique IPs:"
    find_log_files | xargs cat | awk '{
        print $1
    }' | sort -u
}

analyze_option_3() {
    echo "error requests (4xx or 5xx):"
    find_log_files | xargs cat | awk '{
        if ($9 >= 400) {
            print $0
        }
    }'
}

analyze_option_4() {
    echo "unique IP from error requests:"
    find_log_files | xargs cat | awk '{
        if ($9 >= 400) {
            print $1
        }
    }' | sort -u
}