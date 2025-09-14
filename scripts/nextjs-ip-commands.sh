#!/bin/bash

# Quick commands untuk manajemen IP Next.js
# Usage: source /home/rafirsqullah/Documents/bookshelf/scripts/nextjs-ip-commands.sh

# Function to add IP quickly
addip() {
    local ip=$1
    local desc="${2:-Device}"
    
    if [ -z "$ip" ]; then
        echo "Usage: addip <IP_ADDRESS> [DESCRIPTION]"
        echo "Example: addip 192.168.1.50 'HP Android'"
        return 1
    fi
    
    # Validate IP
    if [[ ! $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        echo "❌ Invalid IP format!"
        return 1
    fi
    
    echo "Adding access for IP: $ip ($desc)"
    sudo ufw allow from $ip to any port 3000 comment "Next.js - $desc"
    
    if [ $? -eq 0 ]; then
        echo "✅ IP $ip successfully added!"
        echo "🔗 Access URL: http://$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d'/' -f1):3000"
    fi
}

# Function to remove IP quickly  
removeip() {
    local ip=$1
    
    if [ -z "$ip" ]; then
        echo "Usage: removeip <IP_ADDRESS>"
        echo "Example: removeip 192.168.1.50"
        return 1
    fi
    
    # Find and remove the rule
    rule_num=$(sudo ufw status numbered | grep "from $ip" | grep "3000" | head -1 | grep -oP '^\[\s*\K\d+')
    
    if [ -z "$rule_num" ]; then
        echo "❌ IP $ip not found in firewall rules"
        return 1
    fi
    
    echo "Removing access for IP: $ip (Rule #$rule_num)"
    sudo ufw delete $rule_num
    
    if [ $? -eq 0 ]; then
        echo "✅ IP $ip successfully removed!"
    fi
}

# Function to list allowed IPs
listips() {
    echo "🔒 Allowed IPs for Next.js (Port 3000):"
    echo "----------------------------------------"
    
    rules=$(sudo ufw status numbered | grep "3000" | grep "ALLOW IN")
    
    if [ -z "$rules" ]; then
        echo "❌ No IPs allowed except localhost"
    else
        echo "$rules" | while read line; do
            rule_num=$(echo "$line" | grep -oP '^\[\s*\K\d+')
            ip_address=$(echo "$line" | grep -oP 'from \K[^\s]+')
            comment=$(echo "$line" | grep -oP 'comment.*$' | sed 's/comment //')
            echo "   [$rule_num] $ip_address ($comment)"
        done
    fi
}

# Function to test access
testaccess() {
    local server_ip=$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d'/' -f1)
    
    echo "🧪 Testing Next.js Access:"
    echo "-------------------------"
    
    echo -n "📍 Localhost: "
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 --connect-timeout 5 | grep -q "200"; then
        echo "✅ OK"
    else
        echo "❌ FAIL"
    fi
    
    echo -n "📍 Server IP: "
    if curl -s -o /dev/null -w "%{http_code}" http://$server_ip:3000 --connect-timeout 5 | grep -q "200"; then
        echo "✅ OK"
    else
        echo "❌ FAIL"
    fi
    
    echo
    echo "🔗 Access URLs:"
    echo "   • http://localhost:3000"
    echo "   • http://$server_ip:3000"
}

# Function to get server info
serverinfo() {
    echo "🖥️ Server Information:"
    echo "---------------------"
    
    server_ip=$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d'/' -f1)
    gateway=$(ip route | grep default | awk '{print $3}')
    interface=$(ip route | grep default | awk '{print $5}')
    
    echo "📍 Server IP: $server_ip"
    echo "🌐 Gateway: $gateway"
    echo "🔌 Interface: $interface"
    echo "🔗 Next.js URL: http://$server_ip:3000"
}

# Show available commands
nextjs-help() {
    echo "📋 Available Commands:"
    echo "---------------------"
    echo "addip <IP> [DESC]     - Add IP access"
    echo "removeip <IP>         - Remove IP access"
    echo "listips               - List allowed IPs"
    echo "testaccess            - Test Next.js access"
    echo "serverinfo            - Show server info"
    echo "nextjs-help           - Show this help"
    echo
    echo "📝 Examples:"
    echo "addip 192.168.1.50 'HP Android'"
    echo "removeip 192.168.1.50"
    echo "listips"
    echo "testaccess"
}

echo "✅ Next.js IP management commands loaded!"
echo "Type 'nextjs-help' to see available commands."
