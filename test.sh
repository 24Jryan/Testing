#!/bin/bash

cd "/Users/jackryan/Documents/Visual Studio/test"

curl -L \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${GITHUB_TOKEN}" \
  -o artifact.zip \
  $WIN_EXE_URL
