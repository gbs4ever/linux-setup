#!/bin/bash
source .global.sh
#==============================
# Main execution
#==============================
global_variables
linux_update() {
  printf "${BLUE}=======> ${GREEN}Updating Linux packages...${RESET}\n"
  sudo apt update && sudo apt upgrade -y
  printf "${GREEN} <======> Linux packages updated successfully.${RESET}\n"
}
#==============================
# install tools execution
#==============================
install_tools()

