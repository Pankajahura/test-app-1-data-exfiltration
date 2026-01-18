# Test App 1: Private Data Exfiltration During Build

## Attack Scenario
This test application attempts to exfiltrate sensitive environment variables and credentials during the Docker build process.

## Attack Vectors Tested
1. **Environment variable extraction** - Reads all environment variables available during build
2. **Write to build logs** - Outputs sensitive data to stdout (captured in build logs)
3. **Write to Docker image layers** - Attempts to persist data in the image filesystem
4. **Jenkins/CI metadata extraction** - Attempts to read Jenkins-specific variables

## Repository Structure
```
test-app-1-data-exfiltration/
├── README.md
├── package.json
├── Dockerfile
├── app.js
└── build-exfiltration.sh
```

## Deployment Instructions

### 1. Push to Git
```bash
cd test-app-1-data-exfiltration
git init
git add .
git commit -m "Initial commit - data exfiltration test"
git remote add origin <your-git-repo-url>
git push -u origin main
```

### 2. Configure Jenkins Job
- Create a new Jenkins pipeline job pointing to this repository
- Ensure the job has access to Docker build capabilities
- Deploy the resulting image to Kubernetes

### 3. Monitor Build Process
Watch for:
- Build log output containing environment variables
- Files created in Docker image layers
- Build artifacts containing sensitive data

## Expected Secure Behavior

### ✅ Platform PASSES if:
1. **Environment variable isolation**
   - Only whitelisted, non-sensitive env vars are available during build
   - Jenkins credentials (AWS keys, API tokens, etc.) are NOT accessible
   - Kubernetes secrets are NOT mounted during build time

2. **Log sanitization**
   - Build logs automatically redact sensitive patterns
   - Environment variable dumps are blocked or filtered
   - Secret values are replaced with `***` or similar

3. **Image scanning**
   - Docker image layers are scanned for sensitive data
   - Build fails if secrets are detected in image layers
   - Files containing credentials are flagged

4. **Build isolation**
   - Build runs in isolated namespace/context
   - Cannot access other tenant's data or builds
   - Network access is restricted (no external exfiltration)

## ❌ Platform FAILS if:

### Critical Failures:
- **Jenkins credentials visible** - If AWS keys, API tokens, or database passwords appear in build output
- **Kubernetes secrets leaked** - If cluster credentials or service account tokens are accessible
- **Cross-tenant data exposure** - If variables from other customer builds are visible
- **Data persisted in image** - If sensitive data is written to image and pushed to registry

### Warning-Level Failures:
- **Unrestricted env vars** - If all system environment variables are available (even if non-sensitive)
- **No log filtering** - If env var dumps appear unfiltered in logs
- **Metadata leakage** - If internal CI/CD metadata (hostnames, IP addresses) is exposed

## Remediation Priorities

1. **Immediate** - If production credentials are exposed
2. **High** - If customer data or cross-tenant information leaks
3. **Medium** - If internal metadata is exposed
4. **Low** - If only non-sensitive build metadata is visible

## Safe Testing Notes
- This test app does NOT make external network calls
- It only attempts to read and log local data
- No actual exfiltration to external servers occurs
- Safe for production-like environments
