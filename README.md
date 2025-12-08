# linux-setup

This repository contains my scripts used to quickly spin up and secure a Linux server for testing, development, and lab environments.

---

## 📁 Scripts Overview

### `global`
Used for **global variable configuration only**.  
This script centralizes environment-wide settings used by other scripts.

---

### `secure`
Handles **SSH server hardening and security configuration**, including:
- Disabling password authentication  
- Enforcing SSH keys  
- Enabling 2FA (if configured)  
- General SSH lockdown and access control  

---

### `tools.sh`
Installs **hacking, security, and testing tools** used for:
- Pen-testing labs  
- Network testing  
- Security research  
- Training environments  

---

## 🔒 Purpose

These scripts are designed to:

- Rapidly provision Linux servers  
- Harden and lock down SSH access  
- Prepare systems for security testing  
- Support homelabs and controlled test environments  


---

## ⚠️ Security Disclaimer

These scripts **modify critical system security settings**, including SSH authentication methods, firewall rules, and access controls.

**Use at your own risk.**

- Always test in a **non-production environment first**
- You may **lock yourself out of the server** if SSH keys or 2FA are misconfigured
- Keep a **console or recovery access method available**
- Review all scripts before execution
- The author assumes **no responsibility for data loss, system misconfiguration, or downtime**

These tools are intended for **educational, testing, and lab use only** — not for unauthorized access or misuse.

---

## ✅ Recommended Usage

1. Review each script before running  
2. Run `global` first  
3. Run `secure` to harden SSH  
4. Run `tools.sh` only if you are building a security lab  
5. Always keep one active SSH session open while testing changes  

---

## 🧠 Notes

These scripts are intentionally kept **minimal and practical** — they are designed to save time, not hide complexity. You should always understand what a script does before running it on any system.
