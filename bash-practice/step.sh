#!/bin/bash
echo "step 1: start"
ls /does-not-exist
echo "step 2: exit code of ls was $?"
echo "step 3: end"
