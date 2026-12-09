#!/bin/bash
set -e
echo "step 1: start"
ls /does-not-exist
echo "step 2: this line should not print"
