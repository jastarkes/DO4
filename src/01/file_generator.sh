#!/bin/bash

source "$(dirname "$0")/utils.sh"

create_folders_and_files() {
    local base_path="$1"
    local folders_count="$2"
    local folder_chars="$3"
    local files_count="$4"
    local file_chars="$5"
    local file_size="$6"
    
    local date=$(date +%d%m%y)
    local size_num=$(echo "$file_size" | sed 's/[^0-9]//g')
    local log_file="$base_path/creation_log_$(date +%Y%m%d_%H%M%S).log"
    
    local file_name_chars file_ext_chars
    if [[ "$file_chars" == *.* ]]; then
        IFS='.' read -ra parts <<< "$file_chars"
        file_name_chars="${parts[0]}"
        file_ext_chars="${parts[1]}"
    else
        file_name_chars="$file_chars"
        file_ext_chars=""
    fi
    
    for (( i=1; i<=folders_count; i++ )); do
        if ! check_free_space; then
            break
        fi
        
        local folder_name=$(generate_name "$folder_chars")
        local full_folder_name="${folder_name}_${date}"
        local folder_path="$base_path/$full_folder_name"
        
        mkdir -p "$folder_path"
        log_entry "$log_file" "FOLDER" "$folder_path"
        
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
            
            dd if=/dev/zero of="$file_path" bs=1024 count="$size_num" 2>/dev/null
            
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
    done
    
    echo "Script completed. Log file: $log_file"
}