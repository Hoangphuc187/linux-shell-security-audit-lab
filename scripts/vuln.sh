#!/bin/bash
# ==============================================================================
# Lab 1: Vulnerable Shell Script — OS Command Injection Demonstration
# WARNING: FOR EDUCATIONAL USE IN AN ISOLATED LAB ENVIRONMENT ONLY.
# Demonstrates the security risk of passing unsanitized user input into `eval`.
# Example payload: .; whoami
# ==============================================================================

echo "=== Vulnerable Script ==="
read -r -p "Enter directory: " dir
echo "Listing files..."

# VULNERABLE: Unsanitized input executed via eval allows command injection
eval "ls $dir"
