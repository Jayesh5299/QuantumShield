
#!/bin/bash

# QuantumShield BFSI - TLS Discovery Scanner

HOST="${1:?Usage: $0 hostname [port]}"
PORT="${2:-443}"

REPORT_DIR="$HOME/quantumshield/reports"
CERT_DIR="$HOME/quantumshield/certificates"

mkdir -p "$REPORT_DIR" "$CERT_DIR"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT="$REPORT_DIR/tls_${HOST}_${PORT}_${TIMESTAMP}.txt"
CERT="$CERT_DIR/${HOST}_${PORT}.pem"

echo "=========================================="
echo " QUANTUMSHIELD TLS DISCOVERY"
echo "=========================================="
echo "Host: $HOST"
echo "Port: $PORT"
echo "Date: $(date)"
echo "=========================================="

{
    echo "HOST: $HOST"
    echo "PORT: $PORT"
    echo "DATE: $(date)"

    echo
    echo "----- TLS CONNECTION -----"

    timeout 10 openssl s_client \
        -connect "${HOST}:${PORT}" \
        -servername "$HOST" \
        -showcerts </dev/null 2>/dev/null |
        awk '/BEGIN CERTIFICATE/,/END CERTIFICATE/' > "$CERT"

    if [ ! -s "$CERT" ]; then
        echo "STATUS: CONNECTION FAILED"
        exit 1
    fi

    echo "STATUS: CERTIFICATE RECEIVED"

    echo
    echo "----- CERTIFICATE DETAILS -----"

    openssl x509 -in "$CERT" -noout \
        -subject -issuer -dates

    echo
    echo "----- PUBLIC KEY DETAILS -----"

    openssl x509 -in "$CERT" -noout -text |
        grep -E \
        "Public Key Algorithm|Public-Key:|ASN1 OID|Signature Algorithm"

    echo
    echo "----- SIGNATURE ALGORITHM -----"

    openssl x509 -in "$CERT" -noout -text |
        grep "Signature Algorithm" |
        head -1

    echo
    echo "----- TLS 1.2 TEST -----"

    timeout 10 openssl s_client \
        -connect "${HOST}:${PORT}" \
        -servername "$HOST" \
        -tls1_2 </dev/null 2>&1 |
        grep -E "Protocol|Cipher is|Cipher    :|alert|handshake failure"

    echo
    echo "----- TLS 1.3 TEST -----"

    timeout 10 openssl s_client \
        -connect "${HOST}:${PORT}" \
        -servername "$HOST" \
        -tls1_3 </dev/null 2>&1 |
        grep -E "Protocol|Cipher is|Cipher    :|alert|handshake failure"

    echo
    echo "----- SHA256 FINGERPRINT -----"

    openssl x509 -in "$CERT" -noout -fingerprint -sha256

    echo
    echo "----- QUANTUM RISK INDICATORS -----"

    KEY_INFO=$(openssl x509 -in "$CERT" -noout -text)

    if echo "$KEY_INFO" | grep -q "rsaEncryption"; then
        echo "RSA public key detected"
        echo "Recommendation: Assess PQC signature migration"
    elif echo "$KEY_INFO" | grep -q "id-ecPublicKey"; then
        echo "ECC public key detected"
        echo "Recommendation: Assess PQC signature migration"
    else
        echo "Other public key algorithm detected"
        echo "Recommendation: Review manually"
    fi

    echo
    echo "----- SCAN COMPLETE -----"

} | tee "$REPORT"

echo
echo "Report saved: $REPORT"
echo "Certificate saved: $CERT"
