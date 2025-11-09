# Security File Organization Script

A comprehensive Bash script that combines file organization, permission management, and brute-force attack prevention functionality. This script is designed to work on both Linux and macOS systems.

## Features

### 1. File Organization

- Automatically organizes files in the specified directory by their extensions
- Creates subdirectories for each file type
- Moves files into appropriate subdirectories
- Generates a summary of file organization results
- Ignores hidden files and log files during organization

### 2. Permission Management

- Recursively manages permissions for files and directories
- Sets secure default permissions:
  - Files: 600 (owner read/write only)
  - Directories: 700 (owner read/write/execute only)
- Logs all permission changes to `permissions_log.txt`
- Cross-platform permission handling for both Linux and macOS

### 3. Brute-Force Attack Prevention

- Monitors system authentication logs for failed login attempts
- Tracks failed login attempts by IP address
- Automatically blocks IPs after 5 failed attempts
- Implements platform-specific firewall rules:
  - Linux: Uses iptables
  - macOS: Uses pfctl
- Logs blocked IPs to `blocked_ips.log`

## Prerequisites

- Bash shell
- Root/sudo access (for brute-force prevention features)
- System-specific requirements:
  - Linux: `iptables`
  - macOS: `pfctl`

## Installation

1. Download the script
2. Make it executable:
   ```bash
   chmod +x script_name.sh
   ```

## Usage

```bash
./script_name.sh <directory_path>
```

Example:

```bash
./script_name.sh /path/to/target/directory
```

## Output Files

The script creates two log files in the specified directory:

1. `permissions_log.txt`: Records all permission changes with timestamps
2. `blocked_ips.log`: Records all blocked IP addresses with timestamps

## Log Format

### Permissions Log

```
YYYY-MM-DD HH:MM:SS - File/Directory: [path] - Old: [old_permissions] - New: [new_permissions]
```

### Blocked IPs Log

```
YYYY-MM-DD HH:MM:SS - Blocked IP: [ip_address] - Failed attempts: [number_of_attempts]
```

## Security Considerations

- The script requires root privileges for brute-force prevention features
- File permissions are set to restrictive defaults
- The script monitors system logs, which requires appropriate system access
- Firewall rules may need manual cleanup if the script is terminated unexpectedly

## Limitations

- Brute-force prevention requires different implementations for Linux and macOS
- The script must be run with appropriate permissions to modify file permissions and firewall rules
- System log locations vary between operating systems
- File organization is limited to the top level of the specified directory

## Error Handling

The script includes error checking for:

- Invalid directory paths
- Missing command-line arguments
- Missing system log files
- File permission operations
- Platform-specific operations

## Termination

To stop the script:

1. Press Ctrl+C
2. The script will clean up temporary files and terminate monitoring

## Contributing

Feel free to submit issues and enhancement requests!

## License

[Specify your license here]
