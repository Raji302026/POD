#!/bin/bash
ls /does-not-exist 2>/dev/null | wc -l
echo "exit code of the pipeline: $?"
