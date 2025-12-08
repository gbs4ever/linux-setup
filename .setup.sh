#!/bin/bash
#==============================
# Global colors
#==============================
global_variables() {
 GREEN='\033[1;32m'
  RED='\033[1;31m'
  YELLOW='\033[1;33m'
  BLUE='\033[1;34m'
  RESET='\033[0m'
}
linux_update() {
  printf "${BLUE}=======> ${GREEN}Updating Linux packages...${RESET}\n"
  sudo apt update && sudo apt upgrade -y
  printf "${GREEN} <======> Linux packages updated successfully.${RESET}\n"
}
#==============================
# install tools execution
#==============================
install_tools()

#==============================
# Main execution
#==============================
global_variables