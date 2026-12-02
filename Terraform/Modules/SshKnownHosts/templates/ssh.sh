#!/bin/bash

ssh -i "${pk}" -o "UserKnownHostsFile=\"${exDir}/gen/${serverDir}/known_hosts\"" ${user}@${ip} "$@"