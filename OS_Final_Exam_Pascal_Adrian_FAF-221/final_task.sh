#!/bin/bash

# Check if directory path is provided
if [ $# -ne 1 ]; then
    echo "Usage: $0 <directory_path>"
    exit 1
fi

# Validate directory path
DIR_PATH="$1"
if [ ! -d "$DIR_PATH" ]; then
    echo "Error: Directory '$DIR_PATH' does not exist."
    exit 1
fi

# Initialize log files
PERM_LOG="$DIR_PATH/permissions_log.txt"
BLOCKED_LOG="$DIR_PATH/blocked_ips.log"
touch "$PERM_LOG" "$BLOCKED_LOG"

# Function to get permissions in octal format (cross-platform compatible)
get_permissions() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        stat -f "%Lp" "$1"
    else
        # Linux
        stat -c "%a" "$1"
    fi
}

# Function to organize files
organize_files() {
    local dir="$1"
    local summary_file=$(mktemp)
    
    echo "Organizing files in $dir..."
    
    # Process each non-hidden file
    find "$dir" -maxdepth 1 -type f ! -name ".*" ! -name "blocked_ips.log" | while read -r file; do
        # Get file extension
        filename=$(basename "$file")
        extension="${filename##*.}"
        if [ "$filename" = "$extension" ]; then
            extension="no_extension"
        fi
        
        # Create subdirectory if it doesn't exist
        subdir="$dir/$extension"
        mkdir -p "$subdir"
        
        # Move file to appropriate subdirectory
        mv "$file" "$subdir/"
        
        # Add to summary
        echo "$extension" >> "$summary_file"
    done
    
    # Display summary
    echo -e "\nFile Organization Summary:"
    sort "$summary_file" | uniq -c | while read -r count ext; do
        echo ".$ext: $count files"
    done
    
    rm -f "$summary_file"
}

# Function to manage file permissions
manage_permissions() {
    local dir="$1"
    
    echo "Managing file permissions..."
    
    # Process all files and directories recursively
    find "$dir" -mindepth 1 | while read -r item; do
        if [ -f "$item" ]; then
            # File permissions
            old_perms=$(get_permissions "$item")
            chmod 600 "$item"
            new_perms=$(get_permissions "$item")
            
            if [ "$old_perms" != "$new_perms" ]; then
                echo "$(date '+%Y-%m-%d %H:%M:%S') - File: $item - Old: $old_perms - New: $new_perms" >> "$PERM_LOG"
            else
                echo "File $item already has correct permissions"
            fi
        elif [ -d "$item" ]; then
            # Directory permissions
            old_perms=$(get_permissions "$item")
            chmod 700 "$item"
            new_perms=$(get_permissions "$item")
            
            if [ "$old_perms" != "$new_perms" ]; then
                echo "$(date '+%Y-%m-%d %H:%M:%S') - Directory: $item - Old: $old_perms - New: $new_perms" >> "$PERM_LOG"
            else
                echo "Directory $item already has correct permissions"
            fi
        fi
    done
}

# Function to monitor and prevent brute-force attempts
monitor_brute_force() {
    echo "Monitoring for brute-force attempts..."
    
    # Check if auth.log exists
    AUTH_LOG="/var/log/auth.log"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        AUTH_LOG="/var/log/system.log"  # macOS uses system.log
    fi
    
    if [ ! -f "$AUTH_LOG" ]; then
        echo "Error: $AUTH_LOG not found"
        return 1
    fi
    
    # Create temporary file to store IP attempts
    ip_count_file=$(mktemp)
    
    # Monitor log file for failed login attempts
    tail -f "$AUTH_LOG" | while read -r line; do
        if echo "$line" | grep -q "Failed password"; then
            ip=$(echo "$line" | grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b")
            
            if [ -n "$ip" ]; then
                # Record attempt
                echo "$ip" >> "$ip_count_file"
                attempts=$(grep -c "$ip" "$ip_count_file")
                
                # Check if threshold exceeded
                if [ "$attempts" -gt 5 ]; then
                    # Block IP using appropriate firewall command
                    if [[ "$OSTYPE" == "darwin"* ]]; then
                        # Use pfctl for macOS
                        if ! pfctl -t bruteforce -T show | grep -q "$ip"; then
                            pfctl -t bruteforce -T add "$ip"
                            echo "$(date '+%Y-%m-%d %H:%M:%S') - Blocked IP: $ip - Failed attempts: $attempts" >> "$BLOCKED_LOG"
                            echo "Blocked IP: $ip"
                        fi
                    else
                        # Use iptables for Linux
                        if ! iptables -L INPUT | grep -q "$ip"; then
                            iptables -A INPUT -s "$ip" -j DROP
                            echo "$(date '+%Y-%m-%d %H:%M:%S') - Blocked IP: $ip - Failed attempts: $attempts" >> "$BLOCKED_LOG"
                            echo "Blocked IP: $ip"
                        fi
                    fi
                fi
            fi
        fi
    done
    
    # Cleanup
    rm -f "$ip_count_file"
}

# Main execution
echo "Starting security-focused file organization script..."

# Run file organization
organize_files "$DIR_PATH"

# Manage permissions
manage_permissions "$DIR_PATH"

# Start brute-force prevention in background
monitor_brute_force &
MONITOR_PID=$!

# Allow some time for monitoring
echo "Monitoring for brute-force attempts. Press Ctrl+C to stop..."
trap 'kill $MONITOR_PID; exit' INT

# Keep script running
wait $MONITOR_PID