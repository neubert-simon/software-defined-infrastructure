#!/bin/bash
until ssh \
    -i "${pk}" \
    -o "UserKnownHostsFile=\"${exDir}/gen/${serverDir}/known_hosts\"" \
    -o BatchMode=yes \
    -o ConnectTimeout=5 \
    -o ServerAliveInterval=5 \
    -o ServerAliveCountMax=3 \
    "${user}@${host}" \
    "cloud-init status --wait && nc -z -w 3 '${interface}' 3142"
  do
     sleep 8 # wait 8 second for next poll
     echo "apt-cacher-ng not ready ..."
  done

echo "apt-cacher-ng service ready"