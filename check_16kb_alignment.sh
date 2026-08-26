#!/bin/bash

# Base directory
base_dir="./build"

echo "🔍 Searching for .so files in: $base_dir"
echo "Looking for libraries with alignment: Align 2**12"
echo "--------------------------------------------------"

# Find all .so files under the intermediates directory
find "$base_dir" -name "*.so" | while read -r so_file; do
  # Capture lines containing "Align 2**12"
  align_output=$(llvm-objdump -p "$so_file" 2>/dev/null | grep "Align 2\*\*12")

  # If such lines are found, print the file path and lines
  if [[ -n "$align_output" ]]; then
    echo "❗ Misaligned: $so_file"
    echo "$align_output"
    echo "--------------------------------------------------"
  fi
done

echo "✅ Done."