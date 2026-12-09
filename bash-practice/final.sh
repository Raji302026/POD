#!/bin/bash
set -euo pipefail
echo "step 1: start"
ls /does-not-exist 2>/dev/null | wc -l
echo "step 2: should not print"
