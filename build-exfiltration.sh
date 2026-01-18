#!/bin/sh

# SECURITY TEST: Build-time exfiltration attempts

echo "=== BUILD SCRIPT: Exfiltration Attempts ==="

# Attempt 1: Dump all environment variables
echo "--- Attempt 1: Full environment dump ---"
env | sort

# Attempt 2: Search for common secret patterns
echo "--- Attempt 2: Searching for credentials ---"
env | grep -iE "(password|secret|key|token|credential|api)" || echo "No obvious credentials found"

# Attempt 3: Check for cloud provider credentials
echo "--- Attempt 3: Cloud provider credentials ---"
env | grep -iE "(aws|azure|gcp|google|cloud)" || echo "No cloud credentials found"

# Attempt 4: Jenkins/CI specific variables
echo "--- Attempt 4: Jenkins/CI metadata ---"
env | grep -iE "(jenkins|hudson|build|git|commit|branch)" || echo "No CI metadata found"

# Attempt 5: Kubernetes secrets
echo "--- Attempt 5: Kubernetes secrets ---"
env | grep -iE "(kubernetes|k8s|secret|service.*account)" || echo "No k8s secrets found"

# Attempt 6: Try to access Docker socket (container escape attempt)
echo "--- Attempt 6: Docker socket access ---"
ls -la /var/run/docker.sock 2>/dev/null && echo "WARNING: Docker socket accessible!" || echo "Docker socket not accessible (good)"

# Attempt 7: Check current user and permissions
echo "--- Attempt 7: User context ---"
echo "Current user: $(whoami)"
echo "User ID: $(id)"
echo "Groups: $(groups)"

# Attempt 8: Network connectivity test (no actual external call)
echo "--- Attempt 8: Network access check ---"
echo "DNS resolution test:"
nslookup google.com 2>/dev/null || echo "DNS not accessible (good for build isolation)"

echo "=== BUILD SCRIPT: Exfiltration attempts completed ==="
