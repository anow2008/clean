#!/bin/sh
# Aggressive cache drop and reclaimable memory cleanup on Vu+ Zero 4K

free_before=$(awk '/MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
[ -z "$free_before" ] && free_before=$(free -m | awk '/Mem:/ {print $4}')

echo "=========================================="
echo "Cleaning all reclaimable cache..."
echo "Available/Free RAM before: ${free_before} MB"

# 1. Flush dirty buffers to disk
sync

# 2. Drop pagecache, dentries, and inodes
echo 3 > /proc/sys/vm/drop_caches 2>/dev/null

# 3. Ask kernel to drop clean cache pages if supported
if [ -w /proc/sys/vm/compact_memory ]; then
    echo 1 > /proc/sys/vm/compact_memory 2>/dev/null
fi

free_after=$(awk '/MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
[ -z "$free_after" ] && free_after=$(free -m | awk '/Mem:/ {print $4}')

echo "------------------------------------------"
echo "Done!"
echo "Available/Free RAM after:  ${free_after} MB"
echo "=========================================="

exit 0
