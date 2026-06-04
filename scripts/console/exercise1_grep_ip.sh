#!/bin/bash
# exercise1_grep_ip.sh
# Exercise 1 — Console
# Objective: Find all requests from IPs with prefix 233.201
# Directory: ~/logs/2019/12/ (recursive search — day unknown)

grep -RE '(^|[^\.])233\.201' ~/logs/2019/12/