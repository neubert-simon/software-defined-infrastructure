#!/bin/bash
echo "Waiting for apt-cacher-ng ..."
while ! nc -z ${interface} 3142;
  do
     sleep 8 # wait 8 second for next poll
     echo "apt-cacher-ng not yet ready ..."
  done

echo "apt-cacher-ng service ready"
exit 0