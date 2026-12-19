# QuantumShield
perform the TLS and certificate discovery directly from a Linux shell without Python.

**Steps to implement the script**
1. Install required Linux packages
sudo apt update
sudo apt install -y openssl ca-certificates coreutils gawk grep sed bash
 
2. Create the TLS discovery scanner
mkdir -p ~/quantumshield/{scripts,reports,certificates}
cd ~/quantumshield

3. Create the script:
copy the file into the Linux Machine from the git added here in the repo

4. Provide the permissions for the file 
chmod +x scripts/tls_discovery.sh

5. Execute the scanner: Test against an authorized endpoint:
./scripts/tls_discovery.sh example.com 443

Replace example hostnames with actual reachable endpoints. MQ listeners may require a specific TLS configuration and client certificate, so a generic HTTPS-style scan is not sufficient for MQQ
