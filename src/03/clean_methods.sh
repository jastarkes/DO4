#!/bin/bash

clean_by_log() {
    echo "Select log file for clean:"
    local log_files=($(find /tmp -name "file_creation_log_*.log" 2>/dev/null))
    
    if [ ${#log_files[@]} -eq 0 ]; then
        echo "log files not found in /tmp"
        return 1
    fi
    
    for i in "${!log_files[@]}"; do
        echo "$((i+1)). ${log_files[i]}"
    done
    
    read -p "Enter log file number: " choice
    
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#log_files[@]} ]; then
        echo "Invalid choice"
        return 1
    fi
    
    local log_file="${log_files[$((choice-1))]}"
    local deleted_count=0
    
    echo "Cleaning files from log: $log_file"
    
    tac "$log_file" | while read -r line; do
        if [[ "$line" =~ FILE\ (.+)\ [0-9]+B$ ]]; then
            local file_path="${BASH_REMATCH[1]}"
            if [ -f "$file_path" ]; then
                rm -f "$file_path" && echo "Deleted file: $file_path"
            fi
        elif [[ "$line" =~ FOLDER\ (.+)$ ]]; then
            local folder_path="${BASH_REMATCH[1]}"
            if [ -d "$folder_path" ]; then
                rmdir "$folder_path" 2>/dev/null && echo "Deleted folder: $folder_path"
            fi
        fi
    done
}

clean_by_date() {
    echo "Start date and time (YYYY-MM-DD HH:MM):"
    read -r start_datetime
    echo "End date and time (YYYY-MM-DD HH:MM):"
    read -r end_datetime
    
    if ! date -d "$start_datetime" >/dev/null 2>&1; then
        echo "Invalid start date format"
        return 1
    fi
    
    if ! date -d "$end_datetime" >/dev/null 2>&1; then
        echo "Invalid end date format"
        return 1
    fi
    
    local start_timestamp=$(date -d "$start_datetime" +%s)
    local end_timestamp=$(date -d "$end_datetime" +%s)
    
    echo "Searching for files created between $start_datetime and $end_datetime"
    
    find / -type f -newermt "$start_datetime" ! -newermt "$end_datetime" 2>/dev/null | while read -r file; do
        if [[ "$file" =~ _[0-9]{6}\. ]] || [[ "$file" =~ _[0-9]{6}$ ]]; then
            rm -f "$file" && echo "Deleted file: $file"
        fi
    done
    
    find / -type d -newermt "$start_datetime" ! -newermt "$end_datetime" 2>/dev/null | while read -r dir; do
        if [[ "$dir" =~ _[0-9]{6}$ ]]; then
            rmdir "$dir" 2>/dev/null && echo "Deleted folder: $dir"
        fi
    done
}

clean_by_mask() {
    echo "Enter characters for folder mask:"
    read -r folder_chars
    echo "Enter characters for file mask:"
    read -r file_chars
    echo "Enter date in DDMMYY format:"
    read -r date_mask
    
    if [[ ! "$date_mask" =~ ^[0-9]{6}$ ]]; then
        echo "Invalid date. Use DDMMYY"
        return 1
    fi
    
    echo "Searching for files and folders with mask..."
    
    local folder_pattern="*${folder_chars}*_${date_mask}"
    local file_pattern="*${file_chars}*_${date_mask}*"
    
    find / -type f -name "$file_pattern" 2>/dev/null | while read -r file; do
        rm -f "$file" && echo "Deleted file: $file"
    done
    
    find / -type d -name "$folder_pattern" 2>/dev/null | while read -r dir; do
        rmdir "$dir" 2>/dev/null && echo "Deleted folder: $dir"
    done
}