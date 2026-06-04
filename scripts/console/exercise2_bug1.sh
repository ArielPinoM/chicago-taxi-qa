#!/bin/bash
# exercise2_bug1.sh
# Exercise 2 — Console
# Objective: Isolate logs from 30/12/2019 containing 400 and 500 errors into separate files

# Create directory structure
mkdir ~/bug1
mkdir ~/bug1/events

# Extract all logs from 30/12/2019
grep -R '30/12/2019' ./logs/2019/12/ > ~/bug1/main.txt

# Classify by status code
grep ' 400 ' ~/bug1/main.txt > ~/bug1/events/400.txt
grep ' 500 ' ~/bug1/main.txt > ~/bug1/events/500.txt