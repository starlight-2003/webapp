#!/bin/bash
registry_url="10.6.18.16"
registry_port="5000"
cert_dir="/etc/docker/certs.d/$registry_url:$registry_port"
cert_file="$cert_dir/ca.crt"
mkdir -p "$cert_dir"

# Get cert from registry
if openssl s_client -showcerts -connect "$registry_url:$registry_port" </dev/null 2>/dev/null | openssl x509 -outform PEM > "$cert_file"; then
    echo "Cert saved in $cert_file"

    # Restart docker to apply change
    systemctl restart docker
    echo "Docker had been restarted."
else
    echo "Error: Cannot get cert from $registry_url:$registry_port"
    exit 1
fi