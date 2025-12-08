#!/usr/bin/env bash
set -e

source .global.sh

update_services() {
    printf "${BLUE}=======> ${GREEN}Updating system ..${RESET}\n"
    sudo apt update -y && sudo apt full-upgrade -y && sudo apt autoremove -y && sudo apt autoclean -y
    }
install_fail_ban() {
    sudo apt install -y fail2ban
    sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local

    printf "${GREEN}<======> Edit /etc/fail2ban/jail.local and add:\n"
    printf "# [sshd]\n"
    printf "enabled = true\n"
    printf "bantime = 4w\n"
    printf "maxretry = 4\n${RESET}"
}

edit_sshd_config() {
    printf "${BLUE}=======> ${GREEN}Securing SSH configuration...${RESET}\n"
    sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

    sudo sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config
    sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
    sudo sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
    sudo sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding no/' /etc/ssh/sshd_config
    sudo sed -i 's/#X11Forwarding yes/X11Forwarding no/' /etc/ssh/sshd_config

    printf "${GREEN} <======> SSH configuration secured. Restarting SSH service...${RESET}\n"
    sudo systemctl restart sshd
}
ensure_authorized_keys() {
     global_variables
  local ssh_dir="$HOME/.ssh"
  local auth_keys="$ssh_dir/authorized_keys"

  echo "==> Checking for existing SSH public key..."

  # Require an existing public key (no auto-generation)
  if [[ ! -f "$ssh_dir/id_ed25519.pub" && ! -f "$ssh_dir/id_rsa.pub" ]]; then
    printf "${RED}ERROR: No SSH public key found in %s${RESET}\n" "$ssh_dir" >&2
    printf "${RED}Create one first, for example:${RESET}\n" >&2
    printf "${RED}  ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519${RESET}\n" >&2
    exit 1
  fi

  mkdir -p "$ssh_dir"
  chmod 700 "$ssh_dir"
  touch "$auth_keys"
  chmod 600 "$auth_keys"
}

add_2fa() {
  echo "=========================================="
  echo " Installing Google Authenticator for SSH "
  echo "=========================================="

  # 1. Install PAM module
  sudo apt update
  sudo apt install -y libpam-google-authenticator

  # 2. Run Google Authenticator setup for current user
  echo ""
  echo "Running google-authenticator..."
  echo "Follow the prompts carefully."
  google-authenticator

  # 3. Backup PAM SSH config
  echo ""
  echo "Backing up PAM SSH config..."
  sudo cp /etc/pam.d/sshd /etc/pam.d/sshd.bak

  # 4. Ensure Google Authenticator is required in PAM
  if ! grep -q "pam_google_authenticator.so" /etc/pam.d/sshd; then
    echo "Configuring PAM for 2FA..."
    sudo sed -i '1iauth required pam_google_authenticator.so' /etc/pam.d/sshd
    sudo sed -i '2iauth required pam_permit.so' /etc/pam.d/sshd
  else
    echo "PAM already configured for Google Authenticator."
  fi

  # 5. Backup SSH daemon config
  echo ""
  echo "Backing up SSH daemon config..."
  sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

  # 6. Enforce key + 2FA (publickey + keyboard-interactive)
 
    echo "Checking for public key line"
    ensure_authorized_keys()
    sudo sed -i 's/^AuthenticationMethods.*/AuthenticationMethods publickey,keyboard-interactive/' /etc/ssh/sshd_config
    sudo sed -i 's/^PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
    printf "AuthenticationMethods publickey,keyboard-interactive\nPasswordAuthentication no\n" | sudo tee -a /etc/ssh/sshd_config >/dev/null
    # 9. Restart SSH safely
    echo ""
    printf "${GREEN}✅ 2FA setup completed. Restarting SSH service...${RESET}\n"
    sudo sshd -t && sudo systemctl restart sshd

    echo ""
    printf "${YELLOW}⚠️  IMPORTANT:${RESET}\n"
    printf "${BLUE}Open a NEW terminal and test SSH login BEFORE closing this one!${RESET}\n"
    printf "${BLUE}If something breaks, restore configs with:${RESET}\n"
    printf "  ${YELLOW}sudo cp /etc/ssh/sshd_config.bak /etc/ssh/sshd_config${RESET}\n"
    printf "  ${YELLOW}sudo cp /etc/pam.d/sshd.bak /etc/pam.d/sshd${RESET}\n"
    printf "  ${YELLOW}sudo systemctl restart sshd${RESET}\n"
    }
