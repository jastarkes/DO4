#!/bin/bash

validate_parameters() {
    if [ $# -ne 3 ]; then
        echo "Error! (need 3 parameters)"
        echo "Example: $0 <folderChars> <fileChars> <fileSize>"
        return 1
    fi

    local folder_chars="$1"
    local file_chars="$2"
    local file_size="$3"

    if [[ ${#folder_chars} -gt 7 ]] || [[ ${#folder_chars} -eq 0 ]] || ! [[ "$folder_chars" =~ ^[a-zA-Z]+$ ]]; then
        echo "Error! (folder must be 1-7 letters)"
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
            echo "Error! (extension must be 1-3 letters)"
            return 1
        fi
    else
        if [[ ${#file_chars} -gt 7 ]] || [[ ${#file_chars} -eq 0 ]] || ! [[ "$file_chars" =~ ^[a-zA-Z]+$ ]]; then
            echo "Error! (file must be 1-7 letters)"
            return 1
        fi
    fi

    local size_num=$(echo "$file_size" | sed 's/[^0-9]//g')
    local size_unit=$(echo "$file_size" | sed 's/[0-9]//g' | tr '[:upper:]' '[:lower:]')
    
    if ! [[ "$size_num" =~ ^[0-9]+$ ]] || [ "$size_num" -le 0 ] || [ "$size_num" -gt 100 ]; then
        echo "Error! (file size must be 1-100)"
        return 1
    fi
    
    if [[ "$size_unit" != "mb" ]]; then
        echo "Error! (file size must be in MB)"
        return 1
    fi

    return 0
}