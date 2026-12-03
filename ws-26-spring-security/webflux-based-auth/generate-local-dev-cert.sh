#!/bin/sh
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
SSL_DIR="$SCRIPT_DIR/.local-ssl"
RESOURCES_DIR="$SCRIPT_DIR/src/main/resources"
CA_KEYSTORE="$SSL_DIR/local-dev-ca.p12"
SERVER_KEYSTORE="$RESOURCES_DIR/local-dev-keystore.p12"
CA_CERT="$RESOURCES_DIR/local-dev-cert.pem"
CSR="$SSL_DIR/localhost.csr"
SIGNED_CERT="$SSL_DIR/localhost-signed.pem"

if [ -e "$CA_KEYSTORE" ] || [ -e "$SERVER_KEYSTORE" ]; then
    echo "Local TLS keystore already exists; move it aside before regenerating." >&2
    exit 1
fi

mkdir -p "$SSL_DIR"

keytool -genkeypair -noprompt -alias local-dev-ca -keyalg RSA -keysize 3072 \
    -storetype PKCS12 -keystore "$CA_KEYSTORE" \
    -storepass changeit -keypass changeit -validity 3650 \
    -dname "CN=ITPU Local Development CA" \
    -ext "BC=ca:true" -ext "KU=keyCertSign,cRLSign"

keytool -exportcert -rfc -alias local-dev-ca \
    -keystore "$CA_KEYSTORE" -storepass changeit -file "$CA_CERT"

keytool -genkeypair -noprompt -alias localhost -keyalg RSA -keysize 2048 \
    -storetype PKCS12 -keystore "$SERVER_KEYSTORE" \
    -storepass changeit -keypass changeit -validity 365 \
    -dname "CN=localhost" -ext "SAN=dns:localhost,ip:127.0.0.1"

keytool -certreq -alias localhost -keystore "$SERVER_KEYSTORE" \
    -storepass changeit -file "$CSR" \
    -ext "SAN=dns:localhost,ip:127.0.0.1"

keytool -gencert -rfc -alias local-dev-ca -keystore "$CA_KEYSTORE" \
    -storepass changeit -infile "$CSR" -outfile "$SIGNED_CERT" \
    -validity 365 \
    -ext "SAN=dns:localhost,ip:127.0.0.1" \
    -ext "EKU=serverAuth" -ext "BC=ca:false" \
    -ext "KU=digitalSignature,keyEncipherment"

keytool -importcert -noprompt -alias local-dev-ca -file "$CA_CERT" \
    -keystore "$SERVER_KEYSTORE" -storepass changeit

keytool -importcert -noprompt -alias localhost -file "$SIGNED_CERT" \
    -keystore "$SERVER_KEYSTORE" -storepass changeit
