#!/bin/bash

source "$(dirname "$0")/validation.sh"
source "$(dirname "$0")/file_generator.sh"

main() {
    if ! validate_parameters "$@"; then
        exit 1
    fi
    
    create_folders_and_files "$@"
}

main "$@"