install_tools() {
  [[ -f tools.list ]] || { printf "tools.list not found"; return 1; }

  sudo apt update
  sudo apt install -y $(cat tools.list | tr '\n' ' ')
}