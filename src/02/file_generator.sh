#!/bin/bash

source "$(dirname "$0")/utils.sh"

create_files_system() {
    local folder_chars="$1"
    local file_chars="$2"
    local file_size="$3"
    local start_time="$4"
    
    local date=$(date +%d%m%y)
    local size_num=$(echo "$file_size" | sed 's/[^0-9]//g')
    local log_file="/tmp/file_creation_log_$(date +%Y%m%d_%H%M%S).log"
    
    local file_name_chars file_ext_chars
    if [[ "$file_chars" == *.* ]]; then
        IFS='.' read -ra parts <<< "$file_chars"
        file_name_chars="${parts[0]}"
        file_ext_chars="${parts[1]}"
    else
        file_name_chars="$file_chars"
        file_ext_chars=""
    fi
    
    local folders_created=0
    local max_folders=100
    
    while [ $folders_created -lt $max_folders ]; do
        if ! check_free_space; then
            echo "<1GB free space"
            break
        fi
        
        local base_location=$(get_random_location)
        
        local folder_name=$(generate_name "$folder_chars")
        local full_folder_name="${folder_name}_${date}"
        local folder_path="$base_location/$full_folder_name"
        
        mkdir -p "$folder_path" 2>/dev/null || continue
        log_entry "$log_file" "FOLDER" "$folder_path"
        
        local files_count=$((RANDOM % 10 + 1))
        
        for (( j=1; j<=files_count; j++ )); do
            if ! check_free_space; then
                break 2
            fi
            
            local file_name=$(generate_name "$file_name_chars")
            local full_file_name
            
            if [ -n "$file_ext_chars" ]; then
                local file_ext=$(generate_name "$file_ext_chars")
                full_file_name="${file_name}_${date}.${file_ext}"
            else
                full_file_name="${file_name}_${date}"
            fi
            
            local file_path="$folder_path/$full_file_name"
            
            dd if=/dev/zero of="$file_path" bs=1M count="$size_num" 2>/dev/null
            
            local file_size_actual
            if command -v stat >/dev/null 2>&1; then
                if stat -c%s "$file_path" >/dev/null 2>&1; then
                    file_size_actual=$(stat -c%s "$file_path")
                else
                    file_size_actual=$(stat -f%z "$file_path")
                fi
            else
                file_size_actual=$(ls -l "$file_path" | awk '{print $5}')
            fi
            
            log_entry "$log_file" "FILE" "$file_path" "$file_size_actual"
        done
        
        folders_created=$((folders_created + 1))
    done
    
    local end_time=$(date '+%Y-%m-%d %H:%M:%S')
    local start_seconds=$(date -d "$start_time" +%s 2>/dev/null || date -j -f '%Y-%m-%d %H:%M:%S' "$start_time" +%s)
    local end_seconds=$(date +%s)
    local duration=$((end_seconds - start_seconds))
    
    echo "Script start time: $start_time"
    echo "Script end time: $end_time"
    echo "Script execution time: ${duration}s"
    
    echo "" >> "$log_file"
    echo "Script start time: $start_time" >> "$log_file"
    echo "Script end time: $end_time" >> "$log_file"
    echo "Script execution time: ${duration}s" >> "$log_file"
    
    echo "Log file: $log_file"
}