#!/bin/bash
set -o pipefail
ls /does-not-exist 2>/dev/null | wc -l
echo "exit code of the pipeline: $?"
