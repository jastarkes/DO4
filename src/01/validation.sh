#!/bin/bash

validate_parameters() {
    if [ $# -ne 6 ]; then
        echo "Error! (need 6 parameters)"
        echo "Example: $0 <path> <foldersCount> <folderChars> <filesCount> <fileChars> <fileSize>"
        return 1
    fi

    local base_path="$1"
    local foldersCount="$2"
    local folder_chars="$3"
    local files_count="$4"
    local file_chars="$5"
    local file_size="$6"

    # Проверка пути
    if [[ ! -d "$base_path" ]]; then
        echo "Error! (directory not found)"
        return 1
    fi

    if ! [[ "$foldersCount" =~ ^[0-9]+$ ]] || [ "$foldersCount" -le 0 ]; then
        echo "Error! (folders < 1)"
        return 1
    fi

    if [[ ${#folder_chars} -gt 7 ]] || [[ ${#folder_chars} -eq 0 ]] || ! [[ "$folder_chars" =~ ^[a-zA-Z]+$ ]]; then
        echo "Error! (foldername must be 1-7 letters)"
        return 1
    fi

    if ! [[ "$files_count" =~ ^[0-9]+$ ]] || [ "$files_count" -le 0 ]; then
        echo "Error! (files < 1)"
        return 1
    fi

    if [[ "$file_chars" == *.* ]]; then
        IFS='.' read -ra parts <<< "$file_chars"
        local name_chars="${parts[0]}"
        local ext_chars="${parts[1]}"
        
        if [[ ${#name_chars} -gt 7 ]] || [[ ${#name_chars} -eq 0 ]] || ! [[ "$name_chars" =~ ^[a-zA-Z]+$ ]]; then
            echo "Error! (filename must be 1-7 letters)"
            return 1
        fi
        
        if [[ ${#ext_chars} -gt 3 ]] || [[ ${#ext_chars} -eq 0 ]] || ! [[ "$ext_chars" =~ ^[a-zA-Z]+$ ]]; then
            echo "Error! (file extension must be 1-3 letters)"
            return 1
        fi
    else
        if [[ ${#file_chars} -gt 7 ]] || [[ ${#file_chars} -eq 0 ]] || ! [[ "$file_chars" =~ ^[a-zA-Z]+$ ]]; then
            echo "Error! (file chars must be 1-7 letters)"
            return 1
        fi
    fi

    local size_num=$(echo "$file_size" | sed 's/[^0-9]//g')
    local size_unit=$(echo "$file_size" | sed 's/[0-9]//g' | tr '[:upper:]' '[:lower:]')
    
    if ! [[ "$size_num" =~ ^[0-9]+$ ]] || [ "$size_num" -le 0 ] || [ "$size_num" -gt 100 ]; then
        echo "Error! (filesize must be 1-100)"
        return 1
    fi
    
    if [[ "$size_unit" != "kb" ]]; then
        echo "Error! (filesize must be in kb)"
        return 1
    fi

    return 0
}