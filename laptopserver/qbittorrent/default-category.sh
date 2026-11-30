#!/bin/sh
[ -n "$2" ] && exit 0
curl -fsS --data "hashes=$1&category=manual" http://localhost:8080/api/v2/torrents/setCategory
